import 'package:material_ui/material_ui.dart';

import '../models/problem.dart';
import '../services/codelog_controller.dart';
import '../theme/codelog_colors.dart';
import '../utils/duration_formatter.dart';
import '../widgets/daily_goal_card.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/problem_list_tile.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_kpi_card.dart';
import '../widgets/streak_summary_card.dart';
import 'add_edit_problem_screen.dart';
import 'problem_detail_screen.dart';

/// Home dashboard displaying today's daily goal, streak calendar, and recent problems.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    this.onViewAllProblems,
    this.onOpenTopics,
    this.onOpenSettings,
  });

  final CodeLogController controller;
  final VoidCallback? onViewAllProblems;
  final VoidCallback? onOpenTopics;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final stats = controller.statsSummary;
        final recent = controller.recentProblems;
        final weakest = controller.weakestTopics;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              DailyGoalCard(
                progress: controller.dailyGoalProgress,
                onTapSettings: onOpenSettings,
              ),
              const SizedBox(height: 12),
              StreakSummaryCard(streak: controller.streakSummary),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: StatKpiCard(
                      label: 'Total Solved',
                      value: '${stats.totalSolved}',
                      icon: Icons.check_circle_outline_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatKpiCard(
                      label: 'Time Coded',
                      value: DurationFormatter.formatMinutes(
                        stats.totalMinutes,
                      ),
                      icon: Icons.timer_outlined,
                    ),
                  ),
                ],
              ),
              if (weakest.isNotEmpty && stats.totalSolved > 0) ...<Widget>[
                const SizedBox(height: 12),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    onTap: onOpenTopics,
                    leading: const Icon(
                      Icons.track_changes_rounded,
                      color: CodeLogColors.medium,
                    ),
                    title: Text(
                      'Focus next: ${weakest.first.name}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: CodeLogColors.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      '${weakest.first.totalSolved} solved · Tap to inspect topics',
                      style: const TextStyle(
                        fontSize: 12,
                        color: CodeLogColors.textSecondary,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: CodeLogColors.textSecondary,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              SectionHeader(
                title: 'Recent Problems',
                subtitle: recent.isEmpty ? null : 'Latest ${recent.length} logged',
                actionLabel: recent.isEmpty ? null : 'View all',
                onAction: onViewAllProblems,
              ),
              const SizedBox(height: 10),
              if (recent.isEmpty)
                Card(
                  child: EmptyStateView(
                    icon: Icons.code_rounded,
                    title: 'Ready when you are',
                    message:
                        'Log your first solved problem to track topics, streaks, and daily goals.',
                    actionLabel: 'Log Problem',
                    onAction: () => _openAddProblem(context),
                  ),
                )
              else
                Column(
                  children: recent
                      .map(
                        (problem) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: ProblemListTile(
                            problem: problem,
                            onTap: () => _openDetail(context, problem),
                          ),
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
        );
      },
    );
  }

  void _openAddProblem(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddEditProblemScreen(controller: controller),
      ),
    );
  }

  void _openDetail(BuildContext context, Problem problem) {
    if (problem.id == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProblemDetailScreen(
          controller: controller,
          problemId: problem.id!,
        ),
      ),
    );
  }
}
