import 'dart:math';
import '../../core/app_exception.dart';
import '../../core/result.dart';
import '../models/app_user.dart';
import '../models/business.dart';
import '../services/super_admin_service.dart';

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

  Future<Result<BusinessCreated>> createBusiness(NewBusiness b) async {
    final password = _tempPassword();
    final email = b.ownerEmail.trim().toLowerCase();
    try {
      final sent = await _service.createBusiness(
        placeName: b.placeName.trim(),
        address: b.address.trim(),
        type: b.type,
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
}