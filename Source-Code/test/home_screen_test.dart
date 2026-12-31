import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:source_code/models/run_entry.dart';
import 'package:source_code/screens/home_screen.dart';
import 'package:source_code/theme/app_theme.dart';

void main() {
  Widget buildSubject({
    required List<RunEntry> entries,
    VoidCallback? onAddRun,
  }) {
    return MaterialApp(
      theme: AppTheme.light,
      home: HomeScreen(entries: entries, onAddRun: onAddRun),
    );
  }

  testWidgets('shows empty state when there are no runs yet', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      buildSubject(entries: const [], onAddRun: () => tapped = true),
    );

    expect(find.text('No runs yet'), findsOneWidget);
    expect(
      find.text(
        'Add your first run to see your date, distance, duration, and pace here.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Log a run'));
    expect(tapped, isTrue);
  });

  testWidgets('lists all saved runs with date, distance, duration, and pace', (
    tester,
  ) async {
    final entries = [
      RunEntry(
        id: '1',
        date: DateTime(2026, 12, 31),
        distanceKm: 5.0,
        durationSeconds: 1800,
      ),
      RunEntry(
        id: '2',
        date: DateTime(2026, 12, 29),
        distanceKm: 10.0,
        durationSeconds: 3600,
      ),
      RunEntry(
        id: '3',
        date: DateTime(2026, 12, 27),
        distanceKm: 3.5,
        durationSeconds: 1260,
      ),
      RunEntry(
        id: '4',
        date: DateTime(2026, 12, 25),
        distanceKm: 7.25,
        durationSeconds: 2610,
      ),
    ];

    await tester.pumpWidget(buildSubject(entries: entries));

    expect(find.text('No runs yet'), findsNothing);
    expect(find.text('4 runs saved'), findsOneWidget);

    // Run 1: Thu, Dec 31 | 5.00 km | 30:00 | 6:00 min/km
    expect(find.text('Thu, Dec 31'), findsOneWidget);
    expect(find.text('5.00 km'), findsOneWidget);
    expect(find.text('30:00  ·  6:00 min/km'), findsOneWidget);

    // Run 2: Tue, Dec 29 | 10.00 km | 1:00:00 | 6:00 min/km
    expect(find.text('Tue, Dec 29'), findsOneWidget);
    expect(find.text('10.00 km'), findsOneWidget);
    expect(find.text('1:00:00  ·  6:00 min/km'), findsOneWidget);

    // Run 3: Sun, Dec 27 | 3.50 km | 21:00 | 6:00 min/km
    expect(find.text('Sun, Dec 27'), findsOneWidget);
    expect(find.text('3.50 km'), findsOneWidget);
    expect(find.text('21:00  ·  6:00 min/km'), findsOneWidget);

    // Run 4: Fri, Dec 25 | 7.25 km | 43:30 | 6:00 min/km
    expect(find.text('Fri, Dec 25'), findsOneWidget);
    expect(find.text('7.25 km'), findsOneWidget);
    expect(find.text('43:30  ·  6:00 min/km'), findsOneWidget);
  });
}
