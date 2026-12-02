import 'package:codelog/models/streak_summary.dart';
import 'package:codelog/theme/codelog_theme.dart';
import 'package:codelog/widgets/streak_calendar_grid.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('StreakCalendarGrid', () {
    testWidgets('renders day cells and legend for recent days', (
      tester,
    ) async {
      final days = List<DayPractice>.generate(
        14,
        (i) => DayPractice(
          day: DateTime(2026, 11, 19 + i),
          problemCount: i.isEven ? 1 : 0,
          isToday: i == 13,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: Scaffold(
            body: StreakCalendarGrid(days: days),
          ),
        ),
      );

      expect(find.text('19'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('Missed'), findsOneWidget);
      expect(find.text('1 solved'), findsOneWidget);
      expect(find.text('2+ solved'), findsOneWidget);
    });

    testWidgets('renders empty SizedBox when days is empty', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CodeLogTheme.dark(),
          home: const Scaffold(
            body: StreakCalendarGrid(days: <DayPractice>[]),
          ),
        ),
      );

      expect(find.byType(GridView), findsNothing);
    });
  });
}
