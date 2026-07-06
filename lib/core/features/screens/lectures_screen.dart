import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ahmed/core/features/screens/qr_scanner_screen.dart';
import 'package:ahmed/core/features/screens/weekly_schedule_screen.dart';
import 'package:ahmed/core/features/screens/notifications_screen.dart';
import 'package:ahmed/core/features/screens/menu.dart';
import 'package:ahmed/core/features/widgets/header_background.dart';
import 'package:ahmed/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ahmed/models/student.dart';
import 'package:ahmed/models/session.dart';

class LecturesScreen extends StatefulWidget {
  const LecturesScreen({super.key});

  @override
  State<LecturesScreen> createState() => _LecturesScreenState();
}

class _LecturesScreenState extends State<LecturesScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  final ApiService _apiService = ApiService();
  List<Session> _lectures = [];
  bool _isLoading = true;
  String _studentName = "";
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _loadInitialName();
    _loadData();
    
    _refreshTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _loadData(showLoading: false);
    });
  }

  Future<void> _loadInitialName() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('student_name') ?? "";
    if (name.isNotEmpty && mounted) {
      setState(() {
        _studentName = name.trim().split(' ').first;
      });
    }
  }

  Future<void> _loadData({bool showLoading = true}) async {
    if (showLoading && mounted && _lectures.isEmpty) {
      setState(() => _isLoading = true);
    }
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final studentId = prefs.getString('student_id');
      String? studentClassId = prefs.getString('student_class_id');
      
      if (studentId != null && (studentClassId == null || _studentName.isEmpty)) {
        try {
           final profileData = await _apiService.getStudentProfile(studentId);
           if (profileData != null) {
             final student = Student.fromJson(profileData);
             studentClassId = student.classId;
             if (studentClassId != null) await prefs.setString('student_class_id', studentClassId);
             
             if (mounted) {
               setState(() {
                 _studentName = student.fullName.trim().split(' ').first;
               });
             }
           }
        } catch (_) {}
      }

      final data = await _apiService.getLectures(classId: studentClassId);
      
      if (mounted) {
        setState(() {
          _lectures = data.where((item) {
            if (item.status == 'CLOSED' || item.status == 'FINISHED' || item.status == 'INACTIVE') {
              return false;
            }
            

            if (item.isLive) return true;


            int currentDayFlutter = DateTime.now().weekday; 
            int currentDayIndex = currentDayFlutter - 1; // 0=Mon
            
            final String? itemCid = item.classId?.toString();
            final String? studentCid = studentClassId?.toString();
            if (itemCid != null && studentCid != null && itemCid != studentCid) return false;

            if (item.dayOfWeek != null) {
              return item.dayOfWeek == currentDayIndex || item.dayOfWeek == currentDayFlutter;
            }
            
            return true;
          }).toList();


          _lectures.sort((a, b) {
            if (a.isLive && !b.isLive) return -1;
            if (!a.isLive && b.isLive) return 1;
            return 0;
          });

          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const bgGray = Color(0xFFF8F9FB);
    const accentRed = Color(0xFFE78383);
    const textDark = Color(0xFF32324D);

    return Scaffold(
      backgroundColor: bgGray,
      body: Stack(
        children: [
          const HeaderBackground(),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back${_studentName.isNotEmpty ? ", " + _studentName : ""}',
                        style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Here are your lectures',
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 70),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadData,
                    child: _isLoading && _lectures.isEmpty
                    ? const Center(child: CircularProgressIndicator(color: Colors.white))
                    : ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        const SizedBox(height: 100),
                        Row(
                          children: [
                            const Icon(Icons.wifi_tethering, color: accentRed, size: 22),
                            const SizedBox(width: 8),
                            const Text('Live Now', style: TextStyle(color: accentRed, fontSize: 18, fontWeight: FontWeight.w600)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ..._lectures.where((l) => l.isLive).map((lecture) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: LectureCard(
                            id: lecture.id,
                            title: lecture.title,
                            instructor: lecture.instructorName ?? "",
                            time: "${lecture.startTime} - ${lecture.endTime}",
                            students: '${lecture.attendanceCount} students',
                            location: lecture.roomName ?? "TBA",
                            isLive: true,
                            accentColor: accentRed,
                            pulseAnimation: _pulseController,
                            qrToken: lecture.qrToken,
                          ),
                        )),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            const Icon(Icons.menu_book, color: textDark, size: 22),
                            const SizedBox(width: 8),
                            const Text('Upcoming Lectures', style: TextStyle(color: textDark, fontSize: 18, fontWeight: FontWeight.w600)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ..._lectures.where((l) => !l.isLive).map((lecture) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: LectureCard(
                            id: lecture.id,
                            title: lecture.title,
                            instructor: lecture.instructorName ?? "",
                            time: "${lecture.startTime} - ${lecture.endTime}",
                            students: '-- students',
                            location: lecture.roomName ?? "TBA",
                            isLive: false,
                            accentColor: const Color(0xFF9EA1B5),
                          ),
                        )),
                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 20, right: 20, bottom: 30,
            child: Container(
              height: 68,
              decoration: BoxDecoration(color: const Color(0xFF9091B6), borderRadius: BorderRadius.circular(34), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 20, offset: const Offset(0, 10))]),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildNavItem(context, Icons.home_outlined, true),
                  _buildNavItem(context, Icons.calendar_today_outlined, false, onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const WeeklyScheduleScreen()))),
                  // _buildNavItem(context, Icons.notifications_none, false, hasNotification: false, onTap: null), // Disabled Notifications
                  _buildNavItem(context, Icons.menu, false, onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MenuPage()))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, IconData icon, bool isActive, {bool hasNotification = false, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.topRight,
        children: [
          Padding(padding: const EdgeInsets.only(top: 4, right: 4), child: Icon(icon, color: isActive ? Colors.white : Colors.white70, size: 28)),
          if (hasNotification)
            Positioned(right: 2, top: 2, child: Container(width: 8, height: 8, decoration: BoxDecoration(color: const Color(0xFFE78383), shape: BoxShape.circle, border: Border.all(color: const Color(0xFF9091B6), width: 1.5)))),
        ],
      ),
    );
  }
}

class LectureCard extends StatelessWidget {
  final String? id;
  final String title;
  final String instructor;
  final String time;
  final String students;
  final String location;
  final bool isLive;
  final Color accentColor;
  final Animation<double>? pulseAnimation;
  final String? qrToken;

  const LectureCard({super.key, this.id, required this.title, required this.instructor, required this.time, required this.students, required this.location, required this.isLive, required this.accentColor, this.pulseAnimation, this.qrToken});

  @override
  Widget build(BuildContext context) {
    const textDark = Color(0xFF32324D);
    const textGray = Color(0xFF8E8E93);

    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))]),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(width: 5, decoration: BoxDecoration(color: accentColor, borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), bottomLeft: Radius.circular(12)))),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textDark))),
                        if (isLive && pulseAnimation != null)
                          AnimatedBuilder(
                            animation: pulseAnimation!,
                            builder: (context, child) {
                              final opacity = 0.5 + (0.5 * pulseAnimation!.value);
                              return Container(width: 8, height: 8, decoration: BoxDecoration(color: Colors.red.withValues(alpha: opacity), shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.red.withValues(alpha: 0.4), blurRadius: 4 * pulseAnimation!.value, spreadRadius: 2 * pulseAnimation!.value)]));
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(instructor, style: const TextStyle(fontSize: 13, color: textGray, fontWeight: FontWeight.w400)),
                    const SizedBox(height: 12),
                    Wrap(spacing: 14, runSpacing: 8, children: [_infoItem(Icons.access_time_outlined, time), _infoItem(Icons.people_outline, students), _infoItem(Icons.apartment_outlined, location)]),
                    const SizedBox(height: 16),
                    _actionButton(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoItem(IconData icon, String text) {
    return Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 14, color: const Color(0xFFB0B0C0)), const SizedBox(width: 4), Text(text, style: const TextStyle(fontSize: 11, color: Color(0xFFB0B0C0), fontWeight: FontWeight.w500))]);
  }

  Widget _actionButton(BuildContext context) {
    final bgColor = isLive ? const Color(0xFFFDECEC) : const Color(0xFFF2F2F5);
    final buttonColor = isLive ? const Color(0xFFE78383) : const Color(0xFFC7C7CC);

    return GestureDetector(
      onTap: isLive ? () { 
        Navigator.push(
          context, 
          MaterialPageRoute(
            builder: (context) => QRScannerScreen(
              lectureData: {
                'id': id,
                'name': title,
                'instructor': instructor,
                'start_time': time,
                'location': location,
                'scanned_token': qrToken,
              },
            )
          )
        ); 
      } : null,
      child: Container(
        height: 40,
        decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(20)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Row(
            children: [
              Expanded(child: Container(color: buttonColor, alignment: Alignment.center, child: const Text('Scan Now', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)))),
              Container(width: 50, alignment: Alignment.center, child: Text(isLive ? '15:00' : '--:--', style: TextStyle(color: isLive ? const Color(0xFFE78383) : const Color(0xFFC7C7CC), fontSize: 13, fontWeight: FontWeight.bold))),
            ],
          ),
        ),
      ),
    );
  }
}
