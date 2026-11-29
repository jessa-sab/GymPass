import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gympass/core/errors/app_exception.dart';
import 'package:gympass/core/utils/qr_payload.dart';
import 'package:gympass/models/app_user.dart';
import 'package:gympass/models/booking.dart';
import 'package:gympass/models/checkin.dart';
import 'package:gympass/models/gym_class.dart';
import 'package:gympass/models/membership.dart';
import 'package:gympass/providers/booking_provider.dart';
import 'package:gympass/providers/scan_provider.dart';
import 'package:gympass/services/checkin_service.dart';
import 'package:gympass/services/class_service.dart';
import 'package:gympass/services/user_service.dart';

AppUser user(String uid, {String role = 'member'}) => AppUser(
    uid: uid, fullName: 'User $uid', email: '$uid@x.com', role: role, createdAt: DateTime(2026));

Membership plan(String uid, {required bool active}) => Membership(
      uid: uid,
      plan: 'Monthly',
      startedAt: DateTime(2026),
      expiresAt: DateTime.now().add(Duration(days: active ? 10 : -1)),
    );

/// In-memory stand-ins for the Firestore services.
class FakeUserService implements UserService {
  final Map<String, AppUser> users;
  final Map<String, Membership> memberships;
  FakeUserService(this.users, this.memberships);

  @override
  Future<AppUser?> getUser(String uid) async => users[uid];
  @override
  Future<Membership?> getMembership(String uid) async => memberships[uid];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeCheckinService implements CheckinService {
  final List<String> recorded = [];
  bool fail = false;

  @override
  Future<void> recordCheckin(
      {required AppUser member, required Membership membership, required AppUser staff}) async {
    if (fail) throw const AppException('You do not have permission to do this.');
    recorded.add(member.uid);
  }

  @override
  Future<Checkin?> getLastCheckin(String uid) async => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeClassService implements ClassService {
  final Completer<void> pending = Completer<void>();
  int bookCalls = 0;
  String? errorMessage;

  @override
  Future<void> bookClass({required String classId, required AppUser member}) async {
    bookCalls++;
    await pending.future;
    if (errorMessage != null) throw AppException(errorMessage!);
  }

  @override
  Future<void> cancelBooking({required String classId, required String uid}) async {}
  @override
  Stream<List<GymClass>> watchUpcomingClasses() => const Stream.empty();
  @override
  Stream<List<Booking>> watchBookingHistory(String uid) => const Stream.empty();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final staff = user('staff1', role: 'staff');

  group('ScanProvider', () {
    late FakeCheckinService checkins;
    late ScanProvider scan;

    setUp(() {
      checkins = FakeCheckinService();
      scan = ScanProvider(
        FakeUserService(
          {'active1': user('active1'), 'expired1': user('expired1'), 'staff1': staff},
          {'active1': plan('active1', active: true), 'expired1': plan('expired1', active: false)},
        ),
        checkins,
      );
    });

    test('non-GymPass QR shows an error', () async {
      await scan.lookUp('https://example.com');
      expect(scan.step, ScanStep.error);
      expect(scan.error, 'This is not a GymPass member QR code.');
    });

    test('unknown member shows an error', () async {
      await scan.lookUp(QrPayload.encode('nobody'));
      expect(scan.step, ScanStep.error);
      expect(scan.error, 'No member found for this QR code.');
    });

    test('active member: preview then check-in is recorded', () async {
      await scan.lookUp(QrPayload.encode('active1'));
      expect(scan.step, ScanStep.preview);
      expect(scan.canCheckIn, isTrue);
      await scan.confirmCheckin(staff);
      expect(scan.step, ScanStep.success);
      expect(checkins.recorded, ['active1']);
    });

    test('expired member cannot be checked in', () async {
      await scan.lookUp(QrPayload.encode('expired1'));
      expect(scan.step, ScanStep.preview);
      expect(scan.canCheckIn, isFalse);
      await scan.confirmCheckin(staff);
      expect(checkins.recorded, isEmpty);
    });

    test('staff QR codes cannot be checked in', () async {
      await scan.lookUp(QrPayload.encode('staff1'));
      expect(scan.canCheckIn, isFalse);
    });

    test('a failed save shows the error, reset returns to scanning', () async {
      checkins.fail = true;
      await scan.lookUp(QrPayload.encode('active1'));
      await scan.confirmCheckin(staff);
      expect(scan.step, ScanStep.error);
      expect(scan.error, 'You do not have permission to do this.');
      scan.reset();
      expect(scan.step, ScanStep.scanning);
      expect(scan.member, isNull);
    });

    test('repeat camera frames during lookup are ignored', () async {
      final first = scan.lookUp(QrPayload.encode('active1'));
      await scan.lookUp(QrPayload.encode('expired1'));
      await first;
      expect(scan.member?.uid, 'active1');
    });
  });

  group('BookingProvider', () {
    test('double tap books only once and shows busy state', () async {
      final service = FakeClassService();
      final provider = BookingProvider(service);
      final member = user('m1');

      final first = provider.book('c1', member);
      expect(provider.isBusy('c1'), isTrue);
      final second = await provider.book('c1', member); // ignored while busy
      expect(second, isNull);
      service.pending.complete();
      expect(await first, isNull);
      expect(service.bookCalls, 1);
      expect(provider.isBusy('c1'), isFalse);
    });

    test('service errors come back as a message', () async {
      final service = FakeClassService()..errorMessage = 'Sorry, this class is full.';
      service.pending.complete();
      final provider = BookingProvider(service);
      expect(await provider.book('c1', user('m1')), 'Sorry, this class is full.');
    });
  });
}
