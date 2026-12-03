import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'firebase_options.dart';
import 'package:smart_public_complaints/screens/login_screen.dart';
import 'package:smart_public_complaints/screens/feed_screen.dart';
import 'package:smart_public_complaints/screens/admin_dashboard_screen.dart';
import 'package:smart_public_complaints/screens/admin_category_screen.dart';
import 'package:smart_public_complaints/screens/my_complaints_screen.dart';
import 'package:smart_public_complaints/screens/submit_complaint_screen.dart';
import 'package:smart_public_complaints/screens/settings_screen.dart';
import 'package:smart_public_complaints/services/app_settings.dart';
import 'package:smart_public_complaints/services/auth_service.dart';
import 'package:smart_public_complaints/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettings.instance.load();
  var firebaseReady = true;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    firebaseReady = false;
  }
  runApp(ComplaintApp(firebaseReady: firebaseReady));
}

class ComplaintApp extends StatelessWidget {
  const ComplaintApp({super.key, required this.firebaseReady});
  final bool firebaseReady;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, _) => MaterialApp(
            title: 'EZHUCHI KALAM',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            locale: AppSettings.instance.locale,
            supportedLocales: const [Locale('en'), Locale('ta')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: firebaseReady
                ? const AuthGate()
                : const LoginScreen(firebaseUnavailable: true),
            routes: {
              '/feed': (_) => const FeedScreen(),
              '/my': (_) => const MyComplaintsScreen(),
              '/submit': (_) => const SubmitComplaintScreen(),
              '/admin': (_) => const AdminDashboardScreen(),
              '/admin/categories': (_) => const AdminCategoryScreen(),
              '/settings': (_) => const SettingsScreen(),
            },
          ));
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder(
        stream: AuthService.instance.authStateChanges,
        builder: (context, snap) {
          if (!snap.hasData) return const LoginScreen();
          return FutureBuilder<String>(
            future: AuthService.instance.currentRole(),
            builder: (context, role) {
              if (role.connectionState != ConnectionState.done) {
                return const Scaffold(
                    body: Center(child: CircularProgressIndicator()));
              }
              return role.data == 'admin'
                  ? const AdminCategoryScreen()
                  : const FeedScreen();
            },
          );
        },
      );
}
