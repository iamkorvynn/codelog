/// Helpers for local calendar day calculations without DST drift.
abstract final class CodeLogDateUtils {
  /// Returns midnight in the local timezone for [dateTime].
  static DateTime startOfLocalDay(DateTime dateTime) {
    final local = dateTime.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  /// Returns true when [a] and [b] fall on the same local calendar day.
  static bool isSameLocalDay(DateTime a, DateTime b) {
    final la = a.toLocal();
    final lb = b.toLocal();
    return la.year == lb.year && la.month == lb.month && la.day == lb.day;
  }

  /// Subtracts [days] local calendar days safely across DST boundaries.
  static DateTime subtractLocalDays(DateTime dateTime, int days) {
    final start = startOfLocalDay(dateTime);
    return DateTime(start.year, start.month, start.day - days);
  }

  /// Whole calendar day difference between [from] and [to] in local time.
  static int calendarDaysBetween(DateTime from, DateTime to) {
    final utcFrom = DateTime.utc(
      from.toLocal().year,
      from.toLocal().month,
      from.toLocal().day,
    );
    final utcTo = DateTime.utc(
      to.toLocal().year,
      to.toLocal().month,
      to.toLocal().day,
    );
    return utcTo.difference(utcFrom).inDays;
  }

  /// Generates [dayCount] consecutive local calendar days ending on [anchor].
  static List<DateTime> recentLocalDays({
    required DateTime anchor,
    required int dayCount,
  }) {
    if (dayCount <= 0) return const <DateTime>[];
    final today = startOfLocalDay(anchor);
    return List<DateTime>.generate(
      dayCount,
      (index) => subtractLocalDays(today, dayCount - 1 - index),
    );
  }
}
