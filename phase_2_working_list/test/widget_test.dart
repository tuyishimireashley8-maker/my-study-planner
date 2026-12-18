import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:study_planner/main.dart';
import 'package:study_planner/database_helper.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('Study Planner displays the main screen',
      (WidgetTester tester) async {
    await DatabaseHelper.instance.initDatabase();

    await tester.pumpWidget(const StudyPlannerApp());
    await tester.pumpAndSettle();

    expect(find.text('My Study Planner'), findsOneWidget);
    expect(find.text('My Study Goals'), findsOneWidget);
  });
}
