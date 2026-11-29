import 'package:flutter/material.dart';

import '../../core/utils/validators.dart';
import '../../theme/app_spacing.dart';
import '../atoms/app_button.dart';
import '../molecules/app_text_field.dart';

/// Asks for the full name of an account that has no profile yet.
class CompleteProfileForm extends StatefulWidget {
  final bool isLoading;
  final ValueChanged<String> onSubmit;

  const CompleteProfileForm({super.key, required this.isLoading, required this.onSubmit});

  @override
  State<CompleteProfileForm> createState() => _CompleteProfileFormState();
}

class _CompleteProfileFormState extends State<CompleteProfileForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    widget.onSubmit(_name.text.trim());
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
            textInputAction: TextInputAction.done,
            validator: Validators.fullName,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(label: 'Continue', isLoading: widget.isLoading, onPressed: _submit),
        ],
      ),
    );
  }
}
