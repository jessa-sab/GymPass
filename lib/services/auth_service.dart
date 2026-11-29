import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';

/// Email and password sign-in with Firebase Authentication.
class AuthService {
  final FirebaseAuth _auth;

  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  /// Emits the signed-in user's uid, or null when signed out.
  Stream<String?> get uidChanges => _auth.authStateChanges().map((u) => u?.uid);

  String? get currentUid => _auth.currentUser?.uid;

  String? get currentEmail => _auth.currentUser?.email;

  Future<void> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    } on FirebaseAuthException catch (e) {
      throw AppException(_message(e));
    }
  }

  /// Creates the account and returns its uid.
  Future<String> register(String email, String password) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password);
      return result.user!.uid;
    } on FirebaseAuthException catch (e) {
      throw AppException(_message(e));
    }
  }

  Future<void> logout() => _auth.signOut();

  /// Removes a just-created account when its profile could not be saved.
  Future<void> deleteCurrentUser() async {
    try {
      await _auth.currentUser?.delete();
    } catch (e) {
      debugPrint('Could not delete account: $e');
      await _auth.signOut();
    }
  }

  String _message(FirebaseAuthException e) {
    debugPrint('Auth error: ${e.code} ${e.message}');
    switch (e.code) {
      case 'invalid-email':
        return 'Enter a valid email.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists for this email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 8 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'No internet connection. Please try again.';
      case 'operation-not-allowed':
        return 'Email sign-in is not enabled in Firebase yet.';
      default:
        return 'Could not sign in. Please try again.';
    }
  }
}
