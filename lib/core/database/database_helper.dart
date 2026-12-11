import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const String notesTable = 'notes';
  static const String _databaseName = 'notes.db';
  static const int _databaseVersion = 1;

  Database? _database;
  Future<Database>? _databaseFuture;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final future = _databaseFuture ??= _openDatabase();

    try {
      final db = await future;
      _database = db;
      return db;
    } catch (_) {
      _databaseFuture = null;
      rethrow;
    }
  }

  Future<Database> _openDatabase() async {
    final databasesPath = await getDatabasesPath();
    final databasePath = path.join(databasesPath, _databaseName);

    return openDatabase(
      databasePath,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $notesTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        is_pinned INTEGER NOT NULL DEFAULT 0
          CHECK (is_pinned IN (0, 1))
      )
    ''');
  }

  Future<void> close() async {
    final pendingDatabase = _databaseFuture;

    if (pendingDatabase != null) {
      try {
        final db = _database ?? await pendingDatabase;
        await db.close();
      } finally {
        _database = null;
        _databaseFuture = null;
      }
    }
  }
}
