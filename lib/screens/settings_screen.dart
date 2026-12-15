import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../services/codelog_controller.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_motion.dart';
import '../theme/codelog_text_styles.dart';
import '../utils/date_formatters.dart';
import '../utils/validators.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/motion_widgets.dart';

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
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              StaggeredEntrance(
                index: 0,
                child: const Text(
                  'Settings',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: CodeLogColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              StaggeredEntrance(
                index: 1,
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          children: <Widget>[
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Daily Practice Goal',
                                    style: CodeLogTextStyles.sectionTitle,
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Problems per day',
                                    style: CodeLogTextStyles.mutedCaption,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: CodeLogColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: CodeLogColors.border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  IconButton(
                                    key: const ValueKey<String>(
                                      'decrease_goal_button',
                                    ),
                                    onPressed: settings.dailyGoal >
                                            AppSettings.minDailyGoal
                                        ? () => controller.updateDailyGoal(
                                              settings.dailyGoal - 1,
                                            )
                                        : null,
                                    tooltip: 'Decrease daily goal',
                                    icon: const Icon(
                                      Icons.remove_rounded,
                                      size: 16,
                                    ),
                                    visualDensity: VisualDensity.compact,
                                    constraints: const BoxConstraints(
                                      minWidth: 32,
                                      minHeight: 32,
                                    ),
                                    padding: EdgeInsets.zero,
                                  ),
                                  InkWell(
                                    key: const ValueKey<String>(
                                      'edit_goal_tap',
                                    ),
                                    onTap: () => _editGoalDialog(
                                      context,
                                      settings.dailyGoal,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 4,
                                      ),
                                      child: AnimatedSwitcher(
                                        duration: CodeLogMotion.duration(
                                          context,
                                          CodeLogMotion.micro,
                                        ),
                                        child: Text(
                                          '${settings.dailyGoal} / day',
                                          key: ValueKey<int>(settings.dailyGoal),
                                          style: CodeLogTextStyles.monoBadge
                                              .copyWith(
                                            fontSize: 12,
                                            color: CodeLogColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    key: const ValueKey<String>(
                                      'increase_goal_button',
                                    ),
                                    onPressed: settings.dailyGoal <
                                            AppSettings.maxDailyGoal
                                        ? () => controller.updateDailyGoal(
                                              settings.dailyGoal + 1,
                                            )
                                        : null,
                                    tooltip: 'Increase daily goal',
                                    icon: const Icon(
                                      Icons.add_rounded,
                                      size: 16,
                                    ),
                                    visualDensity: VisualDensity.compact,
                                    constraints: const BoxConstraints(
                                      minWidth: 32,
                                      minHeight: 32,
                                    ),
                                    padding: EdgeInsets.zero,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: InkWell(
                                key: const ValueKey<String>(
                                  'reminder_time_tile',
                                ),
                                onTap: () =>
                                    _pickReminderTime(context, settings),
                                borderRadius: BorderRadius.circular(6),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    const Text(
                                      'Daily Reminder',
                                      style: CodeLogTextStyles.sectionTitle,
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: <Widget>[
                                        AnimatedDefaultTextStyle(
                                          duration: CodeLogMotion.duration(
                                            context,
                                            CodeLogMotion.micro,
                                          ),
                                          style: CodeLogTextStyles.monoBadge
                                              .copyWith(
                                            fontSize: 12,
                                            color: settings.reminderEnabled
                                                ? CodeLogColors.accent
                                                : CodeLogColors.textSecondary,
                                          ),
                                          child: Text(
                                            DateFormatters.formatTimeOfDay(
                                              settings.reminderHour,
                                              settings.reminderMinute,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: AnimatedSwitcher(
                                            duration: CodeLogMotion.duration(
                                              context,
                                              CodeLogMotion.micro,
                                            ),
                                            child: Align(
                                              key: ValueKey<bool>(
                                                settings.reminderEnabled,
                                              ),
                                              alignment: Alignment.centerLeft,
                                              child: Text(
                                                settings.reminderEnabled
                                                    ? 'Scheduled daily'
                                                    : 'Off',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: CodeLogTextStyles
                                                    .mutedCaption,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Switch(
                              key: const ValueKey<String>('reminder_toggle'),
                              value: settings.reminderEnabled,
                              onChanged: (val) => _toggleReminder(context, val),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          children: <Widget>[
                            const Expanded(
                              child: Text(
                                'Appearance',
                                style: CodeLogTextStyles.sectionTitle,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: CodeLogColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: CodeLogColors.border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  const Icon(
                                    Icons.lock_outline_rounded,
                                    size: 13,
                                    color: CodeLogColors.textSecondary,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'Dark only',
                                    style: CodeLogTextStyles.monoBadge.copyWith(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: CodeLogColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              StaggeredEntrance(
                index: 2,
                child: AnimatedPressScale(
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      key: const ValueKey<String>('clear_all_data_tile'),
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
                      trailing: const Icon(
                        Icons.delete_forever_rounded,
                        color: CodeLogColors.danger,
                      ),
                      onTap: () => _confirmClearAllData(context),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const StaggeredEntrance(
                index: 3,
                child: Text(
                  'CodeLog · Local SQLite · Offline-first',
                  textAlign: TextAlign.center,
                  style: CodeLogTextStyles.mutedCaption,
                ),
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
    return AnimatedDialogEntrance(
      child: AlertDialog(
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
      ),
    );
  }
}
