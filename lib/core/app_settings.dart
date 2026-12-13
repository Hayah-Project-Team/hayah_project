import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// إعدادات التطبيق: الوضع الليلي واللغة، وبتتحفظ على الجهاز.
class AppSettings extends ChangeNotifier {
  AppSettings._();

  static final AppSettings instance = AppSettings._();

  static const _themeKey = 'hayat-theme';
  static const _langKey = 'hayat-lang';
  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  ThemeMode _themeMode = ThemeMode.light;
  Locale _locale = const Locale('ar');

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;
  bool get isDark => _themeMode == ThemeMode.dark;
  bool get isArabic => _locale.languageCode == 'ar';

  Future<void> load() async {
    try {
      final theme = await _prefs.getString(_themeKey);
      final lang = await _prefs.getString(_langKey);
      _themeMode = theme == 'dark' ? ThemeMode.dark : ThemeMode.light;
      _locale = Locale(lang == 'en' ? 'en' : 'ar');
    } catch (_) {
      // لو التخزين مش متاح، نكمل بالإعدادات الافتراضية
    }
  }

  Future<void> toggleTheme() async {
    _themeMode = isDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    try {
      await _prefs.setString(_themeKey, isDark ? 'dark' : 'light');
    } catch (_) {
      // مش مشكلة لو الحفظ فشل
    }
  }

  Future<void> setLanguage(String code) async {
    _locale = Locale(code == 'en' ? 'en' : 'ar');
    notifyListeners();
    try {
      await _prefs.setString(_langKey, _locale.languageCode);
    } catch (_) {
      // مش مشكلة لو الحفظ فشل
    }
  }
}
