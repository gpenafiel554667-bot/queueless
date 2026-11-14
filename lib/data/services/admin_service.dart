import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/app_exception.dart';

class AdminService {
  AdminService({FirebaseFirestore? db, FirebaseAuth? auth})
      : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  Map<String, dynamic> _ticketMap(String id, Map<String, dynamic> data) {
    final m = <String, dynamic>{'id': id, ...data};
    for (final k in const ['joinedAt', 'calledAt', 'finishedAt']) {
      final v = m[k];
      if (v is Timestamp) m[k] = v.toDate();
    }
    return m;
  }

  /// Tickets of one place that are still in the line.
  Stream<List<Map<String, dynamic>>> watchActiveTickets(String placeId) => _db
      .collection('queues')
      .where('placeId', isEqualTo: placeId)
      .where('status', whereIn: ['waiting', 'called'])
      .snapshots()
      .map((s) => s.docs.map((d) => _ticketMap(d.id, d.data())).toList());

  /// Soft check in the app. Real protection comes from the Firestore rules.
  Future<void> _requireAdmin(Transaction tx) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const AppException('Please log in again.');
    final snap = await tx.get(_db.collection('users').doc(uid));
    if (snap.data()?['role'] != 'admin') {
      throw const AppException('Only admins can do this.');
    }
  }

  Future<void> callTicket(String placeId, String ticketId) async {
    final placeRef = _db.collection('places').doc(placeId);
    final ticketRef = _db.collection('queues').doc(ticketId);

    await _db.runTransaction((tx) async {
      await _requireAdmin(tx);
      final placeSnap = await tx.get(placeRef);
      final ticketSnap = await tx.get(ticketRef);
      final place = placeSnap.data();
      final t = ticketSnap.data();

      if (place == null) throw const AppException('This place no longer exists.');
      if (t == null || t['placeId'] != placeId) {
        throw const AppException('This ticket no longer exists.');
      }
      if (t['status'] != 'waiting') {
        throw const AppException('This ticket is no longer waiting.');
      }

      final currentId = place['currentTicketId'] as String?;
      if (currentId != null && currentId != ticketId) {
        final cur = await tx.get(_db.collection('queues').doc(currentId));
        if (cur.data()?['status'] == 'called') {
          throw const AppException('Finish the current ticket first.');
        }
      }

      tx.update(ticketRef, {
        'status': 'called',
        'calledAt': FieldValue.serverTimestamp(),
      });
      tx.update(placeRef, {
        'nowServing': t['ticketNo'],
        'currentTicketId': ticketId,
        'waitingCount': FieldValue.increment(-1),
      });
    });
  }

  /// status is one of: done, skipped, removed.
  Future<void> closeTicket(
      String placeId, String ticketId, String status) async {
    final placeRef = _db.collection('places').doc(placeId);
    final ticketRef = _db.collection('queues').doc(ticketId);

    await _db.runTransaction((tx) async {
      await _requireAdmin(tx);
      final ticketSnap = await tx.get(ticketRef);
      final t = ticketSnap.data();

      if (t == null || t['placeId'] != placeId) {
        throw const AppException('This ticket no longer exists.');
      }
      final current = t['status'];
      if (status == 'removed') {
        if (current != 'waiting' && current != 'called') {
          throw const AppException('This ticket is already finished.');
        }
      } else if (current != 'called') {
        throw const AppException('Call this ticket first.');
      }

      tx.update(ticketRef, {
        'status': status,
        'finishedAt': FieldValue.serverTimestamp(),
        if (status == 'removed') 'leftBy': 'admin',
      });

      if (current == 'waiting') {
        tx.update(placeRef, {'waitingCount': FieldValue.increment(-1)});
      } else {
        tx.update(placeRef, {'currentTicketId': FieldValue.delete()});
      }
    });
  }

  Future<void> setOpen(String placeId, bool open) async {
    final placeRef = _db.collection('places').doc(placeId);
    await _db.runTransaction((tx) async {
      await _requireAdmin(tx);
      tx.update(placeRef, {'isOpen': open});
    });
  }
}