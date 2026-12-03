import '../../../core/constants/app_constants.dart';
import '../../../data/models/event_item.dart';
import '../../../data/models/period_plan.dart';
import '../../../data/models/user_settings.dart';
import 'battery_rules.dart';

/// 告警等级。
enum AlertLevel { none, warning, danger }

/// 单条告警展示数据。
class AlertItem {
  const AlertItem({
    required this.kind,
    required this.level,
    required this.title,
    required this.message,
  });

  /// 类型标识：traffic / battery / event。
  final String kind;
  final AlertLevel level;
  final String title;
  final String message;

  /// 告警列表去重键。
  String get key => '$kind:$title';
}

/// 告警等级计算与升级判定等纯函数。
abstract final class AlertRules {
  /// 流量告警等级：≥90% 危险；≥用户阈值（默认 75%）警告。
  static AlertLevel trafficLevel(double ratio, int warnPercent) {
    final int percent = (ratio * 100).round();
    if (percent >= AppConstants.dangerDataPercent) {
      return AlertLevel.danger;
    }
    if (percent >= warnPercent) {
      return AlertLevel.warning;
    }
    return AlertLevel.none;
  }

  /// 电量告警等级：≤20% 危险；≤用户阈值（默认 40%）警告；充电中不告警。
  static AlertLevel batteryLevel(BatteryInfo battery, int warnPercent) {
    if (battery.charging || battery.demo) {
      return AlertLevel.none;
    }
    if (battery.level <= AppConstants.dangerBatteryPercent) {
      return AlertLevel.danger;
    }
    if (battery.level <= warnPercent) {
      return AlertLevel.warning;
    }
    return AlertLevel.none;
  }

  /// 汇总当前所有告警条目（不含「一切正常」）。
  ///
  /// [plan] 为当前概览周期套餐；[dueEvents] 为已到点未完成且开启提醒的事件。
  static List<AlertItem> collect({
    required PeriodPlan? plan,
    required BatteryInfo battery,
    required List<EventItem> dueEvents,
    required UserSettings settings,
  }) {
    final List<AlertItem> items = <AlertItem>[];

    // 流量告警。
    if (plan != null && plan.totalGb > 0) {
      final AlertLevel level =
          trafficLevel(plan.usedGb / plan.totalGb, settings.dataWarnPercent);
      if (level != AlertLevel.none) {
        final int percent = (plan.usedGb / plan.totalGb * 100).round();
        items.add(
          AlertItem(
            kind: 'traffic',
            level: level,
            title: '流量用量告警',
            message:
                '本${plan.period.summary}流量已使用 $percent%（${plan.carrier}），'
                '注意控制用量或及时补充流量包',
          ),
        );
      }
    }

    // 电量告警。
    final AlertLevel batteryAlert =
        batteryLevel(battery, settings.batteryWarnPercent);
    if (batteryAlert != AlertLevel.none) {
      items.add(
        AlertItem(
          kind: 'battery',
          level: batteryAlert,
          title: '设备电量告警',
          message:
              '电量剩余 ${battery.level}%，${batteryAlert == AlertLevel.danger ? '请尽快充电' : '建议充电'}',
        ),
      );
    }

    // 到点待办：进入列表但弹窗由事件提醒系统负责。
    for (final EventItem event in dueEvents) {
      items.add(
        AlertItem(
          kind: 'event',
          level: AlertLevel.warning,
          title: '待办到点：${event.title}',
          message: '该事件已到点且未完成，请及时处理',
        ),
      );
    }

    return items;
  }

  /// 是否允许弹窗：等级必须严格高于上次已通知等级。
  ///
  /// [lastNotified] 为 null 表示从未弹过（任何 warning 及以上都弹）。
  static bool shouldNotify(AlertLevel? lastNotified, AlertLevel current) {
    if (current == AlertLevel.none) {
      return false;
    }
    return lastNotified == null ||
        current.index > lastNotified.index;
  }

  /// 「稍后提醒」是唯一允许同级再次弹出的入口。
  static AlertLevel? promoteBaseline(AlertLevel? lastNotified, AlertLevel current) {
    if (lastNotified == null || current.index > lastNotified.index) {
      return current;
    }
    return lastNotified;
  }
}
