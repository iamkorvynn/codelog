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
}
