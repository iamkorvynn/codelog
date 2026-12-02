import 'package:codelog/constants/topics.dart';
import 'package:codelog/models/models.dart';
import 'package:codelog/services/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Problem _make({
  int? id,
  required String title,
  String platform = 'LeetCode',
  String topic = 'Arrays',
  Difficulty difficulty = Difficulty.easy,
  String language = 'Python',
  int timeMinutes = 15,
  required DateTime solvedAt,
  String notes = '',
}) {
  return Problem(
    id: id,
    title: title,
    platform: platform,
    topic: topic,
    difficulty: difficulty,
    language: language,
    timeMinutes: timeMinutes,
    solvedAt: solvedAt,
    notes: notes,
  );
}

void main() {
  sqfliteFfiInit();

  group('ProblemRepository & SettingsRepository edge cases', () {
    late DatabaseHelper db;
    late ProblemRepository problems;
    late SettingsRepository settings;

    setUp(() {
      db = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      problems = ProblemRepository(db);
      settings = SettingsRepository(db);
    });

    tearDown(() async => db.close());

    test('handles special SQL characters in title and notes safely', () async {
      final p = await problems.insert(
        _make(
          title: "K'th Element'; DROP TABLE problems; --",
          notes: "100% O(log n) & 'quoted'",
          solvedAt: DateTime(2026, 12, 2, 10, 0),
        ),
      );
      final fetched = await problems.getById(p.id!);
      expect(fetched?.title, "K'th Element'; DROP TABLE problems; --");
      expect(fetched?.notes, "100% O(log n) & 'quoted'");
    });

    test('deleting a non-existent id is a safe no-op', () async {
      await problems.delete(99999);
      expect(await problems.getAll(), isEmpty);
    });

    test('updating notes to empty string clears previous notes in SQLite', () async {
      final p = await problems.insert(
        _make(
          title: 'Two Sum',
          notes: 'Old notes',
          solvedAt: DateTime(2026, 12, 2),
        ),
      );
      await problems.update(p.copyWith(notes: ''));
      final fetched = await problems.getById(p.id!);
      expect(fetched?.notes, '');
    });

    test('SettingsRepository clamps corrupted out-of-range DB values', () async {
      final rawDb = await db.database;
      await rawDb.insert(
        DatabaseSchema.settingsTable,
        <String, Object?>{'key': 'daily_goal', 'value': '999'},
      );
      await rawDb.insert(
        DatabaseSchema.settingsTable,
        <String, Object?>{'key': 'reminder_hour', 'value': '42'},
      );
      await rawDb.insert(
        DatabaseSchema.settingsTable,
        <String, Object?>{'key': 'reminder_minute', 'value': '-7'},
      );

      final loaded = await settings.load();
      expect(loaded.dailyGoal, AppSettings.maxDailyGoal);
      expect(loaded.reminderHour, 23);
      expect(loaded.reminderMinute, 0);
    });
  });
}
