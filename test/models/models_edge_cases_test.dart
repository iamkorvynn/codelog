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
}
