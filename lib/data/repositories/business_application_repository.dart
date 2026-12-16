import 'package:firebase_auth/firebase_auth.dart';

import '../../core/app_exception.dart';
import '../../core/result.dart';
import '../models/business_application.dart';
import '../services/business_application_service.dart';

class BusinessApplicationRepository {
  BusinessApplicationRepository(this._service);
  final BusinessApplicationService _service;

  Future<Result<void>> submit(NewBusinessApplication application) async {
    try {
      await _service.submit(application);
      return const Ok<void>(null);
    } on FirebaseAuthException catch (e) {
      return Failure<void>(
        AppException(switch (e.code) {
          'network-request-failed' => 'No internet connection.',
          'permission-denied' => 'Your account cannot submit this application.',
          _ => 'Could not submit the application. Try again.',
        }),
      );
    } on AppException catch (e) {
      return Failure<void>(e);
    } catch (_) {
      return const Failure<void>(
        AppException('Could not submit the application. Check your internet.'),
      );
    }
  }
}
