import '../../core/app_exception.dart';
import '../../core/result.dart';
import '../models/app_user.dart';
import '../models/business.dart';
import '../models/business_application.dart';
import '../services/super_admin_service.dart';
import '../../domain/business_types.dart';

class SuperAdminRepository {
  SuperAdminRepository(this._service);
  final SuperAdminService _service;

  /// Ticket prefix: the first letter of the place name, or Q.
  String _prefix(String name) {
    final match = RegExp(r'[A-Za-z]').firstMatch(name);
    return match == null ? 'Q' : match.group(0)!.toUpperCase();
  }

  Stream<List<AppUser>> watchAdmins() => _service.watchAdmins().map(
    (l) => l.map((m) => AppUser.fromMap(m['id'] as String, m)).toList(),
  );

  Stream<List<BusinessApplication>> watchBusinessApplications() =>
      _service.watchBusinessApplications().map(
        (items) => items
            .map(
              (item) => BusinessApplication.fromMap(item['id'] as String, item),
            )
            .toList(),
      );

  Future<Result<void>> _guard(Future<void> Function() action) async {
    try {
      await action();
      return const Ok<void>(null);
    } on AppException catch (e) {
      return Failure<void>(e);
    } catch (_) {
      return const Failure<void>(
        AppException(
          'Something went wrong. Check your internet and try again.',
        ),
      );
    }
  }

  Future<Result<void>> reviewBusinessApplication(
    String ownerUid,
    bool approve,
  ) => _guard(
    () => _service.reviewBusinessApplication(
      ownerUid: ownerUid,
      approve: approve,
    ),
  );
  Future<Result<void>> addPlace(NewPlaceForOwner p) => _guard(
    () => _service.addPlaceToOwner(
      ownerUid: p.ownerUid,
      placeName: p.name.trim(),
      address: p.address.trim(),
      type: BusinessTypes.normalize(p.type),
      prefix: _prefix(p.name),
    ),
  );

  Future<Result<void>> editPlace(PlaceEdit e) => _guard(
    () => _service.updatePlace(
      e.placeId,
      name: e.name.trim(),
      address: e.address.trim(),
      type: BusinessTypes.normalize(e.type),
    ),
  );

  Future<Result<void>> setSuspended(String placeId, bool suspended) =>
      _guard(() => _service.setSuspended(placeId, suspended));

  Future<Result<void>> setPhotos(String placeId, List<String> urls) =>
      _guard(() => _service.setPhotos(placeId, urls));
}
