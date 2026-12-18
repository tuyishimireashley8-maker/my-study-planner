// My Study Planner - Phase 3: Statistics & Cards
// Adds a live summary row (total hours, completed, remaining) built from
// the goal list with fold() and where(), shown with ONE reusable widget.

import 'package:material_ui/material_ui.dart';

void main() => runApp(const StudyPlannerApp());

// STATIC: the root widget.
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

// STATIC: ONE reusable card widget, used three times in the summary row.
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final MaterialColor color;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color.shade50,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color.shade700),
            const SizedBox(height: 6),
            Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class GoalListScreen extends StatefulWidget {
  const GoalListScreen({super.key});

  @override
  State<GoalListScreen> createState() => _GoalListScreenState();
}

class _GoalListScreenState extends State<GoalListScreen> {
  // ===================== LOGIC: data =====================
  final List<Map<String, dynamic>> _goals = [
    {'subject': 'Mathematics', 'hours': 5, 'done': false},
    {'subject': 'Physics', 'hours': 3, 'done': true},
    {'subject': 'Programming', 'hours': 8, 'done': false},
  ];

  static const List<String> _sampleSubjects = [
    'Chemistry',
    'Biology',
    'English',
    'History',
    'Networking',
  ];
  int _sampleCounter = 0;

  // ===================== LOGIC: statistics (getters) =====================
  // Sum of all planned hours. fold() starts at 0 and adds each goal's hours.
  int get _totalHours =>
      _goals.fold<int>(0, (sum, goal) => sum + (goal['hours'] as int));

  // Number of goals marked done. where() filters, length counts.
  int get _completedCount => _goals.where((goal) => goal['done'] == true).length;

  // Goals that are not done yet.
  int get _remainingCount => _goals.length - _completedCount;

  // ===================== LOGIC: functions =====================
  void _addSampleGoal() {
    setState(() {
      final subject = _sampleSubjects[_sampleCounter % _sampleSubjects.length];
      _goals.add({'subject': subject, 'hours': 2, 'done': false});
      _sampleCounter++;
    });
  }

  void _toggleGoal(int index) {
    setState(() {
      _goals[index]['done'] = !(_goals[index]['done'] as bool);
    });
  }

  void _deleteGoal(int index) {
    setState(() {
      _goals.removeAt(index);
    });
  }

  // ===================== STATIC: the screen layout =====================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC: app bar
      appBar: AppBar(
        title: const Text('My Study Planner'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // STATIC: summary row. Row + Expanded share the width evenly.
          // CONNECTION 1 (data -> UI): values come from the LOGIC getters, so
          // they are recalculated on every rebuild after setState().
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
            child: Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Total hours',
                    value: '$_totalHours',
                    icon: Icons.schedule,
                    color: Colors.indigo,
                  ),
                ),
                Expanded(
                  child: StatCard(
                    label: 'Completed goals',
                    value: '$_completedCount',
                    icon: Icons.check_circle_outline,
                    color: Colors.green,
                  ),
                ),
                Expanded(
                  child: StatCard(
                    label: 'Remaining goals',
                    value: '$_remainingCount',
                    icon: Icons.pending_actions,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
          ),
          // STATIC: heading above the list
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'My Study Goals',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          // Empty state or the list (built from data)
          Expanded(
            child: _goals.isEmpty ? _buildEmptyState() : _buildGoalList(),
          ),
        ],
      ),
      // STATIC: floating action button
      floatingActionButton: FloatingActionButton(
        onPressed: _addSampleGoal,
        tooltip: 'Add sample goal',
        child: const Icon(Icons.add),
      ),
    );
  }

  // STATIC: friendly message shown when there are no goals.
  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu_book_outlined, size: 56, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              'No goals yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 4),
            Text(
              'Tap the + button to add your first study goal.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // CONNECTION 2 (UI -> logic): taps call the LOGIC functions above.
  Widget _buildGoalList() {
    return ListView.builder(
      itemCount: _goals.length,
      itemBuilder: (context, index) {
        final goal = _goals[index];
        final bool done = goal['done'] as bool;
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: ListTile(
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
    );
  }
}
