import 'package:codelog/utils/text_normalizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TextNormalizer', () {
    test('collapseWhitespace trims and collapses internal whitespace', () {
      expect(TextNormalizer.collapseWhitespace('  Two   Sum  '), 'Two Sum');
      expect(TextNormalizer.collapseWhitespace('   '), '');
    });

    test('mergeDistinct deduplicates case-insensitively and ignores blanks', () {
      final merged = TextNormalizer.mergeDistinct(
        <String>['Arrays', 'Graphs', '  '],
        <String>['arrays', 'Segment   Tree', 'GRAPHS', 'Trie'],
      );

      expect(merged, <String>['Arrays', 'Graphs', 'Segment Tree', 'Trie']);
    });
  });
}
