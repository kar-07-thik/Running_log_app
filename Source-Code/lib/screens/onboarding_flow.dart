import 'package:material_ui/material_ui.dart';

import '../models/user_profile.dart';
import '../theme/app_theme.dart';
import 'basic_information_screen.dart';

const List<String> runnerTypeOptions = [
  'Beginner',
  'Casual Runner',
  'Regular Runner',
  'Professional Runner',
];

const List<String> experienceDurationOptions = [
  'Just started',
  'Less than 6 months',
  '6 months–1 year',
  '1–3 years',
  'More than 3 years',
];

const List<String> runFrequencyOptions = [
  'Every day',
  '4–5 times a week',
  '2–3 times a week',
  'Once a week',
  'Occasionally',
];

const List<String> primaryGoalOptions = [
  'Lose weight',
  'Improve stamina',
  'Build endurance',
  'Improve running speed',
  'Stay healthy and active',
  'Prepare for competitions',
];

const List<String> usualLocationOptions = [
  'Road',
  'Park',
  'Track',
  'Treadmill',
  'Trails-Hills',
];

const List<String> injuryOptions = [
  'No',
  'Knee issues',
  'Ankle issues',
  'Muscle injuries',
  'Other',
];

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({
    super.key,
    required this.onComplete,
    this.initialProfile,
    this.onCancel,
  });

  final Future<void> Function(UserProfile profile) onComplete;
  final UserProfile? initialProfile;
  final VoidCallback? onCancel;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  int _step = 0; // 0: Basic Info, 1: Experience, 2: Goals, 3: Preferences
  bool _isSaving = false;

  UserProfile? _draftProfile;
  String? _runnerType;
  String? _experienceDuration;
  String? _runFrequency;
  String? _primaryGoal;
  String? _usualLocation;
  String? _injuries;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialProfile;
    _draftProfile = initial;
    _runnerType = initial?.runnerType;
    _experienceDuration = initial?.experienceDuration;
    _runFrequency = initial?.runFrequency;
    _primaryGoal = initial?.primaryGoal;
    _usualLocation = initial?.usualLocation;
    _injuries = initial?.injuries;
  }

  Future<void> _handleBasicInfoNext(UserProfile profile) async {
    setState(() {
      _draftProfile = profile.copyWith(
        runnerType: _runnerType,
        experienceDuration: _experienceDuration,
        runFrequency: _runFrequency,
        primaryGoal: _primaryGoal,
        usualLocation: _usualLocation,
        injuries: _injuries,
      );
      _step = 1;
    });
  }

  Future<void> _finish() async {
    final base = _draftProfile;
    if (base == null) return;
    final fullProfile = base.copyWith(
      runnerType: _runnerType,
      experienceDuration: _experienceDuration,
      runFrequency: _runFrequency,
      primaryGoal: _primaryGoal,
      usualLocation: _usualLocation,
      injuries: _injuries,
    );

    setState(() => _isSaving = true);
    try {
      await widget.onComplete(fullProfile);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save your profile: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _back() {
    if (_step > 0) {
      setState(() => _step--);
    } else if (widget.onCancel != null) {
      widget.onCancel!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (_step) {
      case 0:
        return BasicInformationScreen(
          initialProfile: _draftProfile,
          stepIndex: 1,
          totalSteps: 4,
          onBack: _back,
          onNext: _handleBasicInfoNext,
        );
      case 1:
        return _QuestionStepScaffold(
          stepIndex: 2,
          totalSteps: 4,
          title: 'Running Experience',
          subtitle: 'Tell us a little about your running background.',
          canProceed:
              _runnerType != null &&
              _experienceDuration != null &&
              _runFrequency != null,
          nextLabel: 'Next',
          onBack: _back,
          onNext: () => setState(() => _step = 2),
          children: [
            _OptionQuestion(
              question: 'How would you describe yourself as a runner?',
              options: runnerTypeOptions,
              selected: _runnerType,
              onSelected: (value) => setState(() => _runnerType = value),
            ),
            const SizedBox(height: 22),
            _OptionQuestion(
              question: 'How long have you been running?',
              options: experienceDurationOptions,
              selected: _experienceDuration,
              onSelected: (value) =>
                  setState(() => _experienceDuration = value),
            ),
            const SizedBox(height: 22),
            _OptionQuestion(
              question: 'How often do you run?',
              options: runFrequencyOptions,
              selected: _runFrequency,
              onSelected: (value) => setState(() => _runFrequency = value),
            ),
          ],
        );
      case 2:
        return _QuestionStepScaffold(
          stepIndex: 3,
          totalSteps: 4,
          title: 'Running Goals',
          subtitle: 'What motivates you to lace up?',
          canProceed: _primaryGoal != null,
          nextLabel: 'Next',
          onBack: _back,
          onNext: () => setState(() => _step = 3),
          children: [
            _OptionQuestion(
              question: "What's your primary running goal?",
              options: primaryGoalOptions,
              selected: _primaryGoal,
              onSelected: (value) => setState(() => _primaryGoal = value),
            ),
          ],
        );
      default:
        return _QuestionStepScaffold(
          stepIndex: 4,
          totalSteps: 4,
          title: 'Running Preferences',
          subtitle: 'Where you run and anything we should keep in mind.',
          canProceed: _usualLocation != null && _injuries != null && !_isSaving,
          nextLabel: 'Finish',
          isSaving: _isSaving,
          onBack: _back,
          onNext: _finish,
          children: [
            _OptionQuestion(
              question: 'Where do you usually run?',
              options: usualLocationOptions,
              selected: _usualLocation,
              onSelected: (value) => setState(() => _usualLocation = value),
            ),
            const SizedBox(height: 22),
            _OptionQuestion(
              question:
                  'Do you have any running-related injuries or limitations?',
              options: injuryOptions,
              selected: _injuries,
              onSelected: (value) => setState(() => _injuries = value),
            ),
          ],
        );
    }
  }
}

class _QuestionStepScaffold extends StatelessWidget {
  const _QuestionStepScaffold({
    required this.stepIndex,
    required this.totalSteps,
    required this.title,
    required this.subtitle,
    required this.canProceed,
    required this.nextLabel,
    required this.onBack,
    required this.onNext,
    required this.children,
    this.isSaving = false,
  });

  final int stepIndex;
  final int totalSteps;
  final String title;
  final String subtitle;
  final bool canProceed;
  final String nextLabel;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final List<Widget> children;
  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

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
                    onPressed: onBack,
                    tooltip: 'Back',
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: stepIndex / totalSteps,
                        minHeight: 6,
                        backgroundColor: AppTheme.lightBlue,
                        color: AppTheme.skyBlue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '$stepIndex of $totalSteps',
                    style: textTheme.labelMedium,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                title,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: children,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('onboarding-back-action'),
                      onPressed: onBack,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                      ),
                      child: const Text('Back'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      key: ValueKey(
                        nextLabel == 'Finish'
                            ? 'onboarding-finish-button'
                            : 'onboarding-next-button',
                      ),
                      onPressed: canProceed ? onNext : null,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                      ),
                      child: isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(nextLabel),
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

class _OptionQuestion extends StatelessWidget {
  const _OptionQuestion({
    required this.question,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String question;
  final List<String> options;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question,
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        ...options.map((option) {
          final isSelected = selected == option;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: () => onSelected(option),
              borderRadius: BorderRadius.circular(14),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.lightBlue : AppTheme.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? AppTheme.skyBlue : AppTheme.cardBorder,
                    width: isSelected ? 1.8 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        option,
                        style: textTheme.bodyLarge?.copyWith(
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? AppTheme.textBlack
                              : AppTheme.textBlack,
                        ),
                      ),
                    ),
                    Icon(
                      isSelected
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                      size: 20,
                      color: isSelected
                          ? AppTheme.skyBlue
                          : AppTheme.cardBorder,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
