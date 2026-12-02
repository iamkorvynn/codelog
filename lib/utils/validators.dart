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
}
