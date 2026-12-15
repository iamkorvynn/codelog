import 'package:codelog/models/models.dart';
import 'package:codelog/theme/codelog_motion.dart';
import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('CodeLogMotion & motion widgets', () {
    testWidgets('StaggeredEntrance settles cleanly and respects disableAnimations', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: Column(
                children: <Widget>[
                  StaggeredEntrance(index: 0, child: Text('First')),
                  StaggeredEntrance(index: 3, child: Text('Second')),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('First'), findsOneWidget);
      expect(find.text('Second'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: const Scaffold(
            body: Column(
              children: <Widget>[
                StaggeredEntrance(index: 0, child: Text('AnimatedFirst')),
                StaggeredEntrance(index: 2, child: Text('AnimatedSecond')),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('AnimatedFirst'), findsOneWidget);
      expect(find.text('AnimatedSecond'), findsOneWidget);
    });

    testWidgets('AnimatedPressScale, ErrorShake, and SkeletonLoadingView settle cleanly', (
      tester,
    ) async {
      var shakeCount = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: Column(
                children: <Widget>[
                  AnimatedPressScale(
                    child: FilledButton(
                      onPressed: () => setState(() => shakeCount++),
                      child: const Text('Trigger'),
                    ),
                  ),
                  ErrorShake(
                    shakeKey: shakeCount,
                    child: const Text('Target'),
                  ),
                  const Expanded(child: SkeletonLoadingView()),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      await tester.tap(find.text('Trigger'));
      await tester.pumpAndSettle();

      expect(shakeCount, 1);
      expect(find.text('Target'), findsOneWidget);
      expect(find.byType(SkeletonLoadingView), findsOneWidget);
    });

    testWidgets('DailyGoalCard, BreakdownBarRow, DailyBarChart, and EmptyStateView settle cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  const DailyGoalCard(
                    progress: DailyGoalProgress(solvedToday: 2, goal: 2),
                    currentStreak: 3,
                    longestStreak: 5,
                    focusedMinutesToday: 40,
                  ),
                  const BreakdownBarRow(
                    label: 'Easy',
                    count: 3,
                    total: 4,
                  ),
                  DailyBarChart(
                    series: List<DailyCount>.generate(
                      7,
                      (i) => DailyCount(
                        day: DateTime(2026, 12, 1 + i),
                        count: i,
                      ),
                    ),
                  ),
                  const EmptyStateView(
                    icon: Icons.code_rounded,
                    title: 'Empty',
                    message: 'Nothing here',
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('100%'), findsOneWidget);
      expect(find.text('2 / 2'), findsOneWidget);
      expect(find.text('Easy'), findsOneWidget);
      expect(find.text('Empty'), findsOneWidget);
      expect(
        CodeLogMotion.duration(
          tester.element(find.text('Empty')),
          CodeLogMotion.micro,
        ),
        CodeLogMotion.micro,
      );
    });
  });
}
