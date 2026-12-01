import 'package:flutter_test/flutter_test.dart';
import 'package:resource_sentinel/features/dashboard/application/reminder_rules.dart';

import 'package:resource_sentinel/data/models/event_item.dart';

EventItem _event({
  String date = '2026-12-01',
  String? time = '08:00',
  bool done = false,
  bool fired = false,
  bool remindEnabled = true,
  DateTime? snoozeUntil,
}) {
  final DateTime now = DateTime(2026, 12, 1, 9);
  return EventItem(
    clientUuid: 'e1',
    title: '提交周报',
    date: date,
    time: time,
    done: done,
    fired: fired,
    remindEnabled: remindEnabled,
    snoozeUntil: snoozeUntil,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  final DateTime now = DateTime(2026, 12, 1, 9);
  final DateTime scheduled = DateTime(2026, 12, 1, 8);

  group('fireAt', () {
    test('正常事件返回日期 + 时间组合', () {
      expect(ReminderRules.fireAt(_event()), scheduled);
    });

    test('稍后等待覆盖原时间', () {
      expect(
        ReminderRules.fireAt(_event(snoozeUntil: now.add(const Duration(minutes: 3)))),
        now.add(const Duration(minutes: 3)),
      );
    });

    test('完成 / 删除 / 关闭开关 / 无时间返回 null', () {
      expect(ReminderRules.fireAt(_event(done: true)), isNull);
      expect(
        ReminderRules.fireAt(_event().copyWith(deletedAt: now)),
        isNull,
      );
      expect(ReminderRules.fireAt(_event(remindEnabled: false)), isNull);
      expect(ReminderRules.fireAt(_event(time: null)), isNull);
    });
  });

  group('shouldScheduleNotification', () {
    test('将来提醒的事件需要排通知', () {
      final EventItem item = _event(time: '10:00');
      expect(ReminderRules.shouldScheduleNotification(item, now), isTrue);
    });

    test('已到点（超过 1 分钟）不排，交给前台弹窗', () {
      expect(
        ReminderRules.shouldScheduleNotification(_event(time: '07:00'), now),
        isFalse,
      );
    });

    test('完成 / 删除 / 关闭开关 / 无时间不排', () {
      expect(
        ReminderRules.shouldScheduleNotification(
          _event(time: '10:00', done: true),
          now,
        ),
        isFalse,
      );
      expect(
        ReminderRules.shouldScheduleNotification(
          _event(time: '10:00').copyWith(deletedAt: now),
          now,
        ),
        isFalse,
      );
      expect(
        ReminderRules.shouldScheduleNotification(
          _event(time: '10:00', remindEnabled: false),
          now,
        ),
        isFalse,
      );
      expect(
        ReminderRules.shouldScheduleNotification(_event(time: null), now),
        isFalse,
      );
    });
  });

  group('状态机：到点 → 稍后 → 重开 → 确认', () {
    test('弹出即标记 fired 并记录提醒时间', () {
      final EventItem marked = ReminderRules.markedFired(_event(), now);
      expect(marked.fired, isTrue);
      expect(marked.remindedAt, now);
      expect(marked.dirty, isTrue);
      // 标记后不再到点（不重复弹）。
      expect(ReminderRules.isDue(marked, now), isFalse);
    });

    test('稍后提醒：fired 复位、snooze_until = now + 5 分钟', () {
      final EventItem marked = ReminderRules.markedFired(_event(), now);
      final EventItem snoozed = ReminderRules.snoozed(marked, now);
      expect(snoozed.fired, isFalse);
      expect(snoozed.snoozeUntil, now.add(const Duration(minutes: 5)));
      // 稍后期间不弹。
      expect(ReminderRules.isDue(snoozed, now), isFalse);
      // 稍后时间到达后再次到点。
      expect(
        ReminderRules.isDue(
          snoozed,
          now.add(const Duration(minutes: 5, seconds: 1)),
        ),
        isTrue,
      );
    });

    test('知道了：标记完成并结束提醒，稍后等待清空', () {
      final EventItem marked = ReminderRules.markedFired(_event(), now);
      final EventItem snoozed = ReminderRules.snoozed(marked, now);
      final EventItem ack = ReminderRules.acknowledged(snoozed, now);
      expect(ack.done, isTrue);
      expect(ack.fired, isTrue);
      expect(ack.snoozeUntil, isNull);
      expect(ReminderRules.isDue(ack, now), isFalse);
      expect(ReminderRules.fireAt(ack), isNull);
    });

    test('重开 App：fired=1 的事件不重复弹，未提醒的到点事件补弹', () {
      final EventItem firedAlready = ReminderRules.markedFired(_event(), now);
      expect(ReminderRules.isDue(firedAlready, now), isFalse);

      final EventItem neverFired = _event(fired: false);
      expect(ReminderRules.isDue(neverFired, now), isTrue);
    });

    test('取消完成后重置提醒状态，允许再次提醒', () {
      final EventItem ack = ReminderRules.acknowledged(_event(), now);
      // 模拟用户在列表中取消完成。
      final EventItem revived = ack.copyWith(
        done: false,
        fired: false,
        snoozeUntil: null,
      );
      expect(ReminderRules.isDue(revived, now), isTrue);
    });

    test('关闭提醒开关后不弹窗、不排通知', () {
      final EventItem muted = _event(remindEnabled: false);
      expect(ReminderRules.isDue(muted, now), isFalse);
      expect(
        ReminderRules.shouldScheduleNotification(muted, now),
        isFalse,
      );
    });
  });
}
