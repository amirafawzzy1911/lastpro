import 'package:ahmed/core/features/screens/facereco.dart';
import 'package:ahmed/core/features/screens/forgot_pass.dart';
import 'package:ahmed/core/routing/route.dart';
import 'package:ahmed/core/features/screens/signin_page/sign_in.dart';
import 'package:ahmed/core/features/screens/welcome.dart';
import 'package:ahmed/core/features/screens/my_profile.dart';
import 'package:ahmed/core/features/screens/lectures_screen.dart';
import 'package:ahmed/core/features/screens/otp_verification_screen.dart';
import 'package:ahmed/core/features/screens/attconfirmed.dart';
import 'package:ahmed/core/features/screens/weekly_schedule_screen.dart';
import 'package:ahmed/core/features/screens/notifications_screen.dart';
import 'package:ahmed/core/features/screens/qr_scanner_screen.dart';
import 'package:flutter/material.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.welcome:
        return MaterialPageRoute(builder: (_) => const WelcomePage());
      case Routes.signIn:
        return MaterialPageRoute(builder: (_) => const SignInPage());
      case Routes.forgotPass:
        return MaterialPageRoute(builder: (_) => const ForgetPasswordPage());
      case Routes.myProfile:
        return MaterialPageRoute(builder: (_) => const MyProfile());
      case Routes.lectures:
      case Routes.home:
        return MaterialPageRoute(builder: (_) => const LecturesScreen());
      case Routes.weeklySchedule:
        return MaterialPageRoute(builder: (_) => const WeeklyScheduleScreen());
      // case Routes.notifications:
      //   return MaterialPageRoute(builder: (_) => const NotificationsScreen());
      case Routes.qrScanner:
        final lectureData = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(builder: (_) => QRScannerScreen(lectureData: lectureData));
      case Routes.otp:
        final email = settings.arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (context) => OtpVerificationScreen(email: email),
        );
      case Routes.faceReco:
        return MaterialPageRoute(builder: (_) => const FaceRecognitionPage());
      case Routes.attConfirmed:
        return MaterialPageRoute(
          builder: (_) => const AttendanceConfirmedPage(),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
