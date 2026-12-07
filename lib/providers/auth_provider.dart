import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/constants.dart';
import '../services/notification_service.dart';

enum AuthStatus { initializing, signedOut, authorized }

/// Email/password login. A signed-in user is only let in if a document exists
/// at /admins/{uid} (created by the restaurant owner in the Firebase console).
class AuthProvider extends ChangeNotifier {
  final bool firebaseReady;
  final NotificationService notifications;

  AuthStatus _status = AuthStatus.initializing;
  bool _busy = false;
  String? _error;
  String? _adminName;
  String? _email;
  StreamSubscription<User?>? _sub;

  AuthProvider({required this.firebaseReady, required this.notifications}) {
    if (firebaseReady) {
      _sub = FirebaseAuth.instance.authStateChanges().listen(_onUser);
    } else {
      _status = AuthStatus.signedOut;
    }
  }

  AuthStatus get status => _status;
  bool get isAuthorized => _status == AuthStatus.authorized;
  bool get busy => _busy;
  String? get error => _error;
  String? get adminName => _adminName;
  String? get email => _email;

  Future<void> _onUser(User? user) async {
    if (user == null) {
      _status = AuthStatus.signedOut;
      _busy = false;
      _adminName = null;
      _email = null;
      notifyListeners();
      return;
    }
    try {
      final doc = await FirebaseFirestore.instance.collection(Collections.admins).doc(user.uid).get();
      final data = doc.data();
      final allowed = doc.exists && data?['active'] != false;
      if (allowed) {
        _adminName = data?['name'] as String?;
        _email = user.email;
        _error = null;
        _status = AuthStatus.authorized;
        _busy = false;
        notifyListeners();
        notifications.registerForPush(user.uid);
      } else {
        _error = 'This account is not authorized as a restaurant admin.';
        await FirebaseAuth.instance.signOut();
      }
    } catch (_) {
      _error = 'Could not verify admin access. Please check your internet connection and try again.';
      await FirebaseAuth.instance.signOut();
    }
  }

  Future<void> signIn(String email, String password) async {
    if (_busy || !firebaseReady) return;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email.trim(), password: password);
      // _onUser takes over from here and clears _busy.
    } on FirebaseAuthException catch (e) {
      _error = _message(e.code);
      _busy = false;
      notifyListeners();
    } catch (_) {
      _error = 'Something went wrong. Please try again.';
      _busy = false;
      notifyListeners();
    }
  }

  /// Returns null on success, or an error message.
  Future<String?> sendPasswordReset(String email) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return _message(e.code);
    } catch (_) {
      return 'Could not send the reset email. Please try again.';
    }
  }

  Future<void> signOut() async {
    await notifications.unregister();
    await FirebaseAuth.instance.signOut();
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  String _message(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a few minutes and try again.';
      case 'network-request-failed':
        return 'No internet connection. Please check your connection.';
      default:
        return 'Sign-in failed ($code). Please try again.';
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
