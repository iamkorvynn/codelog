import 'difficulty.dart';

/// Problem count for a single local calendar date.
class DailyCount {
  const DailyCount({
    required this.day,
    required this.count,
  });

  final DateTime day;
  final int count;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DailyCount && other.day == day && other.count == count;
  }

  @override
  int get hashCode => Object.hash(day, count);
}

/// Aggregated practice statistics computed from logged problems.
class StatsSummary {
  const StatsSummary({
    required this.totalSolved,
    required this.byDifficulty,
    required this.byTopic,
    required this.byPlatform,
    required this.last7Days,
    required this.last30Days,
    required this.averageProblemsPerDay30d,
    required this.totalMinutes,
    required this.timedProblemCount,
    required this.averageMinutesPerProblem,
    required this.mostUsedLanguage,
    required this.bestDay,
  });

  final int totalSolved;
  final Map<Difficulty, int> byDifficulty;
  final Map<String, int> byTopic;
  final Map<String, int> byPlatform;
  final List<DailyCount> last7Days;
  final List<DailyCount> last30Days;
  final double averageProblemsPerDay30d;
  final int totalMinutes;
  final int timedProblemCount;
  final double? averageMinutesPerProblem;
  final String? mostUsedLanguage;
  final DailyCount? bestDay;

  static const StatsSummary empty = StatsSummary(
    totalSolved: 0,
    byDifficulty: <Difficulty, int>{
      Difficulty.easy: 0,
      Difficulty.medium: 0,
      Difficulty.hard: 0,
    },
    byTopic: <String, int>{},
    byPlatform: <String, int>{},
    last7Days: <DailyCount>[],
    last30Days: <DailyCount>[],
    averageProblemsPerDay30d: 0.0,
    totalMinutes: 0,
    timedProblemCount: 0,
    averageMinutesPerProblem: null,
    mostUsedLanguage: null,
    bestDay: null,
  );
}
