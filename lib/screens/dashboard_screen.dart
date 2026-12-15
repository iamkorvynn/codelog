import 'package:material_ui/material_ui.dart';

import '../models/problem.dart';
import '../services/codelog_controller.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_motion.dart';
import '../theme/codelog_text_styles.dart';
import '../theme/semantic_colors.dart';
import '../utils/date_utils.dart';
import '../utils/duration_formatter.dart';
import '../widgets/daily_goal_card.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/motion_widgets.dart';
import '../widgets/problem_list_tile.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_kpi_card.dart';
import '../widgets/streak_summary_card.dart';
import 'add_edit_problem_screen.dart';
import 'problem_detail_screen.dart';

/// Home dashboard displaying today's daily goal, streak calendar, weakest topic, and recent problems.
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
        final streak = controller.streakSummary;
        final recent = controller.recentProblems;
        final weakest = controller.weakestTopics;
        final today = streak.recentDays.isNotEmpty
            ? streak.recentDays.last.day
            : DateTime.now();
        final focusedMinutesToday = controller.allProblems
            .where((p) => CodeLogDateUtils.isSameLocalDay(p.solvedAt, today))
            .fold<int>(0, (sum, p) => sum + p.timeMinutes);

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              StaggeredEntrance(
                index: 0,
                child: DailyGoalCard(
                  progress: controller.dailyGoalProgress,
                  currentStreak: streak.currentStreak,
                  longestStreak: streak.longestStreak,
                  focusedMinutesToday: focusedMinutesToday,
                  onTapSettings: onOpenSettings,
                ),
              ),
              const SizedBox(height: 12),
              StaggeredEntrance(
                index: 1,
                child: StreakSummaryCard(streak: streak),
              ),
              const SizedBox(height: 12),
              StaggeredEntrance(
                index: 2,
                child: Row(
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
              ),
              if (weakest.isNotEmpty && stats.totalSolved > 0) ...<Widget>[
                const SizedBox(height: 12),
                StaggeredEntrance(
                  index: 3,
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onOpenTopics,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                const Icon(
                                  Icons.lightbulb_outline_rounded,
                                  size: 16,
                                  color: CodeLogColors.medium,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'WEAKEST TOPIC',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: CodeLogTextStyles.monoBadge.copyWith(
                                      fontSize: 11,
                                      color: CodeLogColors.textSecondary,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: SemanticColors.subtleTint(
                                      CodeLogColors.medium,
                                      alpha: 0.14,
                                    ),
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(
                                      color: SemanticColors.subtleTint(
                                        CodeLogColors.medium,
                                        alpha: 0.35,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    '${weakest.first.totalSolved} solved',
                                    style: CodeLogTextStyles.monoBadge.copyWith(
                                      fontSize: 11,
                                      color: CodeLogColors.medium,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Focus next: ${weakest.first.name}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: CodeLogColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Lowest practice volume across your topics · Tap to inspect topics',
                              style: CodeLogTextStyles.mutedCaption.copyWith(
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 12),
                            AnimatedPressScale(
                              child: SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  onPressed: () => _openAddProblem(
                                    context,
                                    initialTopic: weakest.first.name,
                                  ),
                                  icon: const Icon(
                                    Icons.play_arrow_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Practice 1 Problem'),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: CodeLogColors.accent,
                                    foregroundColor: CodeLogColors.onAccent,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              StaggeredEntrance(
                index: 4,
                child: SectionHeader(
                  title: 'Recent Problems',
                  subtitle:
                      recent.isEmpty ? null : 'Latest ${recent.length} logged',
                  actionLabel: recent.isEmpty ? null : 'View all',
                  onAction: onViewAllProblems,
                ),
              ),
              const SizedBox(height: 10),
              if (recent.isEmpty)
                StaggeredEntrance(
                  index: 5,
                  child: Card(
                    child: EmptyStateView(
                      icon: Icons.code_rounded,
                      title: 'Ready when you are',
                      message:
                          'Log your first solved problem to track topics, streaks, and daily goals.',
                      actionLabel: 'Log Problem',
                      onAction: () => _openAddProblem(context),
                    ),
                  ),
                )
              else
                Column(
                  children: List<Widget>.generate(recent.length, (i) {
                    final problem = recent[i];
                    return StaggeredEntrance(
                      index: 5 + i,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: ProblemListTile(
                          problem: problem,
                          onTap: () => _openDetail(context, problem),
                        ),
                      ),
                    );
                  }),
                ),
            ],
          ),
        );
      },
    );
  }

  void _openAddProblem(BuildContext context, {String? initialTopic}) {
    Navigator.of(context).push(
      CodeLogMotion.route<void>(
        AddEditProblemScreen(
          controller: controller,
          initialTopic: initialTopic,
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, Problem problem) {
    if (problem.id == null) return;
    Navigator.of(context).push(
      CodeLogMotion.route<void>(
        ProblemDetailScreen(
          controller: controller,
          problemId: problem.id!,
        ),
      ),
    );
  }
}
