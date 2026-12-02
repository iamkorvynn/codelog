import 'package:codelog/models/difficulty.dart';
import 'package:codelog/models/problem.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Problem', () {
    final solvedUtc = DateTime.utc(2026, 12, 2, 14, 30);

    Problem sampleProblem({int? id = 1, int timeMinutes = 25}) => Problem(
          id: id,
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Hashing',
          difficulty: Difficulty.easy,
          language: 'Python',
          timeMinutes: timeMinutes,
          solvedAt: solvedUtc.toLocal(),
          notes: 'Hash map single pass O(n)',
        );

    test('serializes solvedAt as UTC epoch millis and restores local time', () {
      final problem = sampleProblem();
      final map = problem.toMap();

      expect(map['id'], 1);
      expect(map['title'], 'Two Sum');
      expect(map['platform'], 'LeetCode');
      expect(map['topic'], 'Hashing');
      expect(map['difficulty'], 'easy');
      expect(map['language'], 'Python');
      expect(map['time_minutes'], 25);
      expect(map['solved_at'], solvedUtc.millisecondsSinceEpoch);
      expect(map['notes'], 'Hash map single pass O(n)');

      final restored = Problem.fromMap(map);
      expect(restored.solvedAt.isUtc, isFalse);
      expect(
        restored.solvedAt.toUtc().millisecondsSinceEpoch,
        solvedUtc.millisecondsSinceEpoch,
      );
      expect(restored, equals(problem));
    });

    test('omits id from map when null', () {
      final problem = sampleProblem(id: null);
      final map = problem.toMap();
      expect(map.containsKey('id'), isFalse);
    });

    test('trims string fields in toMap', () {
      final problem = Problem(
        title: '  Binary Search  ',
        platform: ' LeetCode ',
        topic: ' Binary Search ',
        difficulty: Difficulty.easy,
        language: ' Dart ',
        timeMinutes: 10,
        solvedAt: solvedUtc,
        notes: '  mid = lo + (hi - lo) ~/ 2  ',
      );
      final map = problem.toMap();
      expect(map['title'], 'Binary Search');
      expect(map['platform'], 'LeetCode');
      expect(map['topic'], 'Binary Search');
      expect(map['language'], 'Dart');
      expect(map['notes'], 'mid = lo + (hi - lo) ~/ 2');
    });

    test('hasTimeRecorded returns false for 0 minutes and true for positive', () {
      expect(sampleProblem(timeMinutes: 0).hasTimeRecorded, isFalse);
      expect(sampleProblem(timeMinutes: 1).hasTimeRecorded, isTrue);
    });

    test('throws assertion error when timeMinutes is negative', () {
      expect(
        () => Problem(
          title: 'Invalid',
          platform: 'LeetCode',
          topic: 'Arrays',
          difficulty: Difficulty.easy,
          language: 'Python',
          timeMinutes: -5,
          solvedAt: solvedUtc,
        ),
        throwsAssertionError,
      );
    });

    test('copyWith updates fields and clearId sets id to null', () {
      final original = sampleProblem(id: 7);
      final updated = original.copyWith(
        clearId: true,
        difficulty: Difficulty.medium,
        timeMinutes: 40,
      );

      expect(updated.id, isNull);
      expect(updated.difficulty, Difficulty.medium);
      expect(updated.timeMinutes, 40);
      expect(updated.title, original.title);
    });
  });
}
