import 'package:codelog/models/difficulty.dart';
import 'package:codelog/models/stats_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DailyCount', () {
    test('supports value equality and hashCode', () {
      final a = DailyCount(day: DateTime(2026, 12, 2), count: 3);
      final b = DailyCount(day: DateTime(2026, 12, 2), count: 3);
      final c = DailyCount(day: DateTime(2026, 12, 1), count: 3);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });
  });

  group('StatsSummary', () {
    test('empty constant contains zero totals and null optional metrics', () {
      expect(StatsSummary.empty.totalSolved, 0);
      expect(StatsSummary.empty.byDifficulty[Difficulty.easy], 0);
      expect(StatsSummary.empty.byDifficulty[Difficulty.medium], 0);
      expect(StatsSummary.empty.byDifficulty[Difficulty.hard], 0);
      expect(StatsSummary.empty.byTopic, isEmpty);
      expect(StatsSummary.empty.byPlatform, isEmpty);
      expect(StatsSummary.empty.last7Days, isEmpty);
      expect(StatsSummary.empty.last30Days, isEmpty);
      expect(StatsSummary.empty.averageProblemsPerDay30d, 0.0);
      expect(StatsSummary.empty.totalMinutes, 0);
      expect(StatsSummary.empty.timedProblemCount, 0);
      expect(StatsSummary.empty.averageMinutesPerProblem, isNull);
      expect(StatsSummary.empty.mostUsedLanguage, isNull);
      expect(StatsSummary.empty.bestDay, isNull);
    });
  });
}
