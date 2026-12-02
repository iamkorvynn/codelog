import 'package:codelog/models/difficulty.dart';
import 'package:codelog/models/problem.dart';
import 'package:codelog/models/problem_filter.dart';
import 'package:codelog/utils/problem_query.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final baseTime = DateTime(2026, 12, 2, 12, 0);
  final sampleProblems = <Problem>[
    Problem(
      id: 1,
      title: 'Two Sum',
      platform: 'LeetCode',
      topic: 'Hashing',
      difficulty: Difficulty.easy,
      language: 'Python',
      timeMinutes: 12,
      solvedAt: baseTime.subtract(const Duration(days: 2)),
    ),
    Problem(
      id: 2,
      title: 'Longest Increasing Subsequence',
      platform: 'Codeforces',
      topic: 'Dynamic Programming',
      difficulty: Difficulty.medium,
      language: 'C++',
      timeMinutes: 45,
      solvedAt: baseTime.subtract(const Duration(days: 1)),
    ),
    Problem(
      id: 3,
      title: 'Word Ladder II',
      platform: 'LeetCode',
      topic: 'Graphs',
      difficulty: Difficulty.hard,
      language: 'Python',
      timeMinutes: 0,
      solvedAt: baseTime,
    ),
  ];

  group('ProblemQuery.filter', () {
    test('filters by case-insensitive title substring', () {
      const filter = ProblemFilter(searchQuery: 'ladder');
      final result = ProblemQuery.filter(sampleProblems, filter);
      expect(result.map((p) => p.id), <int?>[3]);
    });

    test('filters by topic, difficulty, platform, and language combined', () {
      const filter = ProblemFilter(
        topic: 'Hashing',
        difficulty: Difficulty.easy,
        platform: 'leetcode',
        language: 'python',
      );
      final result = ProblemQuery.filter(sampleProblems, filter);
      expect(result.map((p) => p.id), <int?>[1]);
    });

    test('returns empty list when criteria exclude all problems', () {
      const filter = ProblemFilter(
        platform: 'Codeforces',
        difficulty: Difficulty.easy,
      );
      expect(ProblemQuery.filter(sampleProblems, filter), isEmpty);
    });
  });

  group('ProblemQuery.sort & apply', () {
    test('sorts by dateNewest and dateOldest', () {
      expect(
        ProblemQuery.sort(sampleProblems, ProblemSortBy.dateNewest)
            .map((p) => p.id),
        <int?>[3, 2, 1],
      );
      expect(
        ProblemQuery.sort(sampleProblems, ProblemSortBy.dateOldest)
            .map((p) => p.id),
        <int?>[1, 2, 3],
      );
    });

    test('sorts by difficultyDesc and difficultyAsc', () {
      expect(
        ProblemQuery.sort(sampleProblems, ProblemSortBy.difficultyDesc)
            .map((p) => p.id),
        <int?>[3, 2, 1],
      );
      expect(
        ProblemQuery.sort(sampleProblems, ProblemSortBy.difficultyAsc)
            .map((p) => p.id),
        <int?>[1, 2, 3],
      );
    });

    test('sorts by timeDesc and puts untimed (0m) last in timeAsc', () {
      expect(
        ProblemQuery.sort(sampleProblems, ProblemSortBy.timeDesc)
            .map((p) => p.id),
        <int?>[2, 1, 3],
      );
      expect(
        ProblemQuery.sort(sampleProblems, ProblemSortBy.timeAsc)
            .map((p) => p.id),
        <int?>[1, 2, 3],
      );
    });

    test('apply combines filter and sort cleanly', () {
      const criteria = ProblemFilter(
        platform: 'LeetCode',
        sortBy: ProblemSortBy.difficultyAsc,
      );
      final result = ProblemQuery.apply(sampleProblems, criteria);
      expect(result.map((p) => p.id), <int?>[1, 3]);
    });
  });
}
