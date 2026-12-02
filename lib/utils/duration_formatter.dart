/// Formats coding practice durations in minutes/hours.
abstract final class DurationFormatter {
  static String formatMinutes(int minutes, {String zeroLabel = '0m'}) {
    if (minutes <= 0) return zeroLabel;
    final hours = minutes ~/ 60;
    final remainder = minutes % 60;
    if (hours == 0) return '${remainder}m';
    if (remainder == 0) return '${hours}h';
    return '${hours}h ${remainder}m';
  }

  static String formatAverageMinutes(double? avgMinutes) {
    if (avgMinutes == null || avgMinutes <= 0) return '—';
    if (avgMinutes < 60) {
      return '${avgMinutes.toStringAsFixed(1)}m';
    }
    return formatMinutes(avgMinutes.round());
  }
}
