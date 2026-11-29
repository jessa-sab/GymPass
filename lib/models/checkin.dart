import 'model_utils.dart';

/// One gym visit recorded by staff at the front desk. Stored at checkins/{checkinId}.
class Checkin {
  final String id;
  final String uid;
  final String memberName;
  final String plan;
  final String staffUid;
  final String staffName;
  final DateTime checkedInAt;

  const Checkin({
    required this.id,
    required this.uid,
    required this.memberName,
    required this.plan,
    required this.staffUid,
    required this.staffName,
    required this.checkedInAt,
  });

  factory Checkin.fromMap(String id, Map<String, dynamic> data) {
    return Checkin(
      id: id,
      uid: (data['uid'] as String?) ?? '',
      memberName: (data['memberName'] as String?) ?? '',
      plan: (data['plan'] as String?) ?? '',
      staffUid: (data['staffUid'] as String?) ?? '',
      staffName: (data['staffName'] as String?) ?? '',
      checkedInAt: readDate(data['checkedInAt']),
    );
  }
}
