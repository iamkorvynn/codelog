import 'package:codelog/models/difficulty.dart';
import 'package:codelog/models/problem.dart';
import 'package:codelog/services/streak_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

Problem _problemAt(DateTime solvedAt, {String title = 'P'}) {
  return Problem(
    title: title,
    platform: 'LeetCode',
    topic: 'Arrays',
    difficulty: Difficulty.easy,
    language: 'Python',
    timeMinutes: 15,
    solvedAt: solvedAt,
  );
}

void main() {
  final today = DateTime(2026, 12, 2, 14, 0);

  group('StreakCalculator streaks', () {
    test('returns zeroes when no problems exist', () {
      final summary = StreakCalculator.calculate(const <Problem>[], now: today);
      expect(summary.currentStreak, 0);
      expect(summary.longestStreak, 0);
      expect(summary.practisedToday, isFalse);
      expect(summary.recentDays.length, 28);
      expect(summary.recentDays.every((d) => !d.practised), isTrue);
      expect(summary.recentDays.last.isToday, isTrue);
    });

    test('counts consecutive days ending today even with multiple problems per day', () {
      final problems = <Problem>[
        _problemAt(DateTime(2026, 12, 2, 9, 0)),
        _problemAt(DateTime(2026, 12, 2, 21, 0)),
        _problemAt(DateTime(2026, 12, 1, 18, 0)),
        _problemAt(DateTime(2026, 11, 30, 8, 0)),
      ];

      final summary = StreakCalculator.calculate(problems, now: today);
      expect(summary.currentStreak, 3);
      expect(summary.longestStreak, 3);
      expect(summary.practisedToday, isTrue);
    });

    test('preserves active streak from yesterday before midnight if today has 0 solves', () {
      final problems = <Problem>[
        _problemAt(DateTime(2026, 12, 1, 20, 0)),
        _problemAt(DateTime(2026, 11, 30, 20, 0)),
      ];

      final summary = StreakCalculator.calculate(problems, now: today);
      expect(summary.currentStreak, 2);
      expect(summary.longestStreak, 2);
      expect(summary.practisedToday, isFalse);
    });

    test('resets current streak to 0 when both today and yesterday were missed', () {
      final problems = <Problem>[
        _problemAt(DateTime(2026, 11, 29)),
        _problemAt(DateTime(2026, 11, 28)),
        _problemAt(DateTime(2026, 11, 27)),
      ];

      final summary = StreakCalculator.calculate(problems, now: today);
      expect(summary.currentStreak, 0);
      expect(summary.longestStreak, 3);
      expect(summary.practisedToday, isFalse);
    });

    test('tracks longest historical streak separately from shorter current streak', () {
      final problems = <Problem>[
        // Historical 4-day streak
        _problemAt(DateTime(2026, 11, 10)),
        _problemAt(DateTime(2026, 11, 11)),
        _problemAt(DateTime(2026, 11, 12)),
        _problemAt(DateTime(2026, 11, 13)),
        // Current 2-day streak
        _problemAt(DateTime(2026, 12, 1)),
        _problemAt(DateTime(2026, 12, 2)),
      ];

      final summary = StreakCalculator.calculate(problems, now: today);
      expect(summary.currentStreak, 2);
      expect(summary.longestStreak, 4);
    });
  });

  group('StreakCalculator calendar grid', () {
    test('marks practised vs missed days across requested window', () {
      final problems = <Problem>[
        _problemAt(DateTime(2026, 12, 2, 10, 0)),
        _problemAt(DateTime(2026, 12, 2, 11, 0)),
        _problemAt(DateTime(2026, 11, 29, 15, 0)),
      ];

      final summary = StreakCalculator.calculate(
        problems,
        now: today,
        calendarDays: 7,
      );

      expect(summary.recentDays.length, 7);
      expect(summary.recentDays.first.day, DateTime(2026, 11, 26));
      expect(summary.recentDays.last.day, DateTime(2026, 12, 2));
      expect(summary.recentDays.last.isToday, isTrue);
      expect(summary.recentDays.last.problemCount, 2);
      expect(summary.recentDays[3].day, DateTime(2026, 11, 29));
      expect(summary.recentDays[3].practised, isTrue);
      expect(summary.recentDays[4].practised, isFalse);
    });
  });
}
