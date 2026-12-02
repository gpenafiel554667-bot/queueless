import 'package:firebase_auth/firebase_auth.dart';
import '../../core/app_exception.dart';
import '../../core/result.dart';
import '../services/account_service.dart';

class AccountRepository {
  AccountRepository(this._service);
  final AccountService _service;

  Future<Result<void>> updateProfile(String name, String? photoUrl) async {
    try {
      await _service.updateAuthProfile(name, photoUrl);
      return const Ok<void>(null);
    } on AppException catch (e) {
      return Failure<void>(e);
    } on FirebaseAuthException catch (e) {
      return Failure<void>(AppException(switch (e.code) {
        'network-request-failed' => 'No internet connection.',
        'requires-recent-login' => 'Please log in again, then try once more.',
        _ => 'Could not update your profile. Try again.',
      }));
    } catch (_) {
      return const Failure<void>(
          AppException('Could not update your profile. Try again.'));
    }
  }

  Future<Result<void>> setAlertAhead(String uid, int value) async {
    try {
      await _service.setAlertAhead(uid, value);
      return const Ok<void>(null);
    } catch (_) {
      return const Failure<void>(AppException(
          'Could not save your alert setting. Check your internet.'));
    }
  }

  Future<Result<void>> sendPasswordReset(String email) async {
    try {
      await _service.sendPasswordReset(email);
      return const Ok<void>(null);
    } on FirebaseAuthException catch (e) {
      // Do not reveal whether an email has an account.
      if (e.code == 'user-not-found') return const Ok<void>(null);
      return Failure<void>(AppException(switch (e.code) {
        'invalid-email' => 'That email does not look right.',
        'network-request-failed' => 'No internet connection.',
        _ => 'Could not send the reset link. Try again.',
      }));
    } catch (_) {
      return const Failure<void>(
          AppException('Could not send the reset link. Try again.'));
    }
  }

  Future<Result<void>> deleteAccount(String password) async {
    try {
      await _service.deleteAccount(password);
      return const Ok<void>(null);
    } on AppException catch (e) {
      return Failure<void>(e);
    } on FirebaseAuthException catch (e) {
      return Failure<void>(AppException(switch (e.code) {
        'wrong-password' || 'invalid-credential' => 'Wrong password.',
        'requires-recent-login' => 'Please log in again, then try once more.',
        'network-request-failed' => 'No internet connection.',
        _ => 'Could not delete the account. Try again.',
      }));
    } catch (_) {
      return const Failure<void>(
          AppException('Could not delete the account. Try again.'));
    }
  }
}
