import 'package:codelog/constants/platforms.dart';
import 'package:codelog/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Problem Difficulty x Platform matrix', () {
    for (final difficulty in Difficulty.values) {
      for (final platform in BuiltInPlatforms.presets) {
        test('round-trips ${difficulty.label} on $platform via SQLite map', () {
          final original = Problem(
            id: 42,
            title: 'Sample ${difficulty.label} $platform',
            platform: platform,
            topic: 'Arrays',
            difficulty: difficulty,
            language: 'Python',
            timeMinutes: 20,
            solvedAt: DateTime.utc(2026, 12, 2, 10, 30).toLocal(),
            notes: 'Notes for $platform',
          );
          final restored = Problem.fromMap(original.toMap());
          expect(restored, equals(original));
        });
      }
    }
  });
}
