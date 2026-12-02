import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'database_schema.dart';

/// Manages opening, initializing, and closing the local CodeLog SQLite database.
class DatabaseHelper {
  DatabaseHelper({
    DatabaseFactory? databaseFactory,
    String? databasePath,
  })  : _databaseFactory = databaseFactory,
        _databasePath = databasePath;

  final DatabaseFactory? _databaseFactory;
  final String? _databasePath;
  Database? _database;

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final factory = _databaseFactory ?? sqfliteDatabaseFactory;
    final path = _databasePath ??
        p.join(await factory.getDatabasesPath(), DatabaseSchema.databaseName);

    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: DatabaseSchema.databaseVersion,
        onCreate: _onCreate,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute(DatabaseSchema.createProblemsTable);
    await db.execute(DatabaseSchema.createCustomTopicsTable);
    await db.execute(DatabaseSchema.createSettingsTable);
    for (final indexSql in DatabaseSchema.createIndexes) {
      await db.execute(indexSql);
    }
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    if (db != null && db.isOpen) {
      await db.close();
    }
  }
}
