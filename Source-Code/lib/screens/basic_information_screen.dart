import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:material_ui/material_ui.dart';

import '../models/user_profile.dart';
import '../theme/app_theme.dart';

class BasicInformationScreen extends StatefulWidget {
  const BasicInformationScreen({
    super.key,
    required this.onBack,
    required this.onNext,
    this.initialProfile,
    this.stepIndex = 1,
    this.totalSteps = 4,
  });

  final VoidCallback onBack;
  final Future<void> Function(UserProfile profile) onNext;
  final UserProfile? initialProfile;
  final int stepIndex;
  final int totalSteps;

  @override
  State<BasicInformationScreen> createState() => _BasicInformationScreenState();
}

class _BasicInformationScreenState extends State<BasicInformationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _weightController = TextEditingController();
  DateTime? _dateOfBirth;
  String? _gender;
  bool _showBirthDateError = false;
  bool _isSaving = false;

  bool get _canProceed =>
      _nameController.text.trim().isNotEmpty && _dateOfBirth != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialProfile;
    if (initial != null) {
      _nameController.text = initial.name;
      _dateOfBirth = initial.dateOfBirth;
      _gender = initial.gender;
      if (initial.weightKg != null) {
        _weightController.text = initial.weightKg!.toString();
      }
    }
    _nameController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _selectDateOfBirth() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(today.year - 21, today.month, 1),
      firstDate: DateTime(1900),
      lastDate: today,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: AppTheme.skyBlue,
          ),
        ),
        child: child!,
      ),
    );
    if (selectedDate != null) {
      setState(() {
        _dateOfBirth = DateUtils.dateOnly(selectedDate);
        _showBirthDateError = false;
      });
    }
  }

  Future<void> _continue() async {
    final valid = _formKey.currentState!.validate();
    setState(() => _showBirthDateError = _dateOfBirth == null);
    if (!valid || _dateOfBirth == null) return;

    setState(() => _isSaving = true);
    try {
      await widget.onNext(
        UserProfile(
          name: _nameController.text.trim(),
          dateOfBirth: _dateOfBirth,
          gender: _gender,
          weightKg: double.tryParse(_weightController.text.trim()),
          runnerType: widget.initialProfile?.runnerType,
          experienceDuration: widget.initialProfile?.experienceDuration,
          runFrequency: widget.initialProfile?.runFrequency,
          primaryGoal: widget.initialProfile?.primaryGoal,
          usualLocation: widget.initialProfile?.usualLocation,
          injuries: widget.initialProfile?.injuries,
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save your information: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final birthDate = _dateOfBirth;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    key: const ValueKey('onboarding-back-button'),
                    onPressed: widget.onBack,
                    tooltip: 'Back',
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: widget.stepIndex / widget.totalSteps,
                        minHeight: 6,
                        backgroundColor: AppTheme.lightBlue,
                        color: AppTheme.skyBlue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${widget.stepIndex} of ${widget.totalSteps}',
                    style: textTheme.labelMedium,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Basic Information',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'A few details to make your journal yours.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      Text("What's your name?", style: textTheme.titleSmall),
                      const SizedBox(height: 8),
                      TextFormField(
                        key: const ValueKey('profile-name-input'),
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          hintText: 'Your name',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Enter your name'
                                : null,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "What's your date of birth?",
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        key: const ValueKey('profile-birth-date-input'),
                        onTap: _selectDateOfBirth,
                        borderRadius: BorderRadius.circular(14),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            errorText: _showBirthDateError
                                ? 'Select your date of birth'
                                : null,
                            suffixIcon: Icon(
                              Icons.calendar_today_outlined,
                              color: colors.primary,
                            ),
                          ),
                          child: Text(
                            birthDate == null
                                ? 'Select your date of birth'
                                : '${_formatDate(birthDate)} · ${_calculateAge(birthDate)} years old',
                            style: textTheme.bodyLarge,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "What's your gender? (optional)",
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final option in const [
                            'Male',
                            'Female',
                            'Prefer not to say',
                          ])
                            ChoiceChip(
                              label: Text(option),
                              selected: _gender == option,
                              onSelected: (_) => setState(
                                () =>
                                    _gender = _gender == option ? null : option,
                              ),
                              selectedColor: colors.primaryContainer,
                              labelStyle: TextStyle(
                                color: _gender == option
                                    ? colors.primary
                                    : colors.onSurface,
                              ),
                              side: BorderSide(
                                color: _gender == option
                                    ? colors.primary
                                    : colors.outlineVariant,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "What's your current weight in kg? (optional)",
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        key: const ValueKey('profile-weight-input'),
                        controller: _weightController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                        decoration: const InputDecoration(
                          hintText: 'Weight',
                          suffixText: 'kg',
                        ),
                        validator: (value) {
                          final weight = double.tryParse(value?.trim() ?? '');
                          if (value != null &&
                              value.trim().isNotEmpty &&
                              (weight == null || weight <= 0)) {
                            return 'Enter a weight greater than zero';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('onboarding-back-action'),
                      onPressed: widget.onBack,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                      ),
                      child: const Text('Back'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      key: const ValueKey('onboarding-next-button'),
                      onPressed: (_isSaving || !_canProceed) ? null : _continue,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Next'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

int _calculateAge(DateTime birthDate, {DateTime? today}) {
  final currentDate = today ?? DateTime.now();
  var age = currentDate.year - birthDate.year;
  if (currentDate.month < birthDate.month ||
      (currentDate.month == birthDate.month &&
          currentDate.day < birthDate.day)) {
    age--;
  }
  return age;
}

String _formatDate(DateTime date) {
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}
