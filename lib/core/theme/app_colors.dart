import 'package:flutter/material.dart';

/// ألوان التطبيق كلها في مكان واحد، بنفس أسماء التصميم في HTML.
///
/// الفكرة: [applyMode] بيتنادى مرة واحدة قبل بناء [MaterialApp]،
/// وباقي الشاشات بتقرأ الألوان من هنا، فأول ما الوضع يتغير كل حاجة بتتغير معاه.
class AppColors {
  AppColors._();

  static bool _dark = false;

  static bool get isDark => _dark;

  static void applyMode(bool dark) => _dark = dark;

  // ألوان البراند: ثابتة في الوضعين
  static const Color teal = Color(0xFF2A9D8F);
  static const Color tealDark = Color(0xFF1E6B62);
  static const Color coral = Color(0xFFE76F51);
  static const Color coralDark = Color(0xFFC75337);
  static const Color peach = Color(0xFFF4A261);

  // خلفيات وأسطح
  static Color get page => _dark ? const Color(0xFF020617) : const Color(0xFFEEF2F7);
  static Color get app => _dark ? const Color(0xFF0B1220) : const Color(0xFFF8F9FA);
  static Color get card => _dark ? const Color(0xFF1B2536) : Colors.white;
  static Color get panel => _dark ? const Color(0xFF0F172A) : Colors.white;
  static Color get subtle => _dark ? const Color(0xFF16202F) : const Color(0xFFF8FAFC);
  static Color get subtle2 => _dark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);

  // خطوط
  static Color get line => _dark ? const Color(0xFF2C3A4F) : const Color(0xFFE2E8F0);
  static Color get lineSoft => _dark ? const Color(0xFF22304A) : const Color(0xFFF1F5F9);

  // نصوص
  static Color get ink => _dark ? const Color(0xFFE6EDF5) : const Color(0xFF264653);
  static Color get inkSoft => _dark ? const Color(0xFFB9C5D4) : const Color(0xFF4B5D6B);
  static Color get inkMute => _dark ? const Color(0xFF8494A8) : const Color(0xFF94A3B8);

  // ألوان مشتقة
  static Color get tealSoft => _dark ? const Color(0xFF123B36) : const Color(0xFFE8F6F4);
  static Color get tealDeep => _dark ? const Color(0xFF8FE3D6) : const Color(0xFF1E6B62);
  static Color get coralSoft => _dark ? const Color(0xFF3A211B) : const Color(0xFFFDF0ED);
  static Color get coralDeep => _dark ? const Color(0xFFFFAB94) : const Color(0xFFC75337);
  static Color get warnSoft => _dark ? const Color(0xFF3A2E1B) : const Color(0xFFFFF7E9);
  static Color get warnInk => _dark ? const Color(0xFFF2C97D) : const Color(0xFF9B6A1E);
  static Color get deep => _dark ? const Color(0xFF101B2A) : const Color(0xFF264653);
  static Color get navy => _dark ? const Color(0xFF101B2A) : const Color(0xFF264653);

  // أسماء قديمة، موجودة عشان أي كود قديم يفضل شغال
  static Color get primaryTeal => teal;
  static Color get lightTeal => tealSoft;
  static Color get coralAccent => coral;
  static Color get softBackground => page;
  static Color get cardSurface => card;
  static Color get textDark => ink;
  static Color get textMuted => inkMute;
}
