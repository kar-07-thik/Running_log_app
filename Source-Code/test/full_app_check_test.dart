import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:source_code/app.dart';
import 'package:source_code/models/run_entry.dart';
import 'package:source_code/models/user_profile.dart';
import 'package:source_code/screens/history_screen.dart';
import 'package:source_code/screens/home_screen.dart';
import 'package:source_code/screens/profile_screen.dart';
import 'package:source_code/screens/stats_screen.dart';
import 'package:source_code/services/storage_service.dart';
import 'package:source_code/theme/app_theme.dart';

void main() {
  // Thursday, Dec 31, 2026 -> current week is Mon Dec 28, 2026 – Sun Jan 3, 2027.
  final testNow = DateTime(2026, 12, 31);
  final sampleRuns = [
    RunEntry(
      id: 'r1',
      date: DateTime(2026, 12, 28),
      distanceKm: 3.0,
      durationSeconds: 18 * 60,
      note: 'Easy Monday shakeout',
    ),
    RunEntry(
      id: 'r2',
      date: DateTime(2026, 12, 29),
      distanceKm: 5.0,
      durationSeconds: 25 * 60,
      note: 'Tempo loop in the park',
    ),
    RunEntry(
      id: 'r3',
      date: DateTime(2026, 12, 29),
      distanceKm: 4.0,
      durationSeconds: 22 * 60,
      note: 'Evening cooldown',
    ),
  ];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Prompt 25 weekly totals check: 12 km, 1:05:00, 3 runs, 5:25 min/km', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomeScreen(
          entries: sampleRuns,
          userName: 'Karthik',
          now: testNow,
        ),
      ),
    );

    expect(find.text('Hi, Karthik'), findsOneWidget);
    expect(find.text('12.00 km'), findsOneWidget);
    expect(find.text('1:05:00'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('5:25 min/km'), findsOneWidget);
  });

  testWidgets('StatsScreen shows empty state and populated stats', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: StatsScreen(entries: const [], now: testNow)),
      ),
    );
    expect(
      find.text('No stats yet. Add your first run to see your progress.'),
      findsOneWidget,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: StatsScreen(entries: sampleRuns, now: testNow)),
      ),
    );
    expect(find.text('12 km'), findsWidgets);
    expect(find.text('1:05:00'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('5:25 min/km'), findsOneWidget);
    expect(find.text('This week vs last week'), findsOneWidget);
    expect(find.text('Personal bests'), findsOneWidget);
    expect(find.text('Monthly summary'), findsOneWidget);
    expect(find.text('December 2026'), findsOneWidget);
  });

  testWidgets('HistoryScreen shows empty state, grouping, filters, and search', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HistoryScreen(
            entries: const [],
            onAddRun: () {},
            now: testNow,
          ),
        ),
      ),
    );
    expect(
      find.text('No runs yet. Tap + to add your first run.'),
      findsOneWidget,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HistoryScreen(
            entries: sampleRuns,
            onAddRun: () {},
            now: testNow,
          ),
        ),
      ),
    );
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('12 km  ·  3 runs'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('history-search-input')),
      'tempo',
    );
    await tester.pump();
    expect(find.text('Tempo loop in the park'), findsOneWidget);
    expect(find.text('Easy Monday shakeout'), findsNothing);
  });

  testWidgets('ProfileScreen displays user info, stats, and Not set for skipped fields', (
    tester,
  ) async {
    final profile = UserProfile(
      name: 'Karthik Kumar',
      dateOfBirth: DateTime(2000, 1, 1),
      runnerType: 'Regular Runner',
      experienceDuration: '1–3 years',
      runFrequency: '4–5 times a week',
      primaryGoal: 'Build endurance',
      usualLocation: 'Park',
      injuries: 'No',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: ProfileScreen(
            profile: profile,
            entries: sampleRuns,
            onEditProfile: () {},
          ),
        ),
      ),
    );

    expect(find.text('KK'), findsOneWidget);
    expect(find.text('Karthik Kumar'), findsOneWidget);
    expect(find.text('Regular Runner'), findsOneWidget);
    expect(find.text('Not set'), findsNWidgets(2)); // Gender & Weight skipped
    expect(find.byKey(const ValueKey('edit-profile-button')), findsOneWidget);
  });

  testWidgets('Opens Home directly when profile exists and switches tabs', (
    tester,
  ) async {
    final storage = StorageService();
    await storage.saveUserProfile(
      UserProfile(
        name: 'Karthik',
        dateOfBirth: DateTime(2000, 1, 1),
        runnerType: 'Casual Runner',
        experienceDuration: '6 months–1 year',
        runFrequency: '2–3 times a week',
        primaryGoal: 'Improve stamina',
        usualLocation: 'Road',
        injuries: 'No',
      ),
    );
    await storage.saveRuns(sampleRuns);

    await tester.pumpWidget(const RunningLogApp());
    await tester.pumpAndSettle();

    expect(find.text('Hi, Karthik'), findsOneWidget);

    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('Personal bests'), findsOneWidget);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Running profile'), findsOneWidget);
    expect(find.text('Casual Runner'), findsOneWidget);
  });
}
