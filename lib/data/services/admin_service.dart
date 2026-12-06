import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/app_exception.dart';
import '../../domain/photo_rules.dart';
import '../../domain/queue_rules.dart';
import '../models/place.dart';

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

  void _checkManager(Map<String, dynamic>? u, String placeId) {
    final places = ((u?['placeIds'] ?? const []) as List).map(
      (e) => e.toString(),
    );
    if (u?['role'] != 'admin' || !places.contains(placeId)) {
      throw const AppException('You can only manage your own business.');
    }
  }

  /// Soft check in the app. Real protection comes from the Firestore rules.
  Future<void> _requireManager(Transaction tx, String placeId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const AppException('Please log in again.');
    final snap = await tx.get(_db.collection('users').doc(uid));
    _checkManager(snap.data(), placeId);
  }

  void _notSuspended(Map<String, dynamic> place) {
    if (place['suspended'] == true) {
      throw const AppException(
        'This business is suspended. Contact the QueueLess developer.',
      );
    }
  }

  /// Today's numbers for the owner. The counters restart when the date changes.
  Map<String, dynamic> _stats(
    Map<String, dynamic> place, {
    int served = 0,
    int skipped = 0,
    int wait = 0,
    int waitN = 0,
    int service = 0,
    int serviceN = 0,
  }) {
    final today = Place.dayKey(DateTime.now());
    final same = place['serveDate'] == today;
    int cur(String k) => same ? ((place[k] ?? 0) as num).toInt() : 0;
    return {
      'serveDate': today,
      'servedToday': cur('servedToday') + served,
      'skippedToday': cur('skippedToday') + skipped,
      'waitTotal': cur('waitTotal') + wait,
      'waitSamples': cur('waitSamples') + waitN,
      'serviceTotal': cur('serviceTotal') + service,
      'serviceSamples': cur('serviceSamples') + serviceN,
    };
  }

  Future<void> callTicket(String placeId, String ticketId) async {
    final placeRef = _db.collection('places').doc(placeId);
    final ticketRef = _db.collection('queues').doc(ticketId);

    await _db.runTransaction((tx) async {
      await _requireManager(tx, placeId);
      final placeSnap = await tx.get(placeRef);
      final ticketSnap = await tx.get(ticketRef);
      final place = placeSnap.data();
      final t = ticketSnap.data();

      if (place == null) {
        throw const AppException('This place no longer exists.');
      }
      _notSuspended(place);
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

      final joined = t['joinedAt'];
      final waited = joined is Timestamp
          ? QueueRules.minutesBetween(joined.toDate(), DateTime.now())
          : null;

      tx.update(ticketRef, {
        'status': 'called',
        'calledAt': FieldValue.serverTimestamp(),
      });
      tx.update(placeRef, {
        'nowServing': t['ticketNo'],
        'currentTicketId': ticketId,
        'waitingCount': FieldValue.increment(-1),
        ..._stats(place, wait: waited ?? 0, waitN: waited == null ? 0 : 1),
      });
    });
  }

  /// status is one of: done, skipped, removed.
  Future<void> closeTicket(
    String placeId,
    String ticketId,
    String status,
  ) async {
    final placeRef = _db.collection('places').doc(placeId);
    final ticketRef = _db.collection('queues').doc(ticketId);

    await _db.runTransaction((tx) async {
      await _requireManager(tx, placeId);
      final ticketSnap = await tx.get(ticketRef);
      final placeSnap = await tx.get(placeRef);
      final t = ticketSnap.data();
      final place = placeSnap.data() ?? <String, dynamic>{};
      _notSuspended(place);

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

      final updates = <String, dynamic>{};
      if (current == 'waiting') {
        updates['waitingCount'] = FieldValue.increment(-1);
      } else {
        updates['currentTicketId'] = FieldValue.delete();
        if (status == 'done') {
          final calledAt = t['calledAt'];
          final minutes = calledAt is Timestamp
              ? QueueRules.minutesBetween(calledAt.toDate(), DateTime.now())
              : null;
          updates.addAll(
            _stats(
              place,
              served: 1,
              service: minutes ?? 0,
              serviceN: minutes == null ? 0 : 1,
            ),
          );
        } else if (status == 'skipped') {
          updates.addAll(_stats(place, skipped: 1));
        }
      }
      tx.update(placeRef, updates);
    });
  }

  Future<void> setOpen(String placeId, bool open) async {
    final placeRef = _db.collection('places').doc(placeId);
    await _db.runTransaction((tx) async {
      await _requireManager(tx, placeId);
      final place = (await tx.get(placeRef)).data() ?? <String, dynamic>{};
      _notSuspended(place);
      tx.update(placeRef, {'isOpen': open});
    });
  }

  Future<void> updateSettings(
    String placeId, {
    required int serviceMinutes,
    required int maxQueue,
    required bool priorityEnabled,
  }) async {
    final problem = QueueRules.validateSettings(
      serviceMinutes: serviceMinutes,
      maxQueue: maxQueue,
    );
    if (problem != null) throw AppException(problem);

    final placeRef = _db.collection('places').doc(placeId);
    await _db.runTransaction((tx) async {
      await _requireManager(tx, placeId);
      final place = (await tx.get(placeRef)).data() ?? <String, dynamic>{};
      _notSuspended(place);
      tx.update(placeRef, {
        'serviceMinutes': serviceMinutes,
        'maxQueue': maxQueue,
        'priorityEnabled': priorityEnabled,
      });
    });
  }

  /// Updates only the assigned owner's place photos.
  Future<void> setPhotos(String placeId, List<String> urls) async {
    if (urls.length > PhotoRules.maxPhotos ||
        urls.any((url) => !PhotoRules.isValidUrl(url))) {
      throw const AppException('Use up to four secure Cloudinary photo URLs.');
    }

    final placeRef = _db.collection('places').doc(placeId);
    await _db.runTransaction((tx) async {
      await _requireManager(tx, placeId);
      final place = (await tx.get(placeRef)).data();
      if (place == null) {
        throw const AppException('This place no longer exists.');
      }
      _notSuspended(place);
      tx.update(placeRef, {'photoUrls': urls});
    });
  }

  /// Ends the day: everyone still in line is removed and the place closes.
  Future<void> closeDay(String placeId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const AppException('Please log in again.');
    final me = (await _db.collection('users').doc(uid).get()).data();
    _checkManager(me, placeId);

    final placeRef = _db.collection('places').doc(placeId);
    final place = (await placeRef.get()).data();
    if (place == null) throw const AppException('This place no longer exists.');
    _notSuspended(place);

    final open = await _db
        .collection('queues')
        .where('placeId', isEqualTo: placeId)
        .where('status', whereIn: ['waiting', 'called'])
        .get();

    final batch = _db.batch();
    for (final d in open.docs) {
      batch.update(d.reference, {
        'status': 'removed',
        'leftBy': 'admin',
        'finishedAt': FieldValue.serverTimestamp(),
      });
    }
    batch.update(placeRef, {
      'isOpen': false,
      'waitingCount': 0,
      'nowServing': '-',
      'currentTicketId': FieldValue.delete(),
    });
    await batch.commit();
  }
}
