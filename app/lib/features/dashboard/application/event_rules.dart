import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/event_item.dart';

/// 事件列表展示信息，由 `EventItem` 派生。
class EventRowData {
  const EventRowData({required this.item, required this.overdue});

  final EventItem item;

  /// 已到点未完成且未标记提醒完成。
  final bool overdue;

  /// 展示文案：`今天 20:00` / `11-30 09:00`。
  String timeLabelFor(DateTime now) {
    final String? time = item.time;
    if (time == null) {
      return item.date.substring(5);
    }
    final String dateLabel =
        isSameDay(_parseDate(item.date), now) ? '今天' : item.date.substring(5);
    return '$dateLabel $time';
  }
}

DateTime _parseDate(String value) {
  final List<String> parts = value.split('-');
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

/// 事件排序与到点判断的纯规则。
abstract final class EventRules {
  /// 未完成优先、提醒时间升序，已完成置底（再按更新时间倒序）。
  static int compare(EventItem a, EventItem b) {
    if (a.done != b.done) {
      return a.done ? 1 : -1;
    }
    final int dateCompare = a.date.compareTo(b.date);
    if (dateCompare != 0) {
      return dateCompare;
    }
    final String? aTime = a.time;
    final String? bTime = b.time;
    // 无时间的事件排在有时间之后。
    if ((aTime == null) != (bTime == null)) {
      return aTime == null ? 1 : -1;
    }
    if (aTime != null && bTime != null) {
      final int timeCompare = aTime.compareTo(bTime);
      if (timeCompare != 0) {
        return timeCompare;
      }
    }
    return b.updatedAt.compareTo(a.updatedAt);
  }

  /// 排序并过滤软删除。
  static List<EventItem> sortActive(Iterable<EventItem> items) {
    final List<EventItem> active = items
        .where((EventItem item) => !item.isDeleted)
        .toList()
      ..sort(compare);
    return active;
  }

  /// 到点判断：有提醒时间、未完成、开关开启、时间已到、尚未提醒过、未在稍后提醒等待中。
  static bool isDue(EventItem item, DateTime now) {
    if (item.done || item.isDeleted || !item.remindEnabled) {
      return false;
    }
    final String? time = item.time;
    if (time == null) {
      return false;
    }
    final DateTime scheduled = scheduledDateTime(item.date, time);
    if (now.isBefore(scheduled)) {
      return false;
    }
    if (item.fired) {
      return false;
    }
    final DateTime? snooze = item.snoozeUntil;
    if (snooze != null && now.isBefore(snooze)) {
      return false;
    }
    return true;
  }

  /// 完成事件后重置提醒状态：取消完成时允许再次提醒。
  static EventItem toggleDone(EventItem item, DateTime now) {
    final bool nextDone = !item.done;
    final EventItem toggled = item.copyWith(
      done: nextDone,
      // 完成即视为已处理；重新置为未完成时允许再次提醒。
      fired: nextDone ? true : false,
      updatedAt: now,
      dirty: true,
    );
    // copyWith 无法置空可空字段，稍后提醒等待需要显式清除。
    return nextDone
        ? EventItem(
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
          )
        : toggled;
  }

  /// 由日期 `YYYY-MM-DD` + 时间 `HH:mm` 组合出触发时刻。
  static DateTime scheduledDateTime(String date, String time) {
    final List<String> dateParts = date.split('-');
    final List<String> timeParts = time.split(':');
    return DateTime(
      int.parse(dateParts[0]),
      int.parse(dateParts[1]),
      int.parse(dateParts[2]),
      int.parse(timeParts[0]),
      timeParts.length > 1 ? int.parse(timeParts[1]) : 0,
    );
  }

  /// 新增事件默认日期：今天。
  static DateTime defaultReminderDate(DateTime now) => startOfDay(now);

  /// 标题校验：非空且不超过 60 字。
  static bool isValidTitle(String title) {
    final String trimmed = title.trim();
    return trimmed.isNotEmpty && trimmed.length <= AppConstants.maxEventTitleLength;
  }
}
