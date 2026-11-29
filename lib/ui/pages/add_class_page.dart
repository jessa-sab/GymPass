import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_exception.dart';
import '../../providers/auth_provider.dart';
import '../../services/class_service.dart';
import '../../theme/app_spacing.dart';
import '../molecules/message_view.dart';
import '../organisms/add_class_form.dart';

/// Staff only: schedule a new class.
class AddClassPage extends StatefulWidget {
  const AddClassPage({super.key});

  @override
  State<AddClassPage> createState() => _AddClassPageState();
}

class _AddClassPageState extends State<AddClassPage> {
  bool _saving = false;

  Future<void> _save(NewClassData data) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      await context.read<ClassService>().addClass(
            name: data.name,
            instructor: data.instructor,
            startsAt: data.startsAt,
            durationMinutes: data.durationMinutes,
            capacity: data.capacity,
          );
      messenger.showSnackBar(SnackBar(content: Text('${data.name} added.')));
      navigator.pop();
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isStaff = context.watch<AuthProvider>().user?.isStaff ?? false;
    return Scaffold(
      appBar: AppBar(title: const Text('Add Class')),
      body: isStaff
          ? SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.page),
              child: AddClassForm(isLoading: _saving, onSubmit: _save),
            )
          : const MessageView(
              icon: Icons.lock_outline,
              title: 'Staff only',
              message: 'Only gym staff can add classes.',
            ),
    );
  }
}
