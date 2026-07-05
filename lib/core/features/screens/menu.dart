import 'package:flutter/material.dart';
import 'termatt.dart';
import 'my_profile.dart';
import 'package:ahmed/core/features/screens/lectures_screen.dart';
import 'package:ahmed/core/features/screens/weekly_schedule_screen.dart';
import 'package:ahmed/core/features/screens/notifications_screen.dart';
import 'package:ahmed/core/features/widgets/header_background.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ahmed/core/routing/route.dart';
import 'package:url_launcher/url_launcher.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  String _name = "Student Name";
  String _studentCode = "Code";
  String _studentId = "ID";
  String _role = "STUDENT";
  String _department = "Information Technology";
  bool _isArabic = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _name = prefs.getString('student_name') ?? "Student Name";
      _studentCode = prefs.getString('student_code') ?? "Academic Code";
      _studentId = prefs.getString('student_id') ?? "ID";
      _role = prefs.getString('user_role') ?? "STUDENT";
      _department = prefs.getString('user_department') ?? "Information Technology";
      _isArabic = prefs.getBool('is_arabic') ?? false;
    });
  }

  Future<void> _showLanguageDialog() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _isArabic ? "اختر اللغة" : "Select Language",
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.language, color: Colors.blue),
                title: const Text("English"),
                trailing: !_isArabic ? const Icon(Icons.check, color: Colors.green) : null,
                onTap: () {
                  _setLanguage(false);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.language, color: Colors.green),
                title: const Text("العربية"),
                trailing: _isArabic ? const Icon(Icons.check, color: Colors.green) : null,
                onTap: () {
                  _setLanguage(true);
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Future<void> _setLanguage(bool isArabic) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isArabic = isArabic;
    });
    await prefs.setBool('is_arabic', isArabic);
  }

  @override
  Widget build(BuildContext context) {
    const bgGray = Color(0xFFF8F9FB);
    const headerColor = Color(0xFF6F6AA8); // Header Purple/Slate color
    const textDark = Color(0xFF32324D);
    const textGrey = Color(0xFF8E8E93);

    return Scaffold(
      backgroundColor: bgGray,
      body: Stack(
        children: [
          const HeaderBackground(),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Area
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  child: Row(
                    children: [
                      const Icon(Icons.menu, color: Colors.white, size: 28),
                      const SizedBox(width: 12),
                      Text(
                        _isArabic ? 'القائمة' : 'Menu',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 40),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      // Profile Card
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 36,
                            backgroundColor: Color(0xFFF2F2F5),
                            child: Icon(Icons.person, size: 38, color: Color(0xFF9091B6)),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 22,
                                    color: headerColor, // Name in header color
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _department,
                                  style: const TextStyle(color: textGrey, fontSize: 14),
                                ),
                                Text(
                                  _studentCode,
                                  style: const TextStyle(color: textGrey, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 40),

                      _menuItem(
                        context,
                        Icons.person_outline,
                        _isArabic ? "الحساب الشخصي" : "Profile",
                        _isArabic ? "إدارة حسابك" : "Manage your account",
                        const MyProfile(),
                      ),
                      const SizedBox(height: 16),
                      _menuItem(
                        context,
                        Icons.fact_check_outlined,
                        _isArabic ? "سجل الحضور" : "Term Attendance",
                        _isArabic ? "عرض سجلات الحضور" : "View attendance records",
                        const TermAttendancePage(),
                      ),
                      const SizedBox(height: 16),
                      _menuItem(
                        context,
                        Icons.language,
                        _isArabic ? "اللغة" : "Language",
                        _isArabic ? "العربية - English" : "English - العربية",
                        const SizedBox(),
                        onTap: _showLanguageDialog,
                      ),
                      const SizedBox(height: 16),
                      _menuItem(
                        context,
                        Icons.help_outline,
                        _isArabic ? "المساعدة والدعم" : "Help & Support",
                        _isArabic ? "الأسئلة الشائعة والإرشادات" : "FAQs and guides",
                        const SizedBox(),
                      ),
                      const SizedBox(height: 16),
                      _menuItem(
                        context,
                        Icons.info_outline,
                        _isArabic ? "الإصدار" : "Version",
                        "${_isArabic ? 'إصدار التطبيق' : 'App version'} 1.0.0",
                        const SizedBox(),
                      ),
                      
                      const SizedBox(height: 30),
                      
                      // Logout Button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE78383), // Salmon color from design
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          onPressed: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                title: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold)),
                                content: const Text('Are you sure you want to logout?'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFE78383), 
                                      foregroundColor: Colors.white, 
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                                    ),
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text('Logout'),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed == true) {
                              final prefs = await SharedPreferences.getInstance();
                              await prefs.clear();
                              if (mounted) {
                                Navigator.pushNamedAndRemoveUntil(context, Routes.signIn, (route) => false);
                              }
                            }
                          },
                          child: Text(_isArabic ? "تسجيل الخروج" : "Logout", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Bottom Navigation Bar
          Positioned(
            left: 20,
            right: 20,
            bottom: 30,
            child: Container(
              height: 68,
              decoration: BoxDecoration(
                color: const Color(0xFF9091B6),
                borderRadius: BorderRadius.circular(34),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildNavItem(context, Icons.home_outlined, false, onTap: () {
                    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LecturesScreen()), (route) => false);
                  }),
                  _buildNavItem(context, Icons.calendar_today_outlined, false, onTap: () {
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const WeeklyScheduleScreen()));
                  }),
                  // _buildNavItem(context, Icons.notifications_none, false, hasNotification: false, onTap: null), // Disabled Notifications
                  _buildNavItem(context, Icons.menu, true),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuItem(BuildContext context, IconData icon, String title, String subtitle, Widget page, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap ?? () {
        if (page is! SizedBox) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => page)).then((_) => _loadUserData());
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF2F2F5),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xFF9091B6), size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF32324D),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF8E8E93),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFFB0B0C0)),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, IconData icon, bool isActive, {bool hasNotification = false, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.topRight,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4, right: 4),
            child: Icon(icon, color: isActive ? Colors.white : Colors.white70, size: 28),
          ),
          if (hasNotification)
            Positioned(
              right: 2,
              top: 2,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: const Color(0xFFE78383),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF9091B6), width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
