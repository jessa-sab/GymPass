import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../models/app_user.dart';
import '../models/booking.dart';
import '../models/gym_class.dart';
import 'firestore_errors.dart';

/// Classes and bookings. Booking and cancelling run in a transaction so the
/// slot count and the booking always change together (no overbooking).
class ClassService {
  final FirebaseFirestore _db;

  ClassService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _classes =>
      _db.collection(AppConstants.classesCollection);

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _db.collection(AppConstants.bookingsCollection);

  /// Live list of classes that have not started yet, soonest first.
  /// Slot counts update on every phone when anyone books or cancels.
  Stream<List<GymClass>> watchUpcomingClasses() {
    final now = Timestamp.fromDate(DateTime.now());
    return _classes
        .where('startsAt', isGreaterThanOrEqualTo: now)
        .orderBy('startsAt')
        .limit(AppConstants.classesLimit)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => GymClass.fromMap(d.id, d.data())).toList());
  }

  /// Ids of the classes the member currently holds a booking for.
  Stream<Set<String>> watchActiveBookingClassIds(String uid) {
    return _bookings
        .where('uid', isEqualTo: uid)
        .where('status', isEqualTo: Booking.statusBooked)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => (d.data()['classId'] as String?) ?? '')
            .toSet());
  }

  /// The member's bookings for History, newest class first.
  Stream<List<Booking>> watchBookingHistory(String uid) {
    return _bookings
        .where('uid', isEqualTo: uid)
        .orderBy('classStartsAt', descending: true)
        .limit(AppConstants.historyLimit)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => Booking.fromMap(d.id, d.data())).toList());
  }

  /// Staff only (checked by security rules).
  Future<void> addClass({
    required String name,
    required String instructor,
    required DateTime startsAt,
    required int durationMinutes,
    required int capacity,
  }) {
    return guardFirestore(() => _classes.add({
          'name': name.trim(),
          'instructor': instructor.trim(),
          'startsAt': Timestamp.fromDate(startsAt),
          'durationMinutes': durationMinutes,
          'capacity': capacity,
          'bookedCount': 0,
          'createdAt': FieldValue.serverTimestamp(),
        }));
  }

  /// Books one slot. Fails if the class is full, has started, or is already booked.
  Future<void> bookClass({required String classId, required AppUser member}) {
    final classRef = _classes.doc(classId);
    final bookingRef = _bookings.doc(Booking.idFor(classId, member.uid));

    return guardFirestore(() => _db.runTransaction((tx) async {
          final classSnap = await tx.get(classRef);
          if (!classSnap.exists) {
            throw const AppException('This class is no longer available.');
          }
          final gymClass = GymClass.fromMap(classSnap.id, classSnap.data()!);
          final bookingSnap = await tx.get(bookingRef);

          if (bookingSnap.exists &&
              bookingSnap.data()!['status'] == Booking.statusBooked) {
            throw const AppException('You already booked this class.');
          }
          if (gymClass.hasStartedAt(DateTime.now())) {
            throw const AppException('This class has already started.');
          }
          if (gymClass.bookedCount >= gymClass.capacity) {
            throw const AppException('Sorry, this class is full.');
          }

          tx.update(classRef, {'bookedCount': gymClass.bookedCount + 1});
          final data = {
            'classId': classId,
            'uid': member.uid,
            'memberName': member.fullName,
            'className': gymClass.name,
            'instructor': gymClass.instructor,
            'classStartsAt': Timestamp.fromDate(gymClass.startsAt),
            'status': Booking.statusBooked,
            'updatedAt': FieldValue.serverTimestamp(),
          };
          if (bookingSnap.exists) {
            // Re-booking after a cancel: only the status and time change.
            tx.update(bookingRef, {
              'status': Booking.statusBooked,
              'updatedAt': FieldValue.serverTimestamp(),
            });
          } else {
            tx.set(bookingRef, data);
          }
        }));
  }

  /// Cancels the member's booking and frees the slot.
  Future<void> cancelBooking({required String classId, required String uid}) {
    final classRef = _classes.doc(classId);
    final bookingRef = _bookings.doc(Booking.idFor(classId, uid));

    return guardFirestore(() => _db.runTransaction((tx) async {
          final classSnap = await tx.get(classRef);
          final bookingSnap = await tx.get(bookingRef);
          if (!bookingSnap.exists ||
              bookingSnap.data()!['status'] != Booking.statusBooked) {
            throw const AppException('You have no booking for this class.');
          }
          if (!classSnap.exists) {
            throw const AppException('This class is no longer available.');
          }
          final gymClass = GymClass.fromMap(classSnap.id, classSnap.data()!);
          if (gymClass.hasStartedAt(DateTime.now())) {
            throw const AppException('You cannot cancel a class that has started.');
          }

          tx.update(classRef, {'bookedCount': gymClass.bookedCount - 1});
          tx.update(bookingRef, {
            'status': Booking.statusCancelled,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }));
  }
}
