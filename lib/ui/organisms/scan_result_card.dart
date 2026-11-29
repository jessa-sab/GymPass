import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../atoms/app_button.dart';

/// Final state of a scan: check-in saved, or the reason it failed.
class ScanResultCard extends StatelessWidget {
  final bool isSuccess;
  final String title;
  final String message;
  final VoidCallback onNext;

  const ScanResultCard({
    super.key,
    required this.isSuccess,
    required this.title,
    required this.message,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSuccess ? AppColors.success : AppColors.danger;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: isSuccess ? AppColors.successLight : AppColors.dangerLight,
              child: Icon(isSuccess ? Icons.check : Icons.close, color: color, size: 32),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: isSuccess ? 'Scan next member' : 'Scan again',
              icon: Icons.qr_code_scanner,
              onPressed: onNext,
            ),
          ],
        ),
      ),
    );
  }
}
