import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/app_exception.dart';
import 'queue_service.dart';

class AccountService {
  AccountService({
    FirebaseFirestore? db,
    FirebaseAuth? auth,
    QueueService? queue,
  })  : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _queue = queue ?? QueueService();

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;
  final QueueService _queue;

  Future<void> setAlertAhead(String uid, int value) => _db
      .collection('users')
      .doc(uid)
      .set({'alertAhead': value}, SetOptions(merge: true));

  Future<void> updateAuthProfile(String name, String? photoUrl) async {
    final user = _auth.currentUser;
    if (user == null) throw const AppException('Please log in again.');
    await user.updateDisplayName(name);
    await user.updatePhotoURL(photoUrl);
    await user.reload();
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  /// Customer accounts only. Order: check, confirm password, free the
  /// active ticket, delete the profile, then delete the login.
  Future<void> deleteAccount(String password) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw const AppException('Please log in again.');
    }

    final userRef = _db.collection('users').doc(user.uid);
    final data = (await userRef.get()).data();
    final role = data?['role'];
    if (role != null && role != 'user') {
      throw const AppException(
          'Business accounts are closed by the developer. Please contact them.');
    }

    await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: password));

    final activeId = data?['activeTicketId'] as String?;
    if (activeId != null) {
      try {
        await _queue.leaveQueue(activeId);
      } on AppException {
        // The ticket is already finished or gone, so nothing to cancel.
      }
    }

    await userRef.delete();
    await user.delete();
  }
}
