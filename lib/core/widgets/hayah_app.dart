import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../../screens/eligibility_screen.dart';
import '../../screens/emergency_feed_screen.dart';
import '../../screens/home_screen.dart';
import '../../screens/hospitals_screen.dart';
import '../../screens/login_screen.dart';
import '../../screens/profile_screen.dart';
import '../../screens/register_screen.dart';
import '../../screens/splash_screen.dart';
import '../../screens/welcome_screen.dart';
import '../app_settings.dart';
import '../constants/app_constants.dart';
import '../../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class HayahApp extends StatelessWidget {
  const HayahApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;

    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        // بنقول للألوان الوضع الحالي قبل ما الشاشات تتبني.
        AppColors.applyMode(settings.isDark);

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          locale: settings.locale,
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: settings.themeMode,
          home: const SplashScreen(),
          routes: {
            WelcomeScreen.routeName: (_) => const WelcomeScreen(),
            EligibilityScreen.routeName: (_) => const EligibilityScreen(),
            HomeScreen.routeName: (_) => const HomeScreen(),
            EmergencyFeedScreen.routeName: (_) => const EmergencyFeedScreen(),
            HospitalsScreen.routeName: (_) => const HospitalsScreen(),
            LoginScreen.routeName: (_) => const LoginScreen(),
            RegisterScreen.routeName: (_) => const RegisterScreen(),
            ProfileScreen.routeName: (context) => ProfileScreen(
              onLogout: () async {
                await AuthService().logout();
                if (!context.mounted) return;
                Navigator.of(context).pushNamedAndRemoveUntil(
                  WelcomeScreen.routeName,
                  (_) => false,
                );
              },
            ),
          },
        );
      },
    );
  }
}
