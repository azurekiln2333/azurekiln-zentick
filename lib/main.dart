import 'dart:async';

import 'package:flutter/material.dart';

void main() {
  runApp(const QfliClockApp());
}

class QfliClockApp extends StatelessWidget {
  const QfliClockApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFB83B2D),
      brightness: Brightness.light,
    );

    return MaterialApp(
      title: 'Qfli Clock',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colorScheme,
        useMaterial3: true,
        scaffoldBackgroundColor: colorScheme.surface,
        appBarTheme: AppBarTheme(
          backgroundColor: colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: .35),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: colorScheme.primary, width: 2),
          ),
        ),
      ),
      home: const PomodoroPage(),
    );
  }
}

enum PomodoroMode { focus, shortBreak, longBreak }

extension PomodoroModeDetails on PomodoroMode {
  String get label => switch (this) {
        PomodoroMode.focus => '专注',
        PomodoroMode.shortBreak => '短休息',
        PomodoroMode.longBreak => '长休息',
      };

  String get description => switch (this) {
        PomodoroMode.focus => '把注意力交给当下',
        PomodoroMode.shortBreak => '离开屏幕，放松一下',
        PomodoroMode.longBreak => '完成一轮，充分休息',
      };

  Duration get duration => switch (this) {
        PomodoroMode.focus => const Duration(minutes: 25),
        PomodoroMode.shortBreak => const Duration(minutes: 5),
        PomodoroMode.longBreak => const Duration(minutes: 15),
      };

  PomodoroMode get next => switch (this) {
        PomodoroMode.focus => PomodoroMode.shortBreak,
        PomodoroMode.shortBreak => PomodoroMode.focus,
        PomodoroMode.longBreak => PomodoroMode.focus,
      };
}

class PomodoroPage extends StatefulWidget {
  const PomodoroPage({super.key});

  @override
  State<PomodoroPage> createState() => _PomodoroPageState();
}

class _PomodoroPageState extends State<PomodoroPage> {
  Timer? _timer;
  PomodoroMode _mode = PomodoroMode.focus;
  int _remainingSeconds = PomodoroMode.focus.duration.inSeconds;
  int _completedSessions = 0;
  int _focusedMinutes = 0;
  int _focusSessionsInCycle = 0;
  bool _isRunning = false;
  final Map<PomodoroMode, int> _durations = {
    for (final mode in PomodoroMode.values) mode: mode.duration.inMinutes,
  };
  final TextEditingController _taskController =
      TextEditingController(text: '深度工作');

  Duration _durationFor(PomodoroMode mode) =>
      Duration(minutes: _durations[mode] ?? mode.duration.inMinutes);

  int get _totalSeconds => _durationFor(_mode).inSeconds;

  double get _progress =>
      (_totalSeconds - _remainingSeconds) / _totalSeconds;

  String get _timeLabel {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String get _dateLabel {
    final now = DateTime.now();
    const weekdays = <String>['一', '二', '三', '四', '五', '六', '日'];
    return '${now.month}月${now.day}日 · 星期${weekdays[now.weekday - 1]}';
  }

  String get _cycleHint {
    final sessionsUntilLongBreak = 4 - _focusSessionsInCycle;
    return sessionsUntilLongBreak <= 0
        ? '下一次休息将进入长休息。'
        : '再完成 $sessionsUntilLongBreak 个专注阶段后，安排一次长休息。';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _taskController.dispose();
    super.dispose();
  }

  void _toggleTimer() {
    if (_isRunning) {
      _pauseTimer();
    } else {
      _startTimer();
    }
  }

  void _startTimer() {
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_remainingSeconds <= 1) {
        _timer?.cancel();
        _finishSession();
        return;
      }
      setState(() => _remainingSeconds--);
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _totalSeconds;
    });
  }

  void _finishSession() {
    final finishedMode = _mode;
    setState(() {
      _isRunning = false;
      if (finishedMode == PomodoroMode.focus) {
        _completedSessions++;
        _focusedMinutes += _durationFor(finishedMode).inMinutes;
        _focusSessionsInCycle++;
      }
      if (finishedMode == PomodoroMode.longBreak) {
        _focusSessionsInCycle = 0;
      }
      _mode = _nextModeAfter(finishedMode);
      _remainingSeconds = _totalSeconds;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          finishedMode == PomodoroMode.focus ? '专注完成，休息一下吧' : '休息结束，准备继续专注',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _selectMode(PomodoroMode mode) {
    if (_isRunning || mode == _mode) return;
    setState(() {
      _mode = mode;
      _remainingSeconds = mode.duration.inSeconds;
    });
  }

  void _skipMode() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      if (_mode == PomodoroMode.longBreak) {
        _focusSessionsInCycle = 0;
      }
      _mode = _nextModeAfter(_mode);
      _remainingSeconds = _totalSeconds;
    });
  }

  PomodoroMode _nextModeAfter(PomodoroMode mode) => switch (mode) {
        PomodoroMode.focus => PomodoroMode.shortBreak,
        PomodoroMode.shortBreak => _focusSessionsInCycle >= 4
            ? PomodoroMode.longBreak
            : PomodoroMode.focus,
        PomodoroMode.longBreak => PomodoroMode.focus,
      };

  void _showSettings() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _TimerSettingsSheet(
        initialMinutes: Map<PomodoroMode, int>.from(_durations),
        onSave: (durations) {
          setState(() {
            _durations
              ..clear()
              ..addAll(durations);
            if (!_isRunning) {
              _remainingSeconds = _totalSeconds;
            }
          });
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _showStats() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('今日专注', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              '保持稳定的节奏，比一次完成很多更重要。',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatValue(value: '$_completedSessions', label: '完成轮次'),
                _StatValue(value: '${_focusedMinutes}m', label: '专注时长'),
                _StatValue(value: '${_focusedMinutes}m', label: '累计分钟'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Qfli Clock'),
        actions: [
          IconButton(
            onPressed: _showStats,
            tooltip: '查看今日统计',
            icon: const Icon(Icons.insights_outlined),
          ),
          IconButton(
            onPressed: _showSettings,
            tooltip: '计时设置',
            icon: const Icon(Icons.tune_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '今天也要保持专注',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _dateLabel,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<PomodoroMode>(
                          segments: PomodoroMode.values
                              .map(
                                (mode) => ButtonSegment<PomodoroMode>(
                                  value: mode,
                                  label: Text(mode.label),
                                ),
                              )
                              .toList(),
                          selected: {_mode},
                          onSelectionChanged: _isRunning
                              ? null
                              : (selection) => _selectMode(selection.first),
                          showSelectedIcon: false,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Card(
                        elevation: 0,
                        color: colors.primaryContainer,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _mode.label,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      color: colors.onPrimaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    _mode.description,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.onPrimaryContainer
                                          .withValues(alpha: .75),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox.square(
                                    dimension: 236,
                                    child: CircularProgressIndicator(
                                      value: _progress,
                                      strokeWidth: 12,
                                      strokeCap: StrokeCap.round,
                                      backgroundColor: colors.onPrimaryContainer
                                          .withValues(alpha: .12),
                                      color: colors.primary,
                                    ),
                                  ),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _timeLabel,
                                        style: theme.textTheme.displayLarge
                                            ?.copyWith(
                                              fontSize: 62,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0,
                                              color: colors.onPrimaryContainer,
                                            ),
                                      ),
                                      Text(
                                        _isRunning ? '正在进行' : '准备开始',
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                              color: colors.onPrimaryContainer
                                                  .withValues(alpha: .72),
                                            ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  FilledButton.icon(
                                    onPressed: _toggleTimer,
                                    icon: Icon(
                                      _isRunning ? Icons.pause : Icons.play_arrow,
                                    ),
                                    label: Text(_isRunning ? '暂停' : '开始专注'),
                                    style: FilledButton.styleFrom(
                                      minimumSize: const Size(148, 52),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  IconButton.filledTonal(
                                    onPressed: _resetTimer,
                                    tooltip: '重置计时',
                                    icon: const Icon(Icons.refresh),
                                  ),
                                  const SizedBox(width: 4),
                                  IconButton.filledTonal(
                                    onPressed: _skipMode,
                                    tooltip: '跳过当前阶段',
                                    icon: const Icon(Icons.skip_next),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        '当前任务',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _taskController,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          hintText: '输入这轮要完成的事情',
                          prefixIcon: Icon(Icons.check_circle_outline),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: colors.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _StatValue(
                                value: '$_completedSessions',
                                label: '完成轮次',
                                crossAxisAlignment: CrossAxisAlignment.start,
                              ),
                            ),
                            Expanded(
                              child: _StatValue(
                                value: '${_focusedMinutes}m',
                                label: '专注时长',
                                crossAxisAlignment: CrossAxisAlignment.start,
                              ),
                            ),
                            Expanded(
                              child: _StatValue(
                                value: '${_focusedMinutes}m',
                                label: '累计分钟',
                                crossAxisAlignment: CrossAxisAlignment.start,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Icon(Icons.tips_and_updates_outlined,
                              size: 18, color: colors.onSurfaceVariant),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _cycleHint,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StatValue extends StatelessWidget {
  const _StatValue({
    required this.value,
    required this.label,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  });

  final String value;
  final String label;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _TimerSettingsSheet extends StatefulWidget {
  const _TimerSettingsSheet({
    required this.initialMinutes,
    required this.onSave,
  });

  final Map<PomodoroMode, int> initialMinutes;
  final ValueChanged<Map<PomodoroMode, int>> onSave;

  @override
  State<_TimerSettingsSheet> createState() => _TimerSettingsSheetState();
}

class _TimerSettingsSheetState extends State<_TimerSettingsSheet> {
  late final Map<PomodoroMode, int> _minutes =
      Map<PomodoroMode, int>.from(widget.initialMinutes);

  List<int> _optionsFor(PomodoroMode mode) => switch (mode) {
        PomodoroMode.focus => [15, 20, 25, 30, 45, 60],
        PomodoroMode.shortBreak => [3, 5, 10, 15],
        PomodoroMode.longBreak => [10, 15, 20, 30],
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('计时设置', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            '根据你的节奏调整每个阶段的时长。',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          ...PomodoroMode.values.map(_buildDurationRow),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => widget.onSave(_minutes),
              icon: const Icon(Icons.check),
              label: const Text('保存设置'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDurationRow(PomodoroMode mode) {
    final theme = Theme.of(context);
    final options = _optionsFor(mode);
    final selected = _minutes[mode] ?? mode.duration.inMinutes;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        mode == PomodoroMode.focus
            ? Icons.center_focus_strong_outlined
            : Icons.self_improvement_outlined,
        color: theme.colorScheme.primary,
      ),
      title: Text(mode.label),
      subtitle: Text(mode.description),
      trailing: DropdownButton<int>(
        value: selected,
        borderRadius: BorderRadius.circular(12),
        items: options
            .map(
              (minutes) => DropdownMenuItem<int>(
                value: minutes,
                child: Text('$minutes 分钟'),
              ),
            )
            .toList(),
        onChanged: (value) {
          if (value == null) return;
          setState(() => _minutes[mode] = value);
        },
      ),
    );
  }
}
