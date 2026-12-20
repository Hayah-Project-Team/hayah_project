import 'package:flutter/material.dart';

import '../app_settings.dart';

/// Rebuilds the active screen when the app language or theme changes.
class AppSettingsBuilder extends StatelessWidget {
  const AppSettingsBuilder({super.key, required this.builder});

  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: AppSettings.instance,
    builder: (context, _) => builder(context),
  );
}
