import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../core/app_exception.dart';

/// Registers this device for queue notifications. The server sends the
/// notification; this class stores only the device token in the user's record.
class PushNotificationService {
  PushNotificationService({
    FirebaseMessaging? messaging,
    FirebaseFirestore? db,
    FirebaseAuth? auth,
  }) : _messaging = messaging ?? FirebaseMessaging.instance,
       _db = db ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  final FirebaseMessaging _messaging;
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;
  StreamSubscription<String>? _refreshSub;

  Future<void> enable() async {
    if (kIsWeb) {
      throw const AppException(
        'Phone notifications work in the Android app.',
      );
    }
    final user = _auth.currentUser;
    if (user == null) throw const AppException('Please log in again.');

    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      throw const AppException(
        'Notifications are blocked. Enable them in your phone settings.',
      );
    }

    final token = await _messaging.getToken();
    if (token == null || token.isEmpty) {
      throw const AppException(
        'Could not register this phone for notifications. Try again.',
      );
    }
    final userRef = _db.collection('users').doc(user.uid);
    await userRef.set({
      'fcmTokens': FieldValue.arrayUnion([token]),
      'pushEnabled': true,
    }, SetOptions(merge: true));

    await _refreshSub?.cancel();
    _refreshSub = _messaging.onTokenRefresh.listen((newToken) {
      userRef.set({
        'fcmTokens': FieldValue.arrayUnion([newToken]),
        'pushEnabled': true,
      }, SetOptions(merge: true));
    });
  }

  Future<void> disable() async {
    if (kIsWeb) return;
    final user = _auth.currentUser;
    final token = await _messaging.getToken();
    await _refreshSub?.cancel();
    _refreshSub = null;
    if (user == null) return;
    await _db.collection('users').doc(user.uid).set({
      'fcmTokens': token == null
          ? <String>[]
          : FieldValue.arrayRemove([token]),
      'pushEnabled': false,
    }, SetOptions(merge: true));
  }

  Future<void> detachCurrentToken() async {
    if (kIsWeb) return;
    final user = _auth.currentUser;
    final token = await _messaging.getToken();
    await _refreshSub?.cancel();
    _refreshSub = null;
    if (user != null && token != null) {
      await _db.collection('users').doc(user.uid).set({
        'fcmTokens': FieldValue.arrayRemove([token]),
      }, SetOptions(merge: true));
    }
  }
}

@pragma('vm:entry-point')
Future<void> queueLessBackgroundMessageHandler(RemoteMessage message) async {
  // Android and iOS display notification payloads while the app is in the
  // background. This entry point is kept for future data-only handling.
}
