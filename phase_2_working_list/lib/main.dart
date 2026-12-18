// My Study Planner - Phase 2: Working List
// Goals live in a List of Maps (subject, hours, done).
// The UI is rebuilt from that list; every change goes through setState().

import 'package:material_ui/material_ui.dart';

void main() => runApp(const StudyPlannerApp());

// STATIC: the root widget. It never changes, so it is a StatelessWidget.
class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Study Planner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const GoalListScreen(),
    );
  }
}

// The screen is a StatefulWidget because its data changes over time.
class GoalListScreen extends StatefulWidget {
  const GoalListScreen({super.key});

  @override
  State<GoalListScreen> createState() => _GoalListScreenState();
}

class _GoalListScreenState extends State<GoalListScreen> {
  // ===================== LOGIC: data =====================
  // Each goal is a Map with the keys: subject (String), hours (int), done (bool).
  final List<Map<String, dynamic>> _goals = [
    {'subject': 'Mathematics', 'hours': 5, 'done': false},
    {'subject': 'Physics', 'hours': 3, 'done': true},
    {'subject': 'Programming', 'hours': 8, 'done': false},
  ];

  // Subjects used by the sample-goal button (replaced by a form in Phase 4).
  static const List<String> _sampleSubjects = [
    'Chemistry',
    'Biology',
    'English',
    'History',
    'Networking',
  ];
  int _sampleCounter = 0;

  // ===================== LOGIC: functions =====================
  // Adds a sample goal to the list.
  void _addSampleGoal() {
    setState(() {
      final subject = _sampleSubjects[_sampleCounter % _sampleSubjects.length];
      _goals.add({'subject': subject, 'hours': 2, 'done': false});
      _sampleCounter++;
    });
  }

  // Flips the done value of the goal at [index].
  void _toggleGoal(int index) {
    setState(() {
      _goals[index]['done'] = !(_goals[index]['done'] as bool);
    });
  }

  // Removes the goal at [index].
  void _deleteGoal(int index) {
    setState(() {
      _goals.removeAt(index);
    });
  }

  // ===================== STATIC: the screen layout =====================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC: app bar with the title
      appBar: AppBar(
        title: const Text('My Study Planner'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // STATIC: heading above the list
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'My Study Goals',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          // CONNECTION 1 (data -> UI): ListView.builder reads _goals and
          // builds one card per item. No hard-coded cards.
          Expanded(
            child: ListView.builder(
              itemCount: _goals.length,
              itemBuilder: (context, index) {
                final goal = _goals[index];
                final bool done = goal['done'] as bool;
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: ListTile(
                    // CONNECTION 2 (UI -> logic): taps call the LOGIC functions,
                    // which change the data inside setState().
                    onTap: () => _toggleGoal(index),
                    leading: Checkbox(
                      value: done,
                      onChanged: (_) => _toggleGoal(index),
                    ),
                    title: Text(
                      goal['subject'] as String,
                      style: TextStyle(
                        decoration: done ? TextDecoration.lineThrough : null,
                        color: done ? Colors.grey : null,
                      ),
                    ),
                    subtitle: Text('${goal['hours']} hours'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Delete goal',
                      onPressed: () => _deleteGoal(index),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      // STATIC: floating action button (calls LOGIC through CONNECTION 2)
      floatingActionButton: FloatingActionButton(
        onPressed: _addSampleGoal,
        tooltip: 'Add sample goal',
        child: const Icon(Icons.add),
      ),
    );
  }
}
