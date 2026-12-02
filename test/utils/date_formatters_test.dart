import 'package:codelog/utils/date_formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DateFormatters', () {
    final sample = DateTime(2026, 12, 2, 9, 5);

    test('formats short, compact, weekday, and full date-time strings', () {
      expect(DateFormatters.formatShortDate(sample), 'Dec 2, 2026');
      expect(DateFormatters.formatCompactDate(sample), 'Dec 2');
      expect(DateFormatters.formatWeekdayShort(sample), 'Wed');
      expect(DateFormatters.formatDateTime(sample), 'Dec 2, 2026 · 09:05');
    });

    test('formats 24-hour time with leading zeros', () {
      expect(DateFormatters.formatTimeOfDay(0, 0), '00:00');
      expect(DateFormatters.formatTimeOfDay(8, 7), '08:07');
      expect(DateFormatters.formatTimeOfDay(21, 45), '21:45');
    });
  });
}
