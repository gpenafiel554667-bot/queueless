import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../core/app_exception.dart';
import '../../core/result.dart';
import '../services/push_notification_service.dart';

class PushNotificationRepository {
  PushNotificationRepository(this._service);
  final PushNotificationService _service;

  Future<Result<void>> enable() async {
    try {
      await _service.enable();
      return const Ok<void>(null);
    } on AppException catch (error) {
      return Failure<void>(error);
    } on FirebaseException catch (_) {
      return const Failure<void>(
        AppException('Could not save notification settings. Check your connection.'),
      );
    } catch (_) {
      return const Failure<void>(
        AppException('Could not enable notifications on this phone.'),
      );
    }
  }

  /// Unlinks this phone from the signed-in account (used on log out).
  Future<void> detach() async {
    try {
      await _service.detachCurrentToken();
    } catch (_) {
      // Logging out must never fail because of notifications.
    }
  }

  Future<Result<void>> disable() async {
    try {
      await _service.disable();
      return const Ok<void>(null);
    } catch (_) {
      return const Failure<void>(
        AppException('Could not update notification settings.'),
      );
    }
  }
}
