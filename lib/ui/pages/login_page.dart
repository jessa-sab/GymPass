import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../routes/app_routes.dart';
import '../organisms/login_form.dart';
import '../templates/auth_template.dart';

/// Login screen for members and staff. After login, AuthGate shows the
/// screens for the user's role.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  Future<void> _login(BuildContext context, String email, String password) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await context.read<AuthProvider>().login(email, password);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = context.watch<AuthProvider>().isBusy;
    return AuthTemplate(
      title: 'Welcome to GymPass',
      subtitle: 'Log in to see your membership, classes and visits.',
      form: LoginForm(
        isLoading: isBusy,
        onSubmit: (email, password) => _login(context, email, password),
      ),
      footer: TextButton(
        onPressed: isBusy
            ? null
            : () => Navigator.of(context).pushNamed(AppRoutes.register),
        child: const Text("Don't have an account? Register"),
      ),
    );
  }
}
