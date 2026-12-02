import 'package:codelog/models/models.dart';
import 'package:codelog/utils/utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CodeLogDateUtils edge cases', () {
    test('handles leap year Feb 29 subtraction and calendar difference', () {
      final mar1 = DateTime(2024, 3, 1, 10, 0);
      expect(
        CodeLogDateUtils.subtractLocalDays(mar1, 1),
        DateTime(2024, 2, 29),
      );
      expect(
        CodeLogDateUtils.calendarDaysBetween(DateTime(2024, 2, 28), mar1),
        2,
      );
    });

    test('handles non-leap year Feb 28 to Mar 1 difference', () {
      final mar1 = DateTime(2026, 3, 1, 10, 0);
      expect(
        CodeLogDateUtils.subtractLocalDays(mar1, 1),
        DateTime(2026, 2, 28),
      );
      expect(
        CodeLogDateUtils.calendarDaysBetween(DateTime(2026, 2, 28), mar1),
        1,
      );
    });

    test('recentLocalDays handles negative count and 30-day window across month', () {
      expect(
        CodeLogDateUtils.recentLocalDays(
          anchor: DateTime(2026, 12, 2),
          dayCount: -5,
        ),
        isEmpty,
      );
      final days30 = CodeLogDateUtils.recentLocalDays(
        anchor: DateTime(2026, 12, 2),
        dayCount: 30,
      );
      expect(days30.length, 30);
      expect(days30.first, DateTime(2026, 11, 3));
      expect(days30.last, DateTime(2026, 12, 2));
    });

    test('isSameLocalDay compares UTC timestamp with matching local day', () {
      final local = DateTime(2026, 12, 2, 23, 0);
      final sameUtc = local.toUtc();
      expect(CodeLogDateUtils.isSameLocalDay(local, sameUtc), isTrue);
    });
  });

  group('DurationFormatter edge cases', () {
    final cases = <int, String>{
      0: '0m',
      1: '1m',
      59: '59m',
      60: '1h',
      61: '1h 1m',
      125: '2h 5m',
      1440: '24h',
    };
    for (final entry in cases.entries) {
      test('formats ${entry.key} minutes as "${entry.value}"', () {
        expect(DurationFormatter.formatMinutes(entry.key), entry.value);
      });
    }

    test('formatAverageMinutes handles boundary around 60 minutes', () {
      expect(DurationFormatter.formatAverageMinutes(59.9), '59.9m');
      expect(DurationFormatter.formatAverageMinutes(60.0), '1h');
      expect(DurationFormatter.formatAverageMinutes(-2.0), '—');
    });
  });

  group('CodeLogValidators boundary cases', () {
    test('accepts problem title of length 1 and 160', () {
      expect(CodeLogValidators.problemTitle('A'), isNull);
      expect(CodeLogValidators.problemTitle('x' * 160), isNull);
      expect(CodeLogValidators.problemTitle('x' * 161), isNotNull);
    });

    test('accepts custom topic of length 1 and 48', () {
      expect(CodeLogValidators.customTopicName('DP'), isNull);
      expect(CodeLogValidators.customTopicName('t' * 48), isNull);
      expect(CodeLogValidators.customTopicName('t' * 49), isNotNull);
    });

    test('optionalPositiveMinutes rejects decimals and accepts 1 and 1440', () {
      expect(CodeLogValidators.optionalPositiveMinutes('12.5'), isNotNull);
      expect(CodeLogValidators.optionalPositiveMinutes('1'), isNull);
      expect(CodeLogValidators.optionalPositiveMinutes('1440'), isNull);
      expect(CodeLogValidators.optionalPositiveMinutes('1441'), isNotNull);
    });

    test('dailyGoal accepts 1 and 50 and rejects 0, -1, 51', () {
      expect(CodeLogValidators.dailyGoal('1'), isNull);
      expect(CodeLogValidators.dailyGoal('50'), isNull);
      expect(CodeLogValidators.dailyGoal('0'), isNotNull);
      expect(CodeLogValidators.dailyGoal('-1'), isNotNull);
      expect(CodeLogValidators.dailyGoal('51'), isNotNull);
    });
  });

  group('ProblemQuery edge cases', () {
    final items = <Problem>[
      Problem(
        id: 1,
        title: 'Alpha',
        platform: 'LeetCode',
        topic: 'Arrays',
        difficulty: Difficulty.easy,
        language: 'Python',
        timeMinutes: 0,
        solvedAt: DateTime(2026, 12, 1, 9, 0),
      ),
      Problem(
        id: 2,
        title: 'Beta',
        platform: 'LeetCode',
        topic: 'Arrays',
        difficulty: Difficulty.easy,
        language: 'Python',
        timeMinutes: 0,
        solvedAt: DateTime(2026, 12, 2, 9, 0),
      ),
      Problem(
        id: 3,
        title: 'Gamma',
        platform: 'Codeforces',
        topic: 'Graphs',
        difficulty: Difficulty.hard,
        language: 'C++',
        timeMinutes: 20,
        solvedAt: DateTime(2026, 12, 2, 12, 0),
      ),
    ];

    test('tie-breaks equal difficulty and equal 0m time by newest date first', () {
      final byDiffAsc = ProblemQuery.sort(items, ProblemSortBy.difficultyAsc);
      expect(byDiffAsc.map((p) => p.id), <int?>[2, 1, 3]);

      final byTimeAsc = ProblemQuery.sort(items, ProblemSortBy.timeAsc);
      expect(byTimeAsc.map((p) => p.id), <int?>[3, 2, 1]);
    });

    test('search ignores leading and trailing whitespace', () {
      final found = ProblemQuery.filter(
        items,
        const ProblemFilter(searchQuery: '  beta  '),
      );
      expect(found.map((p) => p.id), <int?>[2]);
    });
  });

  group('TextNormalizer & LabelFormatter edge cases', () {
    test('collapseWhitespace handles tabs and newlines', () {
      expect(
        TextNormalizer.collapseWhitespace('\tSliding\n\n  Window\t'),
        'Sliding Window',
      );
    });

    test('mergeDistinct preserves first-seen casing across iterables', () {
      final result = TextNormalizer.mergeDistinct(
        <String>['Two Pointers', 'Math'],
        <String>['two pointers', 'MATH', 'Custom Topic'],
      );
      expect(result, <String>['Two Pointers', 'Math', 'Custom Topic']);
    });

    test('LabelFormatter handles custom irregular plurals and 100% cap', () {
      expect(LabelFormatter.countNoun(1, 'entry', plural: 'entries'), '1 entry');
      expect(LabelFormatter.countNoun(3, 'entry', plural: 'entries'), '3 entries');
      expect(LabelFormatter.percentage(4, 4), '100%');
      expect(LabelFormatter.percentage(-1, 4), '0%');
    });
  });
}
