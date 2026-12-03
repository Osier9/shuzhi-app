import 'package:flutter_test/flutter_test.dart';
import 'package:resource_sentinel/core/constants/period_range.dart';
import 'package:resource_sentinel/data/models/event_item.dart';
import 'package:resource_sentinel/data/models/period_plan.dart';
import 'package:resource_sentinel/data/models/user_settings.dart';
import 'package:resource_sentinel/features/dashboard/application/alert_rules.dart';
import 'package:resource_sentinel/features/dashboard/application/battery_rules.dart';

void main() {
  group('AlertRules.trafficLevel', () {
    test('≥90% 危险', () {
      expect(AlertRules.trafficLevel(0.90, 75), AlertLevel.danger);
      expect(AlertRules.trafficLevel(0.95, 75), AlertLevel.danger);
    });

    test('≥阈值（默认 75%）警告', () {
      expect(AlertRules.trafficLevel(0.75, 75), AlertLevel.warning);
      expect(AlertRules.trafficLevel(0.76, 75), AlertLevel.warning);
    });

    test('低于阈值正常', () {
      expect(AlertRules.trafficLevel(0.74, 75), AlertLevel.none);
      expect(AlertRules.trafficLevel(0.10, 75), AlertLevel.none);
    });

    test('自定义阈值生效', () {
      expect(AlertRules.trafficLevel(0.5, 50), AlertLevel.warning);
      expect(AlertRules.trafficLevel(0.49, 50), AlertLevel.none);
    });
  });

  group('AlertRules.batteryLevel', () {
    BatteryInfo battery(int level, {bool charging = false}) =>
        BatteryInfo(level: level, charging: charging, full: charging);

    test('≤20% 危险', () {
      expect(AlertRules.batteryLevel(battery(20), 40), AlertLevel.danger);
      expect(AlertRules.batteryLevel(battery(15), 40), AlertLevel.danger);
    });

    test('≤阈值（默认 40%）警告', () {
      expect(AlertRules.batteryLevel(battery(40), 40), AlertLevel.warning);
      expect(AlertRules.batteryLevel(battery(30), 40), AlertLevel.warning);
    });

    test('高于阈值正常', () {
      expect(AlertRules.batteryLevel(battery(41), 40), AlertLevel.none);
      expect(AlertRules.batteryLevel(battery(80), 40), AlertLevel.none);
    });

    test('充电中不产生电量告警', () {
      expect(AlertRules.batteryLevel(battery(10, charging: true), 40),
          AlertLevel.none);
    });

    test('示例数据不产生告警', () {
      expect(
        AlertRules.batteryLevel(
          const BatteryInfo(
            level: 10,
            charging: false,
            full: false,
            demo: true,
          ),
          40,
        ),
        AlertLevel.none,
      );
    });
  });

  group('AlertRules.shouldNotify（升级去重）', () {
    test('首次（无基线）warning/danger 均弹', () {
      expect(AlertRules.shouldNotify(null, AlertLevel.warning), isTrue);
      expect(AlertRules.shouldNotify(null, AlertLevel.danger), isTrue);
    });

    test('同级不重复弹', () {
      expect(AlertRules.shouldNotify(AlertLevel.warning, AlertLevel.warning),
          isFalse);
      expect(AlertRules.shouldNotify(AlertLevel.danger, AlertLevel.danger),
          isFalse);
    });

    test('降级不弹', () {
      expect(AlertRules.shouldNotify(AlertLevel.danger, AlertLevel.warning),
          isFalse);
    });

    test('升级弹', () {
      expect(AlertRules.shouldNotify(AlertLevel.warning, AlertLevel.danger),
          isTrue);
    });

    test('none 永不弹', () {
      expect(AlertRules.shouldNotify(null, AlertLevel.none), isFalse);
    });
  });

  group('AlertRules.collect', () {
    PeriodPlan plan(double usedGb, double totalGb) => PeriodPlan(
          period: PeriodRange.month,
          carrier: '中国移动',
          totalGb: totalGb,
          usedGb: usedGb,
          todayGb: 0,
          updatedAt: DateTime(2026, 12, 3),
        );

    EventItem dueEvent() => EventItem(
          clientUuid: 'e1',
          title: '缴纳话费',
          date: '2026-12-03',
          time: '10:00',
          done: false,
          remindEnabled: true,
          createdAt: DateTime(2026, 12, 3),
          updatedAt: DateTime(2026, 12, 3),
        );

    test('无告警返回空列表', () {
      final List<AlertItem> items = AlertRules.collect(
        plan: plan(1, 30),
        battery: const BatteryInfo(level: 80, charging: false, full: false),
        dueEvents: const <EventItem>[],
        settings: UserSettings.defaults(),
      );
      expect(items, isEmpty);
    });

    test('流量超阈值生成告警', () {
      final List<AlertItem> items = AlertRules.collect(
        plan: plan(25, 30),
        battery: const BatteryInfo(level: 80, charging: false, full: false),
        dueEvents: const <EventItem>[],
        settings: UserSettings.defaults(),
      );
      expect(items.length, 1);
      expect(items.first.kind, 'traffic');
      expect(items.first.level, AlertLevel.warning);
      expect(items.first.message, contains('83%'));
    });

    test('到点待办以警告进入列表', () {
      final List<AlertItem> items = AlertRules.collect(
        plan: plan(1, 30),
        battery: const BatteryInfo(level: 80, charging: false, full: false),
        dueEvents: <EventItem>[dueEvent()],
        settings: UserSettings.defaults(),
      );
      expect(items.length, 1);
      expect(items.first.kind, 'event');
      expect(items.first.title, contains('缴纳话费'));
    });
  });
}
