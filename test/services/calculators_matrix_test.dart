import 'package:codelog/models/models.dart';
import 'package:codelog/services/services.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
