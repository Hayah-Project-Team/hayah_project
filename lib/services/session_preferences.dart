import 'package:shared_preferences/shared_preferences.dart';

class SessionPreferences {
  SessionPreferences._();

  static const _rememberMeKey = 'remember_me';
  static final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  static Future<bool> getRememberMe() async =>
      await _preferences.getBool(_rememberMeKey) ?? false;

  static Future<void> setRememberMe(bool value) =>
      _preferences.setBool(_rememberMeKey, value);
}
