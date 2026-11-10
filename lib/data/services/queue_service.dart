import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/app_exception.dart';

class QueueService {
  QueueService({FirebaseFirestore? db, FirebaseAuth? auth})
      : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  /// Creates a ticket in one transaction so a number is never repeated.
  Future<Map<String, dynamic>> joinQueue(String placeId,
      {bool priority = false}) async {
    final user = _auth.currentUser;
    if (user == null) throw const AppException('Please log in again.');

    final placeRef = _db.collection('places').doc(placeId);
    final userRef = _db.collection('users').doc(user.uid);
    final ticketRef = _db.collection('queues').doc();

    return _db.runTransaction<Map<String, dynamic>>((tx) async {
      final placeSnap = await tx.get(placeRef);
      final place = placeSnap.data();
      if (place == null) {
        throw const AppException('This place no longer exists.');
      }
      if (place['isOpen'] != true) {
        throw const AppException('This place is closed right now.');
      }

      final userSnap = await tx.get(userRef);
      final activeId = userSnap.data()?['activeTicketId'] as String?;
      if (activeId != null) {
        final activeSnap = await tx.get(_db.collection('queues').doc(activeId));
        final status = activeSnap.data()?['status'];
        if (status == 'waiting' || status == 'called') {
          throw const AppException(
              'You already have an active ticket. Finish or leave it first.');
        }
      }

      final seq = ((place['lastSeq'] ?? 0) as num).toInt() + 1;
      final prefix = (place['prefix'] ?? 'Q') as String;
      final number = seq.toString().padLeft(3, '0');

      final base = <String, dynamic>{
        'placeId': placeId,
        'placeName': place['name'] ?? '',
        'userId': user.uid,
        'seq': seq,
        'ticketNo': '$prefix-$number',
        'status': 'waiting',
        'priority': priority,
      };

      tx.set(ticketRef, {...base, 'joinedAt': FieldValue.serverTimestamp()});
      tx.update(placeRef, {
        'lastSeq': seq,
        'waitingCount': FieldValue.increment(1),
      });
      tx.set(userRef, {'activeTicketId': ticketRef.id}, SetOptions(merge: true));

      return {'id': ticketRef.id, ...base, 'joinedAt': DateTime.now()};
    });
  }
}