import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/command.dart';
import '../../data/models/app_user.dart';
import '../../data/repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repo) {
    _sub = _repo.watchUser().listen(
      (u) {
        _user = u;
        _ready = true;
        notifyListeners();
      },
      onError: (_) {
        _ready = true;
        notifyListeners();
      },
    );
  }

  final AuthRepository _repo;
  StreamSubscription<AppUser?>? _sub;
  AppUser? _user;
  bool _ready = false;

  AppUser? get user => _user;
  bool get ready => _ready;
  bool get isAdmin => _user?.role == UserRole.admin;
  bool get isSuperAdmin => _user?.role == UserRole.superAdmin;

  late final signIn = Command1<void, (String, String)>(
    (a) => _repo.signIn(a.$1, a.$2),
  );
  late final signUp = Command1<void, (String, String, String)>(
    (a) => _repo.signUp(a.$1, a.$2, a.$3),
  );
  late final continueAsGuest = Command0<void>(_repo.signInAnonymously);

  Future<void> signOut() async {
    await _repo.signOut();
    _user = null;
    _ready = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    continueAsGuest.dispose();
    super.dispose();
  }
}
