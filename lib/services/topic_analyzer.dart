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
