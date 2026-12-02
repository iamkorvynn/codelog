/// Pluralization and display label formatting helpers.
abstract final class LabelFormatter {
  static String countNoun(int count, String singular, {String? plural}) {
    final p = plural ?? '${singular}s';
    return '$count ${count == 1 ? singular : p}';
  }

  static String percentage(int part, int total) {
    if (total <= 0 || part <= 0) return '0%';
    final pct = (part / total) * 100;
    return '${pct.round()}%';
  }
}
