import 'dart:math';
import '../../core/app_exception.dart';
import '../../core/result.dart';
import '../models/app_user.dart';
import '../models/business.dart';
import '../services/super_admin_service.dart';
import '../../domain/business_types.dart';

class SuperAdminRepository {
  SuperAdminRepository(this._service);
  final SuperAdminService _service;

  Stream<List<AppUser>> watchAdmins() => _service
      .watchAdmins()
      .map((l) => l.map((m) => AppUser.fromMap(m['id'] as String, m)).toList());

  String _tempPassword() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789';
    final r = Random.secure();
    return List.generate(12, (_) => chars[r.nextInt(chars.length)]).join();
  }

  String _prefix(String name) {
    final m = RegExp(r'[A-Za-z]').firstMatch(name);
    return m == null ? 'Q' : m.group(0)!.toUpperCase();
  }

  Future<Result<void>> _guard(Future<void> Function() action) async {
    try {
      await action();
      return const Ok<void>(null);
    } on AppException catch (e) {
      return Failure<void>(e);
    } catch (_) {
      return const Failure<void>(AppException(
          'Something went wrong. Check your internet and try again.'));
    }
  }

  Future<Result<BusinessCreated>> createBusiness(NewBusiness b) async {
    final password = _tempPassword();
    final email = b.ownerEmail.trim().toLowerCase();
    try {
      final sent = await _service.createBusiness(
        placeName: b.placeName.trim(),
        address: b.address.trim(),
        type: BusinessTypes.normalize(b.type),
        prefix: _prefix(b.placeName),
        ownerName: b.ownerName.trim(),
        ownerEmail: email,
        password: password,
      );
      return Ok<BusinessCreated>(BusinessCreated(
        placeName: b.placeName.trim(),
        ownerEmail: email,
        tempPassword: password,
        emailSent: sent,
      ));
    } on AppException catch (e) {
      return Failure<BusinessCreated>(e);
    } catch (_) {
      return const Failure<BusinessCreated>(
          AppException('Something went wrong. Try again.'));
    }
  }

  Future<Result<void>> addPlace(NewPlaceForOwner p) => _guard(() =>
      _service.addPlaceToOwner(
        ownerUid: p.ownerUid,
        placeName: p.name.trim(),
        address: p.address.trim(),
        type: BusinessTypes.normalize(p.type),
        prefix: _prefix(p.name),
      ));

  Future<Result<void>> editPlace(PlaceEdit e) => _guard(() =>
      _service.updatePlace(e.placeId,
                    name: e.name.trim(),
          address: e.address.trim(),
          type: BusinessTypes.normalize(e.type)));

  Future<Result<void>> setSuspended(String placeId, bool suspended) =>
      _guard(() => _service.setSuspended(placeId, suspended));

        Future<Result<void>> setPhotos(String placeId, List<String> urls) =>
      _guard(() => _service.setPhotos(placeId, urls));
}