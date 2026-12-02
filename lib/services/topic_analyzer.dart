import '../constants/topics.dart';
import '../models/difficulty.dart';
import '../models/problem.dart';
import '../models/topic_summary.dart';
import '../utils/text_normalizer.dart';

/// Computes per-topic practice breakdowns and weakest-topic recommendations.
abstract final class TopicAnalyzer {
  static List<TopicSummary> summarize(
    Iterable<Problem> problems, {
    Iterable<String> customTopics = const <String>[],
  }) {
    final problemList = problems.toList();
    final totalProblems = problemList.length;

    final allNames = TextNormalizer.mergeDistinct(
      BuiltInTopics.all,
      <String>[
        ...customTopics,
        ...problemList.map((p) => p.topic),
      ],
    );

    final byKey = <String, _TopicAccumulator>{
      for (final name in allNames)
        name.toLowerCase(): _TopicAccumulator(
          name: name,
          isCustom: !BuiltInTopics.isBuiltIn(name),
        ),
    };

    for (final problem in problemList) {
      final cleaned = TextNormalizer.collapseWhitespace(problem.topic);
      if (cleaned.isEmpty) continue;
      final key = cleaned.toLowerCase();
      final acc = byKey.putIfAbsent(
        key,
        () => _TopicAccumulator(
          name: cleaned,
          isCustom: !BuiltInTopics.isBuiltIn(cleaned),
        ),
      );
      acc.totalSolved++;
      acc.totalMinutes += problem.timeMinutes;
      switch (problem.difficulty) {
        case Difficulty.easy:
          acc.easyCount++;
        case Difficulty.medium:
          acc.mediumCount++;
        case Difficulty.hard:
          acc.hardCount++;
      }
    }

    return byKey.values
        .map(
          (acc) => TopicSummary(
            name: acc.name,
            isCustom: acc.isCustom,
            totalSolved: acc.totalSolved,
            easyCount: acc.easyCount,
            mediumCount: acc.mediumCount,
            hardCount: acc.hardCount,
            totalMinutes: acc.totalMinutes,
            shareOfTotal:
                totalProblems == 0 ? 0.0 : acc.totalSolved / totalProblems,
          ),
        )
        .toList();
  }

  /// Returns up to [limit] weakest topics (fewest solved, then lowest time).
  /// Returns an empty list if [totalSolvedAcrossAll] is zero? No — if caller
  /// wants recommendations even at 0 or only when problems exist, we provide
  /// deterministic ordering and let UI decide whether to highlight when > 0.
  static List<TopicSummary> weakestTopics(
    List<TopicSummary> summaries, {
    int limit = 3,
  }) {
    if (summaries.isEmpty || limit <= 0) return const <TopicSummary>[];
    final sorted = summaries.toList()
      ..sort((a, b) {
        final byCount = a.totalSolved.compareTo(b.totalSolved);
        if (byCount != 0) return byCount;
        final byTime = a.totalMinutes.compareTo(b.totalMinutes);
        if (byTime != 0) return byTime;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    return sorted.take(limit).toList();
  }
}

class _TopicAccumulator {
  _TopicAccumulator({required this.name, required this.isCustom});

  final String name;
  final bool isCustom;
  int totalSolved = 0;
  int easyCount = 0;
  int mediumCount = 0;
  int hardCount = 0;
  int totalMinutes = 0;
}
