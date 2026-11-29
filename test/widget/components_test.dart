import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gympass/models/app_user.dart';
import 'package:gympass/models/gym_class.dart';
import 'package:gympass/models/membership.dart';
import 'package:gympass/theme/app_colors.dart';
import 'package:gympass/theme/app_theme.dart';
import 'package:gympass/ui/molecules/class_card.dart';
import 'package:gympass/ui/organisms/complete_profile_form.dart';
import 'package:gympass/ui/organisms/login_form.dart';
import 'package:gympass/ui/organisms/member_preview_card.dart';
import 'package:gympass/ui/organisms/membership_card.dart';
import 'package:gympass/ui/organisms/register_form.dart';

Widget wrap(Widget child) => MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

final member = AppUser(
  uid: 'member1',
  fullName: 'Juan Dela Cruz',
  email: 'juan@example.com',
  role: 'member',
  createdAt: DateTime(2026, 1, 1),
);

GymClass gymClass({int capacity = 10, int booked = 3}) => GymClass(
      id: 'c1',
      name: 'Zumba',
      instructor: 'Coach Ana',
      startsAt: DateTime.now().add(const Duration(days: 1)),
      durationMinutes: 60,
      capacity: capacity,
      bookedCount: booked,
    );

Membership membership({required bool active}) => Membership(
      uid: 'member1',
      plan: 'Monthly',
      startedAt: DateTime.now().subtract(const Duration(days: 30)),
      expiresAt: active
          ? DateTime.now().add(const Duration(days: 20))
          : DateTime.now().subtract(const Duration(days: 1)),
    );

void main() {
  group('LoginForm', () {
    testWidgets('empty email shows "Email is required" and does not submit',
        (tester) async {
      var submitted = false;
      await tester.pumpWidget(
          wrap(LoginForm(isLoading: false, onSubmit: (_, _) => submitted = true)));
      await tester.tap(find.text('Log in'));
      await tester.pump();
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      expect(submitted, isFalse);
    });

    testWidgets('valid input is submitted', (tester) async {
      String? email;
      await tester.pumpWidget(
          wrap(LoginForm(isLoading: false, onSubmit: (e, _) => email = e)));
      await tester.enterText(find.byType(TextFormField).at(0), ' juan@example.com ');
      await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
      await tester.tap(find.text('Log in'));
      await tester.pump();
      expect(email, 'juan@example.com');
    });
  });

  group('RegisterForm', () {
    testWidgets('mismatched passwords are rejected', (tester) async {
      var submitted = false;
      await tester.pumpWidget(wrap(
          RegisterForm(isLoading: false, onSubmit: (_, _, _) => submitted = true)));
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Juan Dela Cruz');
      await tester.enterText(fields.at(1), 'juan@example.com');
      await tester.enterText(fields.at(2), 'password1');
      await tester.enterText(fields.at(3), 'password2');
      await tester.ensureVisible(find.text('Create account'));
      await tester.tap(find.text('Create account'));
      await tester.pump();
      expect(find.text('Passwords do not match'), findsOneWidget);
      expect(submitted, isFalse);
    });

    testWidgets('short password is rejected', (tester) async {
      await tester.pumpWidget(
          wrap(RegisterForm(isLoading: false, onSubmit: (_, _, _) {})));
      await tester.enterText(find.byType(TextFormField).at(2), 'short');
      await tester.ensureVisible(find.text('Create account'));
      await tester.tap(find.text('Create account'));
      await tester.pump();
      expect(find.text('Password must be at least 8 characters'), findsOneWidget);
    });
  });

  group('CompleteProfileForm', () {
    testWidgets('requires a name, then submits it', (tester) async {
      String? name;
      await tester.pumpWidget(
          wrap(CompleteProfileForm(isLoading: false, onSubmit: (n) => name = n)));
      await tester.tap(find.text('Continue'));
      await tester.pump();
      expect(find.text('Full name is required'), findsOneWidget);
      expect(name, isNull);
      await tester.enterText(find.byType(TextFormField), ' Juan Dela Cruz ');
      await tester.tap(find.text('Continue'));
      await tester.pump();
      expect(name, 'Juan Dela Cruz');
    });
  });

  group('ClassCard', () {
    testWidgets('open class shows slots and a working Book button', (tester) async {
      var booked = false;
      await tester.pumpWidget(wrap(ClassCard(
          gymClass: gymClass(), isBooked: false, onBook: () => booked = true)));
      expect(find.text('7 of 10 slots available'), findsOneWidget);
      expect(find.text('Open'), findsOneWidget);
      await tester.tap(find.text('Book class'));
      expect(booked, isTrue);
    });

    testWidgets('booked class shows Booked badge and Cancel button', (tester) async {
      var cancelled = false;
      await tester.pumpWidget(wrap(ClassCard(
          gymClass: gymClass(),
          isBooked: true,
          onBook: () {},
          onCancel: () => cancelled = true)));
      expect(find.text('Booked'), findsOneWidget);
      await tester.tap(find.text('Cancel booking'));
      expect(cancelled, isTrue);
    });

    testWidgets('full class disables booking', (tester) async {
      var booked = false;
      await tester.pumpWidget(wrap(ClassCard(
          gymClass: gymClass(capacity: 5, booked: 5),
          isBooked: false,
          onBook: () => booked = true)));
      expect(find.text('Full'), findsOneWidget);
      expect(find.text('0 of 5 slots available'), findsOneWidget);
      await tester.tap(find.text('Class full'));
      expect(booked, isFalse);
    });

    testWidgets('staff view has no action button', (tester) async {
      await tester.pumpWidget(wrap(
          ClassCard(gymClass: gymClass(), isBooked: false, showActions: false)));
      expect(find.text('Book class'), findsNothing);
      expect(find.text('Cancel booking'), findsNothing);
    });
  });

  group('MembershipCard', () {
    testWidgets('active membership shows Active and the QR code', (tester) async {
      await tester.pumpWidget(
          wrap(MembershipCard(user: member, membership: membership(active: true))));
      expect(find.text('Juan Dela Cruz'), findsOneWidget);
      expect(find.text('Monthly'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Show this code at the front desk to check in'), findsOneWidget);
    });

    testWidgets('expired membership shows Expired with a red expiry date',
        (tester) async {
      final plan = membership(active: false);
      await tester.pumpWidget(wrap(MembershipCard(user: member, membership: plan)));
      expect(find.text('Expired'), findsOneWidget);
      final expiry = tester.widget<Text>(find.textContaining(
          RegExp(r'^[A-Z][a-z]{2} \d{1,2}, \d{4}')));
      expect(expiry.style?.color, AppColors.danger);
    });
  });

  group('MemberPreviewCard', () {
    testWidgets('expired member cannot be checked in', (tester) async {
      var confirmed = false;
      await tester.pumpWidget(wrap(MemberPreviewCard(
        member: member,
        membership: membership(active: false),
        lastCheckin: null,
        canCheckIn: false,
        isLoading: false,
        onConfirm: () => confirmed = true,
        onCancel: () {},
      )));
      expect(find.text('Membership expired. Check-in is not allowed.'), findsOneWidget);
      await tester.tap(find.text('Confirm check-in'));
      expect(confirmed, isFalse);
    });

    testWidgets('active member can be checked in', (tester) async {
      var confirmed = false;
      await tester.pumpWidget(wrap(MemberPreviewCard(
        member: member,
        membership: membership(active: true),
        lastCheckin: null,
        canCheckIn: true,
        isLoading: false,
        onConfirm: () => confirmed = true,
        onCancel: () {},
      )));
      expect(find.text('First visit'), findsOneWidget);
      await tester.tap(find.text('Confirm check-in'));
      expect(confirmed, isTrue);
    });
  });
}
