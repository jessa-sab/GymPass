import 'package:flutter/material.dart';

import '../../core/utils/date_formatter.dart';
import '../../models/gym_class.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../atoms/app_button.dart';
import '../atoms/status_badge.dart';

/// One class in the Classes list: name, instructor, time, slots and the
/// Book / Cancel button. Staff see the card without a button.
class ClassCard extends StatelessWidget {
  final GymClass gymClass;
  final bool isBooked;
  final bool isBusy;
  final bool showActions;

  /// Disabled (null) when the member cannot book, e.g. expired membership.
  final VoidCallback? onBook;
  final VoidCallback? onCancel;

  const ClassCard({
    super.key,
    required this.gymClass,
    required this.isBooked,
    this.isBusy = false,
    this.showActions = true,
    this.onBook,
    this.onCancel,
  });

  StatusBadge get _badge {
    if (isBooked) return const StatusBadge(label: 'Booked', tone: BadgeTone.success);
    if (gymClass.isFull) return const StatusBadge(label: 'Full', tone: BadgeTone.danger);
    return const StatusBadge(label: 'Open', tone: BadgeTone.info);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final slots = gymClass.availableSlots;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(gymClass.name, style: textTheme.titleMedium)),
                _badge,
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text('with ${gymClass.instructor}', style: textTheme.bodySmall),
            const SizedBox(height: AppSpacing.md),
            _detail(Icons.schedule, DateFormatter.dayAndTime(gymClass.startsAt)),
            const SizedBox(height: AppSpacing.xs),
            _detail(Icons.timer_outlined, '${gymClass.durationMinutes} min'),
            const SizedBox(height: AppSpacing.xs),
            _detail(
              Icons.people_outline,
              '$slots of ${gymClass.capacity} slots available',
              color: slots == 0 ? AppColors.danger : null,
            ),
            if (showActions) ...[
              const SizedBox(height: AppSpacing.md),
              _actionButton(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _actionButton() {
    if (isBooked) {
      return AppButton(
        label: 'Cancel booking',
        variant: AppButtonVariant.outlined,
        isLoading: isBusy,
        onPressed: onCancel,
      );
    }
    return AppButton(
      label: gymClass.isFull ? 'Class full' : 'Book class',
      isLoading: isBusy,
      onPressed: gymClass.isFull ? null : onBook,
    );
  }

  Widget _detail(IconData icon, String text, {Color? color}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color ?? AppColors.textMuted),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(text,
              style: TextStyle(color: color ?? AppColors.text, fontSize: 14)),
        ),
      ],
    );
  }
}
