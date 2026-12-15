import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/problem_filter.dart';
import '../services/codelog_controller.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_text_styles.dart';
import 'add_edit_problem_screen.dart';
import 'dashboard_screen.dart';
import 'problems_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';
import 'topics_screen.dart';

/// Root Material 3 NavigationBar shell hosting all 5 top-level tabs.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.controller,
  });

  final CodeLogController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  void _goToTab(int index) {
    setState(() => _selectedIndex = index);
  }

  void _openTopicsFilteredInProblems(String topicName) {
    widget.controller.updateFilter(
      ProblemFilter(
        topic: topicName,
        sortBy: widget.controller.filter.sortBy,
      ),
    );
    _goToTab(1);
  }

  Future<void> _openAddProblem() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddEditProblemScreen(controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        if (!widget.controller.isInitialized && widget.controller.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final pages = <Widget>[
          DashboardScreen(
            controller: widget.controller,
            onViewAllProblems: () => _goToTab(1),
            onOpenTopics: () => _goToTab(2),
            onOpenSettings: () => _goToTab(4),
          ),
          ProblemsScreen(controller: widget.controller),
          TopicsScreen(
            controller: widget.controller,
            onFilterByTopic: _openTopicsFilteredInProblems,
          ),
          StatsScreen(controller: widget.controller),
          SettingsScreen(controller: widget.controller),
        ];

        final showFab = _selectedIndex == 0 || _selectedIndex == 1;
        final streakDays = widget.controller.streakSummary.currentStreak;

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: <Widget>[
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: CodeLogColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: CodeLogColors.border),
                  ),
                  child: Icon(
                    PhosphorIconsRegular.terminalWindow,
                    size: 18,
                    color: CodeLogColors.accent,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'CodeLog',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
            actions: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: CodeLogColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: CodeLogColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        PhosphorIconsFill.fire,
                        size: 15,
                        color: streakDays > 0
                            ? CodeLogColors.streakFlame
                            : CodeLogColors.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${streakDays}d',
                        style: CodeLogTextStyles.monoBadge.copyWith(
                          fontSize: 11,
                          color: streakDays > 0
                              ? CodeLogColors.textPrimary
                              : CodeLogColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          body: IndexedStack(
            index: _selectedIndex,
            children: pages,
          ),
          floatingActionButton: showFab
              ? FloatingActionButton(
                  key: const ValueKey<String>('log_problem_fab'),
                  onPressed: _openAddProblem,
                  tooltip: 'Log Problem',
                  child: Icon(PhosphorIconsBold.plus, size: 24),
                )
              : null,
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: CodeLogColors.border),
              ),
            ),
            child: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _goToTab,
              destinations: <NavigationDestination>[
                NavigationDestination(
                  icon: Icon(PhosphorIconsRegular.squaresFour),
                  selectedIcon: Icon(PhosphorIconsFill.squaresFour),
                  label: 'Dashboard',
                ),
                NavigationDestination(
                  icon: Icon(PhosphorIconsRegular.code),
                  selectedIcon: Icon(PhosphorIconsBold.code),
                  label: 'Problems',
                ),
                NavigationDestination(
                  icon: Icon(PhosphorIconsRegular.shapes),
                  selectedIcon: Icon(PhosphorIconsFill.shapes),
                  label: 'Topics',
                ),
                NavigationDestination(
                  icon: Icon(PhosphorIconsRegular.chartBar),
                  selectedIcon: Icon(PhosphorIconsFill.chartBar),
                  label: 'Stats',
                ),
                NavigationDestination(
                  icon: Icon(PhosphorIconsRegular.gear),
                  selectedIcon: Icon(PhosphorIconsFill.gear),
                  label: 'Settings',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
