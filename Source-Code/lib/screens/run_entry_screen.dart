import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show FilteringTextInputFormatter;

import '../models/run_entry.dart';

class RunEntryScreen extends StatefulWidget {
  const RunEntryScreen({super.key, required this.onSave});

  final Future<void> Function(RunEntry entry) onSave;

  @override
  State<RunEntryScreen> createState() => _RunEntryScreenState();
}

class _RunEntryScreenState extends State<RunEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _distanceController = TextEditingController();
  final _hoursController = TextEditingController(text: '0');
  final _minutesController = TextEditingController(text: '0');
  final _secondsController = TextEditingController(text: '0');
  DateTime _date = DateTime.now();
  bool _isSaving = false;

  int get _durationSeconds {
    final hours = int.tryParse(_hoursController.text) ?? 0;
    final minutes = int.tryParse(_minutesController.text) ?? 0;
    final seconds = int.tryParse(_secondsController.text) ?? 0;
    return hours * 3600 + minutes * 60 + seconds;
  }

  double? get _pace {
    final distance = double.tryParse(_distanceController.text);
    if (distance == null || distance <= 0 || _durationSeconds <= 0) {
      return null;
    }
    return _durationSeconds / distance;
  }

  @override
  void dispose() {
    _distanceController.dispose();
    _hoursController.dispose();
    _minutesController.dispose();
    _secondsController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (selectedDate != null) {
      setState(() => _date = selectedDate);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await widget.onSave(
        RunEntry(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          date: DateTime(_date.year, _date.month, _date.day),
          distanceKm: double.parse(_distanceController.text.trim()),
          durationSeconds: _durationSeconds,
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save your run: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final pace = _pace;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          Text(
            'Log a run',
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Add your details. Pace is worked out for you.',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Run date', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _selectDate,
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(_displayDate(_date)),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    alignment: Alignment.centerLeft,
                  ),
                ),
                const SizedBox(height: 22),
                Text('Distance', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                TextFormField(
                  key: const ValueKey('distance-input'),
                  controller: _distanceController,
                  onChanged: (_) => setState(() {}),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: const InputDecoration(
                    hintText: 'e.g. 5.0',
                    suffixText: 'km',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final distance = double.tryParse(value?.trim() ?? '');
                    if (distance == null || distance <= 0) {
                      return 'Enter a distance greater than zero';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 22),
                Text('Duration', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _DurationField(
                      label: 'Hours',
                      controller: _hoursController,
                      onChanged: () => setState(() {}),
                      validator: (_) => _durationSeconds > 0
                          ? null
                          : 'Enter a duration greater than zero',
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text(':'),
                    ),
                    _DurationField(
                      label: 'Minutes',
                      controller: _minutesController,
                      onChanged: () => setState(() {}),
                      validator: (value) => _validatePart(value, 59, 'minutes'),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text(':'),
                    ),
                    _DurationField(
                      label: 'Seconds',
                      controller: _secondsController,
                      onChanged: () => setState(() {}),
                      validator: (value) => _validatePart(value, 59, 'seconds'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colors.secondaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(Icons.speed, color: colors.onSecondaryContainer, size: 28),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'YOUR PACE',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: colors.onSecondaryContainer,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pace == null ? '— /km' : '${formatPace(pace)} /km',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.onSecondaryContainer,
                            ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'min/km',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.onSecondaryContainer),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: _isSaving ? null : _save,
            icon: _isSaving
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            label: Text(_isSaving ? 'Saving…' : 'Save run'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class _DurationField extends StatelessWidget {
  const _DurationField({
    required this.label,
    required this.controller,
    required this.onChanged,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: TextFormField(
        controller: controller,
        onChanged: (_) => onChanged(),
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: validator,
      ),
    );
  }
}

String? _validatePart(String? value, int maximum, String name) {
  final part = int.tryParse(value ?? '');
  if (part == null || part < 0 || part > maximum) {
    return 'Use 0–$maximum $name';
  }
  return null;
}

String _displayDate(DateTime date) => '${date.month}/${date.day}/${date.year}';
