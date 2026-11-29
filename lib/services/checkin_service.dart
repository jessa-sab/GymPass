import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';
import '../models/app_user.dart';
import '../models/checkin.dart';
import '../models/membership.dart';
import 'firestore_errors.dart';

/// Gym visits recorded at the front desk.
class CheckinService {
  final FirebaseFirestore _db;

  CheckinService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _checkins =>
      _db.collection(AppConstants.checkinsCollection);

  /// Staff only. Security rules also reject expired memberships.
  Future<void> recordCheckin({
    required AppUser member,
    required Membership membership,
    required AppUser staff,
  }) {
    return guardFirestore(() => _checkins.add({
          'uid': member.uid,
          'memberName': member.fullName,
          'plan': membership.plan,
          'staffUid': staff.uid,
          'staffName': staff.fullName,
          'checkedInAt': FieldValue.serverTimestamp(),
        }));
  }

  /// The member's most recent visit, or null if they have never checked in.
  Future<Checkin?> getLastCheckin(String uid) {
    return guardFirestore(() async {
      final snap = await _checkins
          .where('uid', isEqualTo: uid)
          .orderBy('checkedInAt', descending: true)
          .limit(1)
          .get();
      if (snap.docs.isEmpty) return null;
      final doc = snap.docs.first;
      return Checkin.fromMap(doc.id, doc.data());
    });
  }

  /// A member's own visits, newest first.
  Stream<List<Checkin>> watchMemberCheckins(String uid) {
    return _checkins
        .where('uid', isEqualTo: uid)
        .orderBy('checkedInAt', descending: true)
        .limit(AppConstants.historyLimit)
        .snapshots()
        .map(_toList);
  }

  /// Staff view: the latest visits from all members.
  Stream<List<Checkin>> watchRecentCheckins() {
    return _checkins
        .orderBy('checkedInAt', descending: true)
        .limit(AppConstants.historyLimit)
        .snapshots()
        .map(_toList);
  }

  List<Checkin> _toList(QuerySnapshot<Map<String, dynamic>> snap) =>
      snap.docs.map((d) => Checkin.fromMap(d.id, d.data())).toList();
}
