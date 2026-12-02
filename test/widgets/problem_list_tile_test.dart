import 'package:codelog/models/difficulty.dart';
import 'package:codelog/models/problem.dart';
import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/widgets/problem_list_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('ProblemListTile', () {
    testWidgets('renders title, badges, topic, language, time, and handles tap', (
      tester,
    ) async {
      var tapped = false;
      final problem = Problem(
        id: 1,
        title: 'Binary Tree Level Order Traversal',
        platform: 'LeetCode',
        topic: 'Trees',
        difficulty: Difficulty.medium,
        language: 'Python',
        timeMinutes: 28,
        solvedAt: DateTime(2026, 12, 2, 10, 0),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(
            body: ProblemListTile(
              problem: problem,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Binary Tree Level Order Traversal'), findsOneWidget);
      expect(find.text('Medium'), findsOneWidget);
      expect(find.text('LeetCode'), findsOneWidget);
      expect(find.text('Trees'), findsOneWidget);
      expect(find.text('Python'), findsOneWidget);
      expect(find.text('28m'), findsOneWidget);
      expect(find.text('Dec 2, 2026'), findsOneWidget);

      await tester.tap(find.byType(ProblemListTile));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('shows No time when timeMinutes is 0', (tester) async {
      final problem = Problem(
        title: 'Two Sum',
        platform: 'LeetCode',
        topic: 'Hashing',
        difficulty: Difficulty.easy,
        language: 'Dart',
        timeMinutes: 0,
        solvedAt: DateTime(2026, 12, 2),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(
            body: ProblemListTile(problem: problem),
          ),
        ),
      );

      expect(find.text('No time'), findsOneWidget);
    });
  });
}
