import 'package:ahmed/models/session.dart';

class AttendanceRecord {
  final String id;
  final String status;
  final DateTime? timestamp;
  final Session? session;

  AttendanceRecord({
    required this.id,
    required this.status,
    this.timestamp,
    this.session,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id']?.toString() ?? '',
      status: json['status']?.toString().toUpperCase() ?? 'ABSENT',
      timestamp: json['timestamp'] != null ? DateTime.tryParse(json['timestamp'].toString()) : null,
      session: json['session'] != null ? Session.fromJson(json['session']) : null,
    );
  }

  bool get isPresent => status == 'PRESENT' || status == 'LATE';
}
