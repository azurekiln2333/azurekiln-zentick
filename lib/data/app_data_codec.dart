import 'dart:convert';

import '../models/app_models.dart';

class AppDataCodec {
  static const schemaVersion = 1;

  static String encode(AppSnapshot snapshot) {
    return const JsonEncoder.withIndent('  ').convert(snapshot.toJson());
  }

  static AppSnapshot decode(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map) {
      throw const FormatException('配置文件必须是 JSON 对象');
    }
    final map = Map<String, dynamic>.from(decoded);
    final version = map['schemaVersion'];
    if (version is! num || version.toInt() != schemaVersion) {
      throw const FormatException('不支持的配置文件版本');
    }
    final taskData = map['tasks'];
    final sessionData = map['sessions'];
    if (taskData is! List || sessionData is! List) {
      throw const FormatException('配置文件缺少任务或专注记录');
    }
    final updatedAt = DateTime.tryParse(map['updatedAt']?.toString() ?? '');
    return AppSnapshot(
      settings: TimerSettings.fromJson(map['settings']),
      tasks: taskData.map(FocusTask.fromJson).toList(growable: true),
      sessions: sessionData.map(FocusSession.fromJson).toList(growable: true),
      updatedAt: updatedAt,
    );
  }
}
