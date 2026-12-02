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
}
