import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const StudyPlannerApp());
}

// STATIC: Main application widget
class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Study Planner',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const StudyPlannerHome(),
    );
  }
}

// STATIC: Home screen
class StudyPlannerHome extends StatelessWidget {
  const StudyPlannerHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC: Application bar
      appBar: AppBar(
        title: const Text('My Study Planner'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      // STATIC: Main screen content
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // STATIC: Screen heading
            const Text(
              'My Study Goals',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            // STATIC: First study goal
            const Card(
              child: ListTile(
                leading: Icon(Icons.menu_book, color: Colors.indigo),
                title: Text('Mobile Application Development'),
                subtitle: Text('Planned study time: 3 hours'),
              ),
            ),

            // STATIC: Second study goal
            const Card(
              child: ListTile(
                leading: Icon(Icons.computer, color: Colors.indigo),
                title: Text('Computer Networks'),
                subtitle: Text('Planned study time: 2 hours'),
              ),
            ),

            // STATIC: Third study goal
            const Card(
              child: ListTile(
                leading: Icon(Icons.code, color: Colors.indigo),
                title: Text('Software Engineering'),
                subtitle: Text('Planned study time: 4 hours'),
              ),
            ),
          ],
        ),
      ),

      // STATIC: Floating action button
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: Colors.indigo,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
