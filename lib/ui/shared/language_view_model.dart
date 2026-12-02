import 'package:flutter/foundation.dart';

import '../../core/app_strings.dart';
import '../../core/result.dart';
import '../../data/repositories/settings_repository.dart';

class LanguageViewModel extends ChangeNotifier {
  LanguageViewModel(this._settings) {
    _load();
  }

  final SettingsRepository _settings;
  AppLanguage _language = AppLanguage.english;
  bool _loaded = false;
  bool _saving = false;
  String? _error;

  AppLanguage get language => _language;
  AppStrings get strings => AppStrings(_language);
  bool get loaded => _loaded;
  bool get saving => _saving;
  String? get error => _error;

  Future<void> _load() async {
    final result = await _settings.languageCode();
    if (result is Ok<String> && !_saving) {
      _language = AppLanguage.fromCode(result.value);
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (_saving || language == _language) return;

    final previous = _language;
    _language = language;
    _saving = true;
    _error = null;
    notifyListeners();

    final result = await _settings.setLanguageCode(language.code);
    if (result is Failure<void>) {
      _language = previous;
      _error = result.error.toString();
    }
    _saving = false;
    notifyListeners();
  }
}
