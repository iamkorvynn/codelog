import 'package:material_ui/material_ui.dart';

import '../models/problem.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_text_styles.dart';
import '../utils/date_formatters.dart';
import '../utils/duration_formatter.dart';
import 'difficulty_badge.dart';
import 'language_chip.dart';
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
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      problem.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: CodeLogColors.textPrimary,
                          ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DifficultyBadge(difficulty: problem.difficulty, compact: true),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  PlatformBadge(platform: problem.platform, compact: true),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: CodeLogColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: CodeLogColors.border),
                    ),
                    child: Text(
                      problem.topic,
                      style: CodeLogTextStyles.mutedCaption.copyWith(
                        fontSize: 11,
                        color: CodeLogColors.textPrimary,
                      ),
                    ),
                  ),
                  LanguageChip(language: problem.language),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.calendar_today_rounded,
                    size: 13,
                    color: CodeLogColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    DateFormatters.formatShortDate(problem.solvedAt),
                    style: CodeLogTextStyles.mutedCaption.copyWith(fontSize: 11),
                  ),
                  const Spacer(),
                  if (problem.hasTimeRecorded) ...<Widget>[
                    const Icon(
                      Icons.timer_outlined,
                      size: 13,
                      color: CodeLogColors.accent,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      DurationFormatter.formatMinutes(problem.timeMinutes),
                      style: CodeLogTextStyles.monoBadge.copyWith(
                        fontSize: 11,
                        color: CodeLogColors.accent,
                      ),
                    ),
                  ] else
                    Text(
                      'No time',
                      style: CodeLogTextStyles.mutedCaption.copyWith(
                        fontSize: 11,
                        color: CodeLogColors.textMuted,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
