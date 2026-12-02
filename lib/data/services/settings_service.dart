import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _kOnboardingSeen = 'onboarding_seen';
  static const _kLanguageCode = 'app_language_code';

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
}
