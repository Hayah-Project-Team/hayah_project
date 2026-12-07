import 'package:flutter/material.dart';

import '../../screens/emergency_feed_screen.dart';
import '../../screens/eligibility_screen.dart';
import '../../screens/home_screen.dart';
import '../../screens/hospitals_screen.dart';
import '../constants/app_constants.dart';
import '../theme/app_theme.dart';
import 'auth_gate.dart';

class HayahApp extends StatelessWidget {
  const HayahApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      theme: AppTheme.light,
      home: const AuthGate(),
      routes: {
        HomeScreen.routeName: (_) => const HomeScreen(),
        EligibilityScreen.routeName: (_) => const EligibilityScreen(),
        EmergencyFeedScreen.routeName: (_) => const EmergencyFeedScreen(),
        HospitalsScreen.routeName: (_) => const HospitalsScreen(),
      },
    );
  }
}
