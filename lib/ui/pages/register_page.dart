import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../molecules/notice_banner.dart';
import '../organisms/register_form.dart';
import '../templates/auth_template.dart';

/// Creates a member account with a free trial plan.
/// Staff accounts are promoted by the gym admin, never chosen here.
class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  Future<void> _register(
      BuildContext context, String name, String email, String password) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final error = await context
        .read<AuthProvider>()
        .register(fullName: name, email: email, password: password);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    // Signed in: go back to the root, where AuthGate now shows Home.
    navigator.popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = context.watch<AuthProvider>().isBusy;
    return AuthTemplate(
      title: 'Create your account',
      subtitle: 'New members start with a free '
          '${AppConstants.trialDays}-day ${AppConstants.trialPlanName} plan.',
      showBack: true,
      form: Column(
        children: [
          RegisterForm(
            isLoading: isBusy,
            onSubmit: (name, email, password) =>
                _register(context, name, email, password),
          ),
          const SizedBox(height: 16),
          const NoticeBanner(
            isError: false,
            message: 'Gym staff: register here, then ask the gym admin '
                'to give your account the staff role.',
          ),
        ],
      ),
      footer: TextButton(
        onPressed: isBusy ? null : () => Navigator.of(context).pop(),
        child: const Text('Already have an account? Log in'),
      ),
    );
  }
}
