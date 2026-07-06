import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ahmed/core/features/screens/attconfirmed.dart';
import 'package:ahmed/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FaceRecognitionPage extends StatefulWidget {
  final Map<String, dynamic>? lectureData;
  const FaceRecognitionPage({super.key, this.lectureData});

  @override
  State<FaceRecognitionPage> createState() => _FaceRecognitionPageState();
}

class _FaceRecognitionPageState extends State<FaceRecognitionPage>
    with SingleTickerProviderStateMixin {
  double progress = 0.0;
  late Timer timer;
  late AnimationController _controller;
  bool _isSubmitting = false;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();

    timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (progress >= 1) {
        timer.cancel();
        _completeRecognition();
      } else {
        setState(() {
          progress += 0.01;
        });
      }
    });

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  Future<void> _completeRecognition() async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final studentId = prefs.getString('student_id') ?? "unknown";
      final sessionId = widget.lectureData?['id']?.toString() ?? "unknown";

      final result = await _apiService.submitAttendance(
        sessionId: sessionId,
        studentId: studentId,
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => AttendanceConfirmedPage(
              attendanceDetails: {
                ...(widget.lectureData ?? {}),
                'check_in_no': result['check_in_number'] ?? "#${result['id'] ?? '23'}",
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${e.toString()}")),
        );
      }
    }
  }

  @override
  void dispose() {
    timer.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(253, 97, 69, 90),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text(
              "Face Recognition",
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 40),
            ScaleTransition(
              scale: Tween(begin: 0.95, end: 1.05).animate(_controller),
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white54, width: 3),
                ),
                child: const Icon(Icons.face, size: 90, color: Colors.white54),
              ),
            ),
            const SizedBox(height: 40),
            Text(
              "${(progress * 100).toInt()}%",
              style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 50),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: const Color.fromARGB(244, 231, 225, 231),
                color: const Color(0xFF32E875),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "Scanning your face...",
              style: TextStyle(color: Colors.white70),
            ),
            if (_isSubmitting) ...[
              const SizedBox(height: 20),
              const CircularProgressIndicator(color: Colors.white),
              const SizedBox(height: 10),
              const Text(
                "Recording attendance...",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ],
            const Spacer(),
            Container(
              margin: const EdgeInsets.all(40),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Row(
                children: [
                  Icon(Icons.lightbulb, color: Colors.amber),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Keep your face centered on the screen and facing forward.",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
