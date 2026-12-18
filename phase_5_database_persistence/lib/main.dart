// My Study Planner - Phase 5: Database Persistence
// Goals are saved in a SQLite database (see database_helper.dart), so they
// survive closing and reopening the app. This file contains only UI and
// screen logic; it never writes SQL.

import 'package:material_ui/material_ui.dart';

import 'database_helper.dart';

// The database must be ready before the app starts.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.initDatabase();
  runApp(const StudyPlannerApp());
}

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

// ===================== First screen: the goal list =====================
class GoalListScreen extends StatefulWidget {
  const GoalListScreen({super.key});

  @override
  State<GoalListScreen> createState() => _GoalListScreenState();
}

class _GoalListScreenState extends State<GoalListScreen> {
  // ===================== LOGIC: data =====================
  // Each goal Map has: id (int, from the database), subject, hours, done.
  final List<Map<String, dynamic>> _goals = [];

  // True while the saved goals are being loaded from the database.
  bool _isLoading = true;

  // initState cannot be async, so it calls a separate async function.
  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  // ===================== LOGIC: statistics (getters) =====================
  int get _totalHours =>
      _goals.fold<int>(0, (sum, goal) => sum + (goal['hours'] as int));

  int get _completedCount => _goals.where((goal) => goal['done'] == true).length;

  int get _remainingCount => _goals.length - _completedCount;

  // ===================== LOGIC: functions =====================
  // Loads all saved goals from the database and shows them on screen.
  Future<void> _loadGoals() async {
    final saved = await DatabaseHelper.instance.getGoals();
    if (!mounted) return;
    setState(() {
      _goals
        ..clear()
        ..addAll(saved);
      _isLoading = false;
    });
  }

  // Opens the add-goal screen, saves the result in the database, then
  // stores the returned id in the goal Map and adds it to the list.
  Future<void> _openAddGoalScreen() async {
    final newGoal = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (context) => const AddGoalScreen()),
    );

    // null means the user pressed back: ignore it.
    if (newGoal == null) return;

    final int newId = await DatabaseHelper.instance.insertGoal(newGoal);
    newGoal['id'] = newId;

    if (!mounted) return;
    setState(() {
      _goals.add(newGoal);
    });
  }

  // Updates the database first, then the screen.
  Future<void> _toggleGoal(int index) async {
    final goal = _goals[index];
    final bool newDone = !(goal['done'] as bool);

    await DatabaseHelper.instance.updateGoal(goal['id'] as int, newDone);

    if (!mounted) return;
    setState(() {
      goal['done'] = newDone;
    });
  }

  // Deletes from the database first, then from the screen.
  Future<void> _deleteGoal(int index) async {
    final goal = _goals[index];

    await DatabaseHelper.instance.deleteGoal(goal['id'] as int);

    if (!mounted) return;
    setState(() {
      _goals.remove(goal);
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
          // STATIC: summary row (CONNECTION 1: data -> UI via the getters)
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
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _goals.isEmpty
                    ? _buildEmptyState()
                    : _buildGoalList(),
          ),
        ],
      ),
      // STATIC: floating action button, now opens the second screen
      // (CONNECTION 2: UI -> logic)
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddGoalScreen,
        tooltip: 'Add goal',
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

  // List built from data; taps call the LOGIC functions (CONNECTION 2).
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

// ===================== Second screen: add a goal =====================
class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  // LOGIC: controllers read the text typed by the user.
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _hoursController = TextEditingController();

  // LOGIC: error messages shown under the fields (null = no error).
  String? _subjectError;
  String? _hoursError;

  // LOGIC: free the controllers when the screen closes.
  @override
  void dispose() {
    _subjectController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  // LOGIC: validate, then send the new goal back with Navigator.pop.
  void _saveGoal() {
    final subject = _subjectController.text.trim();
    final hours = int.tryParse(_hoursController.text.trim());

    final String? subjectError =
        subject.isEmpty ? 'Please enter a subject name' : null;
    final String? hoursError = (hours == null || hours <= 0)
        ? 'Hours must be a whole number greater than 0'
        : null;

    setState(() {
      _subjectError = subjectError;
      _hoursError = hoursError;
    });

    // Stop here if anything is invalid.
    if (subjectError != null || hoursError != null) return;

    Navigator.pop(context, <String, dynamic>{
      'subject': subject,
      'hours': hours,
      'done': false,
    });
  }

  // STATIC: the form layout
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Study Goal'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _subjectController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Subject',
                hintText: 'e.g. Mathematics',
                border: const OutlineInputBorder(),
                errorText: _subjectError,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _hoursController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Planned hours',
                hintText: 'e.g. 4',
                border: const OutlineInputBorder(),
                errorText: _hoursError,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _saveGoal,
              icon: const Icon(Icons.save),
              label: const Text('Save goal'),
            ),
          ],
        ),
      ),
    );
  }
}
