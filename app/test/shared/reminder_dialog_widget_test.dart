import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:resource_sentinel/shared/dialogs/reminder_dialog.dart';

void main() {
  ReminderContent eventContent() => const ReminderContent(
        kind: ReminderKind.event,
        title: '提交周报',
        message: '你设置的事件到点啦',
        timeLabel: '今天 20:00',
        snoozeLabel: '稍后提醒（5 分钟）',
        acknowledgeLabel: '知道了（标记完成）',
      );

  Widget host(Future<String?> Function(BuildContext) open) => MaterialApp(
        home: Builder(
          builder: (BuildContext context) => Center(
            child: TextButton(
              onPressed: () => open(context),
              child: const Text('打开'),
            ),
          ),
        ),
      );

  testWidgets('展示事件提醒内容与双按钮', (WidgetTester tester) async {
    await tester.pumpWidget(
      host((BuildContext context) =>
          showReminderDialog(context: context, content: eventContent())),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();

    expect(find.text('事件提醒'), findsOneWidget);
    expect(find.text('提交周报'), findsOneWidget);
    expect(find.text('你设置的事件到点啦'), findsOneWidget);
    expect(find.text('今天 20:00'), findsOneWidget);
    expect(find.text('稍后提醒（5 分钟）'), findsOneWidget);
    expect(find.text('知道了（标记完成）'), findsOneWidget);
  });

  testWidgets('点「稍后提醒」返回 snooze', (WidgetTester tester) async {
    String? result;
    await tester.pumpWidget(
      host((BuildContext context) async {
        result = await showReminderDialog(
          context: context,
          content: eventContent(),
        );
        return result;
      }),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('稍后提醒（5 分钟）'));
    await tester.pumpAndSettle();

    expect(result, 'snooze');
  });

  testWidgets('点「知道了」返回 acknowledge', (WidgetTester tester) async {
    String? result;
    await tester.pumpWidget(
      host((BuildContext context) async {
        result = await showReminderDialog(
          context: context,
          content: eventContent(),
        );
        return result;
      }),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('知道了（标记完成）'));
    await tester.pumpAndSettle();

    expect(result, 'acknowledge');
  });

  testWidgets('点遮罩与返回键均无法关闭', (WidgetTester tester) async {
    await tester.pumpWidget(
      host((BuildContext context) =>
          showReminderDialog(context: context, content: eventContent())),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();

    // 点遮罩区域（弹窗外）。
    await tester.tapAt(const Offset(10, 10));
    await tester.pump();
    expect(find.text('事件提醒'), findsOneWidget);

    // Android 返回键被 PopScope 拦截。
    final dynamic widgetsAppState = tester.state(find.byType(WidgetsApp));
    await widgetsAppState.didPopRoute();
    await tester.pumpAndSettle();
    expect(find.text('事件提醒'), findsOneWidget);
  });

  testWidgets('无 snoozeLabel 时只显示「知道了」（告警场景）', (WidgetTester tester) async {
    await tester.pumpWidget(
      host(
        (BuildContext context) => showReminderDialog(
          context: context,
          content: const ReminderContent(
            kind: ReminderKind.resourceAlert,
            title: '流量已使用 90%',
            message: '本月流量即将用尽，注意控制用量',
          ),
        ),
      ),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();

    expect(find.text('资源告警'), findsOneWidget);
    expect(find.text('流量已使用 90%'), findsOneWidget);
    expect(find.text('稍后提醒（5 分钟）'), findsNothing);
    expect(find.text('知道了'), findsOneWidget);
  });
}
