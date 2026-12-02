import 'package:material_ui/material_ui.dart';

import '../models/problem_filter.dart';
import '../services/codelog_controller.dart';
import '../theme/codelog_colors.dart';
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

  static const List<String> _titles = <String>[
    'CodeLog',
    'Problems',
    'Topics',
    'Stats',
    'Settings',
  ];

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

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: <Widget>[
                if (_selectedIndex == 0) ...<Widget>[
                  const Icon(
                    Icons.terminal_rounded,
                    size: 22,
                    color: CodeLogColors.accent,
                  ),
                  const SizedBox(width: 8),
                ],
                Text(_titles[_selectedIndex]),
              ],
            ),
          ),
          body: IndexedStack(
            index: _selectedIndex,
            children: pages,
          ),
          floatingActionButton: showFab
              ? FloatingActionButton.extended(
                  key: const ValueKey<String>('log_problem_fab'),
                  onPressed: _openAddProblem,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Log Problem'),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _goToTab,
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard_rounded),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(Icons.list_alt_outlined),
                selectedIcon: Icon(Icons.list_alt_rounded),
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
        );
      },
    );
  }
}
