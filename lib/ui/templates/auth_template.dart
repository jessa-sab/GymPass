import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';

/// Layout shared by Login and Register: logo, title, subtitle, form, footer.
class AuthTemplate extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget form;
  final Widget? footer;
  final bool showBack;

  const AuthTemplate({
    super.key,
    required this.title,
    required this.subtitle,
    required this.form,
    this.footer,
    this.showBack = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: showBack ? AppBar() : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppSpacing.radius),
                    ),
                    child: const Icon(Icons.fitness_center, color: Colors.white, size: 30),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(title, style: textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(subtitle,
                      style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted)),
                  const SizedBox(height: AppSpacing.xxl),
                  form,
                  if (footer != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Center(child: footer!),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
