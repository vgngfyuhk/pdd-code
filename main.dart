import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/landing_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/patient_input_screen.dart';
import 'screens/analysis_screen.dart';
import 'screens/result_screen.dart';
import 'screens/history_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/placeholder_screen.dart';
import 'models/patient_case.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp]);
  runApp(const OpenApexApp());
}

class OpenApexApp extends StatelessWidget {
  const OpenApexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Open Apex DSS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      initialRoute: '/splash',
      routes: {
        '/splash':   (_) => const SplashScreen(),
        '/landing':  (_) => const LandingScreen(),
        '/login':    (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/home':     (_) => const HomeScreen(),
        '/patient':  (_) => const PatientInputScreen(),
        '/history':  (_) => const HistoryScreen(),
        '/settings': (_) => const SettingsScreen(),
        '/notifications': (_) => const NotificationsScreen(),
        '/decision-tree': (_) => const DecisionTreeScreen(),
        '/change-password': (_) => const ChangePasswordScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/analysis') {
          final pc = settings.arguments as PatientCase;
          return MaterialPageRoute(
              builder: (_) => AnalysisScreen(patientCase: pc));
        }
        if (settings.name == '/result') {
          final pc = settings.arguments as PatientCase;
          return MaterialPageRoute(
              builder: (_) => ResultScreen(patientCase: pc));
        }
        // Profile — handled inline in HomeScreen via bottom sheet
        if (settings.name == '/profile') {
          return MaterialPageRoute(
              builder: (_) => const HomeScreen());
        }
        return MaterialPageRoute(
            builder: (_) => const PlaceholderScreen(
                  title: 'Coming Soon',
                  icon: Icons.construction_rounded,
                ));
      },
    );
  }
}
