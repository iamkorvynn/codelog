import 'package:codelog/constants/platforms.dart';
import 'package:codelog/models/models.dart';
import 'package:codelog/services/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Problem _prob({
  String title = 'P',
  String platform = 'LeetCode',
  String topic = 'Arrays',
  Difficulty difficulty = Difficulty.easy,
  String language = 'Python',
  int timeMinutes = 15,
  required DateTime solvedAt,
}) {
  return Problem(
    title: title,
    platform: platform,
    topic: topic,
    difficulty: difficulty,
    language: language,
    timeMinutes: timeMinutes,
    solvedAt: solvedAt,
  );
}

void main() {
  sqfliteFfiInit();
  final anchor = DateTime(2026, 12, 2, 12, 0);

  group('StreakCalculator length matrix', () {
    for (var days = 1; days <= 10; days++) {
      test('computes $days-day unbroken streak accurately', () {
        final list = List<Problem>.generate(
          days,
          (i) => _prob(
            title: 'D$i',
            solvedAt: DateTime(2026, 12, 2 - i, 18, 0),
          ),
        );
        final summary = StreakCalculator.calculate(list, now: anchor);
        expect(summary.currentStreak, days);
        expect(summary.longestStreak, days);
        expect(summary.practisedToday, isTrue);
      });
    }
  });

  group('StatsCalculator window boundary matrix', () {
    for (final daysAgo in <int>[0, 1, 6, 7, 15, 29, 30, 45]) {
      test('places problem from $daysAgo days ago into correct 7d/30d buckets', () {
        final solved = DateTime(anchor.year, anchor.month, anchor.day - daysAgo, 10);
        final stats = StatsCalculator.calculate(
          <Problem>[_prob(solvedAt: solved)],
          now: anchor,
        );
        final in7d = stats.last7Days.fold<int>(0, (s, d) => s + d.count);
        final in30d = stats.last30Days.fold<int>(0, (s, d) => s + d.count);

        expect(in7d, daysAgo <= 6 ? 1 : 0);
        expect(in30d, daysAgo <= 29 ? 1 : 0);
        expect(
          stats.averageProblemsPerDay30d,
          closeTo(daysAgo <= 29 ? 1 / 30.0 : 0.0, 0.0001),
        );
      });
    }
  });

  group('TopicAnalyzer difficulty and share matrix', () {
    for (final difficulty in Difficulty.values) {
      test('aggregates ${difficulty.label} count and share for custom topic', () {
        final summaries = TopicAnalyzer.summarize(
          <Problem>[
            _prob(topic: 'Trie', difficulty: difficulty, solvedAt: anchor),
            _prob(topic: 'Arrays', difficulty: Difficulty.easy, solvedAt: anchor),
          ],
          customTopics: const <String>['Trie'],
        );
        final trie = summaries.firstWhere((s) => s.name == 'Trie');
        expect(trie.totalSolved, 1);
        expect(trie.shareOfTotal, closeTo(0.5, 0.001));
        expect(
          trie.easyCount + trie.mediumCount + trie.hardCount,
          1,
        );
      });
    }
  });

  group('ReminderService schedule matrix', () {
    for (final hour in <int>[0, 6, 9, 12, 17, 20, 22, 23]) {
      test('schedules daily reminder at hour=$hour', () async {
        final gateway = FakeNotificationGateway();
        final service = ReminderService(gateway);
        final ok = await service.applySettings(
          AppSettings(
            dailyGoal: 3,
            reminderEnabled: true,
            reminderHour: hour,
            reminderMinute: 15,
          ),
          requestPermissionIfNeeded: true,
        );
        expect(ok, isTrue);
        final entry =
            gateway.scheduled[ReminderService.dailyReminderNotificationId];
        expect(entry?.hour, hour);
        expect(entry?.minute, 15);
      });
    }
  });

  group('ProblemRepository SQLite platform query matrix', () {
    for (final platform in BuiltInPlatforms.presets) {
      test('queries persisted $platform problems cleanly', () async {
        final db = DatabaseHelper(
          databaseFactory: databaseFactoryFfi,
          databasePath: inMemoryDatabasePath,
        );
        final repo = ProblemRepository(db);
        addTearDown(db.close);

        await repo.insert(_prob(platform: platform, solvedAt: anchor));
        await repo.insert(_prob(platform: 'CustomSite', solvedAt: anchor));

        final results = await repo.query(ProblemFilter(platform: platform));
        expect(results.length, 1);
        expect(results.first.platform, platform);
      });
    }
  });

  group('CodeLogController daily goal transition matrix', () {
    for (var goal = 1; goal <= 5; goal++) {
      test('reaches goal=$goal only after $goal solves on local today', () async {
        final db = DatabaseHelper(
          databaseFactory: databaseFactoryFfi,
          databasePath: inMemoryDatabasePath,
        );
        final controller = CodeLogController(
          problemRepository: ProblemRepository(db),
          topicRepository: TopicRepository(db),
          settingsRepository: SettingsRepository(db),
          reminderService: ReminderService(FakeNotificationGateway()),
          nowProvider: () => anchor,
        );
        await controller.initialize();
        addTearDown(db.close);

        await controller.updateDailyGoal(goal);
        for (var i = 0; i < goal - 1; i++) {
          await controller.addProblem(_prob(title: 'P$i', solvedAt: anchor));
          expect(controller.dailyGoalProgress.isGoalReached, isFalse);
        }
        await controller.addProblem(_prob(title: 'Final', solvedAt: anchor));
        expect(controller.dailyGoalProgress.isGoalReached, isTrue);
      });
    }
  });
}
