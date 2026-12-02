import 'package:flutter/foundation.dart';

import '../constants/languages.dart';
import '../constants/platforms.dart';
import '../constants/topics.dart';
import '../models/app_settings.dart';
import '../models/custom_topic.dart';
import '../models/daily_goal_progress.dart';
import '../models/problem.dart';
import '../models/problem_filter.dart';
import '../models/stats_summary.dart';
import '../models/streak_summary.dart';
import '../models/topic_summary.dart';
import '../utils/date_utils.dart';
import '../utils/problem_query.dart';
import '../utils/text_normalizer.dart';
import 'problem_repository.dart';
import 'reminder_service.dart';
import 'settings_repository.dart';
import 'stats_calculator.dart';
import 'streak_calculator.dart';
import 'topic_analyzer.dart';
import 'topic_repository.dart';

/// Reactive application controller managing SQLite data and derived metrics.
class CodeLogController extends ChangeNotifier {
  CodeLogController({
    required this._problemRepository,
    required this._topicRepository,
    required this._settingsRepository,
    required this._reminderService,
    DateTime Function()? nowProvider,
  }) : _nowProvider = nowProvider ?? DateTime.now;

  final ProblemRepository _problemRepository;
  final TopicRepository _topicRepository;
  final SettingsRepository _settingsRepository;
  final ReminderService _reminderService;
  final DateTime Function() _nowProvider;

  bool _isInitialized = false;
  bool _isLoading = false;

  List<Problem> _allProblems = const <Problem>[];
  List<Problem> _filteredProblems = const <Problem>[];
  List<CustomTopic> _customTopics = const <CustomTopic>[];
  AppSettings _settings = const AppSettings();
  ProblemFilter _filter = const ProblemFilter();

  StreakSummary _streakSummary = StreakSummary.empty;
  List<TopicSummary> _topicSummaries = const <TopicSummary>[];
  List<TopicSummary> _weakestTopics = const <TopicSummary>[];
  StatsSummary _statsSummary = StatsSummary.empty;
  DailyGoalProgress _dailyGoalProgress = const DailyGoalProgress(
    solvedToday: 0,
    goal: AppSettings.defaultDailyGoal,
  );

  bool get isInitialized => _isInitialized;
  bool get isLoading => _isLoading;

  List<Problem> get allProblems => _allProblems;
  List<Problem> get filteredProblems => _filteredProblems;
  List<Problem> get recentProblems => _allProblems.take(5).toList();
  List<CustomTopic> get customTopics => _customTopics;
  AppSettings get settings => _settings;
  ProblemFilter get filter => _filter;

  StreakSummary get streakSummary => _streakSummary;
  List<TopicSummary> get topicSummaries => _topicSummaries;
  List<TopicSummary> get weakestTopics => _weakestTopics;
  StatsSummary get statsSummary => _statsSummary;
  DailyGoalProgress get dailyGoalProgress => _dailyGoalProgress;

  List<String> get availableTopics => TextNormalizer.mergeDistinct(
        BuiltInTopics.all,
        <String>[
          ..._customTopics.map((t) => t.name),
          ..._allProblems.map((p) => p.topic),
        ],
      );

  List<String> get availablePlatforms => TextNormalizer.mergeDistinct(
        BuiltInPlatforms.presets,
        _allProblems.map((p) => p.platform),
      );

  List<String> get availableLanguages => TextNormalizer.mergeDistinct(
        _allProblems.map((p) => p.language),
      );

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _reminderService.initialize();
      await _reloadFromStorage();
      if (_settings.reminderEnabled) {
        await _reminderService.applySettings(_settings);
      }
      _isInitialized = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _reloadFromStorage() async {
    _allProblems = await _problemRepository.getAll();
    _customTopics = await _topicRepository.getCustomTopics();
    _settings = await _settingsRepository.load();
    _recomputeDerivedState();
  }

  void _recomputeDerivedState() {
    final now = _nowProvider();
    _filteredProblems = ProblemQuery.apply(_allProblems, _filter);
    _streakSummary = StreakCalculator.calculate(_allProblems, now: now);
    _topicSummaries = TopicAnalyzer.summarize(
      _allProblems,
      customTopics: _customTopics.map((t) => t.name),
    );
    _weakestTopics = TopicAnalyzer.weakestTopics(_topicSummaries, limit: 3);
    _statsSummary = StatsCalculator.calculate(_allProblems, now: now);

    final solvedToday = _allProblems
        .where((p) => CodeLogDateUtils.isSameLocalDay(p.solvedAt, now))
        .length;
    _dailyGoalProgress = DailyGoalProgress(
      solvedToday: solvedToday,
      goal: _settings.dailyGoal,
    );
  }

  Problem? getProblemById(int id) {
    for (final p in _allProblems) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<Problem> addProblem(Problem problem) async {
    final normalized = _normalizeProblemFields(problem);
    if (!BuiltInTopics.isBuiltIn(normalized.topic)) {
      await _topicRepository.addCustomTopic(
        normalized.topic,
        createdAt: _nowProvider(),
      );
    }
    final inserted = await _problemRepository.insert(normalized);
    await _reloadFromStorage();
    notifyListeners();
    return inserted;
  }

  Future<void> updateProblem(Problem problem) async {
    final normalized = _normalizeProblemFields(problem);
    if (!BuiltInTopics.isBuiltIn(normalized.topic)) {
      await _topicRepository.addCustomTopic(
        normalized.topic,
        createdAt: _nowProvider(),
      );
    }
    await _problemRepository.update(normalized);
    await _reloadFromStorage();
    notifyListeners();
  }

  Problem _normalizeProblemFields(Problem problem) {
    final topic = BuiltInTopics.canonicalize(
      TextNormalizer.collapseWhitespace(problem.topic),
    );
    final platform = BuiltInPlatforms.canonicalize(
      TextNormalizer.collapseWhitespace(problem.platform),
    );
    final language = CommonLanguages.canonicalize(
      TextNormalizer.collapseWhitespace(problem.language),
    );
    return problem.copyWith(
      title: TextNormalizer.collapseWhitespace(problem.title),
      topic: topic,
      platform: platform,
      language: language,
    );
  }

  Future<void> deleteProblem(int id) async {
    await _problemRepository.delete(id);
    await _reloadFromStorage();
    notifyListeners();
  }

  void updateFilter(ProblemFilter nextFilter) {
    if (_filter == nextFilter) return;
    _filter = nextFilter;
    _filteredProblems = ProblemQuery.apply(_allProblems, _filter);
    notifyListeners();
  }

  void setSearchQuery(String query) {
    updateFilter(_filter.copyWith(searchQuery: query));
  }

  void setSortBy(ProblemSortBy sortBy) {
    updateFilter(_filter.copyWith(sortBy: sortBy));
  }

  void clearFilters() {
    updateFilter(_filter.clearAll());
  }

  Future<CustomTopic?> addCustomTopic(String name) async {
    final created = await _topicRepository.addCustomTopic(
      name,
      createdAt: _nowProvider(),
    );
    if (created != null) {
      await _reloadFromStorage();
      notifyListeners();
    }
    return created;
  }

  Future<void> deleteCustomTopic(int id) async {
    await _topicRepository.deleteCustomTopic(id);
    await _reloadFromStorage();
    notifyListeners();
  }

  Future<void> updateDailyGoal(int goal) async {
    final clamped = goal.clamp(
      AppSettings.minDailyGoal,
      AppSettings.maxDailyGoal,
    );
    final updated = _settings.copyWith(dailyGoal: clamped);
    await _settingsRepository.save(updated);
    _settings = updated;
    if (_settings.reminderEnabled) {
      await _reminderService.applySettings(_settings);
    }
    _recomputeDerivedState();
    notifyListeners();
  }

  /// Updates reminder enabled state and/or time. Returns `false` if OS
  /// permission was denied when attempting to enable reminders.
  Future<bool> updateReminder({
    bool? enabled,
    int? hour,
    int? minute,
  }) async {
    final nextEnabled = enabled ?? _settings.reminderEnabled;
    final next = _settings.copyWith(
      reminderEnabled: nextEnabled,
      reminderHour: hour ?? _settings.reminderHour,
      reminderMinute: minute ?? _settings.reminderMinute,
    );

    final permitted = await _reminderService.applySettings(
      next,
      requestPermissionIfNeeded: nextEnabled,
    );
    if (!permitted) {
      final disabled = next.copyWith(reminderEnabled: false);
      await _settingsRepository.save(disabled);
      _settings = disabled;
      notifyListeners();
      return false;
    }

    await _settingsRepository.save(next);
    _settings = next;
    notifyListeners();
    return true;
  }

  Future<void> clearAllData() async {
    await _problemRepository.deleteAll();
    await _topicRepository.deleteAllCustomTopics();
    await _settingsRepository.reset();
    await _reminderService.cancelAll();
    _filter = const ProblemFilter();
    await _reloadFromStorage();
    notifyListeners();
  }
}
