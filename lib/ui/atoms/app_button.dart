import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

enum AppButtonVariant { primary, outlined, danger }

/// The one button style used across the app. Shows a spinner when [isLoading]
/// and is disabled when [onPressed] is null.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final bool expand;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) {
    final action = isLoading ? null : onPressed;
    final isOutlined = variant == AppButtonVariant.outlined;
    final spinnerColor = isOutlined ? AppColors.primary : Colors.white;

    final Widget child = isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: spinnerColor),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );

    final minSize = expand ? const Size.fromHeight(48) : const Size(96, 40);

    final Widget button = switch (variant) {
      AppButtonVariant.primary => FilledButton(
          onPressed: action,
          style: FilledButton.styleFrom(minimumSize: minSize),
          child: child,
        ),
      AppButtonVariant.danger => FilledButton(
          onPressed: action,
          style: FilledButton.styleFrom(
            minimumSize: minSize,
            backgroundColor: AppColors.danger,
          ),
          child: child,
        ),
      AppButtonVariant.outlined => OutlinedButton(
          onPressed: action,
          style: OutlinedButton.styleFrom(minimumSize: minSize),
          child: child,
        ),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
