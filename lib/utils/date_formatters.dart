import 'package:intl/intl.dart';

/// Locale-aware formatting helpers using `intl` in local device time.
abstract final class DateFormatters {
  static final DateFormat _shortDate = DateFormat('MMM d, y');
  static final DateFormat _compactDate = DateFormat('MMM d');
  static final DateFormat _weekdayShort = DateFormat('E');
  static final DateFormat _fullDateTime = DateFormat('MMM d, y · HH:mm');

  static String formatShortDate(DateTime dateTime) {
    return _shortDate.format(dateTime.toLocal());
  }

  static String formatCompactDate(DateTime dateTime) {
    return _compactDate.format(dateTime.toLocal());
  }

  static String formatWeekdayShort(DateTime dateTime) {
    return _weekdayShort.format(dateTime.toLocal());
  }

  static String formatDateTime(DateTime dateTime) {
    return _fullDateTime.format(dateTime.toLocal());
  }

  static String formatTimeOfDay(int hour, int minute) {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
