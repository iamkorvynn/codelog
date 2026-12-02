import 'package:codelog/models/difficulty.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Difficulty', () {
    test('exposes expected labels, db values, and ascending ranks', () {
      expect(Difficulty.easy.label, 'Easy');
      expect(Difficulty.easy.dbValue, 'easy');
      expect(Difficulty.easy.rank, 1);

      expect(Difficulty.medium.label, 'Medium');
      expect(Difficulty.medium.dbValue, 'medium');
      expect(Difficulty.medium.rank, 2);

      expect(Difficulty.hard.label, 'Hard');
      expect(Difficulty.hard.dbValue, 'hard');
      expect(Difficulty.hard.rank, 3);
    });

    test('fromString parses valid values case-insensitively', () {
      expect(Difficulty.fromString('easy'), Difficulty.easy);
      expect(Difficulty.fromString('MEDIUM'), Difficulty.medium);
      expect(Difficulty.fromString(' Hard '), Difficulty.hard);
    });

    test('fromString throws ArgumentError for unknown values', () {
      expect(
        () => Difficulty.fromString('extreme'),
        throwsArgumentError,
      );
    });
  });
}
