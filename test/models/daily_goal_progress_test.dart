import 'package:codelog/models/daily_goal_progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DailyGoalProgress', () {
    test('computes remaining and fraction before goal is reached', () {
      const progress = DailyGoalProgress(solvedToday: 1, goal: 4);
      expect(progress.isGoalReached, isFalse);
      expect(progress.remaining, 3);
      expect(progress.fraction, closeTo(0.25, 0.001));
    });

    test('caps fraction at 1.0 and sets remaining to 0 when goal exceeded', () {
      const progress = DailyGoalProgress(solvedToday: 5, goal: 2);
      expect(progress.isGoalReached, isTrue);
      expect(progress.remaining, 0);
      expect(progress.fraction, 1.0);
    });

    test('supports equality and zero solvedToday', () {
      const a = DailyGoalProgress(solvedToday: 0, goal: 2);
      const b = DailyGoalProgress(solvedToday: 0, goal: 2);
      expect(a.isGoalReached, isFalse);
      expect(a.remaining, 2);
      expect(a.fraction, 0.0);
      expect(a, equals(b));
    });
  });
}
