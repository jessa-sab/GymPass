import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';
import '../models/app_user.dart';
import '../models/membership.dart';
import 'firestore_errors.dart';

/// Reads and writes users/{uid} and memberships/{uid}.
class UserService {
  final FirebaseFirestore _db;

  UserService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userRef(String uid) =>
      _db.collection(AppConstants.usersCollection).doc(uid);

  DocumentReference<Map<String, dynamic>> _membershipRef(String uid) =>
      _db.collection(AppConstants.membershipsCollection).doc(uid);

  /// Creates the profile (always role "member") and a short trial membership
  /// in one batch, so both exist or neither does.
  Future<void> createMemberProfile({
    required String uid,
    required String fullName,
    required String email,
  }) {
    return guardFirestore(() async {
      final now = DateTime.now();
      // An account repaired after a failed sign-up may already have a plan;
      // the rules allow creating it only once, so keep the existing one.
      final hasPlan = (await _membershipRef(uid).get()).exists;
      final batch = _db.batch();
      batch.set(_userRef(uid), {
        'fullName': fullName.trim(),
        'email': email.trim().toLowerCase(),
        'role': AppConstants.roleMember,
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (!hasPlan) {
        batch.set(_membershipRef(uid), {
          'plan': AppConstants.trialPlanName,
          'startedAt': FieldValue.serverTimestamp(),
          'expiresAt': Timestamp.fromDate(
              now.add(const Duration(days: AppConstants.trialDays))),
        });
      }
      await batch.commit();
    });
  }

  /// Live profile; emits null if the document does not exist on the server.
  Stream<AppUser?> watchUser(String uid) {
    return _userRef(uid)
        .snapshots()
        // "Not found" from the offline cache only means "not downloaded yet".
        .where((snap) => snap.exists || !snap.metadata.isFromCache)
        .map((snap) => snap.exists ? AppUser.fromMap(snap.id, snap.data()!) : null);
  }

  Future<AppUser?> getUser(String uid) {
    return guardFirestore(() async {
      final snap = await _userRef(uid).get();
      return snap.exists ? AppUser.fromMap(snap.id, snap.data()!) : null;
    });
  }

  /// Live membership; emits null if the member has no plan yet.
  Stream<Membership?> watchMembership(String uid) {
    return _membershipRef(uid).snapshots().map((snap) =>
        snap.exists ? Membership.fromMap(snap.id, snap.data()!) : null);
  }

  Future<Membership?> getMembership(String uid) {
    return guardFirestore(() async {
      final snap = await _membershipRef(uid).get();
      return snap.exists ? Membership.fromMap(snap.id, snap.data()!) : null;
    });
  }
}
