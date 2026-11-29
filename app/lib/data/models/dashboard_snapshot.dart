import 'app_usage.dart';
import 'custom_site.dart';
import 'event_item.dart';
import 'model_utils.dart';
import 'period_plan.dart';

/// 服务端快照中的设置字段（界面状态如上次页面、周期筛选不参与同步）。
class RemoteSettings {
  const RemoteSettings({
    required this.intervalSec,
    required this.dataWarnPercent,
    required this.batteryWarnPercent,
    required this.updatedAt,
  });

  final int intervalSec;
  final int dataWarnPercent;
  final int batteryWarnPercent;
  final DateTime updatedAt;

  factory RemoteSettings.fromJson(Map<String, Object?> json) {
    return RemoteSettings(
      intervalSec: json['intervalSec'] as int? ?? 5,
      dataWarnPercent: json['dataWarn'] as int? ?? 75,
      batteryWarnPercent: json['battWarn'] as int? ?? 40,
      updatedAt: parseIsoTimestamp(json['updatedAt']),
    );
  }
}

/// `GET /api/data/snapshot` 的完整数据，S9 云同步接入。
class DashboardSnapshot {
  const DashboardSnapshot({
    required this.serverTime,
    required this.periods,
    required this.apps,
    required this.events,
    required this.customSites,
    required this.settings,
  });

  final DateTime serverTime;
  final List<PeriodPlan> periods;
  final List<AppUsage> apps;
  final List<EventItem> events;
  final List<CustomSite> customSites;
  final RemoteSettings? settings;

  factory DashboardSnapshot.fromJson(Map<String, Object?> json) {
    final Map<String, Object?>? settings =
        json['settings'] as Map<String, Object?>?;
    return DashboardSnapshot(
      serverTime: parseIsoTimestamp(json['serverTime']),
      periods: _list(json['periods'], PeriodPlan.fromJson),
      apps: _list(json['apps'], AppUsage.fromJson),
      events: _list(json['events'], EventItem.fromJson),
      customSites: _list(json['customSites'], CustomSite.fromJson),
      settings: settings == null ? null : RemoteSettings.fromJson(settings),
    );
  }

  static List<T> _list<T>(
    Object? raw,
    T Function(Map<String, Object?>) parse,
  ) {
    if (raw is! List<Object?>) {
      return <T>[];
    }
    return raw
        .whereType<Map<String, Object?>>()
        .map(parse)
        .toList(growable: false);
  }
}
