import 'package:codelog/utils/label_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LabelFormatter', () {
    test('pluralizes nouns cleanly for 0, 1, and multiple items', () {
      expect(LabelFormatter.countNoun(0, 'problem'), '0 problems');
      expect(LabelFormatter.countNoun(1, 'problem'), '1 problem');
      expect(LabelFormatter.countNoun(5, 'problem'), '5 problems');
      expect(LabelFormatter.countNoun(2, 'day', plural: 'days'), '2 days');
    });

    test('computes rounded percentages safely when total is zero', () {
      expect(LabelFormatter.percentage(0, 0), '0%');
      expect(LabelFormatter.percentage(3, 0), '0%');
      expect(LabelFormatter.percentage(1, 4), '25%');
      expect(LabelFormatter.percentage(2, 3), '67%');
    });
  });
}
