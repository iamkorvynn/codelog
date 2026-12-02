import 'package:codelog/constants/platforms.dart';
import 'package:codelog/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Problem Difficulty x Platform matrix', () {
    for (final difficulty in Difficulty.values) {
      for (final platform in BuiltInPlatforms.presets) {
        test('round-trips ${difficulty.label} on $platform via SQLite map', () {
          final original = Problem(
            id: 42,
            title: 'Sample ${difficulty.label} $platform',
            platform: platform,
            topic: 'Arrays',
            difficulty: difficulty,
            language: 'Python',
            timeMinutes: 20,
            solvedAt: DateTime.utc(2026, 12, 2, 10, 30).toLocal(),
            notes: 'Notes for $platform',
          );
          final restored = Problem.fromMap(original.toMap());
          expect(restored, equals(original));
        });
      }
    }
  });

  group('AppSettings reminder time formatting matrix', () {
    final timeCases = <(int, int, String)>[
      (0, 0, '00:00'),
      (0, 5, '00:05'),
      (6, 30, '06:30'),
      (9, 9, '09:09'),
      (12, 0, '12:00'),
      (15, 45, '15:45'),
      (19, 1, '19:01'),
      (23, 59, '23:59'),
    ];
    for (final (hour, minute, expected) in timeCases) {
      test('formats ($hour, $minute) as $expected', () {
        final s = AppSettings(reminderHour: hour, reminderMinute: minute);
        expect(s.formattedReminderTime, expected);
      });
    }
  });

  group('DailyGoalProgress matrix', () {
    for (var goal = 1; goal <= 4; goal++) {
      for (var solved = 0; solved <= 3; solved++) {
        test('computes goal=$goal solved=$solved state accurately', () {
          final p = DailyGoalProgress(solvedToday: solved, goal: goal);
          expect(p.isGoalReached, solved >= goal);
          expect(p.remaining, solved >= goal ? 0 : goal - solved);
          expect(p.fraction >= 0.0 && p.fraction <= 1.0, isTrue);
        });
      }
    }
  });
}
