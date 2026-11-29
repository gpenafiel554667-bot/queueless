import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/app_exception.dart';
import '../../domain/queue_rules.dart';
import '../models/place.dart';

class QueueService {
  QueueService({FirebaseFirestore? db, FirebaseAuth? auth})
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

  // Join queue. Two records are written together:
  // the private ticket (queues) and the public line record (lines).
  Future<Map<String, dynamic>> joinQueue(String placeId,
      {bool priority = false}) async {
    final user = _auth.currentUser;
    if (user == null) throw const AppException('Please log in again.');

    final placeRef = _db.collection('places').doc(placeId);
    final userRef = _db.collection('users').doc(user.uid);
    final ticketRef = _db.collection('queues').doc();
    final lineRef = _db.collection('lines').doc(ticketRef.id);

    return _db.runTransaction<Map<String, dynamic>>((tx) async {
      final placeSnap = await tx.get(placeRef);
      final place = placeSnap.data();
      if (place == null) {
        throw const AppException('This place no longer exists.');
      }

      final reason = QueueRules.joinBlockReason(
        isOpen: place['isOpen'] == true,
        suspended: place['suspended'] == true,
        waiting: ((place['waitingCount'] ?? 0) as num).toInt(),
        maxQueue: ((place['maxQueue'] ?? 0) as num).toInt(),
      );
      if (reason != null) throw AppException(reason);

      final userSnap = await tx.get(userRef);
      final activeId = userSnap.data()?['activeTicketId'] as String?;
      if (activeId != null) {
        final activeSnap =
            await tx.get(_db.collection('queues').doc(activeId));
        final status = activeSnap.data()?['status'];
        if (status == 'waiting' || status == 'called') {
          throw const AppException(
              'You already have an active ticket. Finish or leave it first.');
        }
      }

      // seq only ever goes up (it decides the calling order).
      // The number shown to the customer restarts every day (BR-08).
      final seq = ((place['lastSeq'] ?? 0) as num).toInt() + 1;
      final prefix = (place['prefix'] ?? 'Q') as String;
      final today = Place.dayKey(DateTime.now());
      final sameDay = place['statsDate'] == today;
      final dayCount =
          (sameDay ? ((place['todayCount'] ?? 0) as num).toInt() : 0) + 1;
      final usePriority =
          priority && (place['priorityEnabled'] ?? true) == true;

      final base = <String, dynamic>{
        'placeId': placeId,
        'placeName': place['name'] ?? '',
        'userId': user.uid,
        'seq': seq,
        'ticketNo': QueueRules.ticketNumber(prefix, dayCount),
        'status': 'waiting',
        'priority': usePriority,
      };

      tx.set(ticketRef, {...base, 'joinedAt': FieldValue.serverTimestamp()});

      // Public line record: no account ID and no ticket number.
      tx.set(lineRef, {
        'placeId': placeId,
        'seq': seq,
        'priority': usePriority,
        'status': 'waiting',
      });

      tx.update(placeRef, {
        'lastSeq': seq,
        'waitingCount': FieldValue.increment(1),
        'statsDate': today,
        'todayCount': dayCount,
      });
      tx.set(userRef, {'activeTicketId': ticketRef.id}, SetOptions(merge: true));

      return {'id': ticketRef.id, ...base, 'joinedAt': DateTime.now()};
    });
  }

  // Watch the customer's own active ticket (private record).
  Stream<Map<String, dynamic>?> watchMyActiveTicket() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(null);

    late final StreamController<Map<String, dynamic>?> ctrl;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? userSub;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? ticketSub;
    String? currentId;
    var started = false;

    ctrl = StreamController<Map<String, dynamic>?>(
      onListen: () {
        userSub = _db.collection('users').doc(uid).snapshots().listen((u) {
          final id = u.data()?['activeTicketId'] as String?;
          if (started && id == currentId) return;
          started = true;
          currentId = id;
          ticketSub?.cancel();
          ticketSub = null;
          if (id == null) {
            ctrl.add(null);
            return;
          }
          ticketSub =
              _db.collection('queues').doc(id).snapshots().listen((d) {
            final data = d.data();
            ctrl.add(data == null ? null : _ticketMap(d.id, data));
          }, onError: ctrl.addError);
        }, onError: ctrl.addError);
      },
      onCancel: () async {
        await userSub?.cancel();
        await ticketSub?.cancel();
      },
    );
    return ctrl.stream;
  }

  // Watch the waiting line of a place. This reads the public line records,
  // so customers never see other people's tickets.
  Stream<List<Map<String, dynamic>>> watchWaitingTickets(String placeId) => _db
      .collection('lines')
      .where('placeId', isEqualTo: placeId)
      .where('status', isEqualTo: 'waiting')
      .snapshots()
      .map((s) => s.docs.map((d) => _ticketMap(d.id, d.data())).toList());

  // Leave queue
  Future<void> leaveQueue(String ticketId) async {
    final user = _auth.currentUser;
    if (user == null) throw const AppException('Please log in again.');
    final ticketRef = _db.collection('queues').doc(ticketId);
    final lineRef = _db.collection('lines').doc(ticketId);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(ticketRef);
      final t = snap.data();
      if (t == null) throw const AppException('This ticket no longer exists.');
      if (t['userId'] != user.uid) {
        throw const AppException('This is not your ticket.');
      }
      final status = t['status'];
      if (status != 'waiting' && status != 'called') {
        throw const AppException('This ticket is already finished.');
      }

      final placeRef = _db.collection('places').doc(t['placeId'] as String);
      tx.update(ticketRef, {
        'status': 'removed',
        'leftBy': 'user',
        'finishedAt': FieldValue.serverTimestamp(),
      });
      tx.update(lineRef, {'status': 'removed'});
      if (status == 'waiting') {
        tx.update(placeRef, {'waitingCount': FieldValue.increment(-1)});
      }
      if (status == 'called') {
        tx.update(placeRef, {'currentTicketId': FieldValue.delete()});
      }
      tx.update(_db.collection('users').doc(user.uid),
          {'activeTicketId': FieldValue.delete()});
    });
  }

  // Clear active ticket
  Future<void> clearActiveTicket() async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _db
        .collection('users')
        .doc(user.uid)
        .update({'activeTicketId': FieldValue.delete()});
  }
}