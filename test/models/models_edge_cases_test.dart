import 'package:codelog/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Problem edge cases', () {
    test('fromMap handles null notes and null time_minutes gracefully', () {
      final millis = DateTime.utc(2026, 12, 2, 10, 0).millisecondsSinceEpoch;
      final restored = Problem.fromMap(<String, Object?>{
        'id': 9,
        'title': 'Kth Largest',
        'platform': 'LeetCode',
        'topic': 'Arrays',
        'difficulty': 'medium',
        'language': 'Java',
        'time_minutes': null,
        'solved_at': millis,
        'notes': null,
      });

      expect(restored.id, 9);
      expect(restored.timeMinutes, 0);
      expect(restored.hasTimeRecorded, isFalse);
      expect(restored.notes, '');
    });

    test('equality compares solvedAt by UTC epoch millis regardless of local/utc flag', () {
      final utc = DateTime.utc(2026, 12, 2, 15, 45);
      final local = utc.toLocal();

      final a = Problem(
        id: 1,
        title: 'Median of Two Sorted Arrays',
        platform: 'LeetCode',
        topic: 'Binary Search',
        difficulty: Difficulty.hard,
        language: 'C++',
        timeMinutes: 55,
        solvedAt: utc,
      );
      final b = a.copyWith(solvedAt: local);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('copyWith updates every field independently', () {
      final base = Problem(
        id: 1,
        title: 'Old',
        platform: 'LeetCode',
        topic: 'Arrays',
        difficulty: Difficulty.easy,
        language: 'Python',
        timeMinutes: 10,
        solvedAt: DateTime(2026, 12, 1),
        notes: 'old',
      );

      expect(base.copyWith(id: 2).id, 2);
      expect(base.copyWith(title: 'New').title, 'New');
      expect(base.copyWith(platform: 'Codeforces').platform, 'Codeforces');
      expect(base.copyWith(topic: 'Graphs').topic, 'Graphs');
      expect(base.copyWith(difficulty: Difficulty.hard).difficulty, Difficulty.hard);
      expect(base.copyWith(language: 'Rust').language, 'Rust');
      expect(base.copyWith(timeMinutes: 30).timeMinutes, 30);
      expect(base.copyWith(notes: 'new').notes, 'new');
    });
  });

  group('ProblemFilter & AppSettings edge cases', () {
    test('hasActiveFilters detects whitespace-only query as inactive', () {
      const f = ProblemFilter(searchQuery: '   ');
      expect(f.hasActiveFilters, isFalse);
      expect(f.activeFilterCount, 0);
    });

    test('hasActiveFilters detects each single filter field independently', () {
      expect(const ProblemFilter(searchQuery: 'a').hasActiveFilters, isTrue);
      expect(const ProblemFilter(topic: 'Trees').hasActiveFilters, isTrue);
      expect(
        const ProblemFilter(difficulty: Difficulty.hard).hasActiveFilters,
        isTrue,
      );
      expect(
        const ProblemFilter(platform: 'Codeforces').hasActiveFilters,
        isTrue,
      );
      expect(const ProblemFilter(language: 'Rust').hasActiveFilters, isTrue);
    });

    test('activeFilterCount ignores blank topic/platform/language strings', () {
      const f = ProblemFilter(
        topic: '  ',
        platform: '',
        language: '   ',
      );
      expect(f.activeFilterCount, 0);
      expect(f.hasActiveFilters, isFalse);
    });

    test('AppSettings accepts boundary values 1, 50, 00:00, and 23:59', () {
      const min = AppSettings(
        dailyGoal: 1,
        reminderEnabled: true,
        reminderHour: 0,
        reminderMinute: 0,
      );
      const max = AppSettings(
        dailyGoal: 50,
        reminderEnabled: false,
        reminderHour: 23,
        reminderMinute: 59,
      );

      expect(min.formattedReminderTime, '00:00');
      expect(max.formattedReminderTime, '23:59');
      expect(min, isNot(equals(max)));
    });
  });

  group('DailyGoalProgress & Difficulty edge cases', () {
    for (var solved = 0; solved <= 5; solved++) {
      test('DailyGoalProgress computes remaining and fraction for $solved / 3', () {
        final p = DailyGoalProgress(solvedToday: solved, goal: 3);
        expect(p.isGoalReached, solved >= 3);
        expect(p.remaining, solved >= 3 ? 0 : 3 - solved);
        expect(p.fraction, closeTo((solved / 3).clamp(0.0, 1.0), 0.0001));
      });
    }

    test('Difficulty ranks strictly increase from easy to hard', () {
      expect(Difficulty.easy.rank < Difficulty.medium.rank, isTrue);
      expect(Difficulty.medium.rank < Difficulty.hard.rank, isTrue);
    });

    test('Difficulty.fromString rejects empty and partial values', () {
      expect(() => Difficulty.fromString(''), throwsArgumentError);
      expect(() => Difficulty.fromString('med'), throwsArgumentError);
    });
  });
}
