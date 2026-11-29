import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/date_formatter.dart';
import '../../models/app_user.dart';
import '../../models/booking.dart';
import '../../models/checkin.dart';
import '../../providers/auth_provider.dart';
import '../../services/checkin_service.dart';
import '../../services/class_service.dart';
import '../../theme/app_spacing.dart';
import '../atoms/status_badge.dart';
import '../molecules/history_tile.dart';
import '../molecules/message_view.dart';
import '../molecules/stream_view.dart';
import '../templates/page_template.dart';

/// Members: their gym visits and class bookings, in two tabs.
/// Staff: the latest check-ins from all members.
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;
    if (user.isStaff) {
      return PageTemplate(title: 'Recent Check-ins', body: _StaffCheckins());
    }
    return DefaultTabController(
      length: 2,
      child: PageTemplate(
        title: 'History',
        body: Column(
          children: [
            const TabBar(tabs: [Tab(text: 'Gym visits'), Tab(text: 'Class bookings')]),
            Expanded(
              child: TabBarView(
                children: [_MemberVisits(user: user), _MemberBookings(user: user)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A card that holds a list of tiles with dividers between them.
Widget _listCard(List<Widget> tiles) {
  return ListView(
    padding: const EdgeInsets.all(AppSpacing.page),
    children: [
      Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (var i = 0; i < tiles.length; i++) ...[
              if (i > 0) const Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg),
              tiles[i],
            ],
          ],
        ),
      ),
    ],
  );
}

class _MemberVisits extends StatelessWidget {
  final AppUser user;
  const _MemberVisits({required this.user});

  @override
  Widget build(BuildContext context) {
    final service = context.read<CheckinService>();
    return StreamView<List<Checkin>>(
      stream: () => service.watchMemberCheckins(user.uid),
      isEmpty: (list) => list.isEmpty,
      empty: const MessageView(
        icon: Icons.door_front_door_outlined,
        title: 'No visits yet',
        message: 'Your check-ins at the front desk will appear here.',
      ),
      builder: (context, visits) => _listCard([
        for (final v in visits)
          HistoryTile(
            icon: Icons.login,
            title: DateFormatter.date(v.checkedInAt),
            subtitle: 'Checked in at ${DateFormatter.time(v.checkedInAt)}',
            badge: const StatusBadge(label: 'Visited', tone: BadgeTone.success),
          ),
      ]),
    );
  }
}

class _MemberBookings extends StatelessWidget {
  final AppUser user;
  const _MemberBookings({required this.user});

  StatusBadge _badge(BookingDisplayStatus status) => switch (status) {
        BookingDisplayStatus.upcoming =>
          const StatusBadge(label: 'Upcoming', tone: BadgeTone.info),
        BookingDisplayStatus.completed =>
          const StatusBadge(label: 'Completed', tone: BadgeTone.success),
        BookingDisplayStatus.cancelled =>
          const StatusBadge(label: 'Cancelled', tone: BadgeTone.neutral),
      };

  @override
  Widget build(BuildContext context) {
    final service = context.read<ClassService>();
    final now = DateTime.now();
    return StreamView<List<Booking>>(
      stream: () => service.watchBookingHistory(user.uid),
      isEmpty: (list) => list.isEmpty,
      empty: const MessageView(
        icon: Icons.event_note_outlined,
        title: 'No bookings yet',
        message: 'Classes you book will appear here.',
      ),
      builder: (context, bookings) => _listCard([
        for (final b in bookings)
          HistoryTile(
            icon: Icons.event,
            title: b.className,
            subtitle: '${DateFormatter.dayAndTime(b.classStartsAt)}'
                '${b.instructor.isEmpty ? '' : ' · ${b.instructor}'}',
            badge: _badge(b.displayStatusAt(now)),
          ),
      ]),
    );
  }
}

class _StaffCheckins extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final service = context.read<CheckinService>();
    return StreamView<List<Checkin>>(
      stream: service.watchRecentCheckins,
      isEmpty: (list) => list.isEmpty,
      empty: const MessageView(
        icon: Icons.door_front_door_outlined,
        title: 'No check-ins yet',
        message: 'Members you scan will appear here.',
      ),
      builder: (context, visits) => _listCard([
        for (final v in visits)
          HistoryTile(
            icon: Icons.login,
            title: v.memberName,
            subtitle: '${DateFormatter.dateAndTime(v.checkedInAt)} · ${v.plan}',
          ),
      ]),
    );
  }
}
