/// SQLite table names, column names, and schema statements for CodeLog.
abstract final class DatabaseSchema {
  static const String databaseName = 'codelog.db';
  static const int databaseVersion = 1;

  static const String problemsTable = 'problems';
  static const String customTopicsTable = 'custom_topics';
  static const String settingsTable = 'settings';

  static const String createProblemsTable = '''
    CREATE TABLE $problemsTable (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      platform TEXT NOT NULL,
      topic TEXT NOT NULL,
      difficulty TEXT NOT NULL,
      language TEXT NOT NULL,
      time_minutes INTEGER NOT NULL DEFAULT 0,
      solved_at INTEGER NOT NULL,
      notes TEXT NOT NULL DEFAULT ''
    )
  ''';

  static const String createCustomTopicsTable = '''
    CREATE TABLE $customTopicsTable (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL UNIQUE COLLATE NOCASE,
      created_at INTEGER NOT NULL
    )
  ''';

  static const String createSettingsTable = '''
    CREATE TABLE $settingsTable (
      key TEXT PRIMARY KEY,
      value TEXT NOT NULL
    )
  ''';

  static const List<String> createIndexes = <String>[
    'CREATE INDEX idx_problems_solved_at ON $problemsTable(solved_at DESC)',
    'CREATE INDEX idx_problems_topic ON $problemsTable(topic)',
    'CREATE INDEX idx_problems_difficulty ON $problemsTable(difficulty)',
  ];
}
