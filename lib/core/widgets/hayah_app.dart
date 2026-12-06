import 'package:flutter/material.dart';

import '../../screens/hospitals_screen.dart';
import '../../screens/eligibility_screen.dart';
import '../constants/app_constants.dart';
import '../theme/app_theme.dart';

class HayahApp extends StatelessWidget {
  const HayahApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      theme: AppTheme.light,
      initialRoute: EligibilityScreen.routeName,
      routes: {EligibilityScreen.routeName: (_) => const HospitalsScreen()},
    );
  }
}
