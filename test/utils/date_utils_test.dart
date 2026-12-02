import 'package:codelog/utils/date_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CodeLogDateUtils', () {
    test('startOfLocalDay strips hours, minutes, seconds, and millis', () {
      final dt = DateTime(2026, 12, 2, 18, 45, 30, 500);
      final normalized = CodeLogDateUtils.startOfLocalDay(dt);
      expect(normalized, DateTime(2026, 12, 2));
      expect(normalized.isUtc, isFalse);
    });

    test('isSameLocalDay compares calendar date ignoring time of day', () {
      final morning = DateTime(2026, 12, 2, 0, 1);
      final night = DateTime(2026, 12, 2, 23, 59);
      final nextDay = DateTime(2026, 12, 3, 0, 0);

      expect(CodeLogDateUtils.isSameLocalDay(morning, night), isTrue);
      expect(CodeLogDateUtils.isSameLocalDay(night, nextDay), isFalse);
    });

    test('subtractLocalDays rolls across month and year boundaries', () {
      final dec2 = DateTime(2026, 12, 2, 15, 0);
      expect(
        CodeLogDateUtils.subtractLocalDays(dec2, 2),
        DateTime(2026, 11, 30),
      );

      final jan1 = DateTime(2026, 1, 1, 9, 0);
      expect(
        CodeLogDateUtils.subtractLocalDays(jan1, 1),
        DateTime(2025, 12, 31),
      );
    });

    test('calendarDaysBetween calculates exact day offsets', () {
      final from = DateTime(2026, 11, 28, 22, 0);
      final to = DateTime(2026, 12, 2, 6, 0);
      expect(CodeLogDateUtils.calendarDaysBetween(from, to), 4);
      expect(CodeLogDateUtils.calendarDaysBetween(to, from), -4);
      expect(CodeLogDateUtils.calendarDaysBetween(to, to), 0);
    });

    test('recentLocalDays returns ascending days ending at anchor', () {
      final anchor = DateTime(2026, 12, 2, 20, 0);
      final days = CodeLogDateUtils.recentLocalDays(
        anchor: anchor,
        dayCount: 7,
      );

      expect(days.length, 7);
      expect(days.first, DateTime(2026, 11, 26));
      expect(days.last, DateTime(2026, 12, 2));
      expect(
        CodeLogDateUtils.recentLocalDays(anchor: anchor, dayCount: 0),
        isEmpty,
      );
    });
  });
}
