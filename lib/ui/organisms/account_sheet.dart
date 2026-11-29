import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_spacing.dart';
import '../atoms/app_button.dart';
import '../atoms/initials_avatar.dart';
import '../atoms/status_badge.dart';

/// Bottom sheet with the signed-in account and the Log out button.
class AccountSheet extends StatelessWidget {
  const AccountSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => const AccountSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const SizedBox.shrink();
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InitialsAvatar(initials: user.initials, size: 64),
            const SizedBox(height: AppSpacing.md),
            Text(user.fullName, style: textTheme.titleLarge),
            Text(user.email, style: textTheme.bodySmall),
            const SizedBox(height: AppSpacing.sm),
            StatusBadge(
              label: user.roleLabel,
              tone: user.isStaff ? BadgeTone.warning : BadgeTone.info,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: 'Log out',
              icon: Icons.logout,
              variant: AppButtonVariant.outlined,
              onPressed: () {
                final auth = context.read<AuthProvider>();
                Navigator.of(context).pop();
                auth.logout();
              },
            ),
          ],
        ),
      ),
    );
  }
}
