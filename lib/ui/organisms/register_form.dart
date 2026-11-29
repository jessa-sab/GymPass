import 'package:flutter/material.dart';

import '../../core/utils/validators.dart';
import '../../theme/app_spacing.dart';
import '../atoms/app_button.dart';
import '../molecules/app_text_field.dart';

/// Full name, email, password and confirm password.
class RegisterForm extends StatefulWidget {
  final bool isLoading;
  final void Function(String fullName, String email, String password) onSubmit;

  const RegisterForm({super.key, required this.isLoading, required this.onSubmit});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    widget.onSubmit(_name.text.trim(), _email.text.trim(), _password.text);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          AppTextField(
            label: 'Full name',
            controller: _name,
            icon: Icons.person_outline,
            keyboardType: TextInputType.name,
            validator: Validators.fullName,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Email',
            controller: _email,
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.email,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Password',
            controller: _password,
            icon: Icons.lock_outline,
            isPassword: true,
            hint: 'At least 8 characters',
            validator: Validators.password,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Confirm password',
            controller: _confirm,
            icon: Icons.lock_outline,
            isPassword: true,
            textInputAction: TextInputAction.done,
            validator: (v) => Validators.confirmPassword(v, _password.text),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
              label: 'Create account', isLoading: widget.isLoading, onPressed: _submit),
        ],
      ),
    );
  }
}
