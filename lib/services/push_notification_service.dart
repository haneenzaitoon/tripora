import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Registers this device token so the Cloud Function can notify this user
/// when another traveler sends a group-chat message.
class PushNotificationService {
  PushNotificationService._() : _messaging = FirebaseMessaging.instance;

  static final PushNotificationService instance = PushNotificationService._();

  factory PushNotificationService() => instance;

  final FirebaseMessaging _messaging;
  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;

  Future<void> registerCurrentDevice() async {
    if (kIsWeb) return; // Web requires a VAPID key configured for this project.
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.denied) return;

    // Legacy token API: the Cloud Function still targets saved tokens.
    // ignore: deprecated_member_use
    final token = await _messaging.getToken();
    if (token != null && token.isNotEmpty) {
      await _saveToken(user.uid, token);
    }

    await _tokenSubscription?.cancel();
    // Legacy token API: the Cloud Function still targets saved tokens.
    // ignore: deprecated_member_use
    _tokenSubscription = _messaging.onTokenRefresh.listen((newToken) {
      _saveToken(user.uid, newToken);
    });

    await _foregroundSubscription?.cancel();
    _foregroundSubscription = FirebaseMessaging.onMessage.listen((message) {
      final title = message.notification?.title ?? 'Tripora';
      final body = message.notification?.body ?? 'You have a new travel chat message.';
      final context = appNavigatorKey.currentContext;
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$title: $body')),
        );
      }
    });
  }

  Future<void> _saveToken(String uid, String token) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('devices')
        .doc(token)
        .set({
      'token': token,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> dispose() async {
    await _tokenSubscription?.cancel();
    await _foregroundSubscription?.cancel();
  }
}

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();
