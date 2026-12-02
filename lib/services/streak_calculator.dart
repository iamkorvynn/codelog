import '../models/problem.dart';
import '../models/streak_summary.dart';
import '../utils/date_utils.dart';

/// Computes practice streaks and recent calendar activity from logged problems.
abstract final class StreakCalculator {
  static const int defaultCalendarDays = 28;

  static StreakSummary calculate(
    Iterable<Problem> problems, {
    DateTime? now,
    int calendarDays = defaultCalendarDays,
  }) {
    final anchor = CodeLogDateUtils.startOfLocalDay(now ?? DateTime.now());
    final countsByDay = _groupCountsByLocalDay(problems);

    final practisedToday = (countsByDay[anchor] ?? 0) > 0;
    final currentStreak = _computeCurrentStreak(countsByDay, anchor);
    final longestStreak = _computeLongestStreak(countsByDay.keys);

    return StreakSummary(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      practisedToday: practisedToday,
      recentDays: _buildRecentDays(countsByDay, anchor, calendarDays),
    );
  }

  static Map<DateTime, int> _groupCountsByLocalDay(Iterable<Problem> problems) {
    final counts = <DateTime, int>{};
    for (final problem in problems) {
      final day = CodeLogDateUtils.startOfLocalDay(problem.solvedAt);
      counts[day] = (counts[day] ?? 0) + 1;
    }
    return counts;
  }

  static int _computeCurrentStreak(
    Map<DateTime, int> countsByDay,
    DateTime today,
  ) {
    if (countsByDay.isEmpty) return 0;

    var cursor = today;
    if (!countsByDay.containsKey(cursor)) {
      cursor = CodeLogDateUtils.subtractLocalDays(today, 1);
      if (!countsByDay.containsKey(cursor)) {
        return 0;
      }
    }

    var streak = 0;
    while (countsByDay.containsKey(cursor)) {
      streak++;
      cursor = CodeLogDateUtils.subtractLocalDays(cursor, 1);
    }
    return streak;
  }

  static int _computeLongestStreak(Iterable<DateTime> practisedDays) {
    if (practisedDays.isEmpty) return 0;
    final sorted = practisedDays.toList()..sort();

    var longest = 1;
    var current = 1;
    for (var i = 1; i < sorted.length; i++) {
      final diff = CodeLogDateUtils.calendarDaysBetween(
        sorted[i - 1],
        sorted[i],
      );
      if (diff == 1) {
        current++;
        if (current > longest) {
          longest = current;
        }
      } else if (diff > 1) {
        current = 1;
      }
    }
    return longest;
  }

  static List<DayPractice> _buildRecentDays(
    Map<DateTime, int> countsByDay,
    DateTime today,
    int calendarDays,
  ) {
    final days = CodeLogDateUtils.recentLocalDays(
      anchor: today,
      dayCount: calendarDays,
    );
    return days
        .map(
          (day) => DayPractice(
            day: day,
            problemCount: countsByDay[day] ?? 0,
            isToday: day == today,
          ),
        )
        .toList();
  }
}
