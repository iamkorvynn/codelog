import 'difficulty.dart';

/// A solved coding practice problem logged by the user.
class Problem {
  const Problem({
    this.id,
    required this.title,
    required this.platform,
    required this.topic,
    required this.difficulty,
    required this.language,
    required this.timeMinutes,
    required this.solvedAt,
    this.notes = '',
  }) : assert(timeMinutes >= 0, 'timeMinutes cannot be negative');

  final int? id;
  final String title;
  final String platform;
  final String topic;
  final Difficulty difficulty;
  final String language;
  final int timeMinutes;
  final DateTime solvedAt;
  final String notes;

  bool get hasTimeRecorded => timeMinutes > 0;

  Problem copyWith({
    int? id,
    bool clearId = false,
    String? title,
    String? platform,
    String? topic,
    Difficulty? difficulty,
    String? language,
    int? timeMinutes,
    DateTime? solvedAt,
    String? notes,
  }) {
    return Problem(
      id: clearId ? null : (id ?? this.id),
      title: title ?? this.title,
      platform: platform ?? this.platform,
      topic: topic ?? this.topic,
      difficulty: difficulty ?? this.difficulty,
      language: language ?? this.language,
      timeMinutes: timeMinutes ?? this.timeMinutes,
      solvedAt: solvedAt ?? this.solvedAt,
      notes: notes ?? this.notes,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Problem &&
        other.id == id &&
        other.title == title &&
        other.platform == platform &&
        other.topic == topic &&
        other.difficulty == difficulty &&
        other.language == language &&
        other.timeMinutes == timeMinutes &&
        other.solvedAt.toUtc().millisecondsSinceEpoch ==
            solvedAt.toUtc().millisecondsSinceEpoch &&
        other.notes == notes;
  }

  @override
  int get hashCode => Object.hash(
        id,
        title,
        platform,
        topic,
        difficulty,
        language,
        timeMinutes,
        solvedAt.toUtc().millisecondsSinceEpoch,
        notes,
      );
}
