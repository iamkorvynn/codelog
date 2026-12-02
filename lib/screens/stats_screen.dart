import 'package:material_ui/material_ui.dart';

import '../models/difficulty.dart';
import '../models/stats_summary.dart';
import '../services/codelog_controller.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_text_styles.dart';
import '../theme/semantic_colors.dart';
import '../utils/date_formatters.dart';
import '../utils/duration_formatter.dart';
import '../utils/label_formatter.dart';
import '../widgets/breakdown_bar_row.dart';
import '../widgets/daily_bar_chart.dart';
import '../widgets/empty_state_view.dart';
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

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _KpiGrid(stats: stats),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const Expanded(
                            child: Text(
                              'Daily Activity',
                              style: CodeLogTextStyles.sectionTitle,
                            ),
                          ),
                          SegmentedButton<int>(
                            segments: const <ButtonSegment<int>>[
                              ButtonSegment<int>(value: 7, label: Text('7d')),
                              ButtonSegment<int>(value: 30, label: Text('30d')),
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
                      DailyBarChart(series: series),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _DifficultyBreakdownCard(stats: stats),
              const SizedBox(height: 16),
              _MapBreakdownCard(
                title: 'Solved by Platform',
                entries: stats.byPlatform.entries.toList(),
                total: stats.totalSolved,
                colorResolver: SemanticColors.forPlatformName,
              ),
              const SizedBox(height: 16),
              _MapBreakdownCard(
                title: 'Solved by Topic',
                entries: stats.byTopic.entries.toList(),
                total: stats.totalSolved,
                colorResolver: (_) => CodeLogColors.accent,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.stats});

  final StatsSummary stats;

  @override
  Widget build(BuildContext context) {
    final bestDayValue = stats.bestDay == null
        ? '—'
        : '${stats.bestDay!.count}';
    final bestDaySub = stats.bestDay == null
        ? 'No solves yet'
        : DateFormatters.formatCompactDate(stats.bestDay!.day);

    return Column(
      children: <Widget>[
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
                label: 'Avg / Day (30d)',
                value: stats.averageProblemsPerDay30d.toStringAsFixed(2),
                icon: Icons.trending_up_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: StatKpiCard(
                label: 'Total Time',
                value: DurationFormatter.formatMinutes(stats.totalMinutes),
                icon: Icons.schedule_rounded,
              ),
            ),
            const SizedBox(width: 12),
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
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: StatKpiCard(
                label: 'Top Language',
                value: stats.mostUsedLanguage ?? '—',
                icon: Icons.code_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatKpiCard(
                label: 'Best Day',
                value: bestDayValue,
                icon: Icons.emoji_events_outlined,
                subtitle: bestDaySub,
              ),
            ),
          ],
        ),
      ],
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
            const SectionHeader(title: 'Solved by Difficulty'),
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
