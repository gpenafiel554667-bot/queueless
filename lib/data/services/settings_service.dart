import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _kOnboardingSeen = 'onboarding_seen';
  static const _kLanguageCode = 'app_language_code';
  static const _kDarkMode = 'dark_mode';

  Future<bool> onboardingSeen() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_kOnboardingSeen) ?? false;
  }

  Future<void> setOnboardingSeen() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kOnboardingSeen, true);
  }

  Future<String> languageCode() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_kLanguageCode) ?? 'en';
  }

  Future<void> setLanguageCode(String code) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_kLanguageCode, code);
  }

  Future<bool> darkModeEnabled() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_kDarkMode) ?? false;
  }

  Future<void> setDarkModeEnabled(bool enabled) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_kDarkMode, enabled);
  }
}
