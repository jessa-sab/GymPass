import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../models/gym_class.dart';
import '../../models/membership.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../routes/app_routes.dart';
import '../../services/class_service.dart';
import '../../services/user_service.dart';
import '../../theme/app_spacing.dart';
import '../molecules/class_card.dart';
import '../molecules/message_view.dart';
import '../molecules/notice_banner.dart';
import '../molecules/stream_view.dart';
import '../templates/page_template.dart';

/// Upcoming classes with live slot counts.
/// Members book and cancel; staff see the same list and can add classes.
class ClassesPage extends StatelessWidget {
  const ClassesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;
    return PageTemplate(
      title: 'Classes',
      floatingActionButton: user.isStaff
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.of(context).pushNamed(AppRoutes.addClass),
              icon: const Icon(Icons.add),
              label: const Text('Add class'),
            )
          : null,
      body: user.isStaff ? const _ClassList(member: null) : _MemberClasses(member: user),
    );
  }
}

/// Loads what a member needs before showing the list: their plan and bookings.
class _MemberClasses extends StatelessWidget {
  final AppUser member;
  const _MemberClasses({required this.member});

  @override
  Widget build(BuildContext context) {
    final userService = context.read<UserService>();
    final classService = context.read<ClassService>();

    return StreamView<Membership?>(
      stream: () => userService.watchMembership(member.uid),
      builder: (context, membership) => StreamView<Set<String>>(
        stream: () => classService.watchActiveBookingClassIds(member.uid),
        builder: (context, bookedIds) => _ClassList(
          member: member,
          canBook: membership?.isActive ?? false,
          bookedIds: bookedIds,
        ),
      ),
    );
  }
}

class _ClassList extends StatelessWidget {
  /// Null for staff (view only).
  final AppUser? member;
  final bool canBook;
  final Set<String> bookedIds;

  const _ClassList({required this.member, this.canBook = false, this.bookedIds = const {}});

  Future<void> _act(BuildContext context, Future<String?> Function() action,
      String successText) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await action();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(error ?? successText)));
  }

  @override
  Widget build(BuildContext context) {
    final classService = context.read<ClassService>();
    final bookings = context.watch<BookingProvider>();
    final isMember = member != null;

    return StreamView<List<GymClass>>(
      stream: classService.watchUpcomingClasses,
      isEmpty: (list) => list.isEmpty,
      empty: MessageView(
        icon: Icons.event_busy,
        title: 'No upcoming classes',
        message: isMember
            ? 'Check back later for new classes.'
            : 'Tap "Add class" to schedule one.',
      ),
      builder: (context, classes) => ListView.separated(
        // Extra bottom space so the last card is not hidden by the button.
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.page, AppSpacing.page, AppSpacing.page, 88),
        itemCount: classes.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, i) {
          if (i == 0) {
            if (isMember && !canBook) {
              return const NoticeBanner(
                  message: 'An active membership is needed to book classes.');
            }
            return Text('${classes.length} upcoming',
                style: Theme.of(context).textTheme.bodySmall);
          }
          final gymClass = classes[i - 1];
          final isBooked = bookedIds.contains(gymClass.id);
          return ClassCard(
            gymClass: gymClass,
            isBooked: isBooked,
            showActions: isMember,
            isBusy: bookings.isBusy(gymClass.id),
            onBook: canBook
                ? () => _act(context, () => bookings.book(gymClass.id, member!),
                    'Booked ${gymClass.name}.')
                : null,
            onCancel: () => _act(context,
                () => bookings.cancel(gymClass.id, member!.uid),
                'Booking for ${gymClass.name} cancelled.'),
          );
        },
      ),
    );
  }
}
