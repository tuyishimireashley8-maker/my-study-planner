import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:study_planner/main.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('Study Planner displays the main screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const StudyPlannerApp());

    // Allow the database loading operation to complete.
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(seconds: 1));
    });

    // Rebuild the screen after loading.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('My Study Planner'), findsOneWidget);
    expect(find.text('My Study Goals'), findsOneWidget);
  });
}
