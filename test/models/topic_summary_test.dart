import 'package:codelog/models/topic_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TopicSummary', () {
    test('reports isUntouched when totalSolved is zero', () {
      const empty = TopicSummary(
        name: 'Graphs',
        isCustom: false,
        totalSolved: 0,
        easyCount: 0,
        mediumCount: 0,
        hardCount: 0,
        totalMinutes: 0,
        shareOfTotal: 0.0,
      );

      expect(empty.isUntouched, isTrue);
    });

    test('supports equality and populated breakdown metrics', () {
      const a = TopicSummary(
        name: 'Segment Tree',
        isCustom: true,
        totalSolved: 4,
        easyCount: 1,
        mediumCount: 2,
        hardCount: 1,
        totalMinutes: 110,
        shareOfTotal: 0.4,
      );
      const b = TopicSummary(
        name: 'Segment Tree',
        isCustom: true,
        totalSolved: 4,
        easyCount: 1,
        mediumCount: 2,
        hardCount: 1,
        totalMinutes: 110,
        shareOfTotal: 0.4,
      );

      expect(a.isUntouched, isFalse);
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });
  });
}
