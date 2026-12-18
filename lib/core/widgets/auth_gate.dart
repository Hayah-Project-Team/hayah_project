import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../screens/home_screen.dart';
import '../../screens/login_screen.dart';
import '../../screens/welcome_screen.dart';
import '../../services/session_preferences.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Future<Widget> _startup = _resolveStartupScreen();

  Future<Widget> _resolveStartupScreen() async {
    try {
      final rememberMe = await SessionPreferences.getRememberMe();
      final user = FirebaseAuth.instance.currentUser;

      if (user != null && rememberMe) return const HomeScreen();
      if (user != null) await FirebaseAuth.instance.signOut();
    } catch (_) {
      // If local preferences cannot be read, require an explicit login.
      return const LoginScreen();
    }

    return const WelcomeScreen();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _startup,
      builder: (context, snapshot) {
        if (snapshot.hasData) return snapshot.data!;
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
