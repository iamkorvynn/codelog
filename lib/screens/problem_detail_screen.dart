import 'package:material_ui/material_ui.dart';

import '../models/problem.dart';
import '../services/codelog_controller.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_text_styles.dart';
import '../utils/date_formatters.dart';
import '../utils/duration_formatter.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/difficulty_badge.dart';
import '../widgets/language_chip.dart';
import '../widgets/platform_badge.dart';
import 'add_edit_problem_screen.dart';

/// Displays full metadata and notes for a single solved problem, with edit/delete.
class ProblemDetailScreen extends StatelessWidget {
  const ProblemDetailScreen({
    super.key,
    required this.controller,
    required this.problemId,
  });

  final CodeLogController controller;
  final int problemId;

  Future<void> _openEdit(BuildContext context, Problem problem) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddEditProblemScreen(
          controller: controller,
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
    await controller.deleteProblem(problemId);
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final problem = controller.getProblemById(problemId);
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
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          problem.title,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: CodeLogColors.textPrimary,
                              ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            DifficultyBadge(difficulty: problem.difficulty),
                            PlatformBadge(platform: problem.platform),
                            LanguageChip(language: problem.language),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: <Widget>[
                        _MetadataRow(
                          icon: Icons.category_outlined,
                          label: 'Topic',
                          value: problem.topic,
                        ),
                        const Divider(height: 22),
                        _MetadataRow(
                          icon: Icons.calendar_today_rounded,
                          label: 'Solved On',
                          value: DateFormatters.formatShortDate(
                            problem.solvedAt,
                          ),
                        ),
                        const Divider(height: 22),
                        _MetadataRow(
                          icon: Icons.timer_outlined,
                          label: 'Time Taken',
                          value: DurationFormatter.formatMinutes(
                            problem.timeMinutes,
                            zeroLabel: 'Not recorded',
                          ),
                          monoValue: true,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Row(
                          children: <Widget>[
                            Icon(
                              Icons.notes_rounded,
                              size: 18,
                              color: CodeLogColors.accent,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Approach & Takeaways',
                                style: CodeLogTextStyles.sectionTitle,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          problem.notes.isEmpty
                              ? 'No notes recorded for this problem.'
                              : problem.notes,
                          style: TextStyle(
                            color: problem.notes.isEmpty
                                ? CodeLogColors.textMuted
                                : CodeLogColors.textPrimary,
                            height: 1.5,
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

class _MetadataRow extends StatelessWidget {
  const _MetadataRow({
    required this.icon,
    required this.label,
    required this.value,
    this.monoValue = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool monoValue;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 18, color: CodeLogColors.textSecondary),
        const SizedBox(width: 10),
        Text(label, style: CodeLogTextStyles.mutedCaption),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontFamily: monoValue ? 'monospace' : null,
              fontWeight: FontWeight.w600,
              color: CodeLogColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
