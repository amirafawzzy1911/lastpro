import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageManager {
  static final LanguageManager _instance = LanguageManager._internal();
  factory LanguageManager() => _instance;
  LanguageManager._internal();

  final ValueNotifier<Locale> localeNotifier = ValueNotifier(const Locale('en'));

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final bool isArabic = prefs.getBool('is_arabic') ?? false;
    localeNotifier.value = isArabic ? const Locale('ar') : const Locale('en');
  }

  Future<void> changeLanguage(bool isArabic) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_arabic', isArabic);
    localeNotifier.value = isArabic ? const Locale('ar') : const Locale('en');
  }

  bool get isArabic => localeNotifier.value.languageCode == 'ar';

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'welcome': 'Welcome back',
      'lectures': 'Lectures',
      'schedule': 'Weekly Schedule',
      'notifications': 'Notifications',
      'menu': 'Menu',
      'profile': 'Profile',
      'term_attendance': 'Term Attendance',
      'language': 'Language',
      'logout': 'Logout',
      'scan_now': 'Scan Now',
      'live_now': 'Live Now',
      'upcoming': 'Upcoming Lectures',
      'attendance_overview': 'Attendance Overview',
      'overall_rate': 'Overall Attendance Rate',
      'total': 'Total',
      'present': 'Present',
      'absent': 'Absent',
      'select_language': 'Select Language',
      'logout_confirm_title': 'Logout',
      'logout_confirm_msg': 'Are you sure you want to logout?',
      'yes': 'Yes',
      'no': 'No',
    },
    'ar': {
      'welcome': 'مرحباً بك',
      'lectures': 'المحاضرات',
      'schedule': 'الجدول الأسبوعي',
      'notifications': 'التنبيهات',
      'menu': 'القائمة',
      'profile': 'الملف الشخصي',
      'term_attendance': 'سجل الحضور',
      'language': 'اللغة',
      'logout': 'تسجيل الخروج',
      'scan_now': 'فحص الآن',
      'live_now': 'مباشر الآن',
      'upcoming': 'المحاضرات القادمة',
      'attendance_overview': 'ملخص الحضور',
      'overall_rate': 'نسبة الحضور الإجمالية',
      'total': 'إجمالي',
      'present': 'حاضر',
      'absent': 'غائب',
      'select_language': 'اختر اللغة',
      'logout_confirm_title': 'تسجيل الخروج',
      'logout_confirm_msg': 'هل أنت متأكد أنك تريد تسجيل الخروج؟',
      'yes': 'نعم',
      'no': 'لا',
    }
  };

  String translate(String key) {
    return _localizedValues[localeNotifier.value.languageCode]?[key] ?? key;
  }
}
