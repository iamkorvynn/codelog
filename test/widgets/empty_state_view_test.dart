import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/widgets/empty_state_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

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
              icon: PhosphorIconsRegular.terminalWindow,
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
      expect(find.byIcon(PhosphorIconsRegular.terminalWindow), findsOneWidget);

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
          home: Scaffold(
            body: EmptyStateView(
              icon: PhosphorIconsRegular.magnifyingGlass,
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
