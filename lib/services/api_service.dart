import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ahmed/models/student.dart';
import 'package:ahmed/models/session.dart';

class ApiService {
  static const String baseUrl = 'https://attendobackend-production.up.railway.app/api';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // --- Auth Section ---
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'accept': '*/*', 'Content-Type': 'application/json'},
        body: jsonEncode({'email': email.trim(), 'password': password.trim()}),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final prefs = await SharedPreferences.getInstance();
        if (data['token'] != null) {
          await prefs.setString('auth_token', data['token']);
          await prefs.setString('user_email', email.trim());
        }
        await getCurrentUser();
        return data;
      } else {
        throw Exception(data['message'] ?? 'Login failed');
      }
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<Student?> getCurrentUser() async {
    try {
      final token = await _getToken();
      if (token == null) return null;
      final response = await http.get(
        Uri.parse('$baseUrl/auth/me'),
        headers: {'accept': '*/*', 'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final student = Student.fromJson(data);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('student_name', student.fullName);
        await prefs.setString('student_id', student.id);
        await prefs.setString('student_code', student.studentCode);
        if (student.classId != null) await prefs.setString('student_class_id', student.classId!);
        if (student.className != null) await prefs.setString('user_class_name', student.className!);
        if (student.departmentName != null) await prefs.setString('user_department', student.departmentName!);
        if (student.email.isNotEmpty) await prefs.setString('user_email', student.email);
        return student;
      }
      return null;
    } catch (e) { return null; }
  }

  // --- Data Section ---
  Future<List<Session>> getLectures({String? classId}) async {
    try {
      final token = await _getToken();
      final Map<String, Session> uniqueSessions = {};

      // 1. Live Sessions - High Priority for current status
      try {
        String liveUrl = '$baseUrl/live/my-sessions';
        if (classId != null && classId.isNotEmpty) liveUrl += '?classId=$classId';
        final liveRes = await http.get(
          Uri.parse(liveUrl),
          headers: {'accept': '*/*', 'Authorization': 'Bearer $token'},
        );
        if (liveRes.statusCode == 200) {
          final dynamic decoded = jsonDecode(liveRes.body);
          final List list = decoded is List ? decoded : (decoded['data'] ?? []);
          for (var item in list) {
            final session = Session.fromJson(item);
            if (session.id.isNotEmpty) uniqueSessions[session.id] = session;
          }
        }
      } catch (e) { debugPrint("Live fetch error: $e"); }

      // 2. Scheduled Sessions with classId filter
      String url = '$baseUrl/sessions';
      if (classId != null && classId.isNotEmpty) url += '?classId=$classId';

      final response = await http.get(Uri.parse(url), headers: {'accept': '*/*', 'Authorization': 'Bearer $token'});
      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        final List list = decoded is List ? decoded : (decoded['data'] ?? []);
        for (var json in list) {
          final session = Session.fromJson(json);
          // IF the session is already in uniqueSessions (from live list), 
          // we update it ONLY if the new data says it's CLOSED/FINISHED
          if (session.id.isNotEmpty) {
            if (!uniqueSessions.containsKey(session.id) || 
                session.status == 'CLOSED' || 
                session.status == 'FINISHED') {
              uniqueSessions[session.id] = session;
            }
          }
        }
      }
      return uniqueSessions.values.toList();
    } catch (e) { return []; }
  }

  Future<List<dynamic>> getWeeklySchedule({String? classId}) async {
    try {
      final token = await _getToken();
      String url = classId != null ? '$baseUrl/sessions?classId=$classId' : '$baseUrl/schedules';
      final response = await http.get(Uri.parse(url), headers: {'accept': '*/*', 'Authorization': 'Bearer $token'});
      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        return decoded is List ? decoded : (decoded['data'] ?? []);
      }
      return [];
    } catch (e) { return []; }
  }

  Future<List<dynamic>> getModules({String? classId}) async {
    try {
      final token = await _getToken();
      String url = classId != null ? '$baseUrl/sessions?classId=$classId' : '$baseUrl/modules';
      final response = await http.get(Uri.parse(url), headers: {'accept': '*/*', 'Authorization': 'Bearer $token'});
      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        final List list = decoded is List ? decoded : (decoded['data'] ?? []);
        if (classId != null) {
          final Map<String, dynamic> uniqueModules = {};
          for (var session in list) {
            final module = session['module'];
            if (module != null && module['id'] != null) uniqueModules[module['id'].toString()] = module;
          }
          return uniqueModules.values.toList();
        }
        return list;
      }
      return [];
    } catch (e) { return []; }
  }

  // --- Other ---
  Future<Map<String, dynamic>> verifyOTP(String email, String otp) async {
    final response = await http.post(Uri.parse('$baseUrl/auth/verify-otp'), headers: {'accept': '*/*', 'Content-Type': 'application/json'}, body: jsonEncode({'email': email.trim(), 'otp': otp.trim()}));
    return jsonDecode(response.body);
  }
  Future<void> requestPasswordReset(String email) async { await http.post(Uri.parse('$baseUrl/auth/forgot-password'), headers: {'accept': '*/*', 'Content-Type': 'application/json'}, body: jsonEncode({'email': email.trim()})); }
  Future<void> resendOTP(String email) async { await http.post(Uri.parse('$baseUrl/auth/resend-otp'), headers: {'accept': '*/*', 'Content-Type': 'application/json'}, body: jsonEncode({'email': email.trim()})); }
  Future<void> changePassword(String currentPassword, String newPassword) async {
    final token = await _getToken();
    await http.post(Uri.parse('$baseUrl/auth/reset-password'), headers: {'accept': '*/*', 'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}, body: jsonEncode({'newPassword': newPassword}));
  }
  Future<Map<String, dynamic>> getStudentProfile(String id) async {
    final token = await _getToken();
    final response = await http.get(Uri.parse('$baseUrl/students/$id'), headers: {'accept': '*/*', 'Authorization': 'Bearer $token'});
    return jsonDecode(response.body);
  }
  Future<List<dynamic>> getNotifications() async {
    try {
      final token = await _getToken();
      final response = await http.get(Uri.parse('$baseUrl/notifications'), headers: {'accept': '*/*', 'Authorization': 'Bearer $token'});
      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        return decoded is List ? decoded : (decoded['data'] ?? []);
      }
      return [];
    } catch (e) { return []; }
  }
  Future<List<dynamic>> getAttendanceHistory(String studentId) async {
    try {
      final token = await _getToken();
      final response = await http.get(Uri.parse('$baseUrl/students/$studentId/attendance'), headers: {'accept': '*/*', 'Authorization': 'Bearer $token'});
      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        return decoded is List ? decoded : (decoded['data'] ?? []);
      }
      return [];
    } catch (e) { return []; }
  }
  Future<Map<String, dynamic>> submitAttendance({String? sessionId, String? studentId, String? qrToken}) async {
    final token = await _getToken();
    if (qrToken != null) {
      final response = await http.post(Uri.parse('$baseUrl/live/join'), headers: {'accept': 'application/json', 'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}, body: jsonEncode({'token': qrToken}));
      return jsonDecode(response.body);
    } else {
      final response = await http.post(Uri.parse('$baseUrl/attendance'), headers: {'accept': 'application/json', 'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}, body: jsonEncode({'studentId': int.tryParse(studentId ?? '0'), 'sessionId': int.tryParse(sessionId ?? '0'), 'status': 'PRESENT', 'date': DateTime.now().toIso8601String()}));
      return jsonDecode(response.body);
    }
  }
}
