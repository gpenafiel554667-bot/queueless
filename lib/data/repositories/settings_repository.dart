import '../../core/app_exception.dart';
import '../../core/result.dart';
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

  Future<Result<String>> languageCode() async {
    try {
      return Ok<String>(await _service.languageCode());
    } catch (_) {
      return const Failure<String>(
        AppException('Could not load the saved language.'),
      );
    }
  }

  Future<Result<void>> setLanguageCode(String code) async {
    try {
      await _service.setLanguageCode(code);
      return const Ok<void>(null);
    } catch (_) {
      return const Failure<void>(
        AppException('Could not save the language setting.'),
      );
    }
  }

  Future<Result<bool>> darkModeEnabled() async {
    try {
      return Ok<bool>(await _service.darkModeEnabled());
    } catch (_) {
      return const Failure<bool>(
        AppException('Could not load the saved appearance setting.'),
      );
    }
  }

  Future<Result<void>> setDarkModeEnabled(bool enabled) async {
    try {
      await _service.setDarkModeEnabled(enabled);
      return const Ok<void>(null);
    } catch (_) {
      return const Failure<void>(
        AppException('Could not save the appearance setting.'),
      );
    }
  }
}
