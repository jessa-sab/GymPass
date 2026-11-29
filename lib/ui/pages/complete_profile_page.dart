import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../organisms/complete_profile_form.dart';
import '../templates/auth_template.dart';

/// Shown when someone can log in but has no profile yet (for example an
/// account added in the Firebase console, or a sign-up that was interrupted).
class CompleteProfilePage extends StatelessWidget {
  const CompleteProfilePage({super.key});

  Future<void> _save(BuildContext context, String name) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await context.read<AuthProvider>().completeProfile(name);
    if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return AuthTemplate(
      title: 'Finish setting up your account',
      subtitle: 'Enter your full name to create your GymPass membership card.',
      form: CompleteProfileForm(
        isLoading: auth.isBusy,
        onSubmit: (name) => _save(context, name),
      ),
      footer: TextButton(
        onPressed: auth.isBusy ? null : auth.logout,
        child: const Text('Use a different account'),
      ),
    );
  }
}
