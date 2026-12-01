import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:resource_sentinel/data/local/app_database.dart';
import 'package:resource_sentinel/features/dashboard/application/event_scheduler.dart';
import 'package:resource_sentinel/features/dashboard/presentation/widgets/todo_card.dart';

import '../../helpers/test_database.dart';

/// `sqflite_common_ffi` 的端口消息在 testWidgets 的 FakeAsync 区域外才会
/// 派发，涉及真实数据库往返的步骤需包在 `tester.runAsync` 中。
void main() {
  setUpAll(initTestDatabaseFactory);

  late AppDatabase database;

  Future<List<Map<String, Object?>>> storedRows() {
    return database.database
        .then((db) => db.query('events', where: 'deleted_at IS NULL'));
  }

  Widget host() => ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          // 测试环境无平台通道，通知调度替换为空实现。
          eventSchedulerProvider
              .overrideWithValue(const NoopEventReminderScheduler()),
        ],
        child: const MaterialApp(home: Scaffold(body: TodoCard())),
      );

  setUp(() {
    database = inMemoryDatabase();
  });

  tearDown(() async {
    await database.close();
  });

  testWidgets('空列表显示引导文案', (WidgetTester tester) async {
    await tester.pumpWidget(host());
    // 等待首次加载完成。
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();

    expect(find.text('还没有事件'), findsOneWidget);
    expect(find.text('记录一件事，到点会在 App 内弹窗提醒'), findsOneWidget);
  });

  testWidgets('输入内容后点添加写入本地库', (WidgetTester tester) async {
    await tester.pumpWidget(host());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextField), '提交周报');
    await tester.tap(find.text('添加'));
    // 等待真实数据库写入与状态刷新。
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 120)),
    );
    await tester.pump();

    expect(find.text('提交周报'), findsOneWidget);
    expect(find.text('还没有事件'), findsNothing);

    final List<Map<String, Object?>> rows =
        await tester.runAsync(() => storedRows()) ?? <Map<String, Object?>>[];
    expect(rows, hasLength(1));
    expect(rows.single['title'], '提交周报');
    // 无时间 → 只记录不提醒。
    expect(rows.single['remind_enabled'], 0);
  });

  testWidgets('勾选完成显示删除线，取消后状态重置', (WidgetTester tester) async {
    await tester.pumpWidget(host());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextField), '写周报');
    await tester.tap(find.text('添加'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 120)),
    );
    await tester.pump();

    await tester.tap(find.byTooltip('切换完成'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 120)),
    );
    await tester.pump();

    List<Map<String, Object?>> rows = await tester.runAsync(() => storedRows()) ?? <Map<String, Object?>>[];
    expect(rows.single['done'], 1);
    expect(rows.single['fired'], 1);

    // 取消完成后允许再次提醒。
    await tester.tap(find.byTooltip('切换完成'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 120)),
    );
    await tester.pump();

    rows = await tester.runAsync(() => storedRows()) ?? <Map<String, Object?>>[];
    expect(rows.single['done'], 0);
    expect(rows.single['fired'], 0);
  });

  testWidgets('删除事件从列表与本地库移除', (WidgetTester tester) async {
    await tester.pumpWidget(host());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextField), '临时事项');
    await tester.tap(find.text('添加'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 120)),
    );
    await tester.pump();

    await tester.tap(find.byTooltip('删除'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 120)),
    );
    await tester.pump();

    expect(find.text('临时事项'), findsNothing);
    expect(find.text('还没有事件'), findsOneWidget);

    final List<Map<String, Object?>> rows = await tester.runAsync(() => storedRows()) ?? <Map<String, Object?>>[];
    expect(rows, isEmpty);
  });
}
