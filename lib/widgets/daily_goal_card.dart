import 'package:material_ui/material_ui.dart';

import '../models/daily_goal_progress.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_motion.dart';
import '../theme/codelog_text_styles.dart';
import '../theme/semantic_colors.dart';
import '../utils/duration_formatter.dart';
import '../utils/label_formatter.dart';

/// Dashboard hero card showing today's animated circular goal ring, progress, and streak badge.
class DailyGoalCard extends StatelessWidget {
  const DailyGoalCard({
    super.key,
    required this.progress,
    this.onTapSettings,
    this.currentStreak,
    this.longestStreak,
    this.focusedMinutesToday,
  });

  final DailyGoalProgress progress;
  final VoidCallback? onTapSettings;
  final int? currentStreak;
  final int? longestStreak;
  final int? focusedMinutesToday;

  @override
  Widget build(BuildContext context) {
    final reached = progress.isGoalReached;
    final ringColor =
        reached ? CodeLogColors.goalReached : CodeLogColors.accent;
    final duration = CodeLogMotion.duration(context, CodeLogMotion.chart);
    final microDuration = CodeLogMotion.duration(context, CodeLogMotion.micro);

    return AnimatedContainer(
      duration: microDuration,
      curve: CodeLogMotion.standardCurve,
      decoration: BoxDecoration(
        color: CodeLogColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: reached
              ? SemanticColors.subtleTint(CodeLogColors.goalReached, alpha: 0.5)
              : CodeLogColors.border,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: <Widget>[
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: progress.fraction),
              duration: duration,
              curve: CodeLogMotion.standardCurve,
              builder: (context, animatedFraction, _) {
                final pct = (animatedFraction * 100).round();
                return SizedBox(
                  width: 62,
                  height: 62,
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      SizedBox(
                        width: 62,
                        height: 62,
                        child: CircularProgressIndicator(
                          value: animatedFraction,
                          strokeWidth: 5.5,
                          backgroundColor: CodeLogColors.surfaceElevated,
                          valueColor: AlwaysStoppedAnimation<Color>(ringColor),
                          strokeCap: StrokeCap.round,
                        ),
                      ),
                      Text(
                        '$pct%',
                        style: CodeLogTextStyles.monoBadge.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: ringColor,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      const Text(
                        "Today's Goal",
                        style: CodeLogTextStyles.sectionTitle,
                      ),
                      AnimatedSwitcher(
                        duration: microDuration,
                        switchInCurve: CodeLogMotion.springCurve,
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: ScaleTransition(scale: anim, child: child),
                        ),
                        child: reached
                            ? Container(
                                key: const ValueKey<String>('goal_reached_pill'),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: SemanticColors.subtleTint(
                                    CodeLogColors.goalReached,
                                    alpha: 0.14,
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: SemanticColors.subtleTint(
                                      CodeLogColors.goalReached,
                                      alpha: 0.45,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  'Goal reached today',
                                  style: CodeLogTextStyles.monoBadge.copyWith(
                                    color: CodeLogColors.goalReached,
                                    fontSize: 10,
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: AnimatedSwitcher(
                            duration: microDuration,
                            switchInCurve: CodeLogMotion.standardCurve,
                            transitionBuilder: (child, anim) => FadeTransition(
                              opacity: anim,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.16),
                                  end: Offset.zero,
                                ).animate(anim),
                                child: child,
                              ),
                            ),
                            child: Text(
                              '${progress.solvedToday} / ${progress.goal}',
                              key: ValueKey<String>(
                                '${progress.solvedToday}_${progress.goal}',
                              ),
                              style: CodeLogTextStyles.monoMetric.copyWith(
                                color: reached
                                    ? CodeLogColors.goalReached
                                    : CodeLogColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'solved',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: CodeLogTextStyles.mutedCaption,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  AnimatedSwitcher(
                    duration: microDuration,
                    child: Align(
                      key: ValueKey<String>(
                        reached
                            ? 'complete'
                            : 'rem_${progress.remaining}',
                      ),
                      alignment: Alignment.centerLeft,
                      child: Text(
                        reached
                            ? 'Daily target complete'
                            : '${LabelFormatter.countNoun(progress.remaining, 'problem')} left today',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: CodeLogTextStyles.mutedCaption
                            .copyWith(fontSize: 11),
                      ),
                    ),
                  ),
                  if (focusedMinutesToday != null &&
                      focusedMinutesToday! > 0) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      '${DurationFormatter.formatMinutes(focusedMinutesToday!)} focused today',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CodeLogTextStyles.monoBadge.copyWith(
                        fontSize: 11,
                        color: CodeLogColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (currentStreak != null || (!reached && onTapSettings != null))
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  if (currentStreak != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: SemanticColors.subtleTint(
                          CodeLogColors.streakFlame,
                          alpha: 0.14,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: SemanticColors.subtleTint(
                            CodeLogColors.streakFlame,
                            alpha: 0.35,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(
                            Icons.local_fire_department_rounded,
                            size: 14,
                            color: CodeLogColors.streakFlame,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${currentStreak}d',
                            style: CodeLogTextStyles.monoBadge.copyWith(
                              fontSize: 11,
                              color: CodeLogColors.streakFlame,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (!reached && onTapSettings != null)
                    IconButton(
                      onPressed: onTapSettings,
                      tooltip: 'Adjust daily goal',
                      icon: const Icon(
                        Icons.tune_rounded,
                        size: 18,
                        color: CodeLogColors.textSecondary,
                      ),
                      visualDensity: VisualDensity.compact,
                    )
                  else if (longestStreak != null) ...<Widget>[
                    const SizedBox(height: 10),
                    Text(
                      'Best: ${longestStreak}d',
                      style: CodeLogTextStyles.monoBadge.copyWith(
                        fontSize: 10,
                        color: CodeLogColors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }
}
