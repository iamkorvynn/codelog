import 'package:material_ui/material_ui.dart';

import '../models/topic_summary.dart';
import '../services/codelog_controller.dart';
import '../theme/codelog_colors.dart';
import '../utils/validators.dart';
import '../widgets/section_header.dart';
import '../widgets/topic_card.dart';
import '../widgets/weakest_topics_card.dart';
import 'add_edit_problem_screen.dart';

/// Displays weakest topics to practise next and per-topic breakdown cards.
class TopicsScreen extends StatelessWidget {
  const TopicsScreen({
    super.key,
    required this.controller,
    this.onFilterByTopic,
  });

  final CodeLogController controller;
  final ValueChanged<String>? onFilterByTopic;

  Future<void> _showAddCustomTopicDialog(BuildContext context) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _AddCustomTopicDialog(),
    );

    if (name == null || name.isEmpty || !context.mounted) return;
    final created = await controller.addCustomTopic(name);
    if (!context.mounted) return;
    if (created == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Topic already exists.')),
      );
    }
  }

  void _openPracticeForTopic(BuildContext context, TopicSummary topic) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddEditProblemScreen(
          controller: controller,
          initialTopic: topic.name,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final summaries = controller.topicSummaries;
        final weakest = controller.weakestTopics;
        final hasAnyProblems = controller.allProblems.isNotEmpty;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              WeakestTopicsCard(
                weakestTopics: weakest,
                hasAnyProblems: hasAnyProblems,
                onSelectTopic: (topic) {
                  if (onFilterByTopic != null && topic.totalSolved > 0) {
                    onFilterByTopic!(topic.name);
                  } else {
                    _openPracticeForTopic(context, topic);
                  }
                },
              ),
              const SizedBox(height: 18),
              SectionHeader(
                title: 'All Topics (${summaries.length})',
                subtitle: 'Tap a topic to view problems or + to log one',
                actionLabel: '+ Custom',
                onAction: () => _showAddCustomTopicDialog(context),
              ),
              const SizedBox(height: 10),
              ...summaries.map(
                (summary) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TopicCard(
                    summary: summary,
                    onTap: () {
                      if (onFilterByTopic != null) {
                        onFilterByTopic!(summary.name);
                      }
                    },
                    onPractice: () => _openPracticeForTopic(context, summary),
                  ),
                ),
              ),
              if (controller.customTopics.isNotEmpty) ...<Widget>[
                const SizedBox(height: 6),
                Text(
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
    return AlertDialog(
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
    );
  }
}
