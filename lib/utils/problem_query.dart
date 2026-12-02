import '../models/problem.dart';
import '../models/problem_filter.dart';

/// Applies search, filter criteria, and sort order to a list of problems.
abstract final class ProblemQuery {
  static List<Problem> filter(
    Iterable<Problem> problems,
    ProblemFilter criteria,
  ) {
    final query = criteria.searchQuery.trim().toLowerCase();
    final topic = criteria.topic?.trim().toLowerCase();
    final platform = criteria.platform?.trim().toLowerCase();
    final language = criteria.language?.trim().toLowerCase();
    final difficulty = criteria.difficulty;

    return problems.where((problem) {
      if (query.isNotEmpty &&
          !problem.title.toLowerCase().contains(query)) {
        return false;
      }
      if (topic != null &&
          topic.isNotEmpty &&
          problem.topic.trim().toLowerCase() != topic) {
        return false;
      }
      if (difficulty != null && problem.difficulty != difficulty) {
        return false;
      }
      if (platform != null &&
          platform.isNotEmpty &&
          problem.platform.trim().toLowerCase() != platform) {
        return false;
      }
      if (language != null &&
          language.isNotEmpty &&
          problem.language.trim().toLowerCase() != language) {
        return false;
      }
      return true;
    }).toList();
  }

  static List<Problem> sort(
    Iterable<Problem> problems,
    ProblemSortBy sortBy,
  ) {
    final result = problems.toList();
    result.sort((a, b) {
      final primary = switch (sortBy) {
        ProblemSortBy.dateNewest => b.solvedAt.compareTo(a.solvedAt),
        ProblemSortBy.dateOldest => a.solvedAt.compareTo(b.solvedAt),
        ProblemSortBy.difficultyDesc =>
          b.difficulty.rank.compareTo(a.difficulty.rank),
        ProblemSortBy.difficultyAsc =>
          a.difficulty.rank.compareTo(b.difficulty.rank),
        ProblemSortBy.timeDesc => b.timeMinutes.compareTo(a.timeMinutes),
        ProblemSortBy.timeAsc => _compareTimeAsc(a.timeMinutes, b.timeMinutes),
      };
      if (primary != 0) return primary;
      return b.solvedAt.compareTo(a.solvedAt);
    });
    return result;
  }

  static List<Problem> apply(
    Iterable<Problem> problems,
    ProblemFilter criteria,
  ) {
    return sort(filter(problems, criteria), criteria.sortBy);
  }

  static int _compareTimeAsc(int a, int b) {
    if (a == 0 && b == 0) return 0;
    if (a == 0) return 1;
    if (b == 0) return -1;
    return a.compareTo(b);
  }
}
