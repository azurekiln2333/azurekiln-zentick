import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../services/app_controller.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({required this.controller, super.key});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final settings = controller.settings;
        return Scaffold(
          appBar: AppBar(title: const Text('设置')),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                _SectionLabel(label: '计时节奏'),
                _DurationTile(
                  mode: TimerMode.focus,
                  value: settings.focusMinutes,
                  options: const [15, 20, 25, 30, 45, 60],
                  onChanged: (value) => controller.updateSettings(
                    settings.copyWith(focusMinutes: value),
                  ),
                ),
                _DurationTile(
                  mode: TimerMode.shortBreak,
                  value: settings.shortBreakMinutes,
                  options: const [3, 5, 10, 15],
                  onChanged: (value) => controller.updateSettings(
                    settings.copyWith(shortBreakMinutes: value),
                  ),
                ),
                _DurationTile(
                  mode: TimerMode.longBreak,
                  value: settings.longBreakMinutes,
                  options: const [10, 15, 20, 30],
                  onChanged: (value) => controller.updateSettings(
                    settings.copyWith(longBreakMinutes: value),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.flag_outlined),
                  title: const Text('每日专注目标'),
                  subtitle: Text('${settings.dailyGoal} 轮专注'),
                  trailing: SizedBox(
                    width: 150,
                    child: Slider(
                      value: settings.dailyGoal.toDouble(),
                      min: 1,
                      max: 12,
                      divisions: 11,
                      label: '${settings.dailyGoal} 轮',
                      onChanged: (value) => controller.updateSettings(
                        settings.copyWith(dailyGoal: value.round()),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _SectionLabel(label: '专注行为'),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('自动开始下一阶段'),
                  subtitle: const Text('阶段结束后自动开始下一轮计时'),
                  value: settings.autoStartNextPhase,
                  onChanged: (value) => controller.updateSettings(
                    settings.copyWith(autoStartNextPhase: value),
                  ),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('结束提示音'),
                  value: settings.soundEnabled,
                  onChanged: (value) => controller.updateSettings(
                    settings.copyWith(soundEnabled: value),
                  ),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('触感反馈'),
                  value: settings.vibrationEnabled,
                  onChanged: (value) => controller.updateSettings(
                    settings.copyWith(vibrationEnabled: value),
                  ),
                ),
                const SizedBox(height: 16),
                _SectionLabel(label: '外观'),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment<bool>(
                        value: false,
                        icon: Icon(Icons.light_mode_outlined),
                        label: Text('浅色'),
                      ),
                      ButtonSegment<bool>(
                        value: true,
                        icon: Icon(Icons.dark_mode_outlined),
                        label: Text('深色'),
                      ),
                    ],
                    selected: {settings.darkMode},
                    onSelectionChanged: (selection) => controller.updateSettings(
                      settings.copyWith(darkMode: selection.first),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _SectionLabel(label: '数据管理'),
                Card(
                  elevation: 0,
                  color: colors.surfaceContainerLow,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.upload_file_outlined),
                        title: const Text('导出配置'),
                        subtitle: const Text('保存设置、任务和专注记录为 JSON 文件'),
                        onTap: () => _export(context),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.download_outlined),
                        title: const Text('导入配置'),
                        subtitle: const Text('支持替换现有数据或合并任务与记录'),
                        onTap: () => _import(context),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(Icons.restore, color: colors.error),
                        title: Text('恢复默认设置',
                            style: TextStyle(color: colors.error)),
                        onTap: () => _restoreDefaults(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _SectionLabel(label: '关于'),
                Card(
                  elevation: 0,
                  color: colors.surfaceContainerLow,
                  child: ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('关于 ZenTick'),
                    subtitle: const Text('版本 1.0.0 · 本地优先的专注工具'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showAbout(context),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _export(BuildContext context) async {
    try {
      final path = await controller.exportConfig();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(path == null ? '已取消导出' : '配置已导出：$path'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on Object catch (error) {
      if (!context.mounted) return;
      _showError(context, '导出失败：$error');
    }
  }

  Future<void> _import(BuildContext context) async {
    final merge = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('导入配置'),
        content: const Text('替换会覆盖当前设置、任务和记录；合并只添加新任务和新记录。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('合并导入'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('替换导入'),
          ),
        ],
      ),
    );
    if (merge == null || !context.mounted) return;
    try {
      final result = await controller.importConfig(merge: merge);
      if (!context.mounted || result == null) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '已导入 ${result.taskCount} 个任务和 ${result.sessionCount} 条记录',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on Object catch (error) {
      if (!context.mounted) return;
      _showError(context, '导入失败：$error');
    }
  }

  Future<void> _restoreDefaults(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('恢复默认设置？'),
        content: const Text('只会恢复计时、目标和外观设置，不会删除任务或专注记录。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('恢复'),
          ),
        ],
      ),
    );
    if (confirmed == true) controller.restoreDefaults();
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'ZenTick',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.timer_outlined, size: 36),
      children: const [
        Text('一个 Material 3 风格的本地优先番茄钟。'),
        SizedBox(height: 12),
        Text('你的任务、设置和专注记录都保存在本地，也可以随时导出为 JSON。'),
      ],
    );
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _DurationTile extends StatelessWidget {
  const _DurationTile({
    required this.mode,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final TimerMode mode;
  final int value;
  final List<int> options;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        mode == TimerMode.focus
            ? Icons.center_focus_strong_outlined
            : Icons.self_improvement_outlined,
      ),
      title: Text(mode.label),
      subtitle: Text(mode.description),
      trailing: DropdownButton<int>(
        value: value,
        borderRadius: BorderRadius.circular(12),
        items: options
            .map(
              (minutes) => DropdownMenuItem<int>(
                value: minutes,
                child: Text('$minutes 分钟'),
              ),
            )
            .toList(),
        onChanged: (selected) {
          if (selected != null) onChanged(selected);
        },
      ),
    );
  }
}
