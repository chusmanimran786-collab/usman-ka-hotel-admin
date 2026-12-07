import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';

import '../core/constants.dart';

/// New-order sound + Firebase Cloud Messaging (push) preparation.
class NotificationService {
  late final AudioPlayer _player = AudioPlayer();
  StreamSubscription<String>? _refreshSub;
  String? _token;

  Future<void> playNewOrder() async {
    try {
      await _player.stop();
      await _player.play(AssetSource('sounds/new_order.wav'));
    } catch (_) {
      SystemSound.play(SystemSoundType.alert);
    }
  }

  /// Asks for notification permission, subscribes this phone to the
  /// "new_orders" topic and saves its token in /admin_devices so a server
  /// (Cloud Function, see README) can push to it. Never throws.
  Future<void> registerForPush(String uid) async {
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      await messaging.subscribeToTopic(pushTopic);
      final token = await messaging.getToken();
      if (token != null) await _saveToken(uid, token);
      _refreshSub ??= messaging.onTokenRefresh.listen((t) => _saveToken(uid, t));
    } catch (_) {
      // Push is optional; the app works fully without it.
    }
  }

  Future<void> _saveToken(String uid, String token) async {
    _token = token;
    try {
      await FirebaseFirestore.instance.collection(Collections.adminDevices).doc(token).set({
        'uid': uid,
        'token': token,
        'platform': 'android',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  /// Call BEFORE signing out (needs the admin session to delete the token).
  Future<void> unregister() async {
    try {
      await _refreshSub?.cancel();
      _refreshSub = null;
      await FirebaseMessaging.instance.unsubscribeFromTopic(pushTopic);
      final t = _token;
      if (t != null) {
        await FirebaseFirestore.instance.collection(Collections.adminDevices).doc(t).delete();
      }
    } catch (_) {}
    _token = null;
  }
}
