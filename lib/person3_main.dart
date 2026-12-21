// Optional entry point to test Person 3 without changing the team's main.dart.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'screens/auth_screens.dart';
import 'screens/planned_trips_screen.dart';
import 'screens/profile_screens.dart';
import 'services/auth_logic.dart';
import 'theme.dart';

// ملف تشغيل مستقل لتجربة Person 3 من غير تغيير main.dart الأصلي؛ بنهيئ Firebase قبل تشغيل التطبيق.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    // إعادة استخدام AuthProvider الخاص بـ Person 1 لتسجيل الدخول والبروفايل.
    ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: const Person3DemoApp(),
    ),
  );
}

// تجهيز نسخة الاختبار الخاصة بـ Person 3 باستخدام الثيم وشاشات تسجيل الدخول الأصلية.
class Person3DemoApp extends StatelessWidget {
  const Person3DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Travel App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      initialRoute: '/',
      // Navigation: تعريف مسارات الشاشات، وبعد تسجيل الدخول نفتح My Trips في نسخة الاختبار.
      routes: {
        '/': (_) => const SplashScreen(),
        '/login': (_) => const LoginScreen(),
        '/signup': (_) => const SignUpScreen(),
        '/forgot-password': (_) => const ForgotPasswordScreen(),
        '/home': (_) => const PlannedTripsScreen(showProfile: true),
        '/profile': (_) => const ProfileScreen(),
        '/edit-profile': (_) => const EditProfileScreen(),
      },
    );
  }
}
