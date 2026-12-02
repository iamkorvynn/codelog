import 'package:codelog/models/streak_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DayPractice', () {
    test('practised is true only when problemCount > 0', () {
      final day = DateTime(2026, 12, 2);
      expect(
        DayPractice(day: day, problemCount: 0, isToday: true).practised,
        isFalse,
      );
      expect(
        DayPractice(day: day, problemCount: 2, isToday: true).practised,
        isTrue,
      );
    });
  });

  group('StreakSummary', () {
    test('provides empty constant with zeroes and no days', () {
      expect(StreakSummary.empty.currentStreak, 0);
      expect(StreakSummary.empty.longestStreak, 0);
      expect(StreakSummary.empty.practisedToday, isFalse);
      expect(StreakSummary.empty.recentDays, isEmpty);
    });

    test('supports deep equality across recentDays', () {
      final d1 = DayPractice(
        day: DateTime(2026, 12, 1),
        problemCount: 1,
        isToday: false,
      );
      final d2 = DayPractice(
        day: DateTime(2026, 12, 2),
        problemCount: 2,
        isToday: true,
      );

      final a = StreakSummary(
        currentStreak: 2,
        longestStreak: 5,
        practisedToday: true,
        recentDays: <DayPractice>[d1, d2],
      );
      final b = StreakSummary(
        currentStreak: 2,
        longestStreak: 5,
        practisedToday: true,
        recentDays: <DayPractice>[d1, d2],
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });
  });
}
