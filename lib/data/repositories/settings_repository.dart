import '../services/settings_service.dart';

class SettingsRepository {
  SettingsRepository(this._service);
  final SettingsService _service;

  /// If storage fails, treat the Welcome screen as seen so nobody is stuck.
  Future<bool> onboardingSeen() async {
    try {
      return await _service.onboardingSeen();
    } catch (_) {
      return true;
    }
  }

  Future<void> setOnboardingSeen() async {
    try {
      await _service.setOnboardingSeen();
    } catch (_) {}
  }
}