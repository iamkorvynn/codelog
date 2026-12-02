import 'package:codelog/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CodeLogValidators', () {
    test('requiredText rejects null, empty, and whitespace', () {
      expect(
        CodeLogValidators.requiredText(null, fieldName: 'Platform'),
        'Platform is required',
      );
      expect(
        CodeLogValidators.requiredText('   ', fieldName: 'Language'),
        'Language is required',
      );
      expect(
        CodeLogValidators.requiredText('Python', fieldName: 'Language'),
        isNull,
      );
    });

    test('problemTitle validates empty and max length', () {
      expect(CodeLogValidators.problemTitle(''), 'Problem title is required');
      expect(
        CodeLogValidators.problemTitle('a' * 161),
        'Title must be 160 characters or fewer',
      );
      expect(CodeLogValidators.problemTitle('LRU Cache'), isNull);
    });

    test('customTopicName validates empty and max length', () {
      expect(CodeLogValidators.customTopicName(' '), 'Topic name is required');
      expect(
        CodeLogValidators.customTopicName('t' * 49),
        'Topic name must be 48 characters or fewer',
      );
      expect(CodeLogValidators.customTopicName('Segment Tree'), isNull);
    });

    test('optionalPositiveMinutes allows empty and rejects non-positive', () {
      expect(CodeLogValidators.optionalPositiveMinutes(null), isNull);
      expect(CodeLogValidators.optionalPositiveMinutes('  '), isNull);
      expect(
        CodeLogValidators.optionalPositiveMinutes('0'),
        'Time taken must be greater than 0 minutes',
      );
      expect(
        CodeLogValidators.optionalPositiveMinutes('-3'),
        'Time taken must be greater than 0 minutes',
      );
      expect(
        CodeLogValidators.optionalPositiveMinutes('abc'),
        'Enter a whole number of minutes',
      );
      expect(
        CodeLogValidators.optionalPositiveMinutes('1441'),
        'Time taken must be 1440 minutes or fewer',
      );
      expect(CodeLogValidators.optionalPositiveMinutes('25'), isNull);
    });

    test('parseOptionalMinutes maps empty or invalid to 0', () {
      expect(CodeLogValidators.parseOptionalMinutes(''), 0);
      expect(CodeLogValidators.parseOptionalMinutes('  '), 0);
      expect(CodeLogValidators.parseOptionalMinutes('0'), 0);
      expect(CodeLogValidators.parseOptionalMinutes('-2'), 0);
      expect(CodeLogValidators.parseOptionalMinutes('42'), 42);
    });

    test('dailyGoal validates range 1..50', () {
      expect(CodeLogValidators.dailyGoal(''), 'Daily goal is required');
      expect(CodeLogValidators.dailyGoal('x'), 'Enter a whole number');
      expect(
        CodeLogValidators.dailyGoal('0'),
        'Daily goal must be between 1 and 50',
      );
      expect(
        CodeLogValidators.dailyGoal('51'),
        'Daily goal must be between 1 and 50',
      );
      expect(CodeLogValidators.dailyGoal('3'), isNull);
    });
  });
}
