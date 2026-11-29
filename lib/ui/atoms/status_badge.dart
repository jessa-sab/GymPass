import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

enum BadgeTone { success, danger, warning, info, neutral }

/// A small colored label such as "Active", "Expired", "Booked" or "Full".
class StatusBadge extends StatelessWidget {
  final String label;
  final BadgeTone tone;

  const StatusBadge({super.key, required this.label, required this.tone});

  @override
  Widget build(BuildContext context) {
    final (Color background, Color foreground) = switch (tone) {
      BadgeTone.success => (AppColors.successLight, AppColors.success),
      BadgeTone.danger => (AppColors.dangerLight, AppColors.danger),
      BadgeTone.warning => (AppColors.warningLight, AppColors.warning),
      BadgeTone.info => (AppColors.primaryLight, AppColors.primary),
      BadgeTone.neutral => (AppColors.neutralLight, AppColors.textMuted),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: foreground, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
