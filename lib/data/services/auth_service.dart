import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? db})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  bool get currentUserIsAnonymous => _auth.currentUser?.isAnonymous == true;
  String? get currentUserId => _auth.currentUser?.uid;

  Stream<User?> authChanges() => _auth.userChanges();

  Future<UserCredential> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<UserCredential> signUp(String email, String password) =>
      currentUserIsAnonymous
      ? _auth.currentUser!.linkWithCredential(
          EmailAuthProvider.credential(email: email, password: password),
        )
      : _auth.createUserWithEmailAndPassword(email: email, password: password);

  Future<UserCredential> signInAnonymously() => _auth.signInAnonymously();

  Future<void> createGuestProfile(String uid) =>
      _db.collection('users').doc(uid).set({
        'displayName': '',
        'email': '',
        'role': 'user',
        'consentAt': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  Future<void> setAuthName(String name) async =>
      _auth.currentUser?.updateDisplayName(name);

  Future<void> createProfile(
    String uid,
    String name,
    String email, {
    bool preserveCreatedAt = false,
  }) => _db.collection('users').doc(uid).set({
    'displayName': name,
    'email': email,
    'role': 'user',
    'consentAt': FieldValue.serverTimestamp(),
    if (!preserveCreatedAt) 'createdAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));

  Future<void> ensureProfile(String uid, String name, String email) {
    final ref = _db.collection('users').doc(uid);
    return _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) {
        tx.set(ref, {
          if (name.isNotEmpty) 'displayName': name,
          'email': email,
          'role': 'user',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    });
  }

  Stream<Map<String, dynamic>?> watchProfile(String uid) =>
      _db.collection('users').doc(uid).snapshots().map((s) => s.data());

  Future<void> signOut() => _auth.signOut();
}
