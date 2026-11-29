import '../core/constants/app_constants.dart';
import 'model_utils.dart';

/// A GymPass account. Stored at users/{uid}.
class AppUser {
  final String uid;
  final String fullName;
  final String email;
  final String role; // 'member' or 'staff'
  final DateTime createdAt;

  const AppUser({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.role,
    required this.createdAt,
  });

  bool get isStaff => role == AppConstants.roleStaff;

  String get roleLabel => isStaff ? 'Staff' : 'Member';

  /// "Jessa Angela Sabueto" -> "JS"
  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  factory AppUser.fromMap(String uid, Map<String, dynamic> data) {
    return AppUser(
      uid: uid,
      fullName: (data['fullName'] as String?) ?? 'Unknown',
      email: (data['email'] as String?) ?? '',
      role: (data['role'] as String?) ?? AppConstants.roleMember,
      createdAt: readDate(data['createdAt']),
    );
  }
}
