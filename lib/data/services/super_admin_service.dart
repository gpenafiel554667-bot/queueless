import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/app_exception.dart';
import '../../core/app_info.dart';
import '../../domain/business_types.dart';
import '../../domain/queue_rules.dart';

class SuperAdminService {
  SuperAdminService({FirebaseFirestore? db, FirebaseAuth? auth})
    : _db = db ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  Stream<List<Map<String, dynamic>>> watchAdmins() => _db
      .collection('users')
      .where('role', isEqualTo: 'admin')
      .snapshots()
      .map((s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList());

  Stream<List<Map<String, dynamic>>> watchBusinessApplications() => _db
      .collection('businessApplications')
      .where('status', isEqualTo: 'pending')
      .snapshots()
      .map((s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList());

  Map<String, dynamic> _placeData({
    required String name,
    required String address,
    required String type,
    required String prefix,
    required String createdBy,
  }) => {
    'name': name,
    'address': address,
    'type': type,
    'isOpen': true,
    'prefix': prefix,
    'lastSeq': 0,
    'nowServing': '-',
    'waitingCount': 0,
    'todayCount': 0,
    'serviceMinutes': QueueRules.defaultServiceMinutes,
    'maxQueue': 0,
    'priorityEnabled': true,
    'suspended': false,
    'createdAt': FieldValue.serverTimestamp(),
    'createdBy': createdBy,
  };

  Future<void> reviewBusinessApplication({
    required String ownerUid,
    required bool approve,
  }) async {
    final me = _auth.currentUser;
    if (me == null) throw const AppException('Please log in again.');

    final applicationRef = _db.collection('businessApplications').doc(ownerUid);
    final userRef = _db.collection('users').doc(ownerUid);
    final placeRef = _db.collection('places').doc();

    await _db.runTransaction((tx) async {
      final applicationSnap = await tx.get(applicationRef);
      final userSnap = await tx.get(userRef);
      final application = applicationSnap.data();
      final user = userSnap.data();
      if (application == null || application['status'] != 'pending') {
        throw const AppException('This application has already been reviewed.');
      }
      if (user == null || user['role'] != 'user') {
        throw const AppException('The applicant account is not available.');
      }

      final reviewedAt = FieldValue.serverTimestamp();
      if (approve) {
        final placeName = (application['placeName'] ?? '').toString().trim();
        final address = (application['address'] ?? '').toString().trim();
        final type = BusinessTypes.normalize(
          (application['type'] ?? '').toString(),
        );
        tx.set(
          placeRef,
          _placeData(
            name: placeName,
            address: address,
            type: type,
            prefix: _prefix(placeName),
            createdBy: me.uid,
          ),
        );
        tx.update(userRef, {
          'role': 'admin',
          'placeIds': FieldValue.arrayUnion([placeRef.id]),
          'businessApplicationStatus': 'approved',
          'termsAcceptedAt': application['termsAcceptedAt'],
          'termsVersion': application['termsVersion'] ?? AppInfo.termsVersion,
        });
        tx.update(applicationRef, {
          'status': 'approved',
          'placeId': placeRef.id,
          'reviewedBy': me.uid,
          'reviewedAt': reviewedAt,
        });
      } else {
        tx.update(userRef, {'businessApplicationStatus': 'rejected'});
        tx.update(applicationRef, {
          'status': 'rejected',
          'reviewedBy': me.uid,
          'reviewedAt': reviewedAt,
        });
      }
    });
  }

  String _prefix(String name) {
    final match = RegExp(r'[A-Za-z]').firstMatch(name);
    return match == null ? 'Q' : match.group(0)!.toUpperCase();
  }

  /// Another place for an owner who already has an account.
  Future<void> addPlaceToOwner({
    required String ownerUid,
    required String placeName,
    required String address,
    required String type,
    required String prefix,
  }) async {
    final me = _auth.currentUser;
    if (me == null) throw const AppException('Please log in again.');

    final placeRef = _db.collection('places').doc();
    final batch = _db.batch();
    batch.set(
      placeRef,
      _placeData(
        name: placeName,
        address: address,
        type: type,
        prefix: prefix,
        createdBy: me.uid,
      ),
    );
    batch.update(_db.collection('users').doc(ownerUid), {
      'placeIds': FieldValue.arrayUnion([placeRef.id]),
    });
    await batch.commit();
  }

  Future<void> updatePlace(
    String placeId, {
    required String name,
    required String address,
    required String type,
  }) => _db.collection('places').doc(placeId).update({
    'name': name,
    'address': address,
    'type': type,
  });

  Future<void> setSuspended(String placeId, bool suspended) =>
      _db.collection('places').doc(placeId).update({'suspended': suspended});

  /// Saves the list of photo addresses (first one is the main photo).
  Future<void> setPhotos(String placeId, List<String> urls) =>
      _db.collection('places').doc(placeId).update({'photoUrls': urls});
}
