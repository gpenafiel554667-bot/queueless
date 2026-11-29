import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../core/app_exception.dart';
import '../../core/app_info.dart';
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

  Map<String, dynamic> _placeData({
    required String name,
    required String address,
    required String type,
    required String prefix,
    required String createdBy,
  }) =>
      {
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

  /// Creates the owner's login and the place together.
  /// A second temporary Firebase connection is used so the super admin
  /// stays signed in. Returns true if the reset email was sent.
  Future<bool> createBusiness({
    required String placeName,
    required String address,
    required String type,
    required String prefix,
    required String ownerName,
    required String ownerEmail,
    required String password,
  }) async {
    final me = _auth.currentUser;
    if (me == null) throw const AppException('Please log in again.');

    final secondary = await Firebase.initializeApp(
      name: 'business-creator-${DateTime.now().millisecondsSinceEpoch}',
      options: Firebase.app().options,
    );
    final secondaryAuth = FirebaseAuth.instanceFor(app: secondary);
    UserCredential? cred;

    try {
      cred = await secondaryAuth.createUserWithEmailAndPassword(
          email: ownerEmail, password: password);
      await cred.user!.updateDisplayName(ownerName);

      final placeRef = _db.collection('places').doc();
      final userRef = _db.collection('users').doc(cred.user!.uid);

      final batch = _db.batch();
      batch.set(
          placeRef,
          _placeData(
              name: placeName,
              address: address,
              type: type,
              prefix: prefix,
              createdBy: me.uid));
      batch.set(userRef, {
        'displayName': ownerName,
        'email': ownerEmail,
        'role': 'admin',
        'placeIds': [placeRef.id],
        'termsAcceptedAt': FieldValue.serverTimestamp(),
        'termsVersion': AppInfo.termsVersion,
        'createdBy': me.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await batch.commit();
    } on FirebaseAuthException catch (e) {
      throw AppException(switch (e.code) {
        'email-already-in-use' => 'This email already has an account.',
        'invalid-email' => 'That email does not look right.',
        'weak-password' => 'The password is too weak.',
        'network-request-failed' => 'No internet connection.',
        _ => 'Could not create the account. Try again.',
      });
    } catch (_) {
      // Remove the half-made login so the email can be used again.
      try {
        await cred?.user?.delete();
      } catch (_) {}
      throw const AppException(
          'Could not save the business. Check your internet and try again.');
    } finally {
      try {
        await secondaryAuth.signOut();
      } catch (_) {}
      await secondary.delete();
    }

    try {
      await _auth.sendPasswordResetEmail(email: ownerEmail);
      return true;
    } catch (_) {
      return false;
    }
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
            createdBy: me.uid));
    batch.update(_db.collection('users').doc(ownerUid), {
      'placeIds': FieldValue.arrayUnion([placeRef.id]),
    });
    await batch.commit();
  }

  Future<void> updatePlace(String placeId,
          {required String name,
          required String address,
          required String type}) =>
      _db
          .collection('places')
          .doc(placeId)
          .update({'name': name, 'address': address, 'type': type});

  Future<void> setSuspended(String placeId, bool suspended) =>
      _db.collection('places').doc(placeId).update({'suspended': suspended});
      
        /// Saves the list of photo addresses (first one is the main photo).
  Future<void> setPhotos(String placeId, List<String> urls) =>
      _db.collection('places').doc(placeId).update({'photoUrls': urls});

}