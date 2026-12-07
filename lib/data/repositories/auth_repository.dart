import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../../core/app_exception.dart';
import '../../core/result.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';

class AuthRepository {
  AuthRepository(this._service);
  final AuthService _service;

  Stream<AppUser?> watchUser() {
    late final StreamController<AppUser?> ctrl;
    StreamSubscription<User?>? authSub;
    StreamSubscription<Map<String, dynamic>?>? profSub;
    var authVersion = 0;

    AppUser fallback(User u) => AppUser(
      uid: u.uid,
      email: u.email ?? '',
      displayName: u.displayName ?? '',
      role: UserRole.user,
      profilePhotoUrl: u.photoURL,
      isAnonymous: u.isAnonymous,
    );

    ctrl = StreamController<AppUser?>(
      onListen: () {
        authSub = _service.authChanges().listen((u) async {
          final version = ++authVersion;
          await profSub?.cancel();
          profSub = null;
          if (version != authVersion) return;
          if (u == null) {
            ctrl.add(null);
            return;
          }
          if (_service.currentUserId != u.uid) return;
          try {
            await _service.ensureProfile(
              u.uid,
              u.displayName ?? '',
              u.email ?? '',
            );
          } catch (_) {}
          if (version != authVersion || _service.currentUserId != u.uid) {
            return;
          }
          profSub = _service
              .watchProfile(u.uid)
              .listen(
                (data) {
                  if (version != authVersion ||
                      _service.currentUserId != u.uid) {
                    return;
                  }
                  ctrl.add(
                    data != null
                        ? AppUser.fromMap(u.uid, {
                            ...data,
                            'displayName':
                                u.displayName?.trim().isNotEmpty == true
                                ? u.displayName
                                : data['displayName'],
                            'profilePhotoUrl': u.photoURL,
                            'isAnonymous': u.isAnonymous,
                          })
                        : fallback(u),
                  );
                },
                onError: (_) {
                  if (version == authVersion &&
                      _service.currentUserId == u.uid) {
                    ctrl.add(fallback(u));
                  }
                },
              );
        });
      },
      onCancel: () async {
        await authSub?.cancel();
        await profSub?.cancel();
      },
    );
    return ctrl.stream;
  }

  Future<Result<void>> signIn(String email, String password) async {
    try {
      await _service.signIn(email, password);
      return const Ok<void>(null);
    } on FirebaseAuthException catch (e) {
      return Failure<void>(AppException(_message(e.code)));
    } catch (_) {
      return const Failure<void>(
        AppException('Something went wrong. Try again.'),
      );
    }
  }

  Future<Result<void>> signInAnonymously() async {
    try {
      final credential = await _service.signInAnonymously();
      await _service.createGuestProfile(credential.user!.uid);
      return const Ok<void>(null);
    } on FirebaseAuthException catch (e) {
      await _rollbackAnonymousSignIn();
      return Failure<void>(AppException(_anonymousMessage(e.code)));
    } catch (_) {
      await _rollbackAnonymousSignIn();
      return const Failure<void>(
        AppException('Could not start guest access. Check your internet.'),
      );
    }
  }

  Future<void> _rollbackAnonymousSignIn() async {
    if (_service.currentUserIsAnonymous) {
      try {
        await _service.signOut();
      } catch (_) {}
    }
  }

  Future<Result<void>> signUp(
    String name,
    String email,
    String password,
  ) async {
    try {
      final upgradingGuest = _service.currentUserIsAnonymous;
      final cred = await _service.signUp(email, password);
      await _service.setAuthName(name);
      await _service.createProfile(
        cred.user!.uid,
        name,
        email,
        preserveCreatedAt: upgradingGuest,
      );
      return const Ok<void>(null);
    } on FirebaseAuthException catch (e) {
      return Failure<void>(AppException(_message(e.code)));
    } catch (_) {
      return const Failure<void>(
        AppException('Something went wrong. Try again.'),
      );
    }
  }

  Future<void> signOut() => _service.signOut();

  String _message(String code) => switch (code) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => 'Wrong email or password.',
    'email-already-in-use' => 'This email already has an account.',
    'credential-already-in-use' => 'This email already has an account. Your guest ticket is still safe. Finish your queue, then log in to that account.',
    'weak-password' => 'Use at least 6 characters for the password.',
    'invalid-email' => 'That email does not look right.',
    'network-request-failed' => 'No internet connection.',
    _ => 'Something went wrong. Try again.',
  };

  String _anonymousMessage(String code) => switch (code) {
    'operation-not-allowed' => 'Guest access is not enabled yet. Ask the developer to enable Anonymous sign-in in Firebase.',
    'network-request-failed' => 'No internet connection.',
    'too-many-requests' =>
      'Guest access is temporarily unavailable. Try again later.',
    _ => 'Could not start guest access. Try again.',
  };
}
