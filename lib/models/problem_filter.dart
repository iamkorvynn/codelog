import 'difficulty.dart';

/// Sort options for the problems list.
enum ProblemSortBy {
  dateNewest(label: 'Newest first'),
  dateOldest(label: 'Oldest first'),
  difficultyDesc(label: 'Hardest first'),
  difficultyAsc(label: 'Easiest first'),
  timeDesc(label: 'Longest time'),
  timeAsc(label: 'Shortest time');

  const ProblemSortBy({required this.label});

  final String label;
}

/// Active search query, filter criteria, and sort order for problems.
class ProblemFilter {
  const ProblemFilter({
    this.searchQuery = '',
    this.topic,
    this.difficulty,
    this.platform,
    this.language,
    this.sortBy = ProblemSortBy.dateNewest,
  });

  final String searchQuery;
  final String? topic;
  final Difficulty? difficulty;
  final String? platform;
  final String? language;
  final ProblemSortBy sortBy;

  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      (topic != null && topic!.trim().isNotEmpty) ||
      difficulty != null ||
      (platform != null && platform!.trim().isNotEmpty) ||
      (language != null && language!.trim().isNotEmpty);

  int get activeFilterCount {
    var count = 0;
    if (topic != null && topic!.trim().isNotEmpty) count++;
    if (difficulty != null) count++;
    if (platform != null && platform!.trim().isNotEmpty) count++;
    if (language != null && language!.trim().isNotEmpty) count++;
    return count;
  }

  ProblemFilter copyWith({
    String? searchQuery,
    String? topic,
    bool clearTopic = false,
    Difficulty? difficulty,
    bool clearDifficulty = false,
    String? platform,
    bool clearPlatform = false,
    String? language,
    bool clearLanguage = false,
    ProblemSortBy? sortBy,
  }) {
    return ProblemFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      topic: clearTopic ? null : (topic ?? this.topic),
      difficulty: clearDifficulty ? null : (difficulty ?? this.difficulty),
      platform: clearPlatform ? null : (platform ?? this.platform),
      language: clearLanguage ? null : (language ?? this.language),
      sortBy: sortBy ?? this.sortBy,
    );
  }

  ProblemFilter clearCriteriaOnly() {
    return ProblemFilter(searchQuery: searchQuery, sortBy: sortBy);
  }

  ProblemFilter clearAll() {
    return ProblemFilter(sortBy: sortBy);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProblemFilter &&
        other.searchQuery == searchQuery &&
        other.topic == topic &&
        other.difficulty == difficulty &&
        other.platform == platform &&
        other.language == language &&
        other.sortBy == sortBy;
  }

  @override
  int get hashCode => Object.hash(
        searchQuery,
        topic,
        difficulty,
        platform,
        language,
        sortBy,
      );
}
