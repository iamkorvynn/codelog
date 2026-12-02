/// Persisted user preferences for daily goals and reminders.
class AppSettings {
  const AppSettings({
    this.dailyGoal = defaultDailyGoal,
    this.reminderEnabled = false,
    this.reminderHour = defaultReminderHour,
    this.reminderMinute = defaultReminderMinute,
  })  : assert(dailyGoal >= minDailyGoal && dailyGoal <= maxDailyGoal),
        assert(reminderHour >= 0 && reminderHour <= 23),
        assert(reminderMinute >= 0 && reminderMinute <= 59);

  static const int minDailyGoal = 1;
  static const int maxDailyGoal = 50;
  static const int defaultDailyGoal = 2;
  static const int defaultReminderHour = 20;
  static const int defaultReminderMinute = 0;

  final int dailyGoal;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;

  String get formattedReminderTime {
    final hh = reminderHour.toString().padLeft(2, '0');
    final mm = reminderMinute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  AppSettings copyWith({
    int? dailyGoal,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return AppSettings(
      dailyGoal: dailyGoal ?? this.dailyGoal,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettings &&
        other.dailyGoal == dailyGoal &&
        other.reminderEnabled == reminderEnabled &&
        other.reminderHour == reminderHour &&
        other.reminderMinute == reminderMinute;
  }

  @override
  int get hashCode =>
      Object.hash(dailyGoal, reminderEnabled, reminderHour, reminderMinute);
}
