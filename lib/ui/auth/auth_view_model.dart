// ignore_for_file: prefer_initializing_formals
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/command.dart';
import '../../data/models/app_user.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/push_notification_repository.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repo, {PushNotificationRepository? push})
    : _push = push {
    _sub = _repo.watchUser().listen(
      (u) {
        _user = u;
        _ready = true;
        _registerPush(u);
        notifyListeners();
      },
      onError: (_) {
        _ready = true;
        notifyListeners();
      },
    );
  }

  final AuthRepository _repo;
  final PushNotificationRepository? _push;
  String? _pushUid;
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

  /// Registers this phone for closed-app notifications once per login.
  /// Errors are ignored here; the Alerts tab has a manual retry button.
  void _registerPush(AppUser? u) {
    final push = _push;
    if (push == null || u == null || u.uid == _pushUid) return;
    _pushUid = u.uid;
    unawaited(push.enable());
  }

  Future<void> signOut() async {
    // Remove this phone's token first, while we can still write the profile,
    // so the next person on this phone does not get the old account's alerts.
    await _push?.detach();
    _pushUid = null;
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
