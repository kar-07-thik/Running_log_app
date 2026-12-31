import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:source_code/models/run_entry.dart';
import 'package:source_code/screens/add_run_screen.dart';
import 'package:source_code/screens/home_screen.dart';
import 'package:source_code/services/storage_service.dart';
import 'package:source_code/theme/app_theme.dart';

class _TestHost extends StatefulWidget {
  const _TestHost({required this.storage});

  final StorageService storage;

  @override
  State<_TestHost> createState() => _TestHostState();
}

class _TestHostState extends State<_TestHost> {
  List<RunEntry> _entries = [];

  Future<void> _openAddRun() async {
    final added = await Navigator.of(context).push<RunEntry>(
      MaterialPageRoute(
        builder: (_) => AddRunScreen(storageService: widget.storage),
      ),
    );
    if (added != null) {
      final updated = await widget.storage.loadRuns();
      setState(() => _entries = updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    return HomeScreen(entries: _entries, onAddRun: _openAddRun);
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows validation errors and does not save when invalid', (
    tester,
  ) async {
    final storage = StorageService();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: AddRunScreen(storageService: storage),
      ),
    );

    await tester.enterText(find.byKey(const ValueKey('distance-input')), '0');
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('save-run-button')));
    await tester.pumpAndSettle();

    expect(find.text('Distance must be greater than 0'), findsOneWidget);
    expect(find.text('Duration must be greater than 0'), findsOneWidget);
    expect(await storage.loadRuns(), isEmpty);
  });

  testWidgets('saves run with optional note and returns to updated home list', (
    tester,
  ) async {
    final storage = StorageService();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: _TestHost(storage: storage),
      ),
    );

    expect(find.text('No runs yet'), findsOneWidget);

    await tester.drag(find.byType(ListView).last, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log a run'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('distance-input')), '5');
    await tester.enterText(find.byKey(const ValueKey('minutes-input')), '25');
    await tester.enterText(find.byKey(const ValueKey('seconds-input')), '0');
    await tester.enterText(
      find.byKey(const ValueKey('note-input')),
      'Morning park loop',
    );
    await tester.pump();

    expect(find.text('5:00 min/km'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('save-run-button')));
    await tester.pumpAndSettle();

    expect(find.text('No runs yet'), findsNothing);
    expect(find.text('Your runs'), findsOneWidget);
    expect(find.text('5.00 km'), findsNWidgets(2));
    expect(find.text('25:00  ·  5:00 min/km'), findsOneWidget);
    expect(find.text('Morning park loop'), findsOneWidget);

    final storedRuns = await storage.loadRuns();
    expect(storedRuns, hasLength(1));
    expect(storedRuns.single.note, 'Morning park loop');
  });
}
