import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HistoryService {
  HistoryService({FirebaseFirestore? db, FirebaseAuth? auth})
      : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  /// All tickets of the signed-in customer. One equality filter only,
  /// so no custom index is needed. Sorting is done in the app.
  Stream<List<Map<String, dynamic>>> watchMyTickets() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(const []);
    return _db
        .collection('queues')
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((s) => s.docs.map((d) {
              final m = <String, dynamic>{'id': d.id, ...d.data()};
              for (final k in const ['joinedAt', 'calledAt', 'finishedAt']) {
                final v = m[k];
                if (v is Timestamp) m[k] = v.toDate();
              }
              return m;
            }).toList());
  }
}