import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:material_ui/material_ui.dart';

import '../models/run_entry.dart';
import '../services/storage_service.dart';

class AddRunScreen extends StatefulWidget {
  const AddRunScreen({
    super.key,
    this.storageService,
    this.onSave,
    this.initialRun,
  });

  final StorageService? storageService;
  final Future<void> Function(RunEntry entry)? onSave;
  final RunEntry? initialRun;

  @override
  State<AddRunScreen> createState() => _AddRunScreenState();
}

class _AddRunScreenState extends State<AddRunScreen> {
  final _formKey = GlobalKey<FormState>();
  final _distanceController = TextEditingController();
  final _hoursController = TextEditingController(text: '0');
  final _minutesController = TextEditingController(text: '0');
  final _secondsController = TextEditingController(text: '0');
  final _noteController = TextEditingController();
  DateTime _date = DateTime.now();
  bool _isSaving = false;

  late final StorageService _storage =
      widget.storageService ?? StorageService();

  bool get _isEditing => widget.initialRun != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialRun;
    if (initial != null) {
      _date = initial.date;
      _distanceController.text = initial.distanceKm.toString();
      final hours = initial.durationSeconds ~/ 3600;
      final minutes = (initial.durationSeconds % 3600) ~/ 60;
      final seconds = initial.durationSeconds % 60;
      _hoursController.text = hours.toString();
      _minutesController.text = minutes.toString();
      _secondsController.text = seconds.toString();
      _noteController.text = initial.note ?? '';
    }
  }

  int get _durationSeconds {
    final hours = int.tryParse(_hoursController.text.trim()) ?? 0;
    final minutes = int.tryParse(_minutesController.text.trim()) ?? 0;
    final seconds = int.tryParse(_secondsController.text.trim()) ?? 0;
    return hours * 3600 + minutes * 60 + seconds;
  }

  double? get _pace {
    final distance = double.tryParse(_distanceController.text.trim());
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
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (selectedDate != null && mounted) {
      setState(() => _date = selectedDate);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a distance and duration greater than 0.'),
        ),
      );
      return;
    }

    final trimmedNote = _noteController.text.trim();
    final entry = RunEntry(
      id:
          widget.initialRun?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      date: DateTime(_date.year, _date.month, _date.day),
      distanceKm: double.parse(_distanceController.text.trim()),
      durationSeconds: _durationSeconds,
      note: trimmedNote.isEmpty ? null : trimmedNote,
    );

    setState(() => _isSaving = true);
    try {
      if (widget.onSave != null) {
        await widget.onSave!(entry);
      } else {
        final existing = await _storage.loadRuns();
        final updated = _isEditing
            ? existing.map((run) => run.id == entry.id ? entry : run).toList()
            : [entry, ...existing];
        updated.sort((a, b) => b.date.compareTo(a.date));
        final saved = await _storage.saveRuns(updated);
        if (!saved) {
          throw StateError('Your run could not be saved on this device.');
        }
      }

      if (!mounted) return;
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop(entry);
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save your run: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final pace = _pace;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Run' : 'Add Run')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Date', style: textTheme.titleSmall),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: const ValueKey('date-picker-button'),
                    onPressed: _selectDate,
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(_displayDate(_date)),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      alignment: Alignment.centerLeft,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Distance', style: textTheme.titleSmall),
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
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(14)),
                      ),
                    ),
                    validator: (value) {
                      final distance = double.tryParse(value?.trim() ?? '');
                      if (distance == null || distance <= 0) {
                        return 'Distance must be greater than 0';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  Text('Duration', style: textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DurationField(
                        fieldKey: const ValueKey('hours-input'),
                        label: 'Hours',
                        controller: _hoursController,
                        onChanged: () => setState(() {}),
                        validator: (_) => _durationSeconds > 0
                            ? null
                            : 'Duration must be greater than 0',
                      ),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(8, 16, 8, 0),
                        child: Text(':'),
                      ),
                      _DurationField(
                        fieldKey: const ValueKey('minutes-input'),
                        label: 'Minutes',
                        controller: _minutesController,
                        onChanged: () => setState(() {}),
                        validator: (value) =>
                            _validatePart(value, 59, 'minutes'),
                      ),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(8, 16, 8, 0),
                        child: Text(':'),
                      ),
                      _DurationField(
                        fieldKey: const ValueKey('seconds-input'),
                        label: 'Seconds',
                        controller: _secondsController,
                        onChanged: () => setState(() {}),
                        validator: (value) =>
                            _validatePart(value, 59, 'seconds'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Note (optional)', style: textTheme.titleSmall),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const ValueKey('note-input'),
                    controller: _noteController,
                    maxLines: 3,
                    textInputAction: TextInputAction.newline,
                    decoration: const InputDecoration(
                      hintText: 'How did the run feel?',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(14)),
                      ),
                    ),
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
                  Icon(
                    Icons.speed,
                    color: colors.onSecondaryContainer,
                    size: 28,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PACE',
                          style: textTheme.labelMedium?.copyWith(
                            color: colors.onSecondaryContainer,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          pace == null
                              ? '— min/km'
                              : '${formatPace(pace)} min/km',
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              key: const ValueKey('save-run-button'),
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: Text(
                _isSaving
                    ? 'Saving…'
                    : _isEditing
                    ? 'Save changes'
                    : 'Save run',
              ),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DurationField extends StatelessWidget {
  const _DurationField({
    required this.fieldKey,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.validator,
  });

  final Key fieldKey;
  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: TextFormField(
        key: fieldKey,
        controller: controller,
        onChanged: (_) => onChanged(),
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
          enabledBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
            borderSide: BorderSide(color: Color(0xFFE5E7EB)),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
            borderSide: BorderSide(color: Color(0xFF29A8E0), width: 1.5),
          ),
        ),
        validator: validator,
      ),
    );
  }
}

String? _validatePart(String? value, int maximum, String name) {
  final part = int.tryParse((value ?? '').trim());
  if (part == null || part < 0 || part > maximum) {
    return '0–$maximum $name';
  }
  return null;
}

String _displayDate(DateTime date) => '${date.month}/${date.day}/${date.year}';
