import 'dart:async';
import '../../core/app_exception.dart';
import '../../core/result.dart';
import '../services/photo_service.dart';

class PhotoRepository {
  PhotoRepository(this._service);
  final PhotoService _service;

  /// Ok(null) means the person cancelled the picker.
  Future<Result<String?>> pickAndUpload() async {
    try {
      final file = await _service.pick();
      if (file == null) return const Ok<String?>(null);
      return Ok<String?>(await _service.upload(file));
    } on AppException catch (e) {
      return Failure<String?>(e);
    } on TimeoutException {
      return const Failure<String?>(AppException(
          'The upload took too long. Check your internet and try again.'));
    } catch (_) {
      return const Failure<String?>(AppException(
          'Could not upload the photo. Check your internet and try again.'));
    }
  }
}