import 'package:flutter_test/flutter_test.dart';
import 'package:resource_sentinel/data/models/event_item.dart';
import 'package:resource_sentinel/features/dashboard/application/event_rules.dart';

EventItem _item({
  String? uuid,
  String title = '提交周报',
  String date = '2026-11-30',
  String? time = '20:00',
  bool done = false,
  bool fired = false,
  bool remindEnabled = true,
  DateTime? snoozeUntil,
}) {
  final DateTime now = DateTime(2026, 11, 30, 10);
  return EventItem(
    clientUuid: uuid ?? 'u1',
    title: title,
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
  final DateTime now = DateTime(2026, 11, 30, 20, 30);

  group('sortActive', () {
    test('未完成优先、提醒时间升序、已完成置底', () {
      final List<EventItem> sorted = EventRules.sortActive(<EventItem>[
        _item(uuid: 'done', done: true),
        _item(uuid: 'late', time: '22:00'),
        _item(uuid: 'early', time: '09:00'),
        _item(uuid: 'notime', time: null),
      ]);

      expect(
        sorted.map((EventItem item) => item.clientUuid).toList(),
        <String>['early', 'late', 'notime', 'done'],
      );
    });

    test('软删除事件被过滤', () {
      final EventItem deleted =
          _item(uuid: 'gone').copyWith(deletedAt: DateTime(2026, 11, 30));
      expect(
        EventRules.sortActive(<EventItem>[_item(), deleted]).length,
        1,
      );
    });
  });

  group('isDue', () {
    test('到点未完成且未提醒为 true', () {
      expect(EventRules.isDue(_item(time: '20:00'), now), isTrue);
    });

    test('未到点为 false', () {
      expect(
        EventRules.isDue(_item(time: '21:00'), now),
        isFalse,
      );
    });

    test('已完成 / 已提醒 / 关闭提醒 / 无时间为 false', () {
      expect(EventRules.isDue(_item(time: '20:00', done: true), now), isFalse);
      expect(EventRules.isDue(_item(time: '20:00', fired: true), now), isFalse);
      expect(
        EventRules.isDue(_item(time: '20:00', remindEnabled: false), now),
        isFalse,
      );
      expect(EventRules.isDue(_item(time: null), now), isFalse);
    });

    test('稍后提醒未到期为 false，到期后为 true', () {
      final DateTime snoozeUntil = now.add(const Duration(minutes: 5));
      expect(
        EventRules.isDue(_item(time: '20:00', snoozeUntil: snoozeUntil), now),
        isFalse,
      );
      expect(
        EventRules.isDue(
          _item(time: '20:00', snoozeUntil: now.subtract(const Duration(seconds: 1))),
          now,
        ),
        isTrue,
      );
    });
  });

  group('toggleDone', () {
    test('完成时标记 fired，取消完成时重置允许再次提醒', () {
      final DateTime at = DateTime(2026, 11, 30, 21);
      final EventItem active = _item(time: '20:00');

      final EventItem done = EventRules.toggleDone(active, at);
      expect(done.done, isTrue);
      expect(done.fired, isTrue);
      expect(done.snoozeUntil, isNull);
      expect(done.dirty, isTrue);

      // 已到点未提醒的事件被完成后取消，应重新允许提醒。
      final EventItem reopened = EventRules.toggleDone(done, at);
      expect(reopened.done, isFalse);
      expect(reopened.fired, isFalse);
    });

    test('完成清除稍后提醒等待', () {
      final EventItem snoozed =
          _item(time: '20:00', snoozeUntil: now.add(const Duration(minutes: 5)));
      expect(
        EventRules.toggleDone(snoozed, now).snoozeUntil,
        isNull,
      );
    });
  });

  group('校验与默认值', () {
    test('标题校验', () {
      expect(EventRules.isValidTitle('提交周报'), isTrue);
      expect(EventRules.isValidTitle('   '), isFalse);
      expect(EventRules.isValidTitle('a' * 61), isFalse);
      expect(EventRules.isValidTitle('a' * 60), isTrue);
    });

    test('默认提醒日期为今天', () {
      expect(
        EventRules.defaultReminderDate(now),
        DateTime(2026, 11, 30),
      );
    });
  });

  group('timeLabelFor', () {
    test('今天显示“今天”，其他日期显示 MM-DD', () {
      expect(
        EventRowData(item: _item(time: '20:00'), overdue: false)
            .timeLabelFor(now),
        '今天 20:00',
      );
      expect(
        EventRowData(
          item: _item(date: '2026-12-01', time: '09:00'),
          overdue: false,
        ).timeLabelFor(now),
        '12-01 09:00',
      );
      expect(
        EventRowData(item: _item(time: null, date: '2026-12-01'), overdue: false)
            .timeLabelFor(now),
        '12-01',
      );
    });
  });
}
