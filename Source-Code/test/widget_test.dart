import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:source_code/app.dart';
import 'package:source_code/models/run_entry.dart';
import 'package:source_code/models/user_profile.dart';
import 'package:source_code/screens/basic_information_screen.dart';
import 'package:source_code/services/storage_service.dart';
import 'package:source_code/theme/app_theme.dart';

Future<void> _completeWelcomeAndProfile(WidgetTester tester) async {
  await tester.pumpWidget(const RunningLogApp());
  await tester.pump(const Duration(seconds: 2));
  expect(find.text('Running journal'), findsOneWidget);

  await tester.tap(find.byKey(const ValueKey('get-started-button')));
  await tester.pumpAndSettle();
  expect(find.text('Basic Information'), findsOneWidget);
  expect(find.text('1 of 1'), findsOneWidget);
  expect(find.text("What's your name?"), findsOneWidget);
  expect(find.text("What's your date of birth?"), findsOneWidget);
  expect(find.text("What's your gender? (optional)"), findsOneWidget);
  expect(
    find.text("What's your current weight in kg? (optional)"),
    findsOneWidget,
  );

  await tester.enterText(
    find.byKey(const ValueKey('profile-name-input')),
    'Karthik',
  );
  await tester.tap(find.byKey(const ValueKey('profile-birth-date-input')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
  expect(find.textContaining('years old'), findsOneWidget);

  await tester.tap(find.byKey(const ValueKey('onboarding-next-button')));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Journal overview shows weekly totals and navigation', (
    tester,
  ) async {
    await _completeWelcomeAndProfile(tester);

    expect(find.text('Running Journal'), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Stats'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.byKey(const ValueKey('add-run-button')), findsOneWidget);
  });

  testWidgets('Pace is calculated and the run can be saved', (tester) async {
    await _completeWelcomeAndProfile(tester);
    await tester.tap(find.byKey(const ValueKey('add-run-button')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('distance-input')), '5');
    await tester.enterText(find.byType(TextFormField).at(2), '30');
    await tester.pump();

    expect(find.textContaining('6:00 min/km'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save run'));
    await tester.pumpAndSettle();

    expect(find.text('5.00 km'), findsOneWidget);
    expect(find.text('30:00'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('5.00 km'), findsOneWidget);
    expect(find.textContaining('6:00 min/km'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const RunningLogApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('5.00 km'), findsOneWidget);
  });

  testWidgets('Basic information requires a name and date of birth', (
    tester,
  ) async {
    var continued = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BasicInformationScreen(
          onBack: () {},
          onNext: (_) async => continued = true,
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('onboarding-next-button')));
    await tester.pumpAndSettle();

    expect(find.text('Enter your name'), findsOneWidget);
    expect(find.text('Select your date of birth'), findsNWidgets(2));
    expect(continued, isFalse);
  });

  test('StorageService saves, loads, and deletes runs and profile', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    final run = RunEntry(
      id: 'run-1',
      date: DateTime(2026, 1, 2),
      distanceKm: 5,
      durationSeconds: 1800,
    );

    expect(await storage.saveRuns([run]), isTrue);
    expect((await storage.loadRuns()).single.id, 'run-1');

    final profile = UserProfile(
      name: 'Karthik',
      dateOfBirth: DateTime(2005, 5, 12),
      gender: 'Prefer not to say',
      weightKg: 62.5,
    );
    expect(await storage.saveUserProfile(profile), isTrue);
    final loadedProfile = await storage.loadUserProfile();
    expect(loadedProfile?.name, 'Karthik');
    expect(loadedProfile?.dateOfBirth, DateTime(2005, 5, 12));
    expect(loadedProfile?.gender, 'Prefer not to say');
    expect(loadedProfile?.weightKg, 62.5);

    expect(await storage.deleteRuns(), isTrue);
    expect(await storage.loadRuns(), isEmpty);
    expect(await storage.deleteUserProfile(), isTrue);
    expect(await storage.loadUserProfile(), isNull);
    expect(await storage.isWelcomeComplete(), isFalse);
    expect(await storage.setWelcomeComplete(), isTrue);
    expect(await storage.isWelcomeComplete(), isTrue);
  });
}
