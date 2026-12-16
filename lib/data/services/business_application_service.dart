import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/app_exception.dart';
import '../../core/app_info.dart';
import '../../domain/business_types.dart';
import '../models/business_application.dart';

class BusinessApplicationService {
  BusinessApplicationService({FirebaseAuth? auth, FirebaseFirestore? db})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  Future<void> submit(NewBusinessApplication application) async {
    final user = _auth.currentUser;
    if (user == null || user.isAnonymous) {
      throw const AppException(
        'Create or log in to an account before applying.',
      );
    }

    final userRef = _db.collection('users').doc(user.uid);
    final applicationRef = _db.collection('businessApplications').doc(user.uid);
    final existing = await applicationRef.get();
    final oldStatus = existing.data()?['status'];
    if (oldStatus == 'pending' || oldStatus == 'approved') {
      throw const AppException(
        'You already have a business application under review or approved.',
      );
    }

    final batch = _db.batch();
    batch.set(applicationRef, {
      'ownerUid': user.uid,
      'ownerName': application.ownerName.trim(),
      'ownerEmail': user.email?.trim().toLowerCase() ?? '',
      'contactNumber': application.contactNumber.trim(),
      'placeName': application.placeName.trim(),
      'address': application.address.trim(),
      'type': BusinessTypes.normalize(application.type),
      'publicPage': application.publicPage.trim(),
      'status': 'pending',
      'submittedAt': FieldValue.serverTimestamp(),
      'termsAcceptedAt': FieldValue.serverTimestamp(),
      'termsVersion': AppInfo.termsVersion,
    });
    batch.set(userRef, {
      'businessApplicationStatus': 'pending',
      'termsAcceptedAt': FieldValue.serverTimestamp(),
      'termsVersion': AppInfo.termsVersion,
    }, SetOptions(merge: true));
    await batch.commit();
  }
}
