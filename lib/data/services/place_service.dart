import 'package:cloud_firestore/cloud_firestore.dart';

class PlaceService {
  PlaceService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('places');

  Stream<List<Map<String, dynamic>>> watchPlaces() =>
      _col.orderBy('name').snapshots().map(
            (s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList(),
          );

  Stream<Map<String, dynamic>?> watchPlace(String id) =>
      _col.doc(id).snapshots().map((d) {
        final m = d.data();
        return m == null ? null : {'id': d.id, ...m};
      });

  Future<bool> isEmpty() async => (await _col.limit(1).get()).docs.isEmpty;

  Future<void> seed(List<Map<String, dynamic>> places) async {
    final batch = _db.batch();
    for (final m in places) {
      final data = Map<String, dynamic>.of(m)..remove('id');
      batch.set(_col.doc(m['id'] as String), data);
    }
    await batch.commit();
  }
}