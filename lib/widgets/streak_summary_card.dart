import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/streak_summary.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_text_styles.dart';
import '../utils/label_formatter.dart';
import 'streak_calendar_grid.dart';

/// Card displaying current streak, longest streak, and a 4-week calendar grid.
class StreakSummaryCard extends StatelessWidget {
  const StreakSummaryCard({
    super.key,
    required this.streak,
  });

  final StreakSummary streak;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  PhosphorIconsFill.fire,
                  size: 18,
                  color: CodeLogColors.streakFlame,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Practice Streak',
                    style: CodeLogTextStyles.sectionTitle,
                  ),
                ),
                Text(
                  'Last 4 weeks',
                  style: CodeLogTextStyles.monoBadge.copyWith(
                    fontSize: 11,
                    color: CodeLogColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: _StreakMetric(
                    label: 'Current',
                    value: LabelFormatter.countNoun(
                      streak.currentStreak,
                      'day',
                    ),
                    highlighted: streak.currentStreak > 0,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StreakMetric(
                    label: 'Longest',
                    value: LabelFormatter.countNoun(
                      streak.longestStreak,
                      'day',
                    ),
                    highlighted: false,
                  ),
                ),
              ],
            ),
            if (streak.recentDays.isNotEmpty) ...<Widget>[
              const SizedBox(height: 14),
              StreakCalendarGrid(days: streak.recentDays),
            ],
          ],
        ),
      ),
    );
  }
}

class _StreakMetric extends StatelessWidget {
  const _StreakMetric({
    required this.label,
    required this.value,
    required this.highlighted,
  });

  final String label;
  final String value;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: CodeLogColors.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: CodeLogColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: CodeLogTextStyles.mutedCaption),
          const SizedBox(height: 4),
          Text(
            value,
            style: CodeLogTextStyles.monoMetric.copyWith(
              fontSize: 18,
              color: highlighted
                  ? CodeLogColors.accent
                  : CodeLogColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
