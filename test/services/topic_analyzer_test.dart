import 'package:codelog/models/difficulty.dart';
import 'package:codelog/models/problem.dart';
import 'package:codelog/services/topic_analyzer.dart';
import 'package:flutter_test/flutter_test.dart';

Problem _makeProblem({
  required String topic,
  Difficulty difficulty = Difficulty.easy,
  int timeMinutes = 15,
}) {
  return Problem(
    title: 'Problem $topic',
    platform: 'LeetCode',
    topic: topic,
    difficulty: difficulty,
    language: 'Python',
    timeMinutes: timeMinutes,
    solvedAt: DateTime(2026, 12, 2),
  );
}

void main() {
  group('TopicAnalyzer.summarize', () {
    test('returns all 15 built-in topics with zero counts when empty', () {
      final summaries = TopicAnalyzer.summarize(const <Problem>[]);
      expect(summaries.length, 15);
      expect(summaries.every((s) => s.totalSolved == 0), isTrue);
      expect(summaries.every((s) => !s.isCustom), isTrue);
      expect(summaries.every((s) => s.shareOfTotal == 0.0), isTrue);
    });

    test('aggregates counts, difficulty breakdown, time, and shares', () {
      final problems = <Problem>[
        _makeProblem(topic: 'Arrays', difficulty: Difficulty.easy, timeMinutes: 10),
        _makeProblem(topic: 'Arrays', difficulty: Difficulty.medium, timeMinutes: 25),
        _makeProblem(topic: 'arrays', difficulty: Difficulty.hard, timeMinutes: 0),
        _makeProblem(topic: 'Trie', difficulty: Difficulty.medium, timeMinutes: 30),
      ];

      final summaries = TopicAnalyzer.summarize(
        problems,
        customTopics: const <String>['Trie', 'Segment Tree'],
      );

      expect(summaries.length, 17);

      final arrays = summaries.firstWhere((s) => s.name == 'Arrays');
      expect(arrays.isCustom, isFalse);
      expect(arrays.totalSolved, 3);
      expect(arrays.easyCount, 1);
      expect(arrays.mediumCount, 1);
      expect(arrays.hardCount, 1);
      expect(arrays.totalMinutes, 35);
      expect(arrays.shareOfTotal, closeTo(0.75, 0.001));

      final trie = summaries.firstWhere((s) => s.name == 'Trie');
      expect(trie.isCustom, isTrue);
      expect(trie.totalSolved, 1);
      expect(trie.mediumCount, 1);
      expect(trie.totalMinutes, 30);
      expect(trie.shareOfTotal, closeTo(0.25, 0.001));

      final segTree = summaries.firstWhere((s) => s.name == 'Segment Tree');
      expect(segTree.isCustom, isTrue);
      expect(segTree.totalSolved, 0);
    });

    test('recomputes cleanly when problems are removed', () {
      final initial = <Problem>[
        _makeProblem(topic: 'Graphs', difficulty: Difficulty.hard, timeMinutes: 60),
        _makeProblem(topic: 'Arrays', difficulty: Difficulty.easy, timeMinutes: 10),
      ];
      final afterDelete = initial.sublist(1);

      final summaries = TopicAnalyzer.summarize(afterDelete);
      final graphs = summaries.firstWhere((s) => s.name == 'Graphs');
      final arrays = summaries.firstWhere((s) => s.name == 'Arrays');

      expect(graphs.totalSolved, 0);
      expect(graphs.hardCount, 0);
      expect(graphs.totalMinutes, 0);
      expect(arrays.totalSolved, 1);
      expect(arrays.shareOfTotal, 1.0);
    });
  });

  group('TopicAnalyzer.weakestTopics', () {
    test('ranks fewest solved first and tie-breaks by time then name', () {
      final problems = <Problem>[
        _makeProblem(topic: 'Arrays', timeMinutes: 20),
        _makeProblem(topic: 'Arrays', timeMinutes: 20),
        _makeProblem(topic: 'Graphs', timeMinutes: 40),
        _makeProblem(topic: 'Trees', timeMinutes: 15),
      ];

      final summaries = TopicAnalyzer.summarize(problems);
      final weakest = TopicAnalyzer.weakestTopics(summaries, limit: 3);

      expect(weakest.length, 3);
      expect(weakest.every((s) => s.totalSolved == 0), isTrue);
      expect(
        weakest.map((s) => s.name),
        <String>['Binary Search', 'Bit Manipulation', 'Dynamic Programming'],
      );
    });

    test('handles zero or negative limit gracefully', () {
      final summaries = TopicAnalyzer.summarize(const <Problem>[]);
      expect(TopicAnalyzer.weakestTopics(summaries, limit: 0), isEmpty);
    });
  });
}
