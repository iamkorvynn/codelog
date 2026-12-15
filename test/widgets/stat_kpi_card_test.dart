import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/widgets/stat_kpi_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('StatKpiCard', () {
    testWidgets('renders label, value, icon, and optional subtitle', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: const Scaffold(
            body: StatKpiCard(
              label: 'Total Solved',
              value: '42',
              icon: Icons.check_circle_outline,
              subtitle: 'Across 4 platforms',
            ),
          ),
        ),
      );

      expect(find.text('Total Solved'), findsOneWidget);
      expect(find.text('42'), findsOneWidget);
      expect(find.text('Across 4 platforms'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    });
  });
}
