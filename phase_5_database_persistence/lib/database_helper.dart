// My Study Planner - Phase 5: all database code lives in this file.
// The widgets in main.dart never touch SQL; they only call these functions.

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  // Single shared instance (singleton) so the app uses one connection.
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _databaseName = 'goals.db';
  static const String _tableName = 'goals';

  Database? _database;

  // Opens (or creates) goals.db and creates the goals table.
  Future<Database> initDatabase() async {
    final existing = _database;
    if (existing != null) return existing;

    // getDatabasesPath() gives the folder; join() adds the file name.
    final String path = join(await getDatabasesPath(), _databaseName);

    final Database db = await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            subject TEXT NOT NULL,
            hours INTEGER NOT NULL,
            done INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
    _database = db;
    return db;
  }

  // Saves a goal and returns its new id.
  // The goal Map has: subject (String), hours (int), done (bool).
  // bool -> int conversion: SQLite has no bool, so true = 1 and false = 0.
  Future<int> insertGoal(Map<String, dynamic> goal) async {
    final Database db = await initDatabase();
    return db.insert(_tableName, {
      'subject': goal['subject'],
      'hours': goal['hours'],
      'done': goal['done'] == true ? 1 : 0,
    });
  }

  // Returns all saved goals as a list of Maps (oldest first).
  // int -> bool conversion: done is stored as 1 or 0, so compare with 1.
  Future<List<Map<String, dynamic>>> getGoals() async {
    final Database db = await initDatabase();
    final List<Map<String, Object?>> rows =
        await db.query(_tableName, orderBy: 'id ASC');

    // Query results are read-only, so build new, editable Maps.
    return rows
        .map<Map<String, dynamic>>((row) => {
              'id': row['id'] as int,
              'subject': row['subject'] as String,
              'hours': row['hours'] as int,
              'done': row['done'] == 1,
            })
        .toList();
  }

  // Changes the done value of one goal.
  Future<void> updateGoal(int id, bool done) async {
    final Database db = await initDatabase();
    await db.update(
      _tableName,
      {'done': done ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Removes one goal.
  Future<void> deleteGoal(int id) async {
    final Database db = await initDatabase();
    await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
