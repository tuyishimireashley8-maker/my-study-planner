import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/main.dart';

void main() {
  testWidgets('statistics update and empty state appears', (tester) async {
    await tester.pumpWidget(const StudyPlannerApp());

    // 5 + 3 + 8 = 16 hours; three reusable cards
    expect(find.byType(StatCard), findsNWidgets(3));
    expect(find.text('16'), findsOneWidget);

    // Add a sample goal (+2 hours)
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    expect(find.text('18'), findsOneWidget);

    // Delete everything -> empty message
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pump();
    }
    expect(find.text('No goals yet'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(3));
  });
}
