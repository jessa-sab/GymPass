import '../core/constants/app_constants.dart';
import '../core/utils/date_formatter.dart';
import 'model_utils.dart';

/// A member's plan. Stored at memberships/{uid} (same id as the user).
class Membership {
  final String uid;
  final String plan;
  final DateTime startedAt;
  final DateTime expiresAt;

  const Membership({
    required this.uid,
    required this.plan,
    required this.startedAt,
    required this.expiresAt,
  });

  bool isActiveAt(DateTime now) => expiresAt.isAfter(now);

  bool get isActive => isActiveAt(DateTime.now());

  /// Days left (0 on the last day, negative after it ends).
  int daysLeft({DateTime? now}) => DateFormatter.daysUntil(expiresAt, now: now);

  /// True when expired or ending soon; Home shows the expiry date in red.
  bool needsAttention({DateTime? now}) {
    final current = now ?? DateTime.now();
    return !isActiveAt(current) ||
        daysLeft(now: current) <= AppConstants.expiryWarningDays;
  }

  factory Membership.fromMap(String uid, Map<String, dynamic> data) {
    return Membership(
      uid: uid,
      plan: (data['plan'] as String?) ?? 'Unknown plan',
      startedAt: readDate(data['startedAt']),
      expiresAt: readDate(data['expiresAt']),
    );
  }
}
