import 'model_utils.dart';

/// A scheduled gym class. Stored at classes/{classId}.
class GymClass {
  final String id;
  final String name;
  final String instructor;
  final DateTime startsAt;
  final int durationMinutes;
  final int capacity;
  final int bookedCount;

  const GymClass({
    required this.id,
    required this.name,
    required this.instructor,
    required this.startsAt,
    required this.durationMinutes,
    required this.capacity,
    required this.bookedCount,
  });

  int get availableSlots => (capacity - bookedCount).clamp(0, capacity);

  bool get isFull => availableSlots == 0;

  DateTime get endsAt => startsAt.add(Duration(minutes: durationMinutes));

  bool hasStartedAt(DateTime now) => !startsAt.isAfter(now);

  factory GymClass.fromMap(String id, Map<String, dynamic> data) {
    return GymClass(
      id: id,
      name: (data['name'] as String?) ?? 'Class',
      instructor: (data['instructor'] as String?) ?? '',
      startsAt: readDate(data['startsAt']),
      durationMinutes: (data['durationMinutes'] as num?)?.toInt() ?? 60,
      capacity: (data['capacity'] as num?)?.toInt() ?? 0,
      bookedCount: (data['bookedCount'] as num?)?.toInt() ?? 0,
    );
  }
}
