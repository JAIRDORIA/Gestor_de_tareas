import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'taskflow_workspaces.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE workspaces (
        workspaceId TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        ownerId TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        colorTheme INTEGER NOT NULL,
        suggesterEnabled INTEGER NOT NULL,
        classifierEnabled INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE workspace_members (
        userId TEXT NOT NULL,
        workspaceId TEXT NOT NULL,
        name TEXT NOT NULL,
        role TEXT NOT NULL,
        PRIMARY KEY (userId, workspaceId),
        FOREIGN KEY (workspaceId) REFERENCES workspaces (workspaceId)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE tasks (
        taskId TEXT PRIMARY KEY,
        workspaceId TEXT NOT NULL,
        title TEXT NOT NULL,
        isCompleted INTEGER NOT NULL,
        category TEXT NOT NULL,
        priority TEXT NOT NULL,
        dueDate TEXT,
        subtasks TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (workspaceId) REFERENCES workspaces (workspaceId)
          ON DELETE CASCADE
      )
    ''');
  }
}