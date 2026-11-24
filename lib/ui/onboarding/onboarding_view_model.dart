import 'package:flutter/foundation.dart';
import '../../data/repositories/settings_repository.dart';

class OnboardingViewModel extends ChangeNotifier {
  OnboardingViewModel(this._repo) {
    _load();
  }

  final SettingsRepository _repo;
  bool _loaded = false;
  bool _seen = true;

  bool get loaded => _loaded;
  bool get seen => _seen;

  Future<void> _load() async {
    _seen = await _repo.onboardingSeen();
    _loaded = true;
    notifyListeners();
  }

  Future<void> finish() async {
    _seen = true;
    notifyListeners();
    await _repo.setOnboardingSeen();
  }
}