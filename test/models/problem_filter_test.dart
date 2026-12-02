import 'package:codelog/models/difficulty.dart';
import 'package:codelog/models/problem_filter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProblemSortBy', () {
    test('defines all 6 sort modes with readable labels', () {
      expect(ProblemSortBy.values.length, 6);
      expect(ProblemSortBy.dateNewest.label, 'Newest first');
      expect(ProblemSortBy.timeAsc.label, 'Shortest time');
    });
  });

  group('ProblemFilter', () {
    test('defaults to empty query, no criteria, and newest-first sort', () {
      const filter = ProblemFilter();
      expect(filter.searchQuery, '');
      expect(filter.hasActiveFilters, isFalse);
      expect(filter.activeFilterCount, 0);
      expect(filter.sortBy, ProblemSortBy.dateNewest);
    });

    test('counts active filter criteria excluding search query', () {
      const filter = ProblemFilter(
        searchQuery: 'two sum',
        topic: 'Arrays',
        difficulty: Difficulty.easy,
        platform: 'LeetCode',
        language: 'Python',
      );
      expect(filter.hasActiveFilters, isTrue);
      expect(filter.activeFilterCount, 4);
    });

    test('copyWith clears individual fields when clear flags are set', () {
      const filter = ProblemFilter(
        searchQuery: 'dp',
        topic: 'Dynamic Programming',
        difficulty: Difficulty.hard,
        platform: 'Codeforces',
        language: 'C++',
        sortBy: ProblemSortBy.timeDesc,
      );

      final cleared = filter.copyWith(
        clearTopic: true,
        clearDifficulty: true,
        clearPlatform: true,
        clearLanguage: true,
      );

      expect(cleared.searchQuery, 'dp');
      expect(cleared.topic, isNull);
      expect(cleared.difficulty, isNull);
      expect(cleared.platform, isNull);
      expect(cleared.language, isNull);
      expect(cleared.sortBy, ProblemSortBy.timeDesc);
    });

    test('clearCriteriaOnly preserves searchQuery and sortBy', () {
      const filter = ProblemFilter(
        searchQuery: 'tree',
        topic: 'Trees',
        difficulty: Difficulty.medium,
        sortBy: ProblemSortBy.difficultyAsc,
      );

      final updated = filter.clearCriteriaOnly();
      expect(updated.searchQuery, 'tree');
      expect(updated.topic, isNull);
      expect(updated.difficulty, isNull);
      expect(updated.sortBy, ProblemSortBy.difficultyAsc);
    });

    test('clearAll resets query and criteria while preserving sortBy', () {
      const filter = ProblemFilter(
        searchQuery: 'graph',
        topic: 'Graphs',
        sortBy: ProblemSortBy.dateOldest,
      );

      final cleared = filter.clearAll();
      expect(cleared.searchQuery, '');
      expect(cleared.hasActiveFilters, isFalse);
      expect(cleared.sortBy, ProblemSortBy.dateOldest);
    });

    test('supports value equality and hashCode', () {
      const a = ProblemFilter(topic: 'Arrays', difficulty: Difficulty.easy);
      const b = ProblemFilter(topic: 'Arrays', difficulty: Difficulty.easy);
      const c = ProblemFilter(topic: 'Strings', difficulty: Difficulty.easy);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });
  });
}
