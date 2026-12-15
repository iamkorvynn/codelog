import 'package:codelog/models/topic_summary.dart';
import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/widgets/topic_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

void main() {
  group('TopicCard', () {
    testWidgets('displays topic breakdown, custom tag, and time spent', (
      tester,
    ) async {
      var tapped = false;
      var practised = false;

      const summary = TopicSummary(
        name: 'Segment Tree',
        isCustom: true,
        totalSolved: 5,
        easyCount: 1,
        mediumCount: 2,
        hardCount: 2,
        totalMinutes: 135,
        shareOfTotal: 0.5,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(
            body: TopicCard(
              summary: summary,
              onTap: () => tapped = true,
              onPractice: () => practised = true,
            ),
          ),
        ),
      );

      expect(find.text('Segment Tree'), findsOneWidget);
      expect(find.text('Custom'), findsOneWidget);
      expect(find.text('5 solved'), findsOneWidget);
      expect(find.text('E:1'), findsOneWidget);
      expect(find.text('M:2'), findsOneWidget);
      expect(find.text('H:2'), findsOneWidget);
      expect(find.text('2h 15m'), findsOneWidget);

      await tester.tap(find.byIcon(PhosphorIconsRegular.plusCircle));
      await tester.pump();
      expect(practised, isTrue);

      await tester.tap(find.text('Segment Tree'));
      await tester.pump();
      expect(tapped, isTrue);
    });
  });
}
