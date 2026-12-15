import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/widgets/stat_kpi_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

void main() {
  group('StatKpiCard', () {
    testWidgets('renders label, value, icon, and optional subtitle', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(
            body: StatKpiCard(
              label: 'Total Solved',
              value: '42',
              icon: PhosphorIconsRegular.checkCircle,
              subtitle: 'Across 4 platforms',
            ),
          ),
        ),
      );

      expect(find.text('Total Solved'), findsOneWidget);
      expect(find.text('42'), findsOneWidget);
      expect(find.text('Across 4 platforms'), findsOneWidget);
      expect(find.byIcon(PhosphorIconsRegular.checkCircle), findsOneWidget);
    });
  });
}
