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
}
