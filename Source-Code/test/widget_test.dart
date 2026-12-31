import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:source_code/app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Journal overview shows weekly totals and navigation', (
    tester,
  ) async {
    await tester.pumpWidget(const RunningLogApp());
    await tester.pumpAndSettle();

    expect(find.text('Running Log'), findsOneWidget);
    expect(find.text('THIS WEEK'), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Journal'), findsOneWidget);
    expect(find.text('Log a run'), findsNWidgets(2));
  });

  testWidgets('Pace is calculated and the run can be saved', (tester) async {
    await tester.pumpWidget(const RunningLogApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log a run').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('distance-input')), '5');
    await tester.enterText(find.byType(TextFormField).at(2), '30');
    await tester.pump();

    expect(find.textContaining('6:00 /km'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save run'));
    await tester.pumpAndSettle();

    expect(find.text('5.0'), findsOneWidget);
    expect(find.text('1 run  ·  30:00 total'), findsOneWidget);

    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();
    expect(find.text('5.00 km'), findsOneWidget);
    expect(find.textContaining('6:00 /km'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const RunningLogApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();
    expect(find.text('5.00 km'), findsOneWidget);
  });
}
