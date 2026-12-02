import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../services/codelog_controller.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_text_styles.dart';
import '../utils/date_formatters.dart';
import '../utils/validators.dart';
import '../widgets/confirm_dialog.dart';

/// Settings screen for daily goal, daily reminder notification, and data reset.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
  });

  final CodeLogController controller;

  Future<void> _editGoalDialog(BuildContext context, int currentGoal) async {
    final result = await showDialog<int>(
      context: context,
      builder: (_) => _DailyGoalDialog(initialGoal: currentGoal),
    );
    if (result != null) {
      await controller.updateDailyGoal(result);
    }
  }

  Future<void> _toggleReminder(BuildContext context, bool enabled) async {
    final permitted = await controller.updateReminder(enabled: enabled);
    if (!context.mounted) return;
    if (enabled && !permitted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Notification permission denied. Enable notifications in system settings.',
          ),
        ),
      );
    }
  }

  Future<void> _pickReminderTime(
    BuildContext context,
    AppSettings settings,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: settings.reminderHour,
        minute: settings.reminderMinute,
      ),
    );
    if (picked == null || !context.mounted) return;
    final permitted = await controller.updateReminder(
      hour: picked.hour,
      minute: picked.minute,
    );
    if (!context.mounted) return;
    if (settings.reminderEnabled && !permitted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not schedule reminder.')),
      );
    }
  }

  Future<void> _confirmClearAllData(BuildContext context) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Clear All Data',
      message:
          'This permanently deletes all logged problems, custom topics, streaks, and resets preferences to defaults. This cannot be undone.',
      confirmLabel: 'Clear Everything',
    );
    if (!confirmed || !context.mounted) return;
    await controller.clearAllData();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All CodeLog data cleared.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final settings = controller.settings;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Daily Practice Goal',
                        style: CodeLogTextStyles.sectionTitle,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Problems solved per calendar day to complete your goal.',
                        style: CodeLogTextStyles.mutedCaption,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: <Widget>[
                          IconButton.outlined(
                            key: const ValueKey<String>('decrease_goal_button'),
                            onPressed: settings.dailyGoal >
                                    AppSettings.minDailyGoal
                                ? () => controller.updateDailyGoal(
                                      settings.dailyGoal - 1,
                                    )
                                : null,
                            tooltip: 'Decrease daily goal',
                            icon: const Icon(Icons.remove_rounded),
                          ),
                          Expanded(
                            child: InkWell(
                              key: const ValueKey<String>('edit_goal_tap'),
                              borderRadius: BorderRadius.circular(10),
                              onTap: () => _editGoalDialog(
                                context,
                                settings.dailyGoal,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Text(
                                  '${settings.dailyGoal} / day',
                                  textAlign: TextAlign.center,
                                  style: CodeLogTextStyles.monoMetric,
                                ),
                              ),
                            ),
                          ),
                          IconButton.outlined(
                            key: const ValueKey<String>('increase_goal_button'),
                            onPressed: settings.dailyGoal <
                                    AppSettings.maxDailyGoal
                                ? () => controller.updateDailyGoal(
                                      settings.dailyGoal + 1,
                                    )
                                : null,
                            tooltip: 'Increase daily goal',
                            icon: const Icon(Icons.add_rounded),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Column(
                  children: <Widget>[
                    SwitchListTile(
                      key: const ValueKey<String>('reminder_toggle'),
                      title: const Text('Daily Reminder'),
                      subtitle: const Text(
                        'Local notification reminding you to practise',
                      ),
                      value: settings.reminderEnabled,
                      onChanged: (val) => _toggleReminder(context, val),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      key: const ValueKey<String>('reminder_time_tile'),
                      leading: const Icon(
                        Icons.alarm_rounded,
                        color: CodeLogColors.accent,
                      ),
                      title: const Text('Reminder Time'),
                      subtitle: Text(
                        settings.reminderEnabled
                            ? 'Scheduled daily'
                            : 'Reminder is currently off',
                        style: CodeLogTextStyles.mutedCaption,
                      ),
                      trailing: Text(
                        DateFormatters.formatTimeOfDay(
                          settings.reminderHour,
                          settings.reminderMinute,
                        ),
                        style: CodeLogTextStyles.monoMetric.copyWith(
                          fontSize: 16,
                          color: settings.reminderEnabled
                              ? CodeLogColors.accent
                              : CodeLogColors.textSecondary,
                        ),
                      ),
                      onTap: () => _pickReminderTime(context, settings),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: ListTile(
                  key: const ValueKey<String>('clear_all_data_tile'),
                  leading: const Icon(
                    Icons.delete_forever_rounded,
                    color: CodeLogColors.danger,
                  ),
                  title: const Text(
                    'Clear All Data',
                    style: TextStyle(
                      color: CodeLogColors.danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'Remove all ${controller.allProblems.length} logged problems and custom topics',
                    style: CodeLogTextStyles.mutedCaption,
                  ),
                  onTap: () => _confirmClearAllData(context),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'CodeLog · Local SQLite · Offline-first',
                textAlign: TextAlign.center,
                style: CodeLogTextStyles.mutedCaption,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DailyGoalDialog extends StatefulWidget {
  const _DailyGoalDialog({required this.initialGoal});

  final int initialGoal;

  @override
  State<_DailyGoalDialog> createState() => _DailyGoalDialogState();
}

class _DailyGoalDialogState extends State<_DailyGoalDialog> {
  late final TextEditingController _controller;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialGoal.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Set Daily Goal'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const ValueKey<String>('daily_goal_input'),
          controller: _controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Problems per day (1–50)',
          ),
          validator: CodeLogValidators.dailyGoal,
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey<String>('save_daily_goal_button'),
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.of(context).pop(int.parse(_controller.text.trim()));
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
