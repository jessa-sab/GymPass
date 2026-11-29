import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';

/// A small heading above a group of items, e.g. "Gym visits".
class SectionTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const SectionTitle({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          ?trailing, // shown only when not null
        ],
      ),
    );
  }
}
