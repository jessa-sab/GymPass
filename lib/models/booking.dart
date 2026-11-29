import 'model_utils.dart';

/// What the History screen shows for a booking.
enum BookingDisplayStatus { upcoming, completed, cancelled }

/// A member's class booking. Stored at bookings/{classId}_{uid}, so each
/// member can hold at most one booking per class (no duplicates).
class Booking {
  static const String statusBooked = 'booked';
  static const String statusCancelled = 'cancelled';

  final String id;
  final String classId;
  final String uid;
  final String memberName;
  final String className;
  final String instructor;
  final DateTime classStartsAt;
  final String status;
  final DateTime updatedAt;

  const Booking({
    required this.id,
    required this.classId,
    required this.uid,
    required this.memberName,
    required this.className,
    required this.instructor,
    required this.classStartsAt,
    required this.status,
    required this.updatedAt,
  });

  static String idFor(String classId, String uid) => '${classId}_$uid';

  bool get isBooked => status == statusBooked;

  BookingDisplayStatus displayStatusAt(DateTime now) {
    if (!isBooked) return BookingDisplayStatus.cancelled;
    return classStartsAt.isAfter(now)
        ? BookingDisplayStatus.upcoming
        : BookingDisplayStatus.completed;
  }

  factory Booking.fromMap(String id, Map<String, dynamic> data) {
    return Booking(
      id: id,
      classId: (data['classId'] as String?) ?? '',
      uid: (data['uid'] as String?) ?? '',
      memberName: (data['memberName'] as String?) ?? '',
      className: (data['className'] as String?) ?? 'Class',
      instructor: (data['instructor'] as String?) ?? '',
      classStartsAt: readDate(data['classStartsAt']),
      status: (data['status'] as String?) ?? statusCancelled,
      updatedAt: readDate(data['updatedAt']),
    );
  }
}
