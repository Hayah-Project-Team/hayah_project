import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../screens/home_screen.dart';
import '../../screens/welcome_screen.dart';
import 'app_settings_builder.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Future<WidgetBuilder> _startup = _resolveStartupScreen();

  Future<WidgetBuilder> _resolveStartupScreen() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) return (_) => HomeScreen();
    return (_) => WelcomeScreen();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<WidgetBuilder>(
      future: _startup,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return AppSettingsBuilder(builder: snapshot.data!);
        }
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
