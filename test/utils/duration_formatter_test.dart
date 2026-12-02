import 'package:codelog/utils/duration_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DurationFormatter', () {
    test('formats zero and negative minutes using zeroLabel', () {
      expect(DurationFormatter.formatMinutes(0), '0m');
      expect(DurationFormatter.formatMinutes(0, zeroLabel: '—'), '—');
      expect(DurationFormatter.formatMinutes(-10, zeroLabel: 'Not set'), 'Not set');
    });

    test('formats minutes under an hour, exact hours, and hours+minutes', () {
      expect(DurationFormatter.formatMinutes(45), '45m');
      expect(DurationFormatter.formatMinutes(60), '1h');
      expect(DurationFormatter.formatMinutes(120), '2h');
      expect(DurationFormatter.formatMinutes(95), '1h 35m');
    });

    test('formats average minutes and handles null or zero', () {
      expect(DurationFormatter.formatAverageMinutes(null), '—');
      expect(DurationFormatter.formatAverageMinutes(0), '—');
      expect(DurationFormatter.formatAverageMinutes(24.36), '24.4m');
      expect(DurationFormatter.formatAverageMinutes(75.4), '1h 15m');
    });
  });
}
