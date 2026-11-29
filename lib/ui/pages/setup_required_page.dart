import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';
import '../molecules/message_view.dart';

/// Shown instead of the app when Firebase could not start, usually because
/// `flutterfire configure` has not been run yet.
class SetupRequiredPage extends StatelessWidget {
  final String details;

  const SetupRequiredPage({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: MessageView(
            icon: Icons.cloud_off,
            title: 'Firebase is not connected',
            message: 'Add google-services.json to android/app (or run '
                '"flutterfire configure"), then rebuild the app.\n\n$details',
            isError: true,
          ),
        ),
      ),
    );
  }
}
