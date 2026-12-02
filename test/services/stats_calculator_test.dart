import 'package:codelog/models/difficulty.dart';
import 'package:codelog/models/problem.dart';
import 'package:codelog/services/stats_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

Problem _statProblem({
  required String title,
  String platform = 'LeetCode',
  String topic = 'Arrays',
  Difficulty difficulty = Difficulty.easy,
  String language = 'Python',
  int timeMinutes = 20,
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
  final today = DateTime(2026, 12, 2, 16, 0);

  group('StatsCalculator empty and breakdowns', () {
    test('returns empty metrics with 7d and 30d zero-count series', () {
      final stats = StatsCalculator.calculate(const <Problem>[], now: today);
      expect(stats.totalSolved, 0);
      expect(stats.byDifficulty[Difficulty.easy], 0);
      expect(stats.byDifficulty[Difficulty.medium], 0);
      expect(stats.byDifficulty[Difficulty.hard], 0);
      expect(stats.byTopic, isEmpty);
      expect(stats.byPlatform, isEmpty);
      expect(stats.last7Days.length, 7);
      expect(stats.last30Days.length, 30);
      expect(stats.last7Days.every((d) => d.count == 0), isTrue);
      expect(stats.averageProblemsPerDay30d, 0.0);
      expect(stats.totalMinutes, 0);
      expect(stats.timedProblemCount, 0);
      expect(stats.averageMinutesPerProblem, isNull);
      expect(stats.mostUsedLanguage, isNull);
      expect(stats.bestDay, isNull);
    });

    test('computes difficulty, topic, and platform breakdowns sorted by count', () {
      final problems = <Problem>[
        _statProblem(
          title: 'P1',
          platform: 'LeetCode',
          topic: 'Arrays',
          difficulty: Difficulty.easy,
          solvedAt: today,
        ),
        _statProblem(
          title: 'P2',
          platform: 'LeetCode',
          topic: 'Arrays',
          difficulty: Difficulty.medium,
          solvedAt: today,
        ),
        _statProblem(
          title: 'P3',
          platform: 'Codeforces',
          topic: 'Graphs',
          difficulty: Difficulty.hard,
          solvedAt: today,
        ),
      ];

      final stats = StatsCalculator.calculate(problems, now: today);
      expect(stats.totalSolved, 3);
      expect(stats.byDifficulty[Difficulty.easy], 1);
      expect(stats.byDifficulty[Difficulty.medium], 1);
      expect(stats.byDifficulty[Difficulty.hard], 1);
      expect(stats.byTopic.keys.toList(), <String>['Arrays', 'Graphs']);
      expect(stats.byTopic['Arrays'], 2);
      expect(stats.byPlatform.keys.toList(), <String>['LeetCode', 'Codeforces']);
      expect(stats.byPlatform['LeetCode'], 2);
    });
  });

  group('StatsCalculator time, series, language, and best day', () {
    test('excludes 0-minute problems from average time calculation', () {
      final problems = <Problem>[
        _statProblem(title: 'Timed 1', timeMinutes: 20, solvedAt: today),
        _statProblem(title: 'Timed 2', timeMinutes: 40, solvedAt: today),
        _statProblem(title: 'Untimed', timeMinutes: 0, solvedAt: today),
      ];

      final stats = StatsCalculator.calculate(problems, now: today);
      expect(stats.totalMinutes, 60);
      expect(stats.timedProblemCount, 2);
      expect(stats.averageMinutesPerProblem, closeTo(30.0, 0.001));
    });

    test('returns null averageMinutesPerProblem when all problems are untimed', () {
      final problems = <Problem>[
        _statProblem(title: 'Untimed', timeMinutes: 0, solvedAt: today),
      ];

      final stats = StatsCalculator.calculate(problems, now: today);
      expect(stats.totalMinutes, 0);
      expect(stats.timedProblemCount, 0);
      expect(stats.averageMinutesPerProblem, isNull);
    });

    test('computes 7d/30d daily counts and 30d average excluding older problems', () {
      final problems = <Problem>[
        _statProblem(title: 'Today 1', solvedAt: DateTime(2026, 12, 2, 10, 0)),
        _statProblem(title: 'Today 2', solvedAt: DateTime(2026, 12, 2, 18, 0)),
        _statProblem(title: '5 days ago', solvedAt: DateTime(2026, 11, 27, 12, 0)),
        _statProblem(title: '20 days ago', solvedAt: DateTime(2026, 11, 12, 12, 0)),
        // 40 days ago (outside 30-day window)
        _statProblem(title: 'Old', solvedAt: DateTime(2026, 10, 23, 12, 0)),
      ];

      final stats = StatsCalculator.calculate(problems, now: today);
      expect(stats.totalSolved, 5);
      expect(stats.last7Days.last.count, 2);
      expect(
        stats.last7Days.fold<int>(0, (sum, d) => sum + d.count),
        3,
      );
      expect(
        stats.last30Days.fold<int>(0, (sum, d) => sum + d.count),
        4,
      );
      expect(stats.averageProblemsPerDay30d, closeTo(4 / 30.0, 0.0001));
    });

    test('identifies most-used language and best day', () {
      final problems = <Problem>[
        _statProblem(
          title: 'A',
          language: 'Python',
          solvedAt: DateTime(2026, 12, 1, 9, 0),
        ),
        _statProblem(
          title: 'B',
          language: 'C++',
          solvedAt: DateTime(2026, 12, 1, 11, 0),
        ),
        _statProblem(
          title: 'C',
          language: 'C++',
          solvedAt: DateTime(2026, 12, 1, 15, 0),
        ),
        _statProblem(
          title: 'D',
          language: 'Python',
          solvedAt: DateTime(2026, 12, 2, 10, 0),
        ),
        _statProblem(
          title: 'E',
          language: 'C++',
          solvedAt: DateTime(2026, 12, 2, 11, 0),
        ),
      ];

      final stats = StatsCalculator.calculate(problems, now: today);
      expect(stats.mostUsedLanguage, 'C++');
      expect(stats.bestDay?.day, DateTime(2026, 12, 1));
      expect(stats.bestDay?.count, 3);
    });
  });
}
