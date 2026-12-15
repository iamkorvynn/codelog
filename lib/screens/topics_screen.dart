import 'package:material_ui/material_ui.dart';

import '../models/topic_summary.dart';
import '../services/codelog_controller.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_motion.dart';
import '../utils/validators.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/motion_widgets.dart';
import '../widgets/section_header.dart';
import '../widgets/topic_card.dart';
import '../widgets/weakest_topics_card.dart';
import 'add_edit_problem_screen.dart';

enum _TopicSortMode { defaultOrder, mostSolved, fewestSolved }

/// Displays weakest topics to practise next and per-topic breakdown cards.
class TopicsScreen extends StatefulWidget {
  const TopicsScreen({
    super.key,
    required this.controller,
    this.onFilterByTopic,
  });

  final CodeLogController controller;
  final ValueChanged<String>? onFilterByTopic;

  @override
  State<TopicsScreen> createState() => _TopicsScreenState();
}

class _TopicsScreenState extends State<TopicsScreen> {
  _TopicSortMode _sortMode = _TopicSortMode.defaultOrder;

  Future<void> _showAddCustomTopicDialog(BuildContext context) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _AddCustomTopicDialog(),
    );

    if (name == null || name.isEmpty || !context.mounted) return;
    final created = await widget.controller.addCustomTopic(name);
    if (!context.mounted) return;
    if (created == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Topic already exists.')),
      );
    }
  }

  void _openPracticeForTopic(BuildContext context, TopicSummary topic) {
    Navigator.of(context).push(
      CodeLogMotion.route<void>(
        AddEditProblemScreen(
          controller: widget.controller,
          initialTopic: topic.name,
        ),
      ),
    );
  }

  Future<void> _deleteCustomTopic(
    BuildContext context,
    TopicSummary summary,
  ) async {
    final matching = widget.controller.customTopics.where(
      (t) => t.name.toLowerCase() == summary.name.toLowerCase(),
    );
    if (matching.isEmpty || matching.first.id == null) return;

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Custom Topic',
      message: 'Remove "${summary.name}" from your custom topics list?',
      confirmLabel: 'Delete',
    );
    if (!confirmed) return;
    await widget.controller.deleteCustomTopic(matching.first.id!);
  }

  List<TopicSummary> _sortedSummaries(List<TopicSummary> input) {
    final list = input.toList();
    switch (_sortMode) {
      case _TopicSortMode.defaultOrder:
        return list;
      case _TopicSortMode.mostSolved:
        list.sort((a, b) {
          final cmp = b.totalSolved.compareTo(a.totalSolved);
          if (cmp != 0) return cmp;
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
        return list;
      case _TopicSortMode.fewestSolved:
        list.sort((a, b) {
          final cmp = a.totalSolved.compareTo(b.totalSolved);
          if (cmp != 0) return cmp;
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
        return list;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final summaries = _sortedSummaries(widget.controller.topicSummaries);
        final weakest = widget.controller.weakestTopics;
        final hasAnyProblems = widget.controller.allProblems.isNotEmpty;
        final weakestNames = hasAnyProblems
            ? weakest.map((t) => t.name.toLowerCase()).toSet()
            : <String>{};

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              StaggeredEntrance(
                index: 0,
                child: WeakestTopicsCard(
                  weakestTopics: weakest,
                  hasAnyProblems: hasAnyProblems,
                  onSelectTopic: (topic) {
                    if (widget.onFilterByTopic != null &&
                        topic.totalSolved > 0) {
                      widget.onFilterByTopic!(topic.name);
                    } else {
                      _openPracticeForTopic(context, topic);
                    }
                  },
                ),
              ),
              const SizedBox(height: 18),
              StaggeredEntrance(
                index: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    SectionHeader(
                      title: 'All Topics (${summaries.length})',
                      subtitle:
                          'Tap a topic to view problems or + to log one',
                      actionLabel: '+ Custom',
                      onAction: () => _showAddCustomTopicDialog(context),
                    ),
                    const SizedBox(height: 10),
                    SegmentedButton<_TopicSortMode>(
                      segments: const <ButtonSegment<_TopicSortMode>>[
                        ButtonSegment<_TopicSortMode>(
                          value: _TopicSortMode.defaultOrder,
                          label: Text('Default'),
                        ),
                        ButtonSegment<_TopicSortMode>(
                          value: _TopicSortMode.mostSolved,
                          label: Text('Most Solved'),
                        ),
                        ButtonSegment<_TopicSortMode>(
                          value: _TopicSortMode.fewestSolved,
                          label: Text('Weakest'),
                        ),
                      ],
                      selected: <_TopicSortMode>{_sortMode},
                      onSelectionChanged: (sel) {
                        if (sel.isNotEmpty) {
                          setState(() => _sortMode = sel.first);
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TweenAnimationBuilder<double>(
                key: ValueKey<_TopicSortMode>(_sortMode),
                tween: Tween<double>(begin: 0.0, end: 1.0),
                duration: CodeLogMotion.duration(context, CodeLogMotion.micro),
                curve: CodeLogMotion.standardCurve,
                builder: (context, progress, child) {
                  return Opacity(
                    opacity: progress.clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: Offset(0, 8 * (1.0 - progress)),
                      child: child,
                    ),
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: List<Widget>.generate(summaries.length, (i) {
                    final summary = summaries[i];
                    return StaggeredEntrance(
                      index: (2 + i).clamp(0, 8),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: TopicCard(
                          summary: summary,
                          isWeakestHighlight:
                              weakestNames.contains(summary.name.toLowerCase()),
                          onTap: () {
                            if (widget.onFilterByTopic != null) {
                              widget.onFilterByTopic!(summary.name);
                            }
                          },
                          onPractice: () =>
                              _openPracticeForTopic(context, summary),
                          onDelete: summary.isCustom && summary.totalSolved == 0
                              ? () => _deleteCustomTopic(context, summary)
                              : null,
                        ),
                      ),
                    );
                  }),
                ),
              ),
              if (widget.controller.customTopics.isNotEmpty) ...<Widget>[
                const SizedBox(height: 6),
                const Text(
                  'Custom topics stay tracked even when 0 problems remain.',
                  style: TextStyle(
                    fontSize: 11,
                    color: CodeLogColors.textMuted,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _AddCustomTopicDialog extends StatefulWidget {
  const _AddCustomTopicDialog();

  @override
  State<_AddCustomTopicDialog> createState() => _AddCustomTopicDialogState();
}

class _AddCustomTopicDialogState extends State<_AddCustomTopicDialog> {
  final TextEditingController _controller = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedDialogEntrance(
      child: AlertDialog(
        title: const Text('Add Custom Topic'),
        content: Form(
          key: _formKey,
          child: TextFormField(
            key: const ValueKey<String>('new_custom_topic_field'),
            controller: _controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Topic Name',
              hintText: 'e.g. Segment Tree',
            ),
            validator: CodeLogValidators.customTopicName,
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey<String>('save_custom_topic_button'),
            onPressed: () {
              if (_formKey.currentState?.validate() ?? false) {
                Navigator.of(context).pop(_controller.text.trim());
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
