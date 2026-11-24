import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _kOnboardingSeen = 'onboarding_seen';

  Future<bool> onboardingSeen() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_kOnboardingSeen) ?? false;
  }

  Future<void> setOnboardingSeen() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kOnboardingSeen, true);
  }
}