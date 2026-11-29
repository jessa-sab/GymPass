import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';

/// Centered icon + title + message. Used for empty lists and errors.
class MessageView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final bool isError;
  final Widget? action;

  const MessageView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.isError = false,
    this.action,
  });

  const MessageView.error({super.key, required String this.message, this.action})
      : icon = Icons.error_outline,
        title = 'Something went wrong',
        isError = true;

  @override
  Widget build(BuildContext context) {
    final color = isError ? AppColors.danger : AppColors.textMuted;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: AppSpacing.md),
            Text(title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(message!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall),
            ],
            if (action != null) ...[
              const SizedBox(height: AppSpacing.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
