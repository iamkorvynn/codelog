import 'package:flutter/foundation.dart';

/// Practice state for a single local calendar day in the streak grid.
class DayPractice {
  const DayPractice({
    required this.day,
    required this.problemCount,
    required this.isToday,
  });

  final DateTime day;
  final int problemCount;
  final bool isToday;

  bool get practised => problemCount > 0;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DayPractice &&
        other.day == day &&
        other.problemCount == problemCount &&
        other.isToday == isToday;
  }

  @override
  int get hashCode => Object.hash(day, problemCount, isToday);
}

/// Current streak, longest streak, and recent calendar days.
class StreakSummary {
  const StreakSummary({
    required this.currentStreak,
    required this.longestStreak,
    required this.practisedToday,
    required this.recentDays,
  });

  final int currentStreak;
  final int longestStreak;
  final bool practisedToday;
  final List<DayPractice> recentDays;

  static const StreakSummary empty = StreakSummary(
    currentStreak: 0,
    longestStreak: 0,
    practisedToday: false,
    recentDays: <DayPractice>[],
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StreakSummary &&
        other.currentStreak == currentStreak &&
        other.longestStreak == longestStreak &&
        other.practisedToday == practisedToday &&
        listEquals(other.recentDays, recentDays);
  }

  @override
  int get hashCode => Object.hash(
        currentStreak,
        longestStreak,
        practisedToday,
        Object.hashAll(recentDays),
      );
}
