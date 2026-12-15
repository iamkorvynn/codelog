import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/difficulty.dart';
import '../models/problem_filter.dart';
import '../services/codelog_controller.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_text_styles.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/problem_list_tile.dart';
import 'add_edit_problem_screen.dart';
import 'problem_detail_screen.dart';

/// Searchable, filterable, and sortable list of logged coding problems.
class ProblemsScreen extends StatefulWidget {
  const ProblemsScreen({
    super.key,
    required this.controller,
  });

  final CodeLogController controller;

  @override
  State<ProblemsScreen> createState() => _ProblemsScreenState();
}

class _ProblemsScreenState extends State<ProblemsScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.controller.filter.searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openFilterSheet() async {
    final current = widget.controller.filter;
    final topics = widget.controller.availableTopics;
    final platforms = widget.controller.availablePlatforms;
    final languages = widget.controller.availableLanguages;

    String? topic = topics.contains(current.topic) ? current.topic : null;
    Difficulty? difficulty = current.difficulty;
    String? platform =
        platforms.contains(current.platform) ? current.platform : null;
    String? language =
        languages.contains(current.language) ? current.language : null;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CodeLogColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Text(
                            'Filter Problems',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              setModalState(() {
                                topic = null;
                                difficulty = null;
                                platform = null;
                                language = null;
                              });
                            },
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String?>(
                        key: const ValueKey<String>('filter_topic_dropdown'),
                        initialValue: topic,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Topic'),
                        items: <DropdownMenuItem<String?>>[
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('All topics'),
                          ),
                          ...topics.map(
                            (t) => DropdownMenuItem<String?>(
                              value: t,
                              child: Text(t),
                            ),
                          ),
                        ],
                        onChanged: (val) => setModalState(() => topic = val),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<Difficulty?>(
                        key: const ValueKey<String>(
                          'filter_difficulty_dropdown',
                        ),
                        initialValue: difficulty,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Difficulty',
                        ),
                        items: <DropdownMenuItem<Difficulty?>>[
                          const DropdownMenuItem<Difficulty?>(
                            value: null,
                            child: Text('All difficulties'),
                          ),
                          ...Difficulty.values.map(
                            (d) => DropdownMenuItem<Difficulty?>(
                              value: d,
                              child: Text(d.label),
                            ),
                          ),
                        ],
                        onChanged: (val) =>
                            setModalState(() => difficulty = val),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String?>(
                        key: const ValueKey<String>('filter_platform_dropdown'),
                        initialValue: platform,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Platform',
                        ),
                        items: <DropdownMenuItem<String?>>[
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('All platforms'),
                          ),
                          ...platforms.map(
                            (p) => DropdownMenuItem<String?>(
                              value: p,
                              child: Text(p),
                            ),
                          ),
                        ],
                        onChanged: (val) => setModalState(() => platform = val),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String?>(
                        key: const ValueKey<String>('filter_language_dropdown'),
                        initialValue: language,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Language',
                        ),
                        items: <DropdownMenuItem<String?>>[
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('All languages'),
                          ),
                          ...languages.map(
                            (l) => DropdownMenuItem<String?>(
                              value: l,
                              child: Text(l),
                            ),
                          ),
                        ],
                        onChanged: (val) => setModalState(() => language = val),
                      ),
                      const SizedBox(height: 18),
                      FilledButton(
                        key: const ValueKey<String>('apply_filters_button'),
                        onPressed: () {
                          widget.controller.updateFilter(
                            current.copyWith(
                              topic: topic,
                              clearTopic: topic == null,
                              difficulty: difficulty,
                              clearDifficulty: difficulty == null,
                              platform: platform,
                              clearPlatform: platform == null,
                              language: language,
                              clearLanguage: language == null,
                            ),
                          );
                          Navigator.of(sheetContext).pop();
                        },
                        child: const Text('Apply Filters'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final filter = widget.controller.filter;
        if (_searchController.text != filter.searchQuery) {
          _searchController.value = TextEditingValue(
            text: filter.searchQuery,
            selection: TextSelection.collapsed(
              offset: filter.searchQuery.length,
            ),
          );
        }

        final problems = widget.controller.filteredProblems;
        final hasAnyProblems = widget.controller.allProblems.isNotEmpty;

        return Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          key: const ValueKey<String>('problems_search_field'),
                          controller: _searchController,
                          onChanged: widget.controller.setSearchQuery,
                          decoration: InputDecoration(
                            hintText: 'Search problems...',
                            prefixIcon: Icon(
                              PhosphorIconsRegular.magnifyingGlass,
                              size: 20,
                            ),
                            suffixIcon: filter.searchQuery.isNotEmpty
                                ? IconButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      widget.controller.setSearchQuery('');
                                    },
                                    icon: Icon(
                                      PhosphorIconsRegular.x,
                                      size: 18,
                                    ),
                                  )
                                : null,
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Badge(
                        isLabelVisible: filter.activeFilterCount > 0,
                        label: Text('${filter.activeFilterCount}'),
                        child: IconButton.outlined(
                          key: const ValueKey<String>(
                            'open_filter_sheet_button',
                          ),
                          onPressed: _openFilterSheet,
                          tooltip: 'Filter problems',
                          icon: Icon(
                            PhosphorIconsRegular.slidersHorizontal,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      PopupMenuButton<ProblemSortBy>(
                        key: const ValueKey<String>('sort_menu_button'),
                        tooltip: 'Sort problems',
                        initialValue: filter.sortBy,
                        icon: Icon(PhosphorIconsRegular.sortAscending),
                        onSelected: widget.controller.setSortBy,
                        itemBuilder: (context) => ProblemSortBy.values
                            .map(
                              (option) => PopupMenuItem<ProblemSortBy>(
                                value: option,
                                child: Row(
                                  children: <Widget>[
                                    Icon(
                                      filter.sortBy == option
                                          ? PhosphorIconsBold.check
                                          : PhosphorIconsRegular.circle,
                                      size: 16,
                                      color: filter.sortBy == option
                                          ? CodeLogColors.accent
                                          : CodeLogColors.textMuted,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(option.label),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: <Widget>[
                              _QuickFilterPill(
                                label: filter.topic ?? 'Topic',
                                active: filter.topic != null,
                                onTap: _openFilterSheet,
                              ),
                              const SizedBox(width: 6),
                              _QuickFilterPill(
                                label: filter.difficulty?.label ?? 'Difficulty',
                                active: filter.difficulty != null,
                                onTap: _openFilterSheet,
                              ),
                              const SizedBox(width: 6),
                              _QuickFilterPill(
                                label: filter.platform ?? 'Platform',
                                active: filter.platform != null,
                                onTap: _openFilterSheet,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${problems.length} solved',
                        style: CodeLogTextStyles.monoBadge.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: CodeLogColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (filter.activeFilterCount > 0)
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: <Widget>[
                    if (filter.topic != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InputChip(
                          label: Text('Topic: ${filter.topic}'),
                          onDeleted: () => widget.controller.updateFilter(
                            filter.copyWith(clearTopic: true),
                          ),
                        ),
                      ),
                    if (filter.difficulty != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InputChip(
                          label: Text(filter.difficulty!.label),
                          onDeleted: () => widget.controller.updateFilter(
                            filter.copyWith(clearDifficulty: true),
                          ),
                        ),
                      ),
                    if (filter.platform != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InputChip(
                          label: Text(filter.platform!),
                          onDeleted: () => widget.controller.updateFilter(
                            filter.copyWith(clearPlatform: true),
                          ),
                        ),
                      ),
                    if (filter.language != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InputChip(
                          label: Text(filter.language!),
                          onDeleted: () => widget.controller.updateFilter(
                            filter.copyWith(clearLanguage: true),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            Expanded(
              child: problems.isEmpty
                  ? EmptyStateView(
                      icon: hasAnyProblems
                          ? PhosphorIconsRegular.funnelX
                          : PhosphorIconsRegular.terminalWindow,
                      title: hasAnyProblems
                          ? 'No matching problems'
                          : 'No problems logged yet',
                      message: hasAnyProblems
                          ? 'Try clearing your search or active filters.'
                          : 'Log your first solved coding problem to begin building your history.',
                      actionLabel:
                          hasAnyProblems ? 'Clear Filters' : 'Log Problem',
                      onAction: () {
                        if (hasAnyProblems) {
                          _searchController.clear();
                          widget.controller.clearFilters();
                        } else {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => AddEditProblemScreen(
                                controller: widget.controller,
                              ),
                            ),
                          );
                        }
                      },
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 88),
                      itemCount: problems.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final problem = problems[index];
                        return ProblemListTile(
                          problem: problem,
                          onTap: () {
                            if (problem.id == null) return;
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ProblemDetailScreen(
                                  controller: widget.controller,
                                  problemId: problem.id!,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _QuickFilterPill extends StatelessWidget {
  const _QuickFilterPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? CodeLogColors.accent.withValues(alpha: 0.14)
              : CodeLogColors.surfaceElevated,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? CodeLogColors.accent : CodeLogColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                color: active
                    ? CodeLogColors.accent
                    : CodeLogColors.textSecondary,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              PhosphorIconsRegular.caretDown,
              size: 15,
              color: active ? CodeLogColors.accent : CodeLogColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
