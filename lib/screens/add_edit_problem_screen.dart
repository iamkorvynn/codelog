import 'package:material_ui/material_ui.dart';

import '../constants/languages.dart';
import '../constants/platforms.dart';
import '../models/difficulty.dart';
import '../models/problem.dart';
import '../services/codelog_controller.dart';
import '../theme/codelog_colors.dart';
import '../theme/codelog_motion.dart';
import '../theme/codelog_text_styles.dart';
import '../theme/semantic_colors.dart';
import '../utils/date_formatters.dart';
import '../utils/text_normalizer.dart';
import '../utils/validators.dart';
import '../widgets/motion_widgets.dart';

/// Add or edit a solved coding problem using a SingleChildScrollView + Column
/// form so off-screen fields always remain mounted and validated on save.
class AddEditProblemScreen extends StatefulWidget {
  const AddEditProblemScreen({
    super.key,
    required this.controller,
    this.existingProblem,
    this.initialTopic,
  });

  final CodeLogController controller;
  final Problem? existingProblem;
  final String? initialTopic;

  bool get isEditing => existingProblem != null;

  @override
  State<AddEditProblemScreen> createState() => _AddEditProblemScreenState();
}

class _AddEditProblemScreenState extends State<AddEditProblemScreen> {
  static const String _customOption = 'Custom';

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _customPlatformController;
  late final TextEditingController _customTopicController;
  late final TextEditingController _customLanguageController;
  late final TextEditingController _timeController;
  late final TextEditingController _notesController;

  late String _selectedPlatform;
  late String _selectedTopic;
  late Difficulty _selectedDifficulty;
  late String _selectedLanguage;
  late DateTime _solvedDate;
  bool _isSaving = false;
  int _errorShakeCount = 0;

  late final List<String> _topicOptions;
  late final List<String> _languageOptions;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingProblem;

    _titleController = TextEditingController(text: existing?.title ?? '');
    _timeController = TextEditingController(
      text: existing != null && existing.timeMinutes > 0
          ? existing.timeMinutes.toString()
          : '',
    );
    _notesController = TextEditingController(text: existing?.notes ?? '');

    // Platform
    final existingPlatform = existing?.platform.trim() ?? '';
    if (existingPlatform.isEmpty) {
      _selectedPlatform = BuiltInPlatforms.presets.first;
      _customPlatformController = TextEditingController();
    } else if (BuiltInPlatforms.isBuiltIn(existingPlatform)) {
      _selectedPlatform = BuiltInPlatforms.presets.firstWhere(
        (p) => p.toLowerCase() == existingPlatform.toLowerCase(),
      );
      _customPlatformController = TextEditingController();
    } else {
      _selectedPlatform = _customOption;
      _customPlatformController = TextEditingController(text: existingPlatform);
    }

    // Topic
    _topicOptions = TextNormalizer.mergeDistinct(
      widget.controller.availableTopics,
      existing != null ? <String>[existing.topic] : const <String>[],
    );
    final seedTopic = existing?.topic ?? widget.initialTopic ?? '';
    if (seedTopic.isNotEmpty &&
        _topicOptions.any((t) => t.toLowerCase() == seedTopic.toLowerCase())) {
      _selectedTopic = _topicOptions.firstWhere(
        (t) => t.toLowerCase() == seedTopic.toLowerCase(),
      );
      _customTopicController = TextEditingController();
    } else if (seedTopic.isNotEmpty) {
      _selectedTopic = _customOption;
      _customTopicController = TextEditingController(text: seedTopic);
    } else {
      _selectedTopic = _topicOptions.first;
      _customTopicController = TextEditingController();
    }

    // Difficulty
    _selectedDifficulty = existing?.difficulty ?? Difficulty.medium;

    // Language
    _languageOptions = TextNormalizer.mergeDistinct(
      CommonLanguages.presets,
      widget.controller.availableLanguages,
    );
    final existingLang = existing?.language.trim() ?? '';
    if (existingLang.isEmpty) {
      _selectedLanguage = _languageOptions.first;
      _customLanguageController = TextEditingController();
    } else if (_languageOptions
        .any((l) => l.toLowerCase() == existingLang.toLowerCase())) {
      _selectedLanguage = _languageOptions.firstWhere(
        (l) => l.toLowerCase() == existingLang.toLowerCase(),
      );
      _customLanguageController = TextEditingController();
    } else {
      _selectedLanguage = _customOption;
      _customLanguageController = TextEditingController(text: existingLang);
    }

    _solvedDate = existing?.solvedAt ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _customPlatformController.dispose();
    _customTopicController.dispose();
    _customLanguageController.dispose();
    _timeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _solvedDate.isAfter(now) ? now : _solvedDate,
      firstDate: DateTime(2015),
      lastDate: now.add(const Duration(days: 1)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _solvedDate = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _solvedDate.hour,
        _solvedDate.minute,
      );
    });
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _errorShakeCount++);
      return;
    }

    setState(() => _isSaving = true);
    try {
      final platform = _selectedPlatform == _customOption
          ? TextNormalizer.collapseWhitespace(_customPlatformController.text)
          : _selectedPlatform;
      final topic = _selectedTopic == _customOption
          ? TextNormalizer.collapseWhitespace(_customTopicController.text)
          : _selectedTopic;
      final language = _selectedLanguage == _customOption
          ? TextNormalizer.collapseWhitespace(_customLanguageController.text)
          : _selectedLanguage;
      final timeMinutes = CodeLogValidators.parseOptionalMinutes(
        _timeController.text,
      );

      final problem = Problem(
        id: widget.existingProblem?.id,
        title: _titleController.text.trim(),
        platform: platform,
        topic: topic,
        difficulty: _selectedDifficulty,
        language: language,
        timeMinutes: timeMinutes,
        solvedAt: _solvedDate,
        notes: _notesController.text.trim(),
      );

      if (widget.isEditing) {
        await widget.controller.updateProblem(problem);
      } else {
        await widget.controller.addProblem(problem);
      }

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final diffColor = SemanticColors.forDifficultyName(
      _selectedDifficulty.label,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Problem' : 'Log Problem'),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: CodeLogColors.surfaceElevated,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: CodeLogColors.border),
              ),
              child: Text(
                widget.isEditing ? 'EDIT_MODE' : 'NEW_ENTRY',
                style: CodeLogTextStyles.monoBadge.copyWith(
                  fontSize: 10,
                  color: CodeLogColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              StaggeredEntrance(
                index: 0,
                child: TextFormField(
                  key: const ValueKey<String>('problem_title_field'),
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  style: CodeLogTextStyles.monoTitle,
                  decoration: const InputDecoration(
                    labelText: 'Problem Title *',
                    hintText: 'e.g. #322 Coin Change',
                  ),
                  validator: CodeLogValidators.problemTitle,
                ),
              ),
              const SizedBox(height: 14),
              StaggeredEntrance(
                index: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    DropdownButtonFormField<String>(
                      key: const ValueKey<String>('platform_dropdown'),
                      initialValue: _selectedPlatform,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Platform'),
                      items: BuiltInPlatforms.allWithCustom
                          .map(
                            (platform) => DropdownMenuItem<String>(
                              value: platform,
                              child: Text(platform),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedPlatform = value);
                        }
                      },
                    ),
                    AnimatedSize(
                      duration: CodeLogMotion.duration(
                        context,
                        CodeLogMotion.micro,
                      ),
                      curve: CodeLogMotion.standardCurve,
                      child: _selectedPlatform == _customOption
                          ? Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: TextFormField(
                                key: const ValueKey<String>(
                                  'custom_platform_field',
                                ),
                                controller: _customPlatformController,
                                decoration: const InputDecoration(
                                  labelText: 'Custom Platform Name',
                                  hintText: 'e.g. AtCoder',
                                ),
                                validator: (val) =>
                                    CodeLogValidators.requiredText(
                                  val,
                                  fieldName: 'Custom platform',
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              StaggeredEntrance(
                index: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    DropdownButtonFormField<String>(
                      key: const ValueKey<String>('topic_dropdown'),
                      initialValue: _selectedTopic,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Topic',
                        helperText: 'Select primary pattern',
                      ),
                      items: <String>[..._topicOptions, _customOption]
                          .map(
                            (topic) => DropdownMenuItem<String>(
                              value: topic,
                              child: Text(topic),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedTopic = value);
                        }
                      },
                    ),
                    AnimatedSize(
                      duration: CodeLogMotion.duration(
                        context,
                        CodeLogMotion.micro,
                      ),
                      curve: CodeLogMotion.standardCurve,
                      child: _selectedTopic == _customOption
                          ? Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: TextFormField(
                                key: const ValueKey<String>(
                                  'custom_topic_field',
                                ),
                                controller: _customTopicController,
                                decoration: const InputDecoration(
                                  labelText: 'Custom Topic Name',
                                  hintText: 'e.g. Segment Tree',
                                ),
                                validator: CodeLogValidators.customTopicName,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              StaggeredEntrance(
                index: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const _FieldLabel(label: 'Difficulty'),
                    const SizedBox(height: 6),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        return SegmentedButton<Difficulty>(
                          showSelectedIcon: constraints.maxWidth >= 360,
                          style: SegmentedButton.styleFrom(
                            selectedBackgroundColor: SemanticColors.subtleTint(
                              diffColor,
                              alpha: 0.18,
                            ),
                            selectedForegroundColor: diffColor,
                            backgroundColor: CodeLogColors.surface,
                            foregroundColor: CodeLogColors.textSecondary,
                            side: const BorderSide(color: CodeLogColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          segments: Difficulty.values
                              .map(
                                (d) => ButtonSegment<Difficulty>(
                                  value: d,
                                  label: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      d.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          CodeLogTextStyles.monoBadge.copyWith(
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          selected: <Difficulty>{_selectedDifficulty},
                          onSelectionChanged: (selection) {
                            if (selection.isNotEmpty) {
                              setState(
                                () => _selectedDifficulty = selection.first,
                              );
                            }
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              StaggeredEntrance(
                index: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    DropdownButtonFormField<String>(
                      key: const ValueKey<String>('language_dropdown'),
                      initialValue: _selectedLanguage,
                      isExpanded: true,
                      decoration:
                          const InputDecoration(labelText: 'Language Used'),
                      items: <String>[..._languageOptions, _customOption]
                          .map(
                            (lang) => DropdownMenuItem<String>(
                              value: lang,
                              child: Text(lang),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedLanguage = value);
                        }
                      },
                    ),
                    AnimatedSize(
                      duration: CodeLogMotion.duration(
                        context,
                        CodeLogMotion.micro,
                      ),
                      curve: CodeLogMotion.standardCurve,
                      child: _selectedLanguage == _customOption
                          ? Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: TextFormField(
                                key: const ValueKey<String>(
                                  'custom_language_field',
                                ),
                                controller: _customLanguageController,
                                decoration: const InputDecoration(
                                  labelText: 'Custom Language',
                                  hintText: 'e.g. Haskell',
                                ),
                                validator: (val) =>
                                    CodeLogValidators.requiredText(
                                  val,
                                  fieldName: 'Language',
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              StaggeredEntrance(
                index: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final timeField = TextFormField(
                          key: const ValueKey<String>('time_minutes_field'),
                          controller: _timeController,
                          keyboardType: TextInputType.number,
                          style: CodeLogTextStyles.monoTitle,
                          decoration: InputDecoration(
                            labelText: 'Time Taken',
                            hintText: '25',
                            suffixText: 'min',
                            suffixStyle: CodeLogTextStyles.monoBadge.copyWith(
                              color: CodeLogColors.textSecondary,
                            ),
                          ),
                          validator: CodeLogValidators.optionalPositiveMinutes,
                        );
                        final dateField = InkWell(
                          key: const ValueKey<String>('date_picker_field'),
                          onTap: _pickDate,
                          borderRadius: BorderRadius.circular(8),
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Date Solved',
                              suffixIcon: Icon(
                                Icons.calendar_today_rounded,
                                size: 17,
                              ),
                            ),
                            child: Text(
                              DateFormatters.formatShortDate(_solvedDate),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: CodeLogTextStyles.monoBadge.copyWith(
                                fontSize: 13,
                                color: CodeLogColors.textPrimary,
                              ),
                            ),
                          ),
                        );
                        if (constraints.maxWidth < 340) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              timeField,
                              const SizedBox(height: 14),
                              dateField,
                            ],
                          );
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(child: timeField),
                            const SizedBox(width: 12),
                            Expanded(child: dateField),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: <Widget>[
                        ActionChip(
                          key: const ValueKey<String>('quick_date_today'),
                          label: const Text('Today'),
                          onPressed: () {
                            final now = DateTime.now();
                            setState(() => _solvedDate = now);
                          },
                        ),
                        ActionChip(
                          key: const ValueKey<String>('quick_date_yesterday'),
                          label: const Text('Yesterday'),
                          onPressed: () {
                            final now = DateTime.now();
                            setState(
                              () => _solvedDate = DateTime(
                                now.year,
                                now.month,
                                now.day - 1,
                                now.hour,
                                now.minute,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              StaggeredEntrance(
                index: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const _FieldLabel(
                      label: 'Approach & Complexity Notes',
                      trailing: 'Markdown / Mono',
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      key: const ValueKey<String>('notes_field'),
                      controller: _notesController,
                      minLines: 3,
                      maxLines: 6,
                      style: CodeLogTextStyles.monoCode,
                      decoration: const InputDecoration(
                        hintText: '// Intuition, complexity, edge cases...',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ErrorShake(
                shakeKey: _errorShakeCount,
                child: AnimatedPressScale(
                  enabled: !_isSaving,
                  child: FilledButton.icon(
                    key: const ValueKey<String>('save_problem_button'),
                    onPressed: _isSaving ? null : _save,
                    icon: const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 19,
                    ),
                    label: Text(
                      widget.isEditing ? 'Save Changes' : 'Save Problem',
                    ),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({
    required this.label,
    this.trailing,
  });

  final String label;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: CodeLogColors.textSecondary,
            ),
          ),
        ),
        if (trailing != null) ...<Widget>[
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              trailing!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CodeLogTextStyles.monoBadge.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: CodeLogColors.textMuted,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
