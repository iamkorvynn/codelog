import 'package:codelog/models/topic_summary.dart';
import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/widgets/weakest_topics_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('WeakestTopicsCard', () {
    testWidgets('renders weakest topics with counts and triggers tap callback', (
      tester,
    ) async {
      TopicSummary? tapped;
      const topics = <TopicSummary>[
        TopicSummary(
          name: 'Graphs',
          isCustom: false,
          totalSolved: 0,
          easyCount: 0,
          mediumCount: 0,
          hardCount: 0,
          totalMinutes: 0,
          shareOfTotal: 0.0,
        ),
        TopicSummary(
          name: 'Dynamic Programming',
          isCustom: false,
          totalSolved: 1,
          easyCount: 0,
          mediumCount: 1,
          hardCount: 0,
          totalMinutes: 30,
          shareOfTotal: 0.1,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(
            body: WeakestTopicsCard(
              weakestTopics: topics,
              hasAnyProblems: true,
              onSelectTopic: (topic) => tapped = topic,
            ),
          ),
        ),
      );

      expect(find.text('Weakest Topics — Practise Next'), findsOneWidget);
      expect(find.text('Graphs · 0 solved (0%)'), findsOneWidget);
      expect(
        find.text('Dynamic Programming · 1 solved (10%)'),
        findsOneWidget,
      );

      await tester.tap(find.text('Graphs · 0 solved (0%)'));
      await tester.pump();
      expect(tapped?.name, 'Graphs');
    });
  });
}
