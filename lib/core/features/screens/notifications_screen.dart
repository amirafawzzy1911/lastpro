/*
import 'package:flutter/material.dart';
import 'package:ahmed/core/features/screens/lectures_screen.dart';
import 'package:ahmed/core/features/screens/weekly_schedule_screen.dart';
import 'package:ahmed/core/features/screens/menu.dart';
import 'package:ahmed/core/features/widgets/header_background.dart';
import 'package:ahmed/services/api_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final ApiService _apiService = ApiService();
  List<dynamic> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);
    try {
      final data = await _apiService.getNotifications();
      setState(() {
        if (data.isNotEmpty) {
          _notifications = data;
        } else {
          _notifications = [
            {'title': 'Lecture Started', 'description': 'Software Development lecture has started in Q building - lab 3', 'time': '5 minutes ago', 'type': 'alert'},
            {'title': 'Upcoming Lecture', 'description': 'Database Lecture starts in 30 minutes', 'time': '25 minutes ago', 'type': 'info'},
            {'title': 'Missed Attendance', 'description': 'You missed a Computer System lecture yesterday', 'time': '1 day ago', 'type': 'warning'},
          ];
        }
      });
    } catch (e) {
      debugPrint("Error loading notifications: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const bgGray = Color(0xFFF8F9FB);
    const accentRed = Color(0xFFE78383);
    const accentBlue = Color(0xFF9EA1B5);
    const accentOrange = Color(0xFFF4C277);
    return Scaffold(
      backgroundColor: bgGray,
      body: Stack(
        children: [
          const HeaderBackground(),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [const Icon(Icons.notifications_none, color: Colors.white, size: 32), const SizedBox(width: 12), const Text('Notifications', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -0.5))]), const SizedBox(height: 4), const Text('Stay updated with your latest alerts', style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w400))])),
                const SizedBox(height: 80),
                Expanded(
                  child: _isLoading ? const Center(child: CircularProgressIndicator()) : RefreshIndicator(
                      onRefresh: _loadNotifications,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        physics: const BouncingScrollPhysics(),
                        itemCount: _notifications.length,
                        itemBuilder: (context, index) {
                          final notif = _notifications[index];
                          Color accentColor = accentBlue;
                          IconData icon = Icons.notifications;
                          if (notif['type'] == 'alert') { accentColor = accentRed; icon = Icons.error_outline; }
                          else if (notif['type'] == 'warning') { accentColor = accentOrange; icon = Icons.warning_amber_rounded; }
                          else if (notif['type'] == 'info') { accentColor = accentBlue; icon = Icons.info_outline; }
                          return Padding(padding: const EdgeInsets.only(bottom: 16), child: _NotificationCard(title: notif['title'] ?? 'Notification', description: notif['description'] ?? '', time: notif['time'] ?? '', accentColor: accentColor, icon: icon));
                        },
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
              decoration: BoxDecoration(color: const Color(0xFF9091B6), borderRadius: BorderRadius.circular(34), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 10))]),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                _buildNavItem(context, Icons.home_outlined, false, onTap: () { Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LecturesScreen()), (route) => false); }),
                _buildNavItem(context, Icons.calendar_today_outlined, false, onTap: () { Navigator.push(context, MaterialPageRoute(builder: (context) => const WeeklyScheduleScreen())); }),
                _buildNavItem(context, Icons.notifications, true, hasNotification: true),
                _buildNavItem(context, Icons.menu, false, onTap: () { Navigator.push(context, MaterialPageRoute(builder: (context) => const MenuPage())); }),
              ]),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildNavItem(BuildContext context, IconData icon, bool isActive, {bool hasNotification = false, VoidCallback? onTap}) { return GestureDetector(onTap: onTap, child: Stack(alignment: Alignment.topRight, children: [Padding(padding: const EdgeInsets.only(top: 4, right: 4), child: Icon(icon, color: isActive ? Colors.white : Colors.white70, size: 28)), if (hasNotification) Positioned(right: 2, top: 2, child: Container(width: 8, height: 8, decoration: BoxDecoration(color: const Color(0xFFE78383), shape: BoxShape.circle, border: Border.all(color: const Color(0xFF9091B6), width: 1.5))))])); }
}

class _NotificationCard extends StatelessWidget {
  final String title; final String description; final String time; final Color accentColor; final IconData icon;
  const _NotificationCard({required this.title, required this.description, required this.time, required this.accentColor, required this.icon});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))], border: Border.all(color: accentColor.withOpacity(0.1), width: 1)),
      child: IntrinsicHeight(
        child: Row(children: [
          Container(width: 4, decoration: BoxDecoration(color: accentColor, borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)))),
          Expanded(child: Padding(padding: const EdgeInsets.all(16.0), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: accentColor, size: 20), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: accentColor.withOpacity(0.9))), const SizedBox(height: 4), Text(description, style: const TextStyle(fontSize: 14, color: Color(0xFF8E8E93), fontWeight: FontWeight.w400)), const SizedBox(height: 12), Text(time, style: const TextStyle(fontSize: 12, color: Color(0xFFB0B0C0)))]))]))),
        ]),
      ),
    );
  }
}
*/
