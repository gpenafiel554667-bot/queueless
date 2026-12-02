import 'package:flutter/foundation.dart';

import '../../core/result.dart';
import '../../data/repositories/settings_repository.dart';

class AppearanceViewModel extends ChangeNotifier {
  AppearanceViewModel(this._settings) {
    _load();
  }

  final SettingsRepository _settings;
  bool _darkMode = false;
  bool _loaded = false;
  bool _saving = false;

  bool get darkMode => _darkMode;
  bool get loaded => _loaded;
  bool get saving => _saving;

  Future<void> _load() async {
    final result = await _settings.darkModeEnabled();
    if (result is Ok<bool> && !_saving) _darkMode = result.value;
    _loaded = true;
    notifyListeners();
  }

  Future<void> setDarkMode(bool enabled) async {
    if (!_loaded || _saving || enabled == _darkMode) return;
    final previous = _darkMode;
    _darkMode = enabled;
    _saving = true;
    notifyListeners();

    final result = await _settings.setDarkModeEnabled(enabled);
    if (result is Failure<void>) _darkMode = previous;
    _saving = false;
    notifyListeners();
  }
}
