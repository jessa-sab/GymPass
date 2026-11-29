import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/firestore_errors.dart';
import '../services/user_service.dart';

/// Where the app is in the sign-in flow. AuthGate picks a screen from this.
enum AuthStatus {
  checking,
  signedOut,
  loadingProfile,
  signedIn,

  /// Signed in, but users/{uid} does not exist (e.g. the account was made in
  /// the Firebase console). The app asks for a name and creates it.
  profileMissing,
  profileError,
}

/// Holds the signed-in user and their role for the whole app.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final UserService _userService;

  StreamSubscription<String?>? _authSub;
  StreamSubscription<AppUser?>? _profileSub;
  Timer? _slowTimer;

  AuthStatus _status = AuthStatus.checking;
  AppUser? _user;
  String? _profileError;
  bool _isBusy = false;
  bool _isRegistering = false;

  AuthProvider(this._authService, this._userService) {
    _authSub = _authService.uidChanges.listen(_onUidChanged);
  }

  AuthStatus get status => _status;
  AppUser? get user => _user;
  String? get profileError => _profileError;

  /// True while a login or register request is running (button spinners).
  bool get isBusy => _isBusy;

  void _onUidChanged(String? uid) {
    _profileSub?.cancel();
    _slowTimer?.cancel();
    _user = null;
    _profileError = null;
    if (uid == null) {
      _status = AuthStatus.signedOut;
      notifyListeners();
      return;
    }
    _status = AuthStatus.loadingProfile;
    notifyListeners();

    // Never spin forever: if the server has not answered in time, explain why.
    // The listener keeps trying, and Home opens as soon as the profile arrives.
    _slowTimer = Timer(const Duration(seconds: 15), () {
      if (_status != AuthStatus.loadingProfile) return;
      _status = AuthStatus.profileError;
      _profileError = 'Loading your account is taking too long. '
          'Check your internet connection. If it keeps happening, check that '
          'the Firestore database was created in the Firebase console.';
      notifyListeners();
    });

    // Live profile, so a role change by the admin shows up right away.
    _profileSub = _userService.watchUser(uid).listen(
      (profile) {
        _slowTimer?.cancel();
        if (profile == null) {
          // Right after registering, the profile is still being written.
          if (_isRegistering) return;
          _status = AuthStatus.profileMissing;
        } else {
          _user = profile;
          _status = AuthStatus.signedIn;
        }
        notifyListeners();
      },
      onError: (Object e) {
        _slowTimer?.cancel();
        _status = AuthStatus.profileError;
        _profileError = friendlyFirestoreMessage(e);
        notifyListeners();
      },
    );
  }

  /// Returns null on success, or a message to show the user.
  Future<String?> login(String email, String password) {
    return _run(() => _authService.login(email, password));
  }

  /// Creates a member account and its profile. Returns null on success.
  Future<String?> register({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _run(() async {
      _isRegistering = true;
      try {
        final uid = await _authService.register(email, password);
        try {
          await _userService.createMemberProfile(
              uid: uid, fullName: fullName, email: email);
        } catch (_) {
          // Without a profile the account is unusable, so remove it and
          // let the user try again with the same email.
          await _authService.deleteCurrentUser();
          rethrow;
        }
      } finally {
        _isRegistering = false;
      }
    });
  }

  /// Creates the missing profile for the signed-in account.
  /// Returns null on success, or a message to show.
  Future<String?> completeProfile(String fullName) {
    return _run(() async {
      final uid = _authService.currentUid;
      final email = _authService.currentEmail;
      if (uid == null || email == null) {
        throw const AppException('Please log in again.');
      }
      await _userService.createMemberProfile(
          uid: uid, fullName: fullName, email: email);
      // The live profile listener now sees the new document and opens Home.
    });
  }

  Future<void> logout() {
    // Stop listening first, so signing out does not flash a permission error.
    _profileSub?.cancel();
    _slowTimer?.cancel();
    _profileSub = null;
    return _authService.logout();
  }

  Future<String?> _run(Future<void> Function() action) async {
    _isBusy = true;
    notifyListeners();
    try {
      await action();
      return null;
    } on AppException catch (e) {
      return e.message;
    } catch (e) {
      debugPrint('Auth flow error: $e');
      return 'Something went wrong. Please try again.';
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    _slowTimer?.cancel();
    super.dispose();
  }
}
