import 'package:flutter_test/flutter_test.dart';
import 'package:resource_sentinel/data/models/dashboard_snapshot.dart';
import 'package:resource_sentinel/data/models/event_item.dart';
import 'package:resource_sentinel/data/models/user_settings.dart';

void main() {
  group('DashboardSnapshot.fromJson', () {
    test('完整快照解析', () {
      final DashboardSnapshot snapshot = DashboardSnapshot.fromJson(
        <String, Object?>{
          'serverTime': '2026-12-03T07:00:00.000Z',
          'periods': <Map<String, Object?>>[
            <String, Object?>{
              'period': 'month',
              'carrier': '中国移动',
              'total': 30,
              'used': 12.4,
              'today': 0.42,
              'updatedAt': '2026-12-03T06:00:00.000Z',
            },
          ],
          'apps': <Object?>[],
          'events': <Map<String, Object?>>[
            <String, Object?>{
              'clientUuid': '11111111-2222-4333-8444-555555555555',
              'title': '缴纳话费',
              'date': '2026-12-05',
              'time': '10:00',
              'done': false,
              'fired': false,
              'remindEnabled': true,
              'snoozeUntil': null,
              'remindedAt': null,
              'createdAt': '2026-12-03T06:00:00.000Z',
              'updatedAt': '2026-12-03T06:00:00.000Z',
              'deletedAt': null,
            },
          ],
          'customSites': <Object?>[],
          'settings': <String, Object?>{
            'intervalSec': 10,
            'dataWarn': 85,
            'battWarn': 50,
            'updatedAt': '2026-12-03T06:00:00.000Z',
          },
        },
      );
      expect(snapshot.periods, hasLength(1));
      expect(snapshot.periods.first.totalGb, 30);
      expect(snapshot.events, hasLength(1));
      expect(snapshot.events.first.title, '缴纳话费');
      expect(snapshot.settings, isNotNull);
      expect(snapshot.settings!.intervalSec, 10);
      expect(snapshot.settings!.dataWarnPercent, 85);
      expect(snapshot.settings!.batteryWarnPercent, 50);
    });

    test('空快照：服务端无数据', () {
      final DashboardSnapshot snapshot = DashboardSnapshot.fromJson(
        <String, Object?>{
          'serverTime': '2026-12-03T07:00:00.000Z',
          'periods': <Object?>[],
          'apps': <Object?>[],
          'events': <Object?>[],
          'customSites': <Object?>[],
          'settings': null,
        },
      );
      expect(snapshot.periods, isEmpty);
      expect(snapshot.events, isEmpty);
      expect(snapshot.settings, isNull);
    });

    test('settings 缺省字段回落默认值', () {
      final RemoteSettings settings = RemoteSettings.fromJson(
        <String, Object?>{'updatedAt': '2026-12-03T06:00:00.000Z'},
      );
      expect(settings.intervalSec, 5);
      expect(settings.dataWarnPercent, 75);
      expect(settings.batteryWarnPercent, 40);
    });
  });

  group('EventItem JSON 往返（同步载荷）', () {
    test('toJson/fromJson 保留软删与提醒字段', () {
      final EventItem original = EventItem(
        clientUuid: 'aaaaaaaa-bbbb-4ccc-8ddd-eeeeeeeeeeee',
        title: '续费会员',
        date: '2026-12-10',
        time: '09:30',
        done: true,
        fired: true,
        remindEnabled: false,
        snoozeUntil: DateTime.utc(2026, 12, 3, 11, 5),
        remindedAt: DateTime.utc(2026, 12, 3, 10, 0),
        createdAt: DateTime.utc(2026, 12, 1, 8, 0),
        updatedAt: DateTime.utc(2026, 12, 3, 10, 0),
        deletedAt: DateTime.utc(2026, 12, 3, 12, 0),
      );
      final EventItem decoded = EventItem.fromJson(original.toJson());
      expect(decoded.clientUuid, original.clientUuid);
      expect(decoded.title, original.title);
      expect(decoded.done, original.done);
      expect(decoded.fired, original.fired);
      expect(decoded.remindEnabled, original.remindEnabled);
      expect(decoded.snoozeUntil, original.snoozeUntil);
      expect(decoded.remindedAt, original.remindedAt);
      expect(decoded.deletedAt, original.deletedAt);
    });

    test('deletedAt 为 null 表示未删除', () {
      final EventItem item = EventItem.fromJson(<String, Object?>{
        'clientUuid': 'aaaaaaaa-bbbb-4ccc-8ddd-eeeeeeeeeeee',
        'title': '正常事件',
        'date': '2026-12-11',
        'time': null,
        'done': false,
        'fired': false,
        'remindEnabled': true,
        'snoozeUntil': null,
        'remindedAt': null,
        'createdAt': '2026-12-03T06:00:00.000Z',
        'updatedAt': '2026-12-03T06:00:00.000Z',
        'deletedAt': null,
      });
      expect(item.isDeleted, isFalse);
    });
  });

  group('UserSettings 服务端字段', () {
    test('defaults 与服务端默认一致', () {
      final UserSettings settings = UserSettings.defaults();
      expect(settings.intervalSec, 5);
      expect(settings.dataWarnPercent, 75);
      expect(settings.batteryWarnPercent, 40);
    });
  });
}
