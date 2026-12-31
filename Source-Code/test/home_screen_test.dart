import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:source_code/models/run_entry.dart';
import 'package:source_code/screens/home_screen.dart';
import 'package:source_code/theme/app_theme.dart';

void main() {
  // Thursday, Dec 31, 2026 -> current week is Mon Dec 28, 2026 – Sun Jan 3, 2027.
  final pinnedNow = DateTime(2026, 12, 31);

  Widget buildSubject({
    required List<RunEntry> entries,
    VoidCallback? onAddRun,
    DateTime? now,
  }) {
    return MaterialApp(
      theme: AppTheme.light,
      home: HomeScreen(
        entries: entries,
        onAddRun: onAddRun,
        now: now ?? pinnedNow,
      ),
    );
  }

  testWidgets('shows empty state and zeroed weekly summary when no runs yet', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      buildSubject(entries: const [], onAddRun: () => tapped = true),
    );
    await tester.pumpAndSettle();

    expect(find.text('Running Journal'), findsOneWidget);
    expect(find.text('A little better every run'), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);
    expect(find.text('0.00 km'), findsOneWidget);
    expect(find.text('0:00'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('— min/km'), findsOneWidget);

    await tester.drag(find.byType(ListView).last, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('No runs yet'), findsOneWidget);

    for (var i = 0; i < 7; i++) {
      final bar = tester.widget<Container>(find.byKey(ValueKey('day-bar-$i')));
      final decoration = bar.decoration! as BoxDecoration;
      expect(decoration.color, const Color(0xFFE5E7EB));
    }

    await tester.drag(find.byType(ListView).last, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log a run'));
    expect(tapped, isTrue);
  });

  testWidgets(
    'lists all saved runs and counts only current week in summary and chart',
    (tester) async {
      final entries = [
        // Current week: Thu, Dec 31 (5 km in 25:00)
        RunEntry(
          id: '1',
          date: DateTime(2026, 12, 31),
          distanceKm: 5.0,
          durationSeconds: 1500,
        ),
        // Current week: Tue, Dec 29 (10 km in 1:00:00)
        RunEntry(
          id: '2',
          date: DateTime(2026, 12, 29),
          distanceKm: 10.0,
          durationSeconds: 3600,
        ),
        // Previous week: Sun, Dec 27 (must NOT be counted in weekly summary)
        RunEntry(
          id: '3',
          date: DateTime(2026, 12, 27),
          distanceKm: 3.5,
          durationSeconds: 1260,
        ),
        // Previous week: Fri, Dec 25 (must NOT be counted in weekly summary)
        RunEntry(
          id: '4',
          date: DateTime(2026, 12, 25),
          distanceKm: 7.25,
          durationSeconds: 2610,
        ),
      ];

      await tester.pumpWidget(buildSubject(entries: entries));
      await tester.pumpAndSettle();

      // Weekly summary: 5 + 10 = 15.00 km, 25:00 + 1:00:00 = 1:25:00 (5100s),
      // 2 runs, avg pace = 5100 / 15 = 340s = 5:40 min/km.
      expect(find.text('This week'), findsOneWidget);
      expect(find.text('15.00 km'), findsOneWidget);
      expect(find.text('1:25:00'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('5:40 min/km'), findsOneWidget);

      // Bar chart colors: Tue (index 1) and Thu (index 3) are sky blue; others light grey.
      for (var i = 0; i < 7; i++) {
        final bar = tester.widget<Container>(
          find.byKey(ValueKey('day-bar-$i')),
        );
        final decoration = bar.decoration! as BoxDecoration;
        if (i == 1 || i == 3) {
          expect(decoration.color, const Color(0xFF29A8E0));
        } else {
          expect(decoration.color, const Color(0xFFE5E7EB));
        }
      }

      // All 4 saved runs are still listed below.
      expect(find.text('No runs yet'), findsNothing);
      expect(find.text('Your runs'), findsOneWidget);
      await tester.drag(find.byType(ListView).last, const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.text('Thu, Dec 31'), findsOneWidget);
      expect(find.text('5.00 km'), findsOneWidget);
      expect(find.text('25:00  ·  5:00 min/km'), findsOneWidget);
      expect(find.text('Tue, Dec 29'), findsOneWidget);
      expect(find.text('10.00 km'), findsOneWidget);
      expect(find.text('1:00:00  ·  6:00 min/km'), findsOneWidget);
      expect(find.text('Sun, Dec 27'), findsOneWidget);
      expect(find.text('3.50 km'), findsOneWidget);
      expect(find.text('21:00  ·  6:00 min/km'), findsOneWidget);
      expect(find.text('Fri, Dec 25'), findsOneWidget);
      expect(find.text('7.25 km'), findsOneWidget);
      expect(find.text('43:30  ·  6:00 min/km'), findsOneWidget);
    },
  );

  testWidgets(
    'asks confirmation before deleting and updates list, totals, and chart',
    (tester) async {
      final initialEntries = [
        RunEntry(
          id: '1',
          date: DateTime(2026, 12, 31),
          distanceKm: 5.0,
          durationSeconds: 1500,
        ),
        RunEntry(
          id: '2',
          date: DateTime(2026, 12, 29),
          distanceKm: 10.0,
          durationSeconds: 3600,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: StatefulBuilder(
            builder: (context, setState) {
              return HomeScreen(
                entries: initialEntries,
                now: pinnedNow,
                onDeleteRun: (entry) {
                  setState(() {
                    initialEntries.removeWhere((item) => item.id == entry.id);
                  });
                },
              );
            },
          ),
        ),
      );

      // Tap delete on Run 1 (Thu, Dec 31 - 5 km) and cancel.
      await tester.drag(find.byType(ListView).last, const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('delete-run-1')));
      await tester.pumpAndSettle();
      expect(find.text('Delete run?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Still present.
      expect(find.text('15.00 km'), findsOneWidget);
      expect(find.text('Your runs'), findsOneWidget);

      // Tap delete again and confirm.
      await tester.tap(find.byKey(const ValueKey('delete-run-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      // List, totals, and chart updated immediately.
      expect(find.text('Your runs'), findsOneWidget);
      expect(find.text('10.00 km'), findsNWidgets(2));
      expect(find.text('1:00:00'), findsOneWidget);
      expect(find.text('6:00 min/km'), findsOneWidget);

      final thuBar = tester.widget<Container>(
        find.byKey(const ValueKey('day-bar-3')),
      );
      expect(
        (thuBar.decoration! as BoxDecoration).color,
        const Color(0xFFE5E7EB),
      );
      final tueBar = tester.widget<Container>(
        find.byKey(const ValueKey('day-bar-1')),
      );
      expect(
        (tueBar.decoration! as BoxDecoration).color,
        const Color(0xFF29A8E0),
      );
    },
  );
}
