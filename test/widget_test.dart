import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:qfliclock/data/app_data_codec.dart';
import 'package:qfliclock/main.dart';
import 'package:qfliclock/models/app_models.dart';
import 'package:qfliclock/services/app_controller.dart';

Future<AppController> _createController() async {
  SharedPreferences.setMockInitialValues({});
  return AppController.load();
}

void main() {
  testWidgets('navigates between home and profile and controls timer', (
    WidgetTester tester,
  ) async {
    final controller = await _createController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(QfliClockApp(controller: controller));

    expect(find.text('今天也要保持专注'), findsOneWidget);
    expect(find.text('25:00'), findsOneWidget);

    await tester.ensureVisible(find.text('开始专注'));
    await tester.tap(find.text('开始专注'));
    await tester.pump();
    expect(find.text('暂停'), findsOneWidget);

    await tester.tap(find.text('暂停'));
    await tester.pump();
    expect(find.text('开始专注'), findsOneWidget);

    await tester.tap(find.text('我的'));
    await tester.pump();
    expect(find.text('今日概览'), findsOneWidget);
    expect(find.text('设置'), findsOneWidget);
  });

  testWidgets('creates and selects a task from home', (
    WidgetTester tester,
  ) async {
    final controller = await _createController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(QfliClockApp(controller: controller));

    await tester.enterText(find.byType(TextField), '整理项目文档');
    await tester.ensureVisible(find.byTooltip('添加任务'));
    await tester.tap(find.byTooltip('添加任务'));
    await tester.pump();

    expect(find.text('整理项目文档'), findsNWidgets(2));
    expect(controller.activeTask?.title, '整理项目文档');
  });

  testWidgets('opens settings and about information', (
    WidgetTester tester,
  ) async {
    final controller = await _createController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(QfliClockApp(controller: controller));

    await tester.tap(find.text('我的'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.tune), findsOneWidget);
    await tester.ensureVisible(find.byType(ListTile).last);
    await tester.tap(find.byType(ListTile).last);
    await tester.pumpAndSettle();

    expect(find.text('计时节奏'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -520));
    await tester.pump();
    expect(find.text('导出配置'), findsOneWidget);
    expect(find.text('导入配置'), findsOneWidget);

    await tester.tap(find.text('关于 Qfli Clock'));
    await tester.pumpAndSettle();
    expect(find.text('Qfli Clock'), findsWidgets);
    expect(find.text('1.0.0'), findsWidgets);
  });

  test('encodes a versioned snapshot and rejects incompatible data', () {
    final snapshot = AppSnapshot(
      settings: TimerSettings.defaults,
      tasks: [
        FocusTask(
          id: 'task-1',
          title: '测试任务',
          estimate: 2,
          completed: 0,
          createdAt: DateTime(2026, 9, 22),
        ),
      ],
      sessions: const [],
    );

    final decoded = AppDataCodec.decode(AppDataCodec.encode(snapshot));
    expect(decoded.tasks.single.title, '测试任务');
    expect(
      () => AppDataCodec.decode('{"schemaVersion":99}'),
      throwsFormatException,
    );
  });
}
