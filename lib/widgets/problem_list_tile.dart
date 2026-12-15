import 'package:material_ui/material_ui.dart';

import '../models/problem.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_text_styles.dart';
import '../utils/date_formatters.dart';
import '../utils/duration_formatter.dart';
import 'difficulty_badge.dart';
import 'language_chip.dart';
import 'motion_widgets.dart';
import 'platform_badge.dart';

/// Card list item displaying a solved problem summary.
class ProblemListTile extends StatelessWidget {
  const ProblemListTile({
    super.key,
    required this.problem,
    this.onTap,
  });

  final Problem problem;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedPressScale(
      enabled: onTap != null,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      problem.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: CodeLogTextStyles.monoTitle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  DifficultyBadge(difficulty: problem.difficulty, compact: true),
                  const SizedBox(width: 8),
                  Text(
                    problem.hasTimeRecorded
                        ? DurationFormatter.formatMinutes(problem.timeMinutes)
                        : 'No time',
                    style: CodeLogTextStyles.monoBadge.copyWith(
                      fontSize: 11,
                      color: problem.hasTimeRecorded
                          ? CodeLogColors.textSecondary
                          : CodeLogColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        PlatformBadge(platform: problem.platform, compact: true),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: CodeLogColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: CodeLogColors.border),
                          ),
                          child: Text(
                            problem.topic,
                            style: CodeLogTextStyles.monoBadge.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: CodeLogColors.textSecondary,
                            ),
                          ),
                        ),
                        LanguageChip(language: problem.language),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    DateFormatters.formatShortDate(problem.solvedAt),
                    style: CodeLogTextStyles.monoBadge.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: CodeLogColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}
