/// Text normalization and case-insensitive distinct list helpers.
abstract final class TextNormalizer {
  static String collapseWhitespace(String input) {
    return input.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Merges [base] and [extras] preserving first-seen casing and order,
  /// deduplicated case-insensitively.
  static List<String> mergeDistinct(
    Iterable<String> base, [
    Iterable<String> extras = const <String>[],
  ]) {
    final seen = <String>{};
    final result = <String>[];
    for (final raw in <String>[...base, ...extras]) {
      final cleaned = collapseWhitespace(raw);
      if (cleaned.isEmpty) continue;
      final key = cleaned.toLowerCase();
      if (seen.add(key)) {
        result.add(cleaned);
      }
    }
    return result;
  }
}
