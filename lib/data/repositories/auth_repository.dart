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

    AppUser fallback(User u) => AppUser(
          uid: u.uid,
          email: u.email ?? '',
          displayName: u.displayName ?? '',
          role: UserRole.user,
          profilePhotoUrl: u.photoURL,
        );

    ctrl = StreamController<AppUser?>(
      onListen: () {
        authSub = _service.authChanges().listen((u) async {
          await profSub?.cancel();
          profSub = null;
          if (u == null) {
            ctrl.add(null);
            return;
          }
          try {
            await _service.ensureProfile(u.uid, u.displayName ?? '', u.email ?? '');
          } catch (_) {}
          profSub = _service.watchProfile(u.uid).listen(
                (data) => ctrl.add(data != null
                    ? AppUser.fromMap(u.uid, {
                        ...data,
                        'displayName': u.displayName?.trim().isNotEmpty == true
                            ? u.displayName
                            : data['displayName'],
                        'profilePhotoUrl': u.photoURL,
                      })
                    : fallback(u)),
                onError: (_) => ctrl.add(fallback(u)),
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
      return const Failure<void>(AppException('Something went wrong. Try again.'));
    }
  }

  Future<Result<void>> signUp(String name, String email, String password) async {
    try {
      final cred = await _service.signUp(email, password);
      await _service.setAuthName(name);
      await _service.createProfile(cred.user!.uid, name, email);
      return const Ok<void>(null);
    } on FirebaseAuthException catch (e) {
      return Failure<void>(AppException(_message(e.code)));
    } catch (_) {
      return const Failure<void>(AppException('Something went wrong. Try again.'));
    }
  }

  Future<void> signOut() => _service.signOut();

  String _message(String code) => switch (code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' =>
          'Wrong email or password.',
        'email-already-in-use' => 'This email already has an account.',
        'weak-password' => 'Use at least 6 characters for the password.',
        'invalid-email' => 'That email does not look right.',
        'network-request-failed' => 'No internet connection.',
        _ => 'Something went wrong. Try again.',
      };
}
