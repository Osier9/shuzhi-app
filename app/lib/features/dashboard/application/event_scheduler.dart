import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/event_item.dart';
import 'local_notification_scheduler.dart';

/// 事件后台提醒调度接口：UI 不直接接触通知插件，测试可替换为桩。
abstract interface class EventReminderScheduler {
  /// 初始化插件、申请权限；`onTap` 为用户点击通知回到 App 的回调。
  /// 返回通知权限是否可用。
  Future<bool> start({void Function(String clientUuid)? onTap});

  /// 将通知与当前事件列表对齐：
  /// 为将来需要提醒的事件排通知，为完成/删除/关闭开关的事件取消通知。
  Future<void> sync(List<EventItem> items);

  /// 取消单个事件的全部通知（含已送达的前台双提醒）。
  Future<void> cancel(String clientUuid);
}

/// 生产实现基于 `flutter_local_notifications`；Widget 测试中可
/// override 为 `NoopEventReminderScheduler`，避免触发平台通道。
final Provider<EventReminderScheduler> eventSchedulerProvider =
    Provider<EventReminderScheduler>((Ref ref) {
  return LocalNotificationScheduler();
});

/// 空实现：测试与不支持平台使用，避免触发平台通道。
class NoopEventReminderScheduler implements EventReminderScheduler {
  const NoopEventReminderScheduler();

  @override
  Future<bool> start({void Function(String clientUuid)? onTap}) async => true;

  @override
  Future<void> sync(List<EventItem> items) async {}

  @override
  Future<void> cancel(String clientUuid) async {}
}
