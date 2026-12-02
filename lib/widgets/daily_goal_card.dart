import 'package:material_ui/material_ui.dart';

import '../models/daily_goal_progress.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_text_styles.dart';
import '../theme/semantic_colors.dart';
import '../utils/label_formatter.dart';

/// Dashboard card showing today's solved count against the daily goal.
class DailyGoalCard extends StatelessWidget {
  const DailyGoalCard({
    super.key,
    required this.progress,
    this.onTapSettings,
  });

  final DailyGoalProgress progress;
  final VoidCallback? onTapSettings;

  @override
  Widget build(BuildContext context) {
    final reached = progress.isGoalReached;
    final barColor =
        reached ? CodeLogColors.goalReached : CodeLogColors.accent;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: reached
              ? SemanticColors.subtleTint(CodeLogColors.goalReached, alpha: 0.55)
              : CodeLogColors.border,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(
                  Icons.flag_rounded,
                  size: 18,
                  color: CodeLogColors.accent,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    "Today's Goal",
                    style: CodeLogTextStyles.sectionTitle,
                  ),
                ),
                if (reached)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: SemanticColors.subtleTint(
                        CodeLogColors.goalReached,
                        alpha: 0.16,
                      ),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: SemanticColors.subtleTint(
                          CodeLogColors.goalReached,
                          alpha: 0.5,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 14,
                          color: CodeLogColors.goalReached,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Goal reached today',
                          style: CodeLogTextStyles.monoBadge.copyWith(
                            color: CodeLogColors.goalReached,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  )
                else if (onTapSettings != null)
                  IconButton(
                    onPressed: onTapSettings,
                    tooltip: 'Adjust daily goal',
                    icon: const Icon(
                      Icons.tune_rounded,
                      size: 18,
                      color: CodeLogColors.textSecondary,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                Text(
                  '${progress.solvedToday} / ${progress.goal}',
                  style: CodeLogTextStyles.monoMetricLarge.copyWith(
                    color: reached
                        ? CodeLogColors.goalReached
                        : CodeLogColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    reached
                        ? 'Daily target complete'
                        : '${LabelFormatter.countNoun(progress.remaining, 'problem')} left today',
                    style: CodeLogTextStyles.mutedCaption,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress.fraction,
                minHeight: 8,
                backgroundColor: CodeLogColors.surfaceElevated,
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
