import 'package:material_ui/material_ui.dart';

import '../models/difficulty.dart';
import '../models/stats_summary.dart';
import '../services/codelog_controller.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_motion.dart';
import '../theme/codelog_text_styles.dart';
import '../theme/semantic_colors.dart';
import '../utils/date_formatters.dart';
import '../utils/duration_formatter.dart';
import '../utils/label_formatter.dart';
import '../widgets/breakdown_bar_row.dart';
import '../widgets/daily_bar_chart.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/motion_widgets.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_kpi_card.dart';

/// Practice analytics screen showing totals, 7d/30d trends, and breakdowns.
class StatsScreen extends StatefulWidget {
  const StatsScreen({
    super.key,
    required this.controller,
  });

  final CodeLogController controller;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  int _windowDays = 7;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final stats = widget.controller.statsSummary;
        if (stats.totalSolved == 0) {
          return const EmptyStateView(
            icon: Icons.bar_chart_rounded,
            title: 'No stats yet',
            message:
                'Solve and log problems to view difficulty, topic, platform, and daily trend stats.',
          );
        }

        final series = _windowDays == 7 ? stats.last7Days : stats.last30Days;
        final streak = widget.controller.streakSummary;
        final windowTotal = series.fold<int>(0, (sum, d) => sum + d.count);

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              StaggeredEntrance(
                index: 0,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Stats',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: CodeLogColors.textPrimary,
                              letterSpacing: -0.3,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Coding performance & analytics',
                            style: CodeLogTextStyles.mutedCaption,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: CodeLogColors.surface,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: CodeLogColors.border),
                      ),
                      child: Text(
                        'All-time',
                        style: CodeLogTextStyles.monoBadge.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: CodeLogColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              StaggeredEntrance(
                index: 1,
                child: _TotalsSummaryRow(
                  totalSolved: stats.totalSolved,
                  totalMinutes: stats.totalMinutes,
                  currentStreak: streak.currentStreak,
                ),
              ),
              const SizedBox(height: 12),
              StaggeredEntrance(
                index: 2,
                child: _DifficultyBreakdownCard(stats: stats),
              ),
              const SizedBox(height: 12),
              StaggeredEntrance(
                index: 3,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  const Text(
                                    'Daily Activity',
                                    style: CodeLogTextStyles.sectionTitle,
                                  ),
                                  const SizedBox(height: 2),
                                  AnimatedSwitcher(
                                    duration: CodeLogMotion.duration(
                                      context,
                                      CodeLogMotion.micro,
                                    ),
                                    child: Align(
                                      key: ValueKey<int>(_windowDays),
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        '${LabelFormatter.countNoun(windowTotal, 'problem')} in last ${_windowDays}d',
                                        style: CodeLogTextStyles.monoBadge
                                            .copyWith(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: CodeLogColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SegmentedButton<int>(
                              showSelectedIcon: false,
                              style: SegmentedButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                selectedBackgroundColor: CodeLogColors.accent,
                                selectedForegroundColor: CodeLogColors.onAccent,
                                backgroundColor: CodeLogColors.surfaceElevated,
                                foregroundColor: CodeLogColors.textSecondary,
                                side: const BorderSide(
                                  color: CodeLogColors.border,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              segments: const <ButtonSegment<int>>[
                                ButtonSegment<int>(value: 7, label: Text('7d')),
                                ButtonSegment<int>(
                                  value: 30,
                                  label: Text('30d'),
                                ),
                              ],
                              selected: <int>{_windowDays},
                              onSelectionChanged: (sel) {
                                if (sel.isNotEmpty) {
                                  setState(() => _windowDays = sel.first);
                                }
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        AnimatedSwitcher(
                          duration: CodeLogMotion.duration(
                            context,
                            CodeLogMotion.micro,
                          ),
                          child: DailyBarChart(
                            key: ValueKey<int>(_windowDays),
                            series: series,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              StaggeredEntrance(
                index: 4,
                child: _KpiGrid(stats: stats),
              ),
              const SizedBox(height: 12),
              StaggeredEntrance(
                index: 5,
                child: _BestDayCard(bestDay: stats.bestDay),
              ),
              const SizedBox(height: 12),
              StaggeredEntrance(
                index: 6,
                child: _MapBreakdownCard(
                  title: 'Solved by Platform',
                  entries: stats.byPlatform.entries.toList(),
                  total: stats.totalSolved,
                  colorResolver: SemanticColors.forPlatformName,
                ),
              ),
              const SizedBox(height: 12),
              StaggeredEntrance(
                index: 7,
                child: _MapBreakdownCard(
                  title: 'Solved by Topic',
                  entries: stats.byTopic.entries.toList(),
                  total: stats.totalSolved,
                  colorResolver: (_) => CodeLogColors.accent,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TotalsSummaryRow extends StatelessWidget {
  const _TotalsSummaryRow({
    required this.totalSolved,
    required this.totalMinutes,
    required this.currentStreak,
  });

  final int totalSolved;
  final int totalMinutes;
  final int currentStreak;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: StatKpiCard(
            label: 'Total Solved',
            value: '$totalSolved',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatKpiCard(
            label: 'Total Time',
            value: DurationFormatter.formatMinutes(totalMinutes),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatKpiCard(
            label: 'Streak',
            value: '${currentStreak}d',
            icon: Icons.local_fire_department_rounded,
            accentColor: CodeLogColors.streakFlame,
          ),
        ),
      ],
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.stats});

  final StatsSummary stats;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: StatKpiCard(
                label: 'Avg Time / Prob',
                value: DurationFormatter.formatAverageMinutes(
                  stats.averageMinutesPerProblem,
                ),
                icon: Icons.timer_outlined,
                subtitle: stats.timedProblemCount > 0
                    ? '${LabelFormatter.countNoun(stats.timedProblemCount, 'timed')} entry'
                    : 'No timed entries',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatKpiCard(
                label: 'Top Language',
                value: stats.mostUsedLanguage ?? '—',
                icon: Icons.code_rounded,
                subtitle: 'Avg ${stats.averageProblemsPerDay30d.toStringAsFixed(2)}/day (30d)',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BestDayCard extends StatelessWidget {
  const _BestDayCard({required this.bestDay});

  final DailyCount? bestDay;

  @override
  Widget build(BuildContext context) {
    final text = bestDay == null
        ? 'No solves logged yet'
        : '${DateFormatters.formatCompactDate(bestDay!.day)} · '
            '${LabelFormatter.countNoun(bestDay!.count, 'problem')} solved';

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: CodeLogColors.accent.withValues(alpha: 0.5),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: <Widget>[
            const Icon(
              Icons.emoji_events_outlined,
              size: 20,
              color: CodeLogColors.accent,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Best Day',
                    style: CodeLogTextStyles.monoBadge.copyWith(
                      fontSize: 11,
                      color: CodeLogColors.accent,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    text,
                    style: CodeLogTextStyles.monoBadge.copyWith(
                      fontSize: 13,
                      color: CodeLogColors.textPrimary,
                      fontWeight: FontWeight.w500,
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

class _DifficultyBreakdownCard extends StatelessWidget {
  const _DifficultyBreakdownCard({required this.stats});

  final StatsSummary stats;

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
                const Expanded(
                  child: Text(
                    'Solved by Difficulty',
                    style: CodeLogTextStyles.sectionTitle,
                  ),
                ),
                Text(
                  '${stats.totalSolved} total',
                  style: CodeLogTextStyles.monoBadge.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: CodeLogColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...Difficulty.values.map((difficulty) {
              final count = stats.byDifficulty[difficulty] ?? 0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: BreakdownBarRow(
                  label: difficulty.label,
                  count: count,
                  total: stats.totalSolved,
                  color: SemanticColors.forDifficultyName(difficulty.label),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _MapBreakdownCard extends StatelessWidget {
  const _MapBreakdownCard({
    required this.title,
    required this.entries,
    required this.total,
    required this.colorResolver,
  });

  final String title;
  final List<MapEntry<String, int>> entries;
  final int total;
  final Color Function(String key) colorResolver;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SectionHeader(title: title),
            const SizedBox(height: 14),
            ...entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: BreakdownBarRow(
                  label: entry.key,
                  count: entry.value,
                  total: total,
                  color: colorResolver(entry.key),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
