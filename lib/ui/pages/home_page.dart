import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/membership.dart';
import '../../providers/auth_provider.dart';
import '../../services/user_service.dart';
import '../../theme/app_spacing.dart';
import '../molecules/notice_banner.dart';
import '../molecules/stream_view.dart';
import '../organisms/membership_card.dart';
import '../templates/page_template.dart';

/// Member Home: the digital membership card with the personal QR code.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;
    final userService = context.read<UserService>();

    return PageTemplate(
      title: 'My Membership',
      body: StreamView<Membership?>(
        stream: () => userService.watchMembership(user.uid),
        builder: (context, membership) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.page),
            children: [
              if (membership == null)
                const NoticeBanner(
                    message: 'You have no membership plan yet. '
                        'Please visit the front desk.')
              else if (!membership.isActive)
                const NoticeBanner(
                    message: 'Your membership has expired. '
                        'Renew at the front desk to check in and book classes.'),
              if (membership == null || !membership.isActive)
                const SizedBox(height: AppSpacing.md),
              MembershipCard(user: user, membership: membership),
            ],
          );
        },
      ),
    );
  }
}
