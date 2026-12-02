import 'package:codelog/services/database_helper.dart';
import 'package:codelog/services/database_schema.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('DatabaseHelper', () {
    late DatabaseHelper helper;

    setUp(() {
      helper = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
    });

    tearDown(() async {
      await helper.close();
    });

    test('creates empty problems, custom_topics, and settings tables', () async {
      final db = await helper.database;

      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table'",
      );
      final tableNames = tables.map((row) => row['name']).toSet();

      expect(tableNames, containsAll(<String>[
        DatabaseSchema.problemsTable,
        DatabaseSchema.customTopicsTable,
        DatabaseSchema.settingsTable,
      ]));

      final problemRows = await db.query(DatabaseSchema.problemsTable);
      final topicRows = await db.query(DatabaseSchema.customTopicsTable);
      final settingRows = await db.query(DatabaseSchema.settingsTable);

      expect(problemRows, isEmpty);
      expect(topicRows, isEmpty);
      expect(settingRows, isEmpty);
    });

    test('creates indexes on problems table', () async {
      final db = await helper.database;
      final indexes = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'index'",
      );
      final indexNames = indexes.map((row) => row['name']).toSet();

      expect(indexNames, containsAll(<String>[
        'idx_problems_solved_at',
        'idx_problems_topic',
        'idx_problems_difficulty',
      ]));
    });

    test('reuses open database connection and closes cleanly', () async {
      final db1 = await helper.database;
      final db2 = await helper.database;
      expect(identical(db1, db2), isTrue);

      await helper.close();
      expect(db1.isOpen, isFalse);
    });
  });
}
