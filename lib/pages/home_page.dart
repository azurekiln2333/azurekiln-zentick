import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../services/app_controller.dart';

class HomePage extends StatelessWidget {
  const HomePage({required this.controller, super.key});

  final AppController controller;

  String get _dateLabel {
    final now = DateTime.now();
    const weekdays = <String>['一', '二', '三', '四', '五', '六', '日'];
    return '${now.month}月${now.day}日 · 星期${weekdays[now.weekday - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Qfli Clock'),
            actions: [
              IconButton(
                onPressed: () => _showFocusGuide(context),
                tooltip: '专注指南',
                icon: const Icon(Icons.lightbulb_outline),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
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
                      const SizedBox(height: 20),
                      _DailyProgress(controller: controller),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<TimerMode>(
                          segments: TimerMode.values
                              .map(
                                (mode) => ButtonSegment<TimerMode>(
                                  value: mode,
                                  label: Text(mode.label),
                                ),
                              )
                              .toList(),
                          selected: {controller.mode},
                          onSelectionChanged: controller.isRunning
                              ? null
                              : (selection) =>
                                  controller.selectMode(selection.first),
                          showSelectedIcon: false,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _TimerCard(controller: controller),
                      const SizedBox(height: 24),
                      _TaskSection(controller: controller),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showFocusGuide(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => const Padding(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('专注指南', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            SizedBox(height: 12),
            Text('开始前只选一件事，计时结束后再决定下一步。把任务拆小，专注会更容易开始。'),
            SizedBox(height: 16),
            Text('专注阶段结束后，离开屏幕活动一下。稳定的节奏比一次冲刺更重要。'),
          ],
        ),
      ),
    );
  }
}

class _DailyProgress extends StatelessWidget {
  const _DailyProgress({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(Icons.track_changes, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '今日目标 · ${controller.todayCompletedSessions}/${controller.settings.dailyGoal} 轮',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: controller.todayGoalProgress,
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(8),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            '${controller.todayFocusMinutes}m',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimerCard extends StatelessWidget {
  const _TimerCard({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      elevation: 0,
      color: colors.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  controller.mode.label,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  controller.mode.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onPrimaryContainer.withValues(alpha: .75),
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
                    value: controller.progress,
                    strokeWidth: 12,
                    strokeCap: StrokeCap.round,
                    backgroundColor:
                        colors.onPrimaryContainer.withValues(alpha: .12),
                    color: colors.primary,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.timeLabel,
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontSize: 62,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                    Text(
                      controller.isRunning ? '正在进行' : '准备开始',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.onPrimaryContainer.withValues(alpha: .72),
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
                  onPressed: controller.toggleTimer,
                  icon: Icon(
                    controller.isRunning ? Icons.pause : Icons.play_arrow,
                  ),
                  label: Text(controller.isRunning ? '暂停' : '开始专注'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(148, 52),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton.filledTonal(
                  onPressed: controller.resetTimer,
                  tooltip: '重置计时',
                  icon: const Icon(Icons.refresh),
                ),
                const SizedBox(width: 4),
                IconButton.filledTonal(
                  onPressed: controller.skipPhase,
                  tooltip: '跳过当前阶段',
                  icon: const Icon(Icons.skip_next),
                ),
              ],
            ),
            if (controller.activeTask != null) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: colors.onPrimaryContainer.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.playlist_add_check,
                        size: 18, color: colors.onPrimaryContainer),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        controller.activeTask!.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: colors.onPrimaryContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TaskSection extends StatefulWidget {
  const _TaskSection({required this.controller});

  final AppController controller;

  @override
  State<_TaskSection> createState() => _TaskSectionState();
}

class _TaskSectionState extends State<_TaskSection> {
  final _taskController = TextEditingController();

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tasks = widget.controller.tasks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '今日任务',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${tasks.where((task) => task.isCompleted).length}/${tasks.length}',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _taskController,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _addTask(),
          decoration: InputDecoration(
            hintText: '添加今天要完成的任务',
            prefixIcon: const Icon(Icons.add_task),
            suffixIcon: IconButton(
              onPressed: _addTask,
              tooltip: '添加任务',
              icon: const Icon(Icons.arrow_upward),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (tasks.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Icon(Icons.inbox_outlined,
                    size: 32, color: colors.onSurfaceVariant),
                const SizedBox(height: 8),
                Text(
                  '还没有任务，先写下今天最重要的一件事。',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          ...tasks.map((task) => _TaskRow(
                task: task,
                active: task.id == widget.controller.activeTaskId,
                onSelect: () => widget.controller.selectTask(task.id),
                onToggle: () => widget.controller.toggleTask(task.id),
                onDelete: () => widget.controller.removeTask(task.id),
              )),
      ],
    );
  }

  void _addTask() {
    widget.controller.addTask(_taskController.text);
    _taskController.clear();
    FocusScope.of(context).unfocus();
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.task,
    required this.active,
    required this.onSelect,
    required this.onToggle,
    required this.onDelete,
  });

  final FocusTask task;
  final bool active;
  final VoidCallback onSelect;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: active ? colors.secondaryContainer : colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: active ? colors.secondary : colors.outlineVariant,
        ),
      ),
      child: ListTile(
        onTap: onSelect,
        leading: Checkbox(value: task.isCompleted, onChanged: (_) => onToggle()),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text('${task.completed}/${task.estimate} 个番茄'),
        trailing: IconButton(
          onPressed: onDelete,
          tooltip: '删除任务',
          icon: const Icon(Icons.delete_outline),
        ),
      ),
    );
  }
}
