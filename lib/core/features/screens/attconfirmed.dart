import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ahmed/core/routing/route.dart';

class AttendanceConfirmedPage extends StatefulWidget {
  final Map<String, dynamic>? attendanceDetails;
  const AttendanceConfirmedPage({super.key, this.attendanceDetails});

  @override
  State<AttendanceConfirmedPage> createState() =>
      _AttendanceConfirmedPageState();
}

class _AttendanceConfirmedPageState extends State<AttendanceConfirmedPage> {
  int seconds = 5;
  late Timer timer;
  String studentName = "user";

  @override
  void initState() {
    super.initState();
    _loadStudentName();

    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (seconds == 0) {
        timer.cancel();
        Navigator.pushNamedAndRemoveUntil(context, Routes.lectures, (route) => false);
      } else {
        setState(() {
          seconds--;
        });
      }
    });
  }

  Future<void> _loadStudentName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      studentName = prefs.getString('student_name') ?? "user";
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final details = widget.attendanceDetails;
    final moduleName = details?['name'] ?? details?['module'] ?? "Software Development";
    final location = details?['location'] ?? "Q building - lab 3";
    final time = details?['start_time'] ?? "2/6/2026 - 10:03AM";
    final checkInNo = details?['check_in_no'] ?? "#23";

    return Scaffold(
      backgroundColor: const Color(0xFF4C466A),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 60),

            Container(
              width: 140,
              height: 140,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF9BE3A1),
              ),
              child: const Icon(
                Icons.check,
                size: 80,
                color: Color(0xFF4C466A),
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              "Attendance Confirmed!",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 30),

            
            ClipRRect(
              borderRadius: BorderRadius.circular(25),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 25),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Column(
                    children: [
                      _InfoRow("Student Name", studentName),
                      const Divider(color: Colors.white24),
                      _InfoRow("Module", moduleName),
                      const Divider(color: Colors.white24),
                      _InfoRow("Location", location),
                      const Divider(color: Colors.white24),
                      _InfoRow("Date & time", time),
                      const Divider(color: Colors.white24),
                      _InfoRow("Check-in number", checkInNo),
                    ],
                  ),
                ),
              ),
            ),

            const Spacer(),

            Text(
              "Returning to Home in $seconds...",
              style: const TextStyle(color: Colors.white70),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String title;
  final String value;

  const _InfoRow(this.title, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white70)),
          Text(value, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}
