import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/widgets/breakdown_bar_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('BreakdownBarRow', () {
    testWidgets('displays label, count, percentage, and progress bar', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: const Scaffold(
            body: BreakdownBarRow(
              label: 'LeetCode',
              count: 3,
              total: 4,
            ),
          ),
        ),
      );

      expect(find.text('LeetCode'), findsOneWidget);
      expect(find.text('3 (75%)'), findsOneWidget);
      final indicator = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(indicator.value, closeTo(0.75, 0.001));
    });

    testWidgets('handles zero total safely', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: const Scaffold(
            body: BreakdownBarRow(
              label: 'Easy',
              count: 0,
              total: 0,
            ),
          ),
        ),
      );

      expect(find.text('0 (0%)'), findsOneWidget);
    });
  });
}
