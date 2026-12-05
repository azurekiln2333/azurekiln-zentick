import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/app_data_codec.dart';
import '../models/app_models.dart';
import 'config_file_transport.dart';
import 'local_json_store.dart';

class ImportResult {
  const ImportResult({
    required this.taskCount,
    required this.sessionCount,
    required this.merged,
  });

  final int taskCount;
  final int sessionCount;
  final bool merged;
}

class AppController extends ChangeNotifier {
  AppController._(this._store, this._configFileTransport);

  static const _legacyStorageKey = 'qfliclock.snapshot.v1';

  final LocalJsonStore? _store;
  final ConfigFileTransport _configFileTransport;
  Timer? _timer;
  TimerMode _mode = TimerMode.focus;
  TimerSettings _settings = TimerSettings.defaults;
  List<FocusTask> _tasks = <FocusTask>[];
  List<FocusSession> _sessions = <FocusSession>[];
  String? _activeTaskId;
  int _remainingSeconds = TimerMode.focus.defaultMinutes * 60;
  int _focusSessionsInCycle = 0;
  bool _isRunning = false;

  static Future<AppController> load({
    ConfigFileTransport? configFileTransport,
  }) async {
    final store = await LocalJsonStore.open();
    var source = await store?.read();

    // Migrate snapshots written by the previous SharedPreferences backend.
    if (source == null) {
      try {
        final legacyPreferences = await SharedPreferences.getInstance();
        source = legacyPreferences.getString(_legacyStorageKey);
        if (source != null) await store?.write(source);
      } on MissingPluginException {
        // Some Flutter platforms do not provide the legacy plugin.
      }
    }
    final controller = AppController._(
      store,
      configFileTransport ?? ConfigFileTransport(),
    );
    controller._restore(source);
    return controller;
  }

  TimerMode get mode => _mode;
  TimerSettings get settings => _settings;
  List<FocusTask> get tasks => List.unmodifiable(_tasks);
  List<FocusSession> get sessions => List.unmodifiable(_sessions);
  String? get activeTaskId => _activeTaskId;
  FocusTask? get activeTask => _findTask(_activeTaskId);
  bool get isRunning => _isRunning;
  int get remainingSeconds => _remainingSeconds;
  int get totalSeconds => _settings.minutesFor(_mode) * 60;
  double get progress => (totalSeconds - _remainingSeconds) / totalSeconds;

  String get timeLabel {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  List<FocusSession> get todaySessions {
    final now = DateTime.now();
    return _sessions
        .where((session) => _sameDay(session.completedAt, now))
        .toList(growable: false);
  }

  int get todayFocusMinutes =>
      todaySessions.fold(0, (total, session) => total + session.minutes);

  int get todayCompletedSessions => todaySessions.length;

  double get todayGoalProgress =>
      (todayCompletedSessions / _settings.dailyGoal).clamp(0.0, 1.0);

  int get currentStreak {
    if (_sessions.isEmpty) return 0;
    final days =
        _sessions
            .map((session) => _dateKey(session.completedAt))
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));
    var streak = 0;
    var cursor = DateTime.now();
    for (final day in days) {
      final expected = _dateKey(cursor);
      if (day != expected) break;
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  void toggleTimer() {
    if (_isRunning) {
      pauseTimer();
    } else {
      startTimer();
    }
  }

  void startTimer() {
    if (_isRunning) return;
    _isRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), _tick);
    notifyListeners();
  }

  void pauseTimer() {
    _timer?.cancel();
    _timer = null;
    _isRunning = false;
    notifyListeners();
  }

  void resetTimer() {
    _timer?.cancel();
    _timer = null;
    _isRunning = false;
    _remainingSeconds = totalSeconds;
    notifyListeners();
  }

  void selectMode(TimerMode mode) {
    if (_isRunning || mode == _mode) return;
    _mode = mode;
    _remainingSeconds = totalSeconds;
    notifyListeners();
  }

  void skipPhase() {
    _timer?.cancel();
    _timer = null;
    _isRunning = false;
    if (_mode == TimerMode.longBreak) {
      _focusSessionsInCycle = 0;
    }
    _mode = _nextModeAfter(_mode);
    _remainingSeconds = totalSeconds;
    notifyListeners();
  }

  void updateSettings(TimerSettings settings) {
    _settings = settings;
    if (!_isRunning) _remainingSeconds = totalSeconds;
    _saveAndNotify();
  }

  void restoreDefaults() {
    updateSettings(TimerSettings.defaults);
  }

  void addTask(String title, {int estimate = 1}) {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) return;
    final task = FocusTask(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: cleanTitle,
      estimate: estimate.clamp(1, 99),
      completed: 0,
      createdAt: DateTime.now(),
    );
    _tasks = [task, ..._tasks];
    _activeTaskId ??= task.id;
    _saveAndNotify();
  }

  void selectTask(String? taskId) {
    if (taskId != null && _findTask(taskId) == null) return;
    _activeTaskId = taskId;
    notifyListeners();
  }

  void toggleTask(String taskId) {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index < 0) return;
    final task = _tasks[index];
    _tasks[index] = task.copyWith(
      completed: task.isCompleted ? 0 : task.estimate,
    );
    _saveAndNotify();
  }

  void removeTask(String taskId) {
    _tasks = _tasks.where((task) => task.id != taskId).toList();
    if (_activeTaskId == taskId) _activeTaskId = null;
    _saveAndNotify();
  }

  Future<String?> exportConfig() async {
    final source = AppDataCodec.encode(_snapshot);
    return _configFileTransport.exportConfig(source);
  }

  Future<ImportResult?> importConfig({bool merge = false}) async {
    final source = await _configFileTransport.importConfig();
    if (source == null) return null;
    final imported = AppDataCodec.decode(source);
    if (merge) {
      final taskIds = _tasks.map((task) => task.id).toSet();
      _tasks = [
        ..._tasks,
        ...imported.tasks.where((task) => taskIds.add(task.id)),
      ];
      final sessionIds = _sessions.map((session) => session.id).toSet();
      _sessions = [
        ..._sessions,
        ...imported.sessions.where((session) => sessionIds.add(session.id)),
      ];
    } else {
      _settings = imported.settings;
      _tasks = [...imported.tasks];
      _sessions = [...imported.sessions];
    }
    _activeTaskId = _tasks.where((task) => !task.isCompleted).firstOrNull?.id;
    resetTimer();
    await _persist();
    notifyListeners();
    return ImportResult(
      taskCount: imported.tasks.length,
      sessionCount: imported.sessions.length,
      merged: merge,
    );
  }

  Future<void> clearAllData() async {
    _timer?.cancel();
    _timer = null;
    _isRunning = false;
    _settings = TimerSettings.defaults;
    _tasks = <FocusTask>[];
    _sessions = <FocusSession>[];
    _activeTaskId = null;
    _mode = TimerMode.focus;
    _focusSessionsInCycle = 0;
    _remainingSeconds = totalSeconds;
    await _persist();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tick(Timer timer) {
    if (_remainingSeconds <= 1) {
      timer.cancel();
      _timer = null;
      _completePhase();
      return;
    }
    _remainingSeconds--;
    notifyListeners();
  }

  void _completePhase() {
    final completedMode = _mode;
    _isRunning = false;
    if (_settings.soundEnabled) {
      unawaited(SystemSound.play(SystemSoundType.alert));
    }
    if (_settings.vibrationEnabled) {
      unawaited(HapticFeedback.mediumImpact());
    }
    if (completedMode == TimerMode.focus) {
      final now = DateTime.now();
      _sessions = [
        ..._sessions,
        FocusSession(
          id: now.microsecondsSinceEpoch.toString(),
          mode: completedMode,
          minutes: _settings.minutesFor(completedMode),
          completedAt: now,
          taskId: _activeTaskId,
        ),
      ];
      _focusSessionsInCycle++;
      final taskIndex = _tasks.indexWhere((task) => task.id == _activeTaskId);
      if (taskIndex >= 0) {
        final task = _tasks[taskIndex];
        _tasks[taskIndex] = task.copyWith(
          completed: (task.completed + 1).clamp(0, task.estimate),
        );
      }
    }
    if (completedMode == TimerMode.longBreak) _focusSessionsInCycle = 0;
    _mode = _nextModeAfter(completedMode);
    _remainingSeconds = totalSeconds;
    _saveAndNotify();
    if (_settings.autoStartNextPhase) startTimer();
  }

  TimerMode _nextModeAfter(TimerMode mode) => switch (mode) {
    TimerMode.focus => TimerMode.shortBreak,
    TimerMode.shortBreak =>
      _focusSessionsInCycle >= 4 ? TimerMode.longBreak : TimerMode.focus,
    TimerMode.longBreak => TimerMode.focus,
  };

  FocusTask? _findTask(String? id) {
    if (id == null) return null;
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  AppSnapshot get _snapshot => AppSnapshot(
    settings: _settings,
    tasks: _tasks,
    sessions: _sessions,
    updatedAt: DateTime.now(),
  );

  void _restore(String? source) {
    if (source == null || source.isEmpty) return;
    try {
      final snapshot = AppDataCodec.decode(source);
      _settings = snapshot.settings;
      _tasks = [...snapshot.tasks];
      _sessions = [...snapshot.sessions];
      _activeTaskId = _tasks.where((task) => !task.isCompleted).firstOrNull?.id;
      _remainingSeconds = totalSeconds;
    } on FormatException {
      // A corrupt snapshot must not prevent the app from opening with defaults.
    }
  }

  void _saveAndNotify() {
    unawaited(_persist());
    notifyListeners();
  }

  Future<void> _persist() async {
    await _store?.write(AppDataCodec.encode(_snapshot));
  }

  static bool _sameDay(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;

  static String _dateKey(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}
