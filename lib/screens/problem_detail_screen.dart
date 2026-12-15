import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/problem.dart';
import '../services/codelog_controller.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_motion.dart';
import '../theme/codelog_text_styles.dart';
import '../utils/date_formatters.dart';
import '../utils/duration_formatter.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/difficulty_badge.dart';
import '../widgets/language_chip.dart';
import '../widgets/motion_widgets.dart';
import '../widgets/platform_badge.dart';
import 'add_edit_problem_screen.dart';

/// Displays full metadata and code-block approach notes for a solved problem.
class ProblemDetailScreen extends StatefulWidget {
  const ProblemDetailScreen({
    super.key,
    required this.controller,
    required this.problemId,
  });

  final CodeLogController controller;
  final int problemId;

  @override
  State<ProblemDetailScreen> createState() => _ProblemDetailScreenState();
}

class _ProblemDetailScreenState extends State<ProblemDetailScreen> {
  bool _copied = false;

  Future<void> _openEdit(BuildContext context, Problem problem) async {
    await Navigator.of(context).push<bool>(
      CodeLogMotion.route<bool>(
        AddEditProblemScreen(
          controller: widget.controller,
          existingProblem: problem,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Problem problem) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Problem',
      message:
          'Delete "${problem.title}"? Topic counts, streaks, and stats will be recalculated.',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !context.mounted) return;
    await widget.controller.deleteProblem(widget.problemId);
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _copyNotes(BuildContext context, String notes) async {
    await Clipboard.setData(ClipboardData(text: notes));
    if (!context.mounted) return;
    setState(() => _copied = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Approach notes copied to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final problem = widget.controller.getProblemById(widget.problemId);
        if (problem == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Problem Detail')),
            body: const Center(
              child: Text(
                'Problem no longer exists.',
                style: TextStyle(color: CodeLogColors.textSecondary),
              ),
            ),
          );
        }

        final timeText = DurationFormatter.formatMinutes(
          problem.timeMinutes,
          zeroLabel: 'Not recorded',
        );
        final dateText = DateFormatters.formatShortDate(problem.solvedAt);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Problem Detail'),
            actions: <Widget>[
              IconButton(
                onPressed: () => _openEdit(context, problem),
                tooltip: 'Edit problem',
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                onPressed: () => _confirmDelete(context, problem),
                tooltip: 'Delete problem',
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: CodeLogColors.danger,
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                StaggeredEntrance(
                  index: 0,
                  child: Text(
                    problem.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: CodeLogColors.textPrimary,
                          letterSpacing: -0.3,
                        ),
                  ),
                ),
                const SizedBox(height: 12),
                StaggeredEntrance(
                  index: 1,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      PlatformBadge(platform: problem.platform),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: CodeLogColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: CodeLogColors.border),
                        ),
                        child: Text(
                          problem.topic,
                          style: CodeLogTextStyles.monoBadge.copyWith(
                            color: CodeLogColors.textSecondary,
                          ),
                        ),
                      ),
                      DifficultyBadge(difficulty: problem.difficulty),
                      LanguageChip(language: problem.language),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                StaggeredEntrance(
                  index: 2,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final timeCard = _MetricTileCard(
                        icon: Icons.schedule_rounded,
                        label: 'Time Taken',
                        value: timeText,
                      );
                      final dateCard = _MetricTileCard(
                        icon: Icons.calendar_today_rounded,
                        label: 'Date Solved',
                        value: dateText,
                      );
                      if (constraints.maxWidth < 290) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            timeCard,
                            const SizedBox(height: 10),
                            dateCard,
                          ],
                        );
                      }
                      return Row(
                        children: <Widget>[
                          Expanded(child: timeCard),
                          const SizedBox(width: 10),
                          Expanded(child: dateCard),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                StaggeredEntrance(
                  index: 3,
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: const BoxDecoration(
                            color: CodeLogColors.surfaceElevated,
                            border: Border(
                              bottom: BorderSide(color: CodeLogColors.border),
                            ),
                          ),
                          child: Row(
                            children: <Widget>[
                              const Icon(
                                Icons.code_rounded,
                                size: 16,
                                color: CodeLogColors.textSecondary,
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'approach_notes.md',
                                  style: CodeLogTextStyles.monoBadge,
                                ),
                              ),
                              if (problem.notes.isNotEmpty)
                                AnimatedPressScale(
                                  child: InkWell(
                                    key: const ValueKey<String>(
                                      'copy_notes_button',
                                    ),
                                    onTap: () =>
                                        _copyNotes(context, problem.notes),
                                    borderRadius: BorderRadius.circular(6),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      child: AnimatedSwitcher(
                                        duration: CodeLogMotion.duration(
                                          context,
                                          CodeLogMotion.micro,
                                        ),
                                        child: Row(
                                          key: ValueKey<bool>(_copied),
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            Icon(
                                              _copied
                                                  ? Icons.check_rounded
                                                  : Icons.content_copy_rounded,
                                              size: 13,
                                              color: _copied
                                                  ? CodeLogColors.easy
                                                  : CodeLogColors.textSecondary,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              _copied ? 'Copied' : 'Copy',
                                              style: CodeLogTextStyles.monoBadge
                                                  .copyWith(
                                                fontSize: 11,
                                                color: _copied
                                                    ? CodeLogColors.easy
                                                    : CodeLogColors
                                                        .textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Container(
                          color: CodeLogColors.surfaceCode,
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            problem.notes.isEmpty
                                ? 'No notes recorded for this problem.'
                                : problem.notes,
                            style: CodeLogTextStyles.monoCode.copyWith(
                              color: problem.notes.isEmpty
                                  ? CodeLogColors.textMuted
                                  : CodeLogColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MetricTileCard extends StatelessWidget {
  const _MetricTileCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: CodeLogColors.surfaceElevated,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: CodeLogColors.border),
              ),
              child: Icon(icon, size: 17, color: CodeLogColors.accent),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: CodeLogTextStyles.mutedCaption.copyWith(fontSize: 11),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: CodeLogTextStyles.monoBadge.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: CodeLogColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
