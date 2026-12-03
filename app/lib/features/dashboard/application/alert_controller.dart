import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/constants/period_range.dart';
import '../../../data/local/app_database.dart';
import '../../../data/models/event_item.dart';
import '../../../data/models/period_plan.dart';
import '../../../data/models/period_selection.dart';
import '../../../data/models/user_settings.dart';
import 'alert_rules.dart';
import 'dashboard_data.dart';
import 'dashboard_data_controller.dart';
import 'device_status.dart';
import 'event_controller.dart';
import 'event_rules.dart';
import 'period_controllers.dart';
import 'settings_controller.dart';

/// 告警中心状态。
class AlertState {
  const AlertState({
    required this.items,
    required this.lastNotified,
  });

  /// 当前告警条目（不含「一切正常」）。
  final List<AlertItem> items;

  /// 各类型上次已通知等级（持久化，重启后同级不重复弹）。
  final Map<String, AlertLevel> lastNotified;

  int get count => items.length;

  AlertLevel get highest {
    AlertLevel level = AlertLevel.none;
    for (final AlertItem item in items) {
      if (item.level.index > level.index) {
        level = item.level;
      }
    }
    return level;
  }
}

/// 告警中心控制器：汇总流量/电量/到点待办，等级升级时请求弹窗。
///
/// 弹窗本体由 UI 层监听 [pendingDialog] 展示；「稍后提醒」通过
/// [snoozeDialog] 允许同级 5 分钟后再次弹出。
class AlertController extends Notifier<AlertState> {
  /// 待弹窗的告警条目（null 表示无）。
  AlertItem? _pendingDialog;
  Timer? _scanTimer;
  bool _disposed = false;

  static const Map<String, AlertLevel> _emptyLastNotified = <String, AlertLevel>{};

  @override
  AlertState build() {
    ref.onDispose(() {
      _disposed = true;
      _scanTimer?.cancel();
    });

    // 依赖变化即重算：套餐/电量/事件/设置。
    ref.listen(dashboardDataProvider, (_, _) => _scan());
    ref.listen(batteryControllerProvider, (_, _) => _scan());
    ref.listen(eventControllerProvider, (_, _) => _scan());
    ref.listen(settingsControllerProvider, (_, _) => _scan());
    _scanTimer = Timer.periodic(const Duration(seconds: 15), (_) => _scan());
    Future<void>.microtask(() async {
      final Map<String, AlertLevel> stored = await _loadLastNotified();
      if (!_disposed && state.lastNotified.isEmpty && stored.isNotEmpty) {
        state = AlertState(items: state.items, lastNotified: stored);
      }
      _scan();
    });
    return const AlertState(items: <AlertItem>[], lastNotified: _emptyLastNotified);
  }

  /// 当前待弹窗条目。
  AlertItem? get pendingDialog => _pendingDialog;

  Future<void> _scan() async {
    if (_disposed) {
      return;
    }
    final UserSettings settings =
        ref.read(settingsControllerProvider).settings ?? UserSettings.defaults();
    final PeriodSelection selection = ref.read(overviewPeriodProvider);
    final DashboardData? data = ref.read(dashboardDataProvider).value;
    final PeriodPlan? plan =
        data?.plans[selection.range] ?? data?.plans[PeriodRange.month];
    final BatteryInfo battery = ref.read(batteryControllerProvider);
    final DateTime now = DateTime.now();
    final List<EventItem> dueEvents = ref
        .read(eventControllerProvider)
        .items
        .where((EventItem item) =>
            !item.done &&
            !item.isDeleted &&
            EventRules.isDue(item, now))
        .toList(growable: false);

    final List<AlertItem> items = AlertRules.collect(
      plan: plan,
      battery: battery,
      dueEvents: dueEvents,
      settings: settings,
    );

    state = AlertState(items: items, lastNotified: state.lastNotified);
    _evaluateDialog(items, settings);
  }

  /// 等级升级时请求弹窗（仅流量/电量两类；待办由事件提醒系统弹）。
  void _evaluateDialog(List<AlertItem> items, UserSettings settings) {
    for (final String kind in const <String>['traffic', 'battery']) {
      final List<AlertItem> kindItems =
          items.where((AlertItem item) => item.kind == kind).toList(growable: false);
      if (kindItems.isEmpty) {
        continue;
      }
      // 取该类型最高等级。
      AlertLevel current = AlertLevel.none;
      for (final AlertItem item in kindItems) {
        if (item.level.index > current.index) {
          current = item.level;
        }
      }
      final AlertLevel? last = state.lastNotified[kind];
      if (AlertRules.shouldNotify(last, current) && _pendingDialog == null) {
        _pendingDialog = kindItems.first;
        state = AlertState(
          items: state.items,
          lastNotified: <String, AlertLevel>{...state.lastNotified, kind: current},
        );
        unawaited(_saveLastNotified(kind, current));
        return;
      }
    }
  }

  /// UI 层取走待弹条目（展示后调用，避免重复弹）。
  AlertItem? takePendingDialog() {
    final AlertItem? item = _pendingDialog;
    _pendingDialog = null;
    return item;
  }

  /// 「稍后提醒」：5 分钟后同级再次弹出（唯一同级重弹入口）。
  void snoozeDialog(AlertItem item) {
    Future<void>.delayed(
      const Duration(minutes: 5),
      () {
        if (!_disposed) {
          _pendingDialog = item;
        }
      },
    );
  }

  Future<Map<String, AlertLevel>> _loadLastNotified() async {
    try {
      final Database db = await ref.read(appDatabaseProvider).database;
      final List<Map<String, Object?>> rows = await db.query(
        'sync_meta',
        where: 'key LIKE ?',
        whereArgs: <Object?>['alert_last_level:%'],
      );
      return <String, AlertLevel>{
        for (final Map<String, Object?> row in rows)
          (row['key']! as String).substring('alert_last_level:'.length):
              AlertLevel.values[(row['value']! as int).clamp(0, 2)],
      };
    } on Object {
      return _emptyLastNotified;
    }
  }

  Future<void> _saveLastNotified(String kind, AlertLevel level) async {
    try {
      final Database db = await ref.read(appDatabaseProvider).database;
      await db.insert(
        'sync_meta',
        <String, Object?>{'key': 'alert_last_level:$kind', 'value': level.index},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } on Object {
      // 持久化失败仅影响重启后的去重，不阻塞。
    }
  }
}

final NotifierProvider<AlertController, AlertState> alertControllerProvider =
    NotifierProvider<AlertController, AlertState>(AlertController.new);
