import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gympass/core/utils/qr_payload.dart';
import 'package:gympass/models/app_user.dart';
import 'package:gympass/models/booking.dart';
import 'package:gympass/models/gym_class.dart';
import 'package:gympass/models/membership.dart';

void main() {
  final now = DateTime(2026, 11, 29, 10);

  group('QrPayload', () {
    test('encode and decode round trip', () {
      final code = QrPayload.encode('abc123XYZ');
      expect(code, 'gympass:abc123XYZ');
      expect(QrPayload.decode(code), 'abc123XYZ');
    });
    test('other QR codes are rejected', () {
      expect(QrPayload.decode('https://example.com'), isNull);
      expect(QrPayload.decode('gympass:'), isNull);
      expect(QrPayload.decode('gympass:abc/../x'), isNull);
      expect(QrPayload.decode(null), isNull);
    });
  });

  group('Membership', () {
    Membership plan(DateTime expires) =>
        Membership(uid: 'u1', plan: 'Monthly', startedAt: now, expiresAt: expires);

    test('active before expiry, expired after', () {
      expect(plan(now.add(const Duration(days: 10))).isActiveAt(now), isTrue);
      expect(plan(now.subtract(const Duration(minutes: 1))).isActiveAt(now), isFalse);
    });
    test('needs attention when expired or within 3 days', () {
      expect(plan(now.add(const Duration(days: 10))).needsAttention(now: now), isFalse);
      expect(plan(now.add(const Duration(days: 2))).needsAttention(now: now), isTrue);
      expect(plan(now.subtract(const Duration(days: 1))).needsAttention(now: now), isTrue);
    });
    test('fromMap reads Firestore timestamps', () {
      final m = Membership.fromMap('u1', {
        'plan': 'Trial',
        'startedAt': Timestamp.fromDate(now),
        'expiresAt': Timestamp.fromDate(now.add(const Duration(days: 7))),
      });
      expect(m.plan, 'Trial');
      expect(m.daysLeft(now: now), 7);
    });
  });

  group('GymClass', () {
    test('available slots and full state', () {
      final c = GymClass.fromMap('c1', {
        'name': 'Zumba',
        'instructor': 'Coach Ana',
        'startsAt': Timestamp.fromDate(now.add(const Duration(hours: 5))),
        'durationMinutes': 60,
        'capacity': 10,
        'bookedCount': 10,
      });
      expect(c.availableSlots, 0);
      expect(c.isFull, isTrue);
      expect(c.hasStartedAt(now), isFalse);
    });
  });

  group('Booking', () {
    Booking booking(String status, DateTime startsAt) => Booking(
          id: Booking.idFor('c1', 'u1'),
          classId: 'c1',
          uid: 'u1',
          memberName: 'Test',
          className: 'Yoga',
          instructor: 'Coach',
          classStartsAt: startsAt,
          status: status,
          updatedAt: now,
        );

    test('id is classId_uid so a member books a class only once', () {
      expect(Booking.idFor('c1', 'u1'), 'c1_u1');
    });
    test('display status', () {
      final later = now.add(const Duration(days: 1));
      final earlier = now.subtract(const Duration(days: 1));
      expect(booking('booked', later).displayStatusAt(now), BookingDisplayStatus.upcoming);
      expect(booking('booked', earlier).displayStatusAt(now), BookingDisplayStatus.completed);
      expect(booking('cancelled', later).displayStatusAt(now), BookingDisplayStatus.cancelled);
    });
  });

  group('AppUser', () {
    test('initials and role', () {
      final u = AppUser(
          uid: 'u1',
          fullName: 'Jessa Angela Sabueto',
          email: 'a@b.com',
          role: 'member',
          createdAt: now);
      expect(u.initials, 'JS');
      expect(u.isStaff, isFalse);
      expect(AppUser.fromMap('u2', {'fullName': 'Staff One', 'role': 'staff'}).isStaff,
          isTrue);
    });
  });
}
