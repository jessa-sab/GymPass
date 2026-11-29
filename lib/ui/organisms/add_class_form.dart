import 'package:flutter/material.dart';

import '../../core/utils/date_formatter.dart';
import '../../core/utils/validators.dart';
import '../../theme/app_spacing.dart';
import '../atoms/app_button.dart';
import '../molecules/app_text_field.dart';

/// Values from the Add class form.
class NewClassData {
  final String name;
  final String instructor;
  final DateTime startsAt;
  final int durationMinutes;
  final int capacity;

  const NewClassData({
    required this.name,
    required this.instructor,
    required this.startsAt,
    required this.durationMinutes,
    required this.capacity,
  });
}

/// Staff form for scheduling a new class.
class AddClassForm extends StatefulWidget {
  final bool isLoading;
  final ValueChanged<NewClassData> onSubmit;

  const AddClassForm({super.key, required this.isLoading, required this.onSubmit});

  @override
  State<AddClassForm> createState() => _AddClassFormState();
}

class _AddClassFormState extends State<AddClassForm> {
  static const _durations = [30, 45, 60, 90];

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _instructor = TextEditingController();
  final _capacity = TextEditingController(text: '15');
  final _dateText = TextEditingController();
  final _timeText = TextEditingController();

  DateTime? _date;
  TimeOfDay? _time;
  int _duration = 60;

  @override
  void dispose() {
    _name.dispose();
    _instructor.dispose();
    _capacity.dispose();
    _dateText.dispose();
    _timeText.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 180)),
    );
    if (picked == null) return;
    setState(() {
      _date = picked;
      _dateText.text = DateFormatter.date(picked);
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 18, minute: 0),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _time = picked;
      _timeText.text = picked.format(context);
    });
  }

  DateTime? get _startsAt {
    if (_date == null || _time == null) return null;
    return DateTime(_date!.year, _date!.month, _date!.day, _time!.hour, _time!.minute);
  }

  String? _validateTime(String? _) {
    if (_time == null) return 'Time is required';
    final start = _startsAt;
    if (start != null && !start.isAfter(DateTime.now())) {
      return 'Pick a time in the future';
    }
    return null;
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    widget.onSubmit(NewClassData(
      name: _name.text.trim(),
      instructor: _instructor.text.trim(),
      startsAt: _startsAt!,
      durationMinutes: _duration,
      capacity: int.parse(_capacity.text.trim()),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            label: 'Class name',
            controller: _name,
            hint: 'e.g. Zumba',
            validator: (v) => Validators.required(v, 'Class name'),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Instructor',
            controller: _instructor,
            validator: (v) => Validators.required(v, 'Instructor'),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextField(
                  label: 'Date',
                  controller: _dateText,
                  icon: Icons.calendar_today_outlined,
                  readOnly: true,
                  onTap: _pickDate,
                  validator: (_) => _date == null ? 'Date is required' : null,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppTextField(
                  label: 'Time',
                  controller: _timeText,
                  icon: Icons.schedule,
                  readOnly: true,
                  onTap: _pickTime,
                  validator: _validateTime,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Duration', style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: AppSpacing.xs + 2),
                    DropdownButtonFormField<int>(
                      initialValue: _duration,
                      items: [
                        for (final m in _durations)
                          DropdownMenuItem(value: m, child: Text('$m min')),
                      ],
                      onChanged: (v) => setState(() => _duration = v ?? _duration),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppTextField(
                  label: 'Slots',
                  controller: _capacity,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  validator: Validators.capacity,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(label: 'Add class', isLoading: widget.isLoading, onPressed: _submit),
        ],
      ),
    );
  }
}
