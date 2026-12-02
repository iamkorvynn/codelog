import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/widgets/empty_state_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('EmptyStateView', () {
    testWidgets('renders title, message, icon, and invokes optional action', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(
            body: EmptyStateView(
              icon: Icons.terminal_rounded,
              title: 'No problems yet',
              message: 'Log your first solved problem to start tracking.',
              actionLabel: 'Log Problem',
              onAction: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('No problems yet'), findsOneWidget);
      expect(
        find.text('Log your first solved problem to start tracking.'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.terminal_rounded), findsOneWidget);

      await tester.tap(find.text('Log Problem'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('hides action button when actionLabel is omitted', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: const Scaffold(
            body: EmptyStateView(
              icon: Icons.search_off_rounded,
              title: 'No matches',
              message: 'Try clearing your search or filters.',
            ),
          ),
        ),
      );

      expect(find.byType(FilledButton), findsNothing);
    });
  });
}
