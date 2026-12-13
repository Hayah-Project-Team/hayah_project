import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final page = isDark ? const Color(0xFF020617) : const Color(0xFFEEF2F7);
    final ink = isDark ? const Color(0xFFE6EDF5) : const Color(0xFF264653);
    final line = isDark ? const Color(0xFF2C3A4F) : const Color(0xFFE2E8F0);
    final card = isDark ? const Color(0xFF1B2536) : Colors.white;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'Arial',
      scaffoldBackgroundColor: page,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.teal,
        brightness: brightness,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: page,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.teal, width: 1.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? const Color(0xFF101B2A) : const Color(0xFF264653),
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 12),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
