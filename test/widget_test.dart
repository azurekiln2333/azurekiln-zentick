import 'package:flutter_test/flutter_test.dart';

import 'package:qfliclock/main.dart';

void main() {
  testWidgets('starts, pauses, resets, and switches pomodoro modes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const QfliClockApp());

    expect(find.text('25:00'), findsOneWidget);
    expect(find.text('开始专注'), findsOneWidget);

    await tester.tap(find.text('开始专注'));
    await tester.pump();
    expect(find.text('暂停'), findsOneWidget);

    await tester.tap(find.text('暂停'));
    await tester.pump();
    expect(find.text('开始专注'), findsOneWidget);

    await tester.tap(find.byTooltip('重置计时'));
    await tester.pump();
    expect(find.text('25:00'), findsOneWidget);

    await tester.tap(find.text('短休息'));
    await tester.pump();
    expect(find.text('05:00'), findsOneWidget);
  });

  testWidgets('shows the daily stats sheet', (WidgetTester tester) async {
    await tester.pumpWidget(const QfliClockApp());

    await tester.tap(find.byTooltip('查看今日统计'));
    await tester.pumpAndSettle();

    expect(find.text('今日专注'), findsOneWidget);
    expect(find.text('完成轮次'), findsNWidgets(2));
  });

  testWidgets('opens timer settings', (WidgetTester tester) async {
    await tester.pumpWidget(const QfliClockApp());

    await tester.tap(find.byTooltip('计时设置'));
    await tester.pumpAndSettle();

    expect(find.text('计时设置'), findsOneWidget);
    expect(find.text('保存设置'), findsOneWidget);
    expect(find.text('25 分钟'), findsOneWidget);
  });
}
