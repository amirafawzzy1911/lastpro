import 'package:flutter/material.dart';
import 'package:ahmed/core/features/screens/menu.dart';
import 'package:ahmed/core/features/screens/lectures_screen.dart';
// import 'package:ahmed/core/features/screens/notifications_screen.dart';
import 'package:ahmed/core/features/widgets/header_background.dart';
import 'package:ahmed/services/api_service.dart';
import 'package:ahmed/models/session.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class WeeklyScheduleScreen extends StatefulWidget {
  const WeeklyScheduleScreen({super.key});

  @override
  State<WeeklyScheduleScreen> createState() => _WeeklyScheduleScreenState();
}

class _WeeklyScheduleScreenState extends State<WeeklyScheduleScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  List<Session> _allSchedules = [];
  String _errorMessage = "";
  final List<String> _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  String _selectedDay = 'Monday';
  String _studentClassName = "Academic Class";

  @override
  void initState() {
    super.initState();
    _setToday();
    _loadSchedule();
  }

  void _setToday() {
    final now = DateTime.now();
    _selectedDay = _days[now.weekday - 1];
  }

  Future<void> _loadSchedule() async {
    setState(() { _isLoading = true; _errorMessage = ""; });
    try {
      final prefs = await SharedPreferences.getInstance();
      final classId = prefs.getString('student_class_id');
      _studentClassName = prefs.getString('user_class_name') ?? "Academic Class";
      
      final data = await _apiService.getWeeklySchedule(classId: classId);
      setState(() { 
        _allSchedules = data.map((json) => Session.fromJson(json)).toList(); 
        if (_allSchedules.isEmpty) _errorMessage = "No schedules found for your class.";
      });
    } catch (e) {
      setState(() => _errorMessage = "Connection error.");
    } finally { setState(() => _isLoading = false); }
  }

  List<Session> get _dayFiltered {
    if (_allSchedules.isEmpty) return [];
    
    // Mapping: Monday=1, ..., Sunday=7
    int targetDay = _days.indexOf(_selectedDay) + 1;
    
    return _allSchedules.where((s) => s.dayOfWeek == targetDay).toList();
  }

  String _formatTime(String t) {
    if (t.isEmpty) return "N/A";
    if (t.contains('T')) {
      try {
        final dt = DateTime.parse(t);
        return DateFormat('h:mm a').format(dt);
      } catch (_) {
        return t.split('T').last.substring(0, 5);
      }
    }
    return t;
  }

  String _calculateDuration(String start, String end) {
    try {
      final sT = start.contains('T') ? start.split('T').last : start;
      final eT = end.contains('T') ? end.split('T').last : end;
      if (sT.contains(':') && eT.contains(':')) {
        final sP = sT.split(':');
        final eP = eT.split(':');
        final diff = (int.parse(eP[0]) * 60 + int.parse(eP[1])) - (int.parse(sP[0]) * 60 + int.parse(sP[1]));
        final h = diff / 60.0;
        return h == h.toInt() ? "${h.toInt()}h" : "${h.toStringAsFixed(1)}h";
      }
    } catch (_) {}
    return "2h";
  }

  @override
  Widget build(BuildContext context) {
    const bgGray = Color(0xFFF8F9FB);
    const accentPurple = Color(0xFF7C7A9B);
    const textGray = Color(0xFF8E8E93);
    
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
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, color: Colors.white, size: 28),
                      const SizedBox(width: 12),
                      const Text('Weekly Schedule', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 50),
                // Day Selector
                SizedBox(
                  height: 44,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _days.length,
                    itemBuilder: (context, index) {
                      final day = _days[index];
                      bool isSel = day == _selectedDay;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedDay = day),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: isSel ? accentPurple : Colors.white, borderRadius: BorderRadius.circular(22)),
                            child: Text(day, style: TextStyle(color: isSel ? Colors.white : textGray, fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 30),
                Expanded(
                  child: _isLoading 
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF9091B6))) 
                  : RefreshIndicator(
                      onRefresh: _loadSchedule,
                      child: _dayFiltered.isEmpty 
                        ? Center(child: Text(_errorMessage.isNotEmpty ? _errorMessage : "No classes for $_selectedDay", style: const TextStyle(color: textGray)))
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            itemCount: _dayFiltered.length,
                            itemBuilder: (context, index) {
                              final s = _dayFiltered[index];
                              final startStr = _formatTime(s.startTime);
                              final timeRange = "$startStr - ${_formatTime(s.endTime)}";
                              final duration = _calculateDuration(s.startTime, s.endTime);
                              
                              return _ScheduleCard(
                                startTime: startStr,
                                title: s.title,
                                className: s.className ?? "Academic Class",
                                location: s.roomName ?? "Hall A-101",
                                timeRange: timeRange,
                                instructor: s.instructorName ?? "N/A",
                                dayInfo: "$_selectedDay • $duration",
                              );
                            },
                          ),
                    ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 30, left: 20, right: 20,
            child: Container(
              height: 68,
              decoration: BoxDecoration(color: const Color(0xFF9091B6), borderRadius: BorderRadius.circular(34)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _navIcon(context, Icons.home_outlined, onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LecturesScreen()))),
                  _navIcon(context, Icons.calendar_today, isActive: true),
                  // _navIcon(context, Icons.notifications_none), // Disabled Notifications
                  _navIcon(context, Icons.menu, onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MenuPage()))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _navIcon(BuildContext ctx, IconData i, {bool isActive = false, VoidCallback? onTap}) => GestureDetector(onTap: onTap, child: Icon(i, color: isActive ? Colors.white : Colors.white70, size: 28));
}

class _ScheduleCard extends StatelessWidget {
  final String startTime, title, className, location, timeRange, instructor, dayInfo;
  const _ScheduleCard({
    required this.startTime, required this.title, required this.className, 
    required this.location, required this.timeRange, required this.instructor, required this.dayInfo
  });

  @override
  Widget build(BuildContext context) {
    const textDark = Color(0xFF32324D);
    const textLight = Color(0xFF9EA1B5);
    const accentPurple = Color(0xFF7C7A9B);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 90,
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: const BoxDecoration(
                color: Color(0xFFF2F2F7),
                borderRadius: BorderRadius.only(topLeft: Radius.circular(20), bottomLeft: Radius.circular(20)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(startTime, style: const TextStyle(color: textDark, fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 4),
                  const Text("Start", style: TextStyle(color: textLight, fontSize: 11, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textDark)),
                    const SizedBox(height: 6),
                    Text(className, style: const TextStyle(fontSize: 13, color: textLight, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 16),
                    _infoRow(Icons.location_on_outlined, location),
                    const SizedBox(height: 8),
                    _infoRow(Icons.access_time, timeRange),
                    const SizedBox(height: 8),
                    _infoRow(Icons.person_outline, instructor),
                    const SizedBox(height: 20),
                    const Divider(height: 1, color: Color(0xFFF2F2F7)),
                    const SizedBox(height: 12),
                    Text(dayInfo, style: const TextStyle(color: accentPurple, fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF9091B6)),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(color: Color(0xFF32324D), fontSize: 12, fontWeight: FontWeight.w400))),
      ],
    );
  }
}
