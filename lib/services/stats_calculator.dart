import '../models/difficulty.dart';
import '../models/problem.dart';
import '../models/stats_summary.dart';
import '../utils/date_utils.dart';

/// Computes aggregate practice statistics from logged problems.
abstract final class StatsCalculator {
  static StatsSummary calculate(
    Iterable<Problem> problems, {
    DateTime? now,
  }) {
    final list = problems.toList();
    if (list.isEmpty) {
      final anchor = CodeLogDateUtils.startOfLocalDay(now ?? DateTime.now());
      return StatsSummary(
        totalSolved: 0,
        byDifficulty: const <Difficulty, int>{
          Difficulty.easy: 0,
          Difficulty.medium: 0,
          Difficulty.hard: 0,
        },
        byTopic: const <String, int>{},
        byPlatform: const <String, int>{},
        last7Days: _emptySeries(anchor, 7),
        last30Days: _emptySeries(anchor, 30),
        averageProblemsPerDay30d: 0.0,
        totalMinutes: 0,
        timedProblemCount: 0,
        averageMinutesPerProblem: null,
        mostUsedLanguage: null,
        bestDay: null,
      );
    }

    final anchor = CodeLogDateUtils.startOfLocalDay(now ?? DateTime.now());
    final byDifficulty = <Difficulty, int>{
      Difficulty.easy: 0,
      Difficulty.medium: 0,
      Difficulty.hard: 0,
    };
    final byTopic = <String, int>{};
    final byPlatform = <String, int>{};
    final byDay = <DateTime, int>{};

    for (final p in list) {
      byDifficulty[p.difficulty] = (byDifficulty[p.difficulty] ?? 0) + 1;
      final topic = p.topic.trim();
      if (topic.isNotEmpty) {
        byTopic[topic] = (byTopic[topic] ?? 0) + 1;
      }
      final platform = p.platform.trim();
      if (platform.isNotEmpty) {
        byPlatform[platform] = (byPlatform[platform] ?? 0) + 1;
      }
      final day = CodeLogDateUtils.startOfLocalDay(p.solvedAt);
      byDay[day] = (byDay[day] ?? 0) + 1;
    }

    final last7Days = _buildSeries(byDay, anchor, 7);
    final last30Days = _buildSeries(byDay, anchor, 30);
    final solvedInLast30Days = last30Days.fold<int>(
      0,
      (sum, entry) => sum + entry.count,
    );

    var totalMinutes = 0;
    var timedProblemCount = 0;
    final languageCounts = <String, int>{};
    final languageDisplay = <String, String>{};
    for (final p in list) {
      if (p.timeMinutes > 0) {
        totalMinutes += p.timeMinutes;
        timedProblemCount++;
      }
      final lang = p.language.trim();
      if (lang.isNotEmpty) {
        final key = lang.toLowerCase();
        languageDisplay.putIfAbsent(key, () => lang);
        languageCounts[key] = (languageCounts[key] ?? 0) + 1;
      }
    }
    final avgMinutes =
        timedProblemCount > 0 ? totalMinutes / timedProblemCount : null;

    return StatsSummary(
      totalSolved: list.length,
      byDifficulty: byDifficulty,
      byTopic: _sortDescByCount(byTopic),
      byPlatform: _sortDescByCount(byPlatform),
      last7Days: last7Days,
      last30Days: last30Days,
      averageProblemsPerDay30d: solvedInLast30Days / 30.0,
      totalMinutes: totalMinutes,
      timedProblemCount: timedProblemCount,
      averageMinutesPerProblem: avgMinutes,
      mostUsedLanguage: _resolveMostUsedLanguage(
        languageCounts,
        languageDisplay,
      ),
      bestDay: _resolveBestDay(byDay),
    );
  }

  static String? _resolveMostUsedLanguage(
    Map<String, int> counts,
    Map<String, String> display,
  ) {
    if (counts.isEmpty) return null;
    final entries = counts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        if (byCount != 0) return byCount;
        return a.key.compareTo(b.key);
      });
    return display[entries.first.key];
  }

  static DailyCount? _resolveBestDay(Map<DateTime, int> byDay) {
    if (byDay.isEmpty) return null;
    final entries = byDay.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        if (byCount != 0) return byCount;
        return b.key.compareTo(a.key);
      });
    final best = entries.first;
    return DailyCount(day: best.key, count: best.value);
  }

  static List<DailyCount> _emptySeries(DateTime anchor, int days) {
    return CodeLogDateUtils.recentLocalDays(anchor: anchor, dayCount: days)
        .map((day) => DailyCount(day: day, count: 0))
        .toList();
  }

  static List<DailyCount> _buildSeries(
    Map<DateTime, int> byDay,
    DateTime anchor,
    int days,
  ) {
    return CodeLogDateUtils.recentLocalDays(anchor: anchor, dayCount: days)
        .map((day) => DailyCount(day: day, count: byDay[day] ?? 0))
        .toList();
  }

  static Map<String, int> _sortDescByCount(Map<String, int> counts) {
    final entries = counts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        if (byCount != 0) return byCount;
        return a.key.toLowerCase().compareTo(b.key.toLowerCase());
      });
    return Map<String, int>.fromEntries(entries);
  }
}
