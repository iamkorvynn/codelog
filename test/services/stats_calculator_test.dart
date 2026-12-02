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
}
