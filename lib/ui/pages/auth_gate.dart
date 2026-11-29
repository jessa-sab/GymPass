import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../atoms/app_button.dart';
import '../atoms/app_loader.dart';
import '../molecules/message_view.dart';
import 'complete_profile_page.dart';
import 'login_page.dart';
import 'main_shell.dart';

/// First screen: opens Home if the user is signed in and Login if not.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    switch (auth.status) {
      case AuthStatus.checking:
      case AuthStatus.loadingProfile:
        return const Scaffold(body: AppLoader());
      case AuthStatus.signedOut:
        return const LoginPage();
      case AuthStatus.profileMissing:
        return const CompleteProfilePage();
      case AuthStatus.profileError:
        return Scaffold(
          body: MessageView.error(
            message: auth.profileError ?? 'Could not load your account.',
            action: AppButton(
              label: 'Log out',
              variant: AppButtonVariant.outlined,
              expand: false,
              onPressed: auth.logout,
            ),
          ),
        );
      case AuthStatus.signedIn:
        // A new key per user resets the tabs when someone else logs in.
        return MainShell(key: ValueKey(auth.user!.uid));
    }
  }
}
