import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/main.dart';

void main() {
  testWidgets('invalid input is rejected, valid goal is added', (tester) async {
    await tester.pumpWidget(const StudyPlannerApp());
    expect(find.byType(ListTile), findsNWidgets(3));

    // Open the second screen
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Add Study Goal'), findsOneWidget);

    // Empty input -> errors, stays on the screen
    await tester.tap(find.text('Save goal'));
    await tester.pump();
    expect(find.text('Please enter a subject name'), findsOneWidget);
    expect(find.text('Hours must be a whole number greater than 0'),
        findsOneWidget);

    // Hours = 0 is rejected
    await tester.enterText(find.byType(TextField).at(0), 'Chemistry');
    await tester.enterText(find.byType(TextField).at(1), '0');
    await tester.tap(find.text('Save goal'));
    await tester.pump();
    expect(find.text('Hours must be a whole number greater than 0'),
        findsOneWidget);

    // Valid input -> returns to the list with the new goal
    await tester.enterText(find.byType(TextField).at(1), '4');
    await tester.tap(find.text('Save goal'));
    await tester.pumpAndSettle();
    expect(find.text('Chemistry'), findsOneWidget);
    expect(find.byType(ListTile), findsNWidgets(4));
    expect(find.text('20'), findsOneWidget); // 5 + 3 + 8 + 4
  });

  testWidgets('pressing back adds nothing', (tester) async {
    await tester.pumpWidget(const StudyPlannerApp());
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsNWidgets(3));
  });
}
