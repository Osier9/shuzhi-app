import '../../../core/constants/app_constants.dart';
import '../../../data/models/event_item.dart';
import 'event_rules.dart';

/// 提醒状态机纯规则：到点、稍后、确认、重开补弹全部由此推导。
abstract final class ReminderRules {
  /// 「稍后提醒」延后时长。
  static const Duration snoozeDelay =
      Duration(minutes: AppConstants.snoozeMinutes);

  /// 下一次应当触发提醒的时刻；无法提醒返回 null。
  ///
  /// 有 `snoozeUntil` 时以稍后时刻为准，否则按日期 + 时间。
  static DateTime? fireAt(EventItem item) {
    if (item.done || item.isDeleted || !item.remindEnabled) {
      return null;
    }
    final DateTime? snooze = item.snoozeUntil;
    if (snooze != null) {
      return snooze;
    }
    final String? time = item.time;
    if (time == null) {
      return null;
    }
    return EventRules.scheduledDateTime(item.date, time);
  }

  /// 是否需要排后台通知：开关开启、有时间、未完成、未删除，且尚未到点。
  /// 已到点的事件不再排（避免前台弹窗与通知双提醒），由启动重排兜底。
  static bool shouldScheduleNotification(EventItem item, DateTime now) {
    if (item.done || item.isDeleted || !item.remindEnabled) {
      return false;
    }
    final DateTime? fire = fireAt(item);
    if (fire == null) {
      return false;
    }
    // 过去仅 1 分钟内仍排（扫描粒度），避免临界抖动。
    return fire.isAfter(now.subtract(const Duration(minutes: 1)));
  }

  /// 弹出弹窗即标记：fired=1、记录提醒时间，防止重开重复弹。
  static EventItem markedFired(EventItem item, DateTime now) {
    return item.copyWith(
      fired: true,
      remindedAt: now,
      updatedAt: now,
      dirty: true,
    );
  }

  /// 「稍后提醒（5 分钟）」：fired=0、snooze_until=now+5min。
  static EventItem snoozed(EventItem item, DateTime now) {
    return item.copyWith(
      fired: false,
      snoozeUntil: now.add(snoozeDelay),
      updatedAt: now,
      dirty: true,
    );
  }

  /// 「知道了」：标记完成并确认提醒结束；稍后等待一并清除。
  /// copyWith 无法置空可空字段，需显式重建。
  static EventItem acknowledged(EventItem item, DateTime now) {
    final EventItem toggled = item.copyWith(
      done: true,
      fired: true,
      remindedAt: item.remindedAt ?? now,
      updatedAt: now,
      dirty: true,
    );
    return EventItem(
      clientUuid: toggled.clientUuid,
      title: toggled.title,
      date: toggled.date,
      time: toggled.time,
      done: toggled.done,
      fired: toggled.fired,
      remindEnabled: toggled.remindEnabled,
      snoozeUntil: null,
      remindedAt: toggled.remindedAt,
      createdAt: toggled.createdAt,
      updatedAt: toggled.updatedAt,
      deletedAt: toggled.deletedAt,
      dirty: toggled.dirty,
    );
  }

  /// 到点未提醒（用于弹窗与角标），复用事件规则中的到点判断。
  static bool isDue(EventItem item, DateTime now) =>
      EventRules.isDue(item, now);
}
