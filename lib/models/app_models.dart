enum TimerMode { focus, shortBreak, longBreak }

extension TimerModeDetails on TimerMode {
  String get label => switch (this) {
        TimerMode.focus => '专注',
        TimerMode.shortBreak => '短休息',
        TimerMode.longBreak => '长休息',
      };

  String get description => switch (this) {
        TimerMode.focus => '把注意力交给当下',
        TimerMode.shortBreak => '离开屏幕，放松一下',
        TimerMode.longBreak => '完成一轮，充分休息',
      };

  int get defaultMinutes => switch (this) {
        TimerMode.focus => 25,
        TimerMode.shortBreak => 5,
        TimerMode.longBreak => 15,
      };

  TimerMode get next => switch (this) {
        TimerMode.focus => TimerMode.shortBreak,
        TimerMode.shortBreak => TimerMode.focus,
        TimerMode.longBreak => TimerMode.focus,
      };
}

class TimerSettings {
  const TimerSettings({
    this.focusMinutes = 25,
    this.shortBreakMinutes = 5,
    this.longBreakMinutes = 15,
    this.dailyGoal = 4,
    this.autoStartNextPhase = false,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.darkMode = false,
  });

  final int focusMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;
  final int dailyGoal;
  final bool autoStartNextPhase;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final bool darkMode;

  static const defaults = TimerSettings();

  TimerSettings copyWith({
    int? focusMinutes,
    int? shortBreakMinutes,
    int? longBreakMinutes,
    int? dailyGoal,
    bool? autoStartNextPhase,
    bool? soundEnabled,
    bool? vibrationEnabled,
    bool? darkMode,
  }) {
    return TimerSettings(
      focusMinutes: focusMinutes ?? this.focusMinutes,
      shortBreakMinutes: shortBreakMinutes ?? this.shortBreakMinutes,
      longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      autoStartNextPhase: autoStartNextPhase ?? this.autoStartNextPhase,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      darkMode: darkMode ?? this.darkMode,
    );
  }

  int minutesFor(TimerMode mode) => switch (mode) {
        TimerMode.focus => focusMinutes,
        TimerMode.shortBreak => shortBreakMinutes,
        TimerMode.longBreak => longBreakMinutes,
      };

  Map<String, dynamic> toJson() => {
        'focusMinutes': focusMinutes,
        'shortBreakMinutes': shortBreakMinutes,
        'longBreakMinutes': longBreakMinutes,
        'dailyGoal': dailyGoal,
        'autoStartNextPhase': autoStartNextPhase,
        'soundEnabled': soundEnabled,
        'vibrationEnabled': vibrationEnabled,
        'darkMode': darkMode,
      };

  factory TimerSettings.fromJson(Object? raw) {
    final map = raw is Map ? Map<String, dynamic>.from(raw) : const {};
    int number(String key, int fallback, int min, int max) {
      final value = map[key];
      if (value is! num) return fallback;
      return value.toInt().clamp(min, max);
    }

    bool flag(String key, bool fallback) => map[key] is bool ? map[key] as bool : fallback;

    return TimerSettings(
      focusMinutes: number('focusMinutes', 25, 1, 120),
      shortBreakMinutes: number('shortBreakMinutes', 5, 1, 60),
      longBreakMinutes: number('longBreakMinutes', 15, 1, 90),
      dailyGoal: number('dailyGoal', 4, 1, 20),
      autoStartNextPhase: flag('autoStartNextPhase', false),
      soundEnabled: flag('soundEnabled', true),
      vibrationEnabled: flag('vibrationEnabled', true),
      darkMode: flag('darkMode', false),
    );
  }
}

class FocusTask {
  const FocusTask({
    required this.id,
    required this.title,
    required this.estimate,
    required this.completed,
    required this.createdAt,
  });

  final String id;
  final String title;
  final int estimate;
  final int completed;
  final DateTime createdAt;

  bool get isCompleted => completed >= estimate;

  FocusTask copyWith({
    String? title,
    int? estimate,
    int? completed,
  }) {
    return FocusTask(
      id: id,
      title: title ?? this.title,
      estimate: estimate ?? this.estimate,
      completed: completed ?? this.completed,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'estimate': estimate,
        'completed': completed,
        'createdAt': createdAt.toIso8601String(),
      };

  factory FocusTask.fromJson(Object? raw) {
    final map = raw is Map ? Map<String, dynamic>.from(raw) : const {};
    final id = map['id']?.toString() ?? '';
    final title = map['title']?.toString().trim() ?? '';
    final createdAt = DateTime.tryParse(map['createdAt']?.toString() ?? '');
    final estimate = map['estimate'] is num ? (map['estimate'] as num).toInt() : 1;
    final completed = map['completed'] is num ? (map['completed'] as num).toInt() : 0;
    if (id.isEmpty || title.isEmpty || createdAt == null) {
      throw const FormatException('任务记录缺少必要字段');
    }
    return FocusTask(
      id: id,
      title: title,
      estimate: estimate.clamp(1, 99),
      completed: completed.clamp(0, 99),
      createdAt: createdAt,
    );
  }
}

class FocusSession {
  const FocusSession({
    required this.id,
    required this.mode,
    required this.minutes,
    required this.completedAt,
    this.taskId,
  });

  final String id;
  final TimerMode mode;
  final int minutes;
  final DateTime completedAt;
  final String? taskId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'mode': mode.name,
        'minutes': minutes,
        'completedAt': completedAt.toIso8601String(),
        'taskId': taskId,
      };

  factory FocusSession.fromJson(Object? raw) {
    final map = raw is Map ? Map<String, dynamic>.from(raw) : const {};
    final id = map['id']?.toString() ?? '';
    final modeName = map['mode']?.toString() ?? TimerMode.focus.name;
    final mode = TimerMode.values.firstWhere(
      (value) => value.name == modeName,
      orElse: () => TimerMode.focus,
    );
    final completedAt = DateTime.tryParse(map['completedAt']?.toString() ?? '');
    final minutes = map['minutes'] is num ? (map['minutes'] as num).toInt() : 0;
    if (id.isEmpty || completedAt == null || minutes <= 0) {
      throw const FormatException('专注记录缺少必要字段');
    }
    return FocusSession(
      id: id,
      mode: mode,
      minutes: minutes.clamp(1, 240),
      completedAt: completedAt,
      taskId: map['taskId']?.toString(),
    );
  }
}

class AppSnapshot {
  const AppSnapshot({
    required this.settings,
    required this.tasks,
    required this.sessions,
  });

  final TimerSettings settings;
  final List<FocusTask> tasks;
  final List<FocusSession> sessions;

  Map<String, dynamic> toJson() => {
        'schemaVersion': 1,
        'settings': settings.toJson(),
        'tasks': tasks.map((task) => task.toJson()).toList(),
        'sessions': sessions.map((session) => session.toJson()).toList(),
      };
}
