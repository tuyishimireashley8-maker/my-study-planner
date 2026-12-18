import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/main.dart';

void main() {
  testWidgets('Study Planner displays the main screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const StudyPlannerApp());

    expect(find.text('My Study Planner'), findsOneWidget);
    expect(find.text('My Study Goals'), findsOneWidget);
  });
}
