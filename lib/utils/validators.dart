/// Form validation helpers for problem logging and settings.
abstract final class CodeLogValidators {
  static String? requiredText(String? value, {required String fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? problemTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Problem title is required';
    }
    if (trimmed.length > 160) {
      return 'Title must be 160 characters or fewer';
    }
    return null;
  }

  static String? customTopicName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Topic name is required';
    }
    if (trimmed.length > 48) {
      return 'Topic name must be 48 characters or fewer';
    }
    return null;
  }

  /// Validates optional time taken in minutes.
  /// Empty input is allowed and maps to 0 (no time recorded).
  /// Non-empty input must be a positive whole number of minutes.
  static String? optionalPositiveMinutes(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a whole number of minutes';
    }
    if (parsed <= 0) {
      return 'Time taken must be greater than 0 minutes';
    }
    if (parsed > 1440) {
      return 'Time taken must be 1440 minutes or fewer';
    }
    return null;
  }

  static int parseOptionalMinutes(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 0;
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed <= 0 || parsed > 1440) return 0;
    return parsed;
  }

  static String? dailyGoal(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Daily goal is required';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a whole number';
    }
    if (parsed < 1 || parsed > 50) {
      return 'Daily goal must be between 1 and 50';
    }
    return null;
  }
}
