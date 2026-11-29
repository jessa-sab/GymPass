import 'package:flutter/material.dart';

import '../../core/utils/date_formatter.dart';
import '../../models/app_user.dart';
import '../../models/checkin.dart';
import '../../models/membership.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../atoms/app_button.dart';
import '../atoms/initials_avatar.dart';
import '../atoms/status_badge.dart';
import '../molecules/info_row.dart';
import '../molecules/notice_banner.dart';

/// Shown to staff after a scan: who the member is, whether their plan is
/// active, and the Confirm check-in / Cancel buttons.
class MemberPreviewCard extends StatelessWidget {
  final AppUser member;
  final Membership? membership;
  final Checkin? lastCheckin;
  final bool canCheckIn;
  final bool isLoading;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const MemberPreviewCard({
    super.key,
    required this.member,
    required this.membership,
    required this.lastCheckin,
    required this.canCheckIn,
    required this.isLoading,
    required this.onConfirm,
    required this.onCancel,
  });

  String? get _blockReason {
    if (member.isStaff) return 'This is a staff account, not a member.';
    if (membership == null) return 'This member has no membership plan.';
    if (!membership!.isActive) return 'Membership expired. Check-in is not allowed.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final plan = membership;
    final active = plan?.isActive ?? false;
    final last = lastCheckin;
    final visitedToday =
        last != null && DateFormatter.isSameDay(last.checkedInAt, DateTime.now());

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                InitialsAvatar(initials: member.initials, size: 52),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(member.fullName, style: textTheme.titleMedium),
                      Text(member.email, style: textTheme.bodySmall),
                    ],
                  ),
                ),
                StatusBadge(
                  label: active ? 'Active' : 'Not active',
                  tone: active ? BadgeTone.success : BadgeTone.danger,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(),
            const SizedBox(height: AppSpacing.sm),
            InfoRow(label: 'Plan', value: plan?.plan ?? 'None'),
            InfoRow(
              label: 'Expires',
              value: plan == null ? '—' : DateFormatter.date(plan.expiresAt),
              valueColor: active ? null : AppColors.danger,
            ),
            InfoRow(
              label: 'Last visit',
              value: last == null ? 'First visit' : DateFormatter.dateAndTime(last.checkedInAt),
            ),
            const SizedBox(height: AppSpacing.md),
            if (_blockReason != null)
              NoticeBanner(message: _blockReason!)
            else if (visitedToday)
              const NoticeBanner(
                  message: 'Already checked in today.', isError: false),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Confirm check-in',
              icon: Icons.check,
              isLoading: isLoading,
              onPressed: canCheckIn ? onConfirm : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Cancel',
              variant: AppButtonVariant.outlined,
              onPressed: isLoading ? null : onCancel,
            ),
          ],
        ),
      ),
    );
  }
}
