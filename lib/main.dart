import 'package:ahmed/ateendo.dart';
import 'package:ahmed/core/routing/route.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ahmed/core/localization/language_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LanguageManager().init();

  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('auth_token');

  // إذا كان التوكن موجوداً، نذهب مباشرة للهوم سكرين
  final initialRoute = (token != null && token.isNotEmpty)
      ? Routes.lectures
      : Routes.welcome;

  runApp(AteendoApp(initialRoute: initialRoute));
}
