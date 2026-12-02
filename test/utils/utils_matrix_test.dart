import 'package:codelog/models/models.dart';
import 'package:codelog/utils/utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DateFormatters 12-month formatting matrix', () {
    const expectedMonths = <int, String>{
      1: 'Jan',
      2: 'Feb',
      3: 'Mar',
      4: 'Apr',
      5: 'May',
      6: 'Jun',
      7: 'Jul',
      8: 'Aug',
      9: 'Sep',
      10: 'Oct',
      11: 'Nov',
      12: 'Dec',
    };

    for (final entry in expectedMonths.entries) {
      test('formats month=${entry.key} as ${entry.value}', () {
        final dt = DateTime(2026, entry.key, 7, 14, 5);
        expect(DateFormatters.formatCompactDate(dt), '${entry.value} 7');
        expect(DateFormatters.formatShortDate(dt), '${entry.value} 7, 2026');
      });
    }
  });

  group('CodeLogDateUtils day offset matrix', () {
    final anchor = DateTime(2026, 12, 2, 16, 45);
    for (final offset in <int>[0, 1, 2, 7, 14, 28, 30, 60, 180, 365]) {
      test('subtractLocalDays and calendarDaysBetween agree for offset=$offset', () {
        final target = CodeLogDateUtils.subtractLocalDays(anchor, offset);
        expect(CodeLogDateUtils.calendarDaysBetween(target, anchor), offset);
        expect(CodeLogDateUtils.calendarDaysBetween(anchor, target), -offset);
      });
    }
  });

  group('DurationFormatter extended matrix', () {
    final cases = <(int, String)>[
      (5, '5m'),
      (15, '15m'),
      (30, '30m'),
      (45, '45m'),
      (60, '1h'),
      (75, '1h 15m'),
      (90, '1h 30m'),
      (120, '2h'),
      (150, '2h 30m'),
      (245, '4h 5m'),
    ];
    for (final (mins, label) in cases) {
      test('formats $mins mins as "$label"', () {
        expect(DurationFormatter.formatMinutes(mins), label);
      });
    }
  });

  group('CodeLogValidators invalid input matrix', () {
    for (final badTime in <String>['0', '-1', '-99', 'abc', '1.5', '15m', '1441']) {
      test('rejects invalid time "$badTime"', () {
        expect(CodeLogValidators.optionalPositiveMinutes(badTime), isNotNull);
        expect(CodeLogValidators.parseOptionalMinutes(badTime), 0);
      });
    }

    for (final badGoal in <String>['', ' ', '0', '-3', '51', 'abc']) {
      test('rejects invalid daily goal "$badGoal"', () {
        expect(CodeLogValidators.dailyGoal(badGoal), isNotNull);
      });
    }
  });

  group('ProblemQuery sort-order matrix', () {
    final dataset = <Problem>[
      Problem(
        id: 1,
        title: 'A',
        platform: 'LeetCode',
        topic: 'Arrays',
        difficulty: Difficulty.medium,
        language: 'Python',
        timeMinutes: 25,
        solvedAt: DateTime(2026, 12, 1),
      ),
      Problem(
        id: 2,
        title: 'B',
        platform: 'Codeforces',
        topic: 'Math',
        difficulty: Difficulty.hard,
        language: 'C++',
        timeMinutes: 10,
        solvedAt: DateTime(2026, 12, 2),
      ),
      Problem(
        id: 3,
        title: 'C',
        platform: 'HackerRank',
        topic: 'Strings',
        difficulty: Difficulty.easy,
        language: 'Dart',
        timeMinutes: 0,
        solvedAt: DateTime(2026, 11, 30),
      ),
    ];

    final expectedIds = <ProblemSortBy, List<int?>>{
      ProblemSortBy.dateNewest: <int?>[2, 1, 3],
      ProblemSortBy.dateOldest: <int?>[3, 1, 2],
      ProblemSortBy.difficultyDesc: <int?>[2, 1, 3],
      ProblemSortBy.difficultyAsc: <int?>[3, 1, 2],
      ProblemSortBy.timeDesc: <int?>[1, 2, 3],
      ProblemSortBy.timeAsc: <int?>[2, 1, 3],
    };

    for (final entry in expectedIds.entries) {
      test('sorts correctly for ${entry.key.name}', () {
        final sorted = ProblemQuery.sort(dataset, entry.key);
        expect(sorted.map((p) => p.id), entry.value);
      });
    }
  });
}
