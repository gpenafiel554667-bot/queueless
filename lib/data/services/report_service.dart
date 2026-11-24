import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/app_exception.dart';

class ReportService {
  ReportService({FirebaseFirestore? db, FirebaseAuth? auth})
      : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  Map<String, dynamic> _map(String id, Map<String, dynamic> data) {
    final m = <String, dynamic>{'id': id, ...data};
    for (final k in const ['createdAt', 'updatedAt']) {
      final v = m[k];
      if (v is Timestamp) m[k] = v.toDate();
    }
    return m;
  }

  Future<void> sendReport({
    required String category,
    required String message,
    required String role,
  }) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw const AppException('Please log in again.');
    }
    await _db.collection('reports').add({
      'userId': user.uid,
      'userEmail': email.toLowerCase(),
      'role': role,
      'category': category,
      'message': message,
      'status': 'sent',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> sendFeedback({
    required int rating,
    required String message,
    required String role,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw const AppException('Please log in again.');
    await _db.collection('feedback').add({
      'userId': user.uid,
      'role': role,
      'rating': rating,
      'message': message,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// The signed-in person's own reports. One equality filter, no index needed.
  Stream<List<Map<String, dynamic>>> watchMyReports() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(const []);
    return _db
        .collection('reports')
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((s) => s.docs.map((d) => _map(d.id, d.data())).toList());
  }

  /// Super admin only (the rules enforce this).
  Stream<List<Map<String, dynamic>>> watchAllReports() => _db
      .collection('reports')
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .map((s) => s.docs.map((d) => _map(d.id, d.data())).toList());

  Stream<List<Map<String, dynamic>>> watchFeedback() => _db
      .collection('feedback')
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .map((s) => s.docs.map((d) => _map(d.id, d.data())).toList());

  Future<void> setStatus(String reportId, String status) =>
      _db.collection('reports').doc(reportId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
}