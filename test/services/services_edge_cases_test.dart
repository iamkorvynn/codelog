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

  group('StreakCalculator edge cases', () {
    final anchor = DateTime(2026, 12, 2, 18, 0);

    test('computes 30-day unbroken streak ending today', () {
      final list = List<Problem>.generate(
        30,
        (i) => _make(
          title: 'Day $i',
          solvedAt: DateTime(2026, 11, 3 + i, 20, 0),
        ),
      );
      final summary = StreakCalculator.calculate(list, now: anchor);
      expect(summary.currentStreak, 30);
      expect(summary.longestStreak, 30);
      expect(summary.practisedToday, isTrue);
    });

    test('handles single problem at 00:01 and 23:59 on consecutive days', () {
      final list = <Problem>[
        _make(title: 'Late', solvedAt: DateTime(2026, 12, 1, 23, 59)),
        _make(title: 'Early', solvedAt: DateTime(2026, 12, 2, 0, 1)),
      ];
      final summary = StreakCalculator.calculate(list, now: anchor);
      expect(summary.currentStreak, 2);
      expect(summary.longestStreak, 2);
    });

    test('handles gap of 1 missed day splitting two streaks', () {
      final list = <Problem>[
        _make(title: 'A', solvedAt: DateTime(2026, 11, 28)),
        _make(title: 'B', solvedAt: DateTime(2026, 11, 29)),
        // Missed Nov 30
        _make(title: 'C', solvedAt: DateTime(2026, 12, 1)),
        _make(title: 'D', solvedAt: DateTime(2026, 12, 2)),
      ];
      final summary = StreakCalculator.calculate(list, now: anchor);
      expect(summary.currentStreak, 2);
      expect(summary.longestStreak, 2);
    });

    test('deleting today problems drops streak back to yesterday streak', () {
      final yesterdayOnly = <Problem>[
        _make(title: 'Y1', solvedAt: DateTime(2026, 12, 1, 10, 0)),
        _make(title: 'Y2', solvedAt: DateTime(2026, 11, 30, 10, 0)),
      ];
      final summary = StreakCalculator.calculate(yesterdayOnly, now: anchor);
      expect(summary.currentStreak, 2);
      expect(summary.practisedToday, isFalse);
    });
  });

  group('TopicAnalyzer & StatsCalculator edge cases', () {
    final anchor = DateTime(2026, 12, 2, 14, 0);

    for (final topic in BuiltInTopics.all) {
      test('TopicAnalyzer tracks built-in topic "$topic"', () {
        final summaries = TopicAnalyzer.summarize(<Problem>[
          _make(
            title: 'Solve $topic',
            topic: topic,
            difficulty: Difficulty.medium,
            timeMinutes: 25,
            solvedAt: anchor,
          ),
        ]);
        final match = summaries.firstWhere((s) => s.name == topic);
        expect(match.totalSolved, 1);
        expect(match.mediumCount, 1);
        expect(match.totalMinutes, 25);
        expect(match.shareOfTotal, 1.0);
      });
    }

    test('StatsCalculator handles problems older than 30 days accurately', () {
      final list = <Problem>[
        _make(
          title: 'Old 1',
          language: 'Java',
          timeMinutes: 30,
          solvedAt: DateTime(2026, 10, 1),
        ),
        _make(
          title: 'Old 2',
          language: 'Java',
          timeMinutes: 50,
          solvedAt: DateTime(2026, 10, 1),
        ),
      ];
      final stats = StatsCalculator.calculate(list, now: anchor);
      expect(stats.totalSolved, 2);
      expect(stats.averageProblemsPerDay30d, 0.0);
      expect(stats.averageMinutesPerProblem, closeTo(40.0, 0.01));
      expect(stats.mostUsedLanguage, 'Java');
      expect(stats.bestDay?.day, DateTime(2026, 10, 1));
      expect(stats.bestDay?.count, 2);
    });

    test('StatsCalculator tie-breaks bestDay by most recent calendar day', () {
      final list = <Problem>[
        _make(title: 'D1a', solvedAt: DateTime(2026, 11, 20, 9, 0)),
        _make(title: 'D1b', solvedAt: DateTime(2026, 11, 20, 11, 0)),
        _make(title: 'D2a', solvedAt: DateTime(2026, 12, 1, 9, 0)),
        _make(title: 'D2b', solvedAt: DateTime(2026, 12, 1, 11, 0)),
      ];
      final stats = StatsCalculator.calculate(list, now: anchor);
      expect(stats.bestDay?.day, DateTime(2026, 12, 1));
      expect(stats.bestDay?.count, 2);
    });
  });

  group('CodeLogController persistence & canonicalization', () {
    test('canonicalizes casing on addProblem and updateProblem', () async {
      final db = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      final controller = CodeLogController(
        problemRepository: ProblemRepository(db),
        topicRepository: TopicRepository(db),
        settingsRepository: SettingsRepository(db),
        reminderService: ReminderService(FakeNotificationGateway()),
        nowProvider: () => DateTime(2026, 12, 2, 12, 0),
      );
      await controller.initialize();
      addTearDown(db.close);

      final inserted = await controller.addProblem(
        _make(
          title: '  Subarray   Sum  ',
          platform: '  leetcode  ',
          topic: '  two   pointers ',
          language: ' python ',
          solvedAt: DateTime(2026, 12, 2),
        ),
      );

      expect(inserted.title, 'Subarray Sum');
      expect(inserted.platform, 'LeetCode');
      expect(inserted.topic, 'Two Pointers');
      expect(inserted.language, 'Python');
      expect(controller.customTopics, isEmpty);
    });

    test('re-schedules active daily notification when daily goal changes', () async {
      final db = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      final gateway = FakeNotificationGateway();
      final controller = CodeLogController(
        problemRepository: ProblemRepository(db),
        topicRepository: TopicRepository(db),
        settingsRepository: SettingsRepository(db),
        reminderService: ReminderService(gateway),
        nowProvider: () => DateTime(2026, 12, 2, 12, 0),
      );
      await controller.initialize();
      addTearDown(db.close);

      await controller.updateReminder(enabled: true, hour: 18, minute: 30);
      await controller.updateDailyGoal(6);

      final scheduled =
          gateway.scheduled[ReminderService.dailyReminderNotificationId];
      expect(scheduled?.body, contains('6 problems'));
    });

    test('recentProblems caps at 5 newest problems', () async {
      final db = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      final controller = CodeLogController(
        problemRepository: ProblemRepository(db),
        topicRepository: TopicRepository(db),
        settingsRepository: SettingsRepository(db),
        reminderService: ReminderService(FakeNotificationGateway()),
        nowProvider: () => DateTime(2026, 12, 2, 12, 0),
      );
      await controller.initialize();
      addTearDown(db.close);

      for (var i = 1; i <= 7; i++) {
        await controller.addProblem(
          _make(
            title: 'Problem $i',
            solvedAt: DateTime(2026, 12, 2, i, 0),
          ),
        );
      }

      expect(controller.allProblems.length, 7);
      expect(controller.recentProblems.length, 5);
      expect(controller.recentProblems.first.title, 'Problem 7');
      expect(controller.recentProblems.last.title, 'Problem 3');
    });
  });
}
