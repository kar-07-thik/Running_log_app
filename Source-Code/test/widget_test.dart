import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:source_code/app.dart';
import 'package:source_code/models/run_entry.dart';
import 'package:source_code/models/user_profile.dart';
import 'package:source_code/services/storage_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Journal overview shows weekly totals and navigation', (
    tester,
  ) async {
    await tester.pumpWidget(const RunningLogApp());
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Running journal'), findsOneWidget);
    expect(find.text('a little better every run'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('get-started-button')));
    await tester.pumpAndSettle();

    expect(find.text('Running Journal'), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Stats'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.byKey(const ValueKey('add-run-button')), findsOneWidget);
  });

  testWidgets('Pace is calculated and the run can be saved', (tester) async {
    await tester.pumpWidget(const RunningLogApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.byKey(const ValueKey('get-started-button')));
    await tester.pumpAndSettle();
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

    expect(
      await storage.saveUserProfile(const UserProfile(name: 'Karthik')),
      isTrue,
    );
    expect((await storage.loadUserProfile())?.name, 'Karthik');

    expect(await storage.deleteRuns(), isTrue);
    expect(await storage.loadRuns(), isEmpty);
    expect(await storage.deleteUserProfile(), isTrue);
    expect(await storage.loadUserProfile(), isNull);
    expect(await storage.isWelcomeComplete(), isFalse);
    expect(await storage.setWelcomeComplete(), isTrue);
    expect(await storage.isWelcomeComplete(), isTrue);
  });
}
