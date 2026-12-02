import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/widgets/section_header.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('SectionHeader', () {
    testWidgets('displays title, subtitle, and triggers action callback', (
      tester,
    ) async {
      var clicked = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(
            body: SectionHeader(
              title: 'Recent Problems',
              subtitle: 'Last 5 solved',
              actionLabel: 'View all',
              onAction: () => clicked = true,
            ),
          ),
        ),
      );

      expect(find.text('Recent Problems'), findsOneWidget);
      expect(find.text('Last 5 solved'), findsOneWidget);
      await tester.tap(find.text('View all'));
      await tester.pump();
      expect(clicked, isTrue);
    });
  });
}
