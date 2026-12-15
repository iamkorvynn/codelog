import 'package:material_ui/material_ui.dart';

import '../models/problem_filter.dart';
import '../services/codelog_controller.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_motion.dart';
import '../theme/codelog_text_styles.dart';
import '../widgets/motion_widgets.dart';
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
      CodeLogMotion.route<bool>(
        AddEditProblemScreen(controller: widget.controller),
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
            body: SafeArea(child: SkeletonLoadingView()),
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
                  child: const Icon(
                    Icons.terminal_rounded,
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
                child: AnimatedContainer(
                  duration: CodeLogMotion.duration(
                    context,
                    CodeLogMotion.micro,
                  ),
                  curve: CodeLogMotion.standardCurve,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: CodeLogColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: streakDays > 0
                          ? CodeLogColors.streakFlame.withValues(alpha: 0.45)
                          : CodeLogColors.border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 15,
                        color: streakDays > 0
                            ? CodeLogColors.streakFlame
                            : CodeLogColors.textMuted,
                      ),
                      const SizedBox(width: 4),
                      AnimatedSwitcher(
                        duration: CodeLogMotion.duration(
                          context,
                          CodeLogMotion.micro,
                        ),
                        child: Text(
                          '${streakDays}d',
                          key: ValueKey<int>(streakDays),
                          style: CodeLogTextStyles.monoBadge.copyWith(
                            fontSize: 11,
                            color: streakDays > 0
                                ? CodeLogColors.textPrimary
                                : CodeLogColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          body: TweenAnimationBuilder<double>(
            key: ValueKey<int>(_selectedIndex),
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: CodeLogMotion.duration(
              context,
              CodeLogMotion.transition,
            ),
            curve: CodeLogMotion.standardCurve,
            builder: (context, progress, child) {
              return Opacity(
                opacity: progress.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, 10 * (1.0 - progress)),
                  child: child,
                ),
              );
            },
            child: IndexedStack(
              index: _selectedIndex,
              children: pages,
            ),
          ),
          floatingActionButton: AnimatedSwitcher(
            duration: CodeLogMotion.duration(context, CodeLogMotion.micro),
            switchInCurve: CodeLogMotion.springCurve,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: ScaleTransition(scale: anim, child: child),
            ),
            child: showFab
                ? AnimatedPressScale(
                    key: const ValueKey<String>('fab_visible'),
                    child: FloatingActionButton(
                      key: const ValueKey<String>('log_problem_fab'),
                      onPressed: _openAddProblem,
                      tooltip: 'Log Problem',
                      child: const Icon(Icons.add_rounded, size: 24),
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey<String>('fab_hidden')),
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: CodeLogColors.border),
              ),
            ),
            child: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _goToTab,
              destinations: const <NavigationDestination>[
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard_rounded),
                  label: 'Dashboard',
                ),
                NavigationDestination(
                  icon: Icon(Icons.code_rounded),
                  selectedIcon: Icon(Icons.code_rounded),
                  label: 'Problems',
                ),
                NavigationDestination(
                  icon: Icon(Icons.category_outlined),
                  selectedIcon: Icon(Icons.category_rounded),
                  label: 'Topics',
                ),
                NavigationDestination(
                  icon: Icon(Icons.bar_chart_outlined),
                  selectedIcon: Icon(Icons.bar_chart_rounded),
                  label: 'Stats',
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings_rounded),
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
