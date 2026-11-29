import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/utils/date_formatter.dart';
import '../../core/utils/qr_payload.dart';
import '../../models/app_user.dart';
import '../../models/membership.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../atoms/initials_avatar.dart';
import '../atoms/status_badge.dart';
import '../molecules/info_row.dart';

/// The digital membership card on Home: name, plan, expiry, status and QR code.
class MembershipCard extends StatelessWidget {
  final AppUser user;
  final Membership? membership;

  const MembershipCard({super.key, required this.user, required this.membership});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final plan = membership;
    final isActive = plan?.isActive ?? false;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Row(
              children: [
                InitialsAvatar(initials: user.initials),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.fullName,
                          style: textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      Text(user.email,
                          style: textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                StatusBadge(
                  label: plan == null ? 'No plan' : (isActive ? 'Active' : 'Expired'),
                  tone: plan == null
                      ? BadgeTone.neutral
                      : (isActive ? BadgeTone.success : BadgeTone.danger),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(),
            const SizedBox(height: AppSpacing.sm),
            InfoRow(label: 'Plan', value: plan?.plan ?? 'None'),
            InfoRow(
              label: 'Expires',
              value: plan == null ? '—' : _expiryText(plan),
              // Shown in red when expired or ending soon (instead of push reminders).
              valueColor: plan != null && plan.needsAttention() ? AppColors.danger : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppSpacing.radius),
              ),
              child: QrImageView(
                data: QrPayload.encode(user.uid),
                size: 200,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('Show this code at the front desk to check in',
                textAlign: TextAlign.center, style: textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  String _expiryText(Membership plan) {
    final date = DateFormatter.date(plan.expiresAt);
    if (!plan.isActive) return date;
    final days = plan.daysLeft();
    if (days <= 0) return '$date (today)';
    return '$date ($days ${days == 1 ? 'day' : 'days'} left)';
  }
}
