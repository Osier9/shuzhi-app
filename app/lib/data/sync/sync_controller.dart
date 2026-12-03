import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../local/app_database.dart';
import '../models/app_usage.dart';
import '../models/custom_site.dart';
import '../models/event_item.dart';
import '../models/model_utils.dart';
import '../models/period_plan.dart';
import '../remote/data_api.dart';

/// 同步状态。
enum SyncStatus { idle, syncing, offline, error }

/// 同步状态 + 最近一次成功同步时间。
class SyncState {
  const SyncState({
    this.status = SyncStatus.idle,
    this.lastSyncedAt,
    this.message,
  });

  final SyncStatus status;

  /// 本地记录的最近成功同步时刻（持久化于 sync_meta）。
  final DateTime? lastSyncedAt;

  /// error 状态下的补充说明。
  final String? message;

  SyncState copyWith({
    SyncStatus? status,
    DateTime? lastSyncedAt,
    String? message,
    bool clearMessage = false,
  }) {
    return SyncState(
      status: status ?? this.status,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      message: clearMessage ? null : (message ?? this.message),
    );
  }
}

/// 云同步引擎：
/// - 登录后 `syncOnLogin`：先推本地 dirty 数据，再拉快照合并落库；
/// - 本地修改通过 `markDirty` 触发防抖推送（1.5s）；
/// - 失败保留 dirty，状态转 error；网络恢复由监听方调用 `syncNow`。
class SyncController extends Notifier<SyncState> {
  Timer? _debounce;
  bool _busy = false;
  bool _pendingAfterBusy = false;

  static const String _lastSyncKey = 'last_synced_at';
  static const Duration _debounceDelay = Duration(milliseconds: 1500);

  @override
  SyncState build() {
    ref.onDispose(() => _debounce?.cancel());
    Future<void>.microtask(_loadLastSynced);
    return const SyncState();
  }

  Future<void> _loadLastSynced() async {
    try {
      final Database db = await ref.read(appDatabaseProvider).database;
      final List<Map<String, Object?>> rows = await db.query(
        'sync_meta',
        where: 'key = ?',
        whereArgs: <Object?>[_lastSyncKey],
        limit: 1,
      );
      if (rows.isNotEmpty) {
        final Object? value = rows.first['value'];
        if (value is String && value.isNotEmpty) {
          state = state.copyWith(lastSyncedAt: DateTime.parse(value));
        }
      }
    } on Object {
      // 本地库不可用时忽略，同步状态保持 idle。
    }
  }

  Future<void> _persistLastSynced(DateTime time) async {
    try {
      final Database db = await ref.read(appDatabaseProvider).database;
      await db.insert(
        'sync_meta',
        <String, Object?>{
          'key': _lastSyncKey,
          'value': time.toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } on Object {
      // 忽略持久化失败，仅影响显示。
    }
  }

  /// 登录成功后调用：推 dirty → 拉快照合并。
  Future<void> syncOnLogin() async {
    await syncNow(reason: SyncReason.login);
  }

  /// 立即同步（网络恢复、手动刷新）。
  Future<void> syncNow({SyncReason reason = SyncReason.manual}) async {
    if (_busy) {
      _pendingAfterBusy = true;
      return;
    }
    _busy = true;
    state = state.copyWith(status: SyncStatus.syncing, clearMessage: true);
    try {
      final DataApi api = ref.read(dataApiProvider);
      await _pushDirty(api);
      await _pullAndMerge(api);
      final DateTime now = DateTime.now();
      await _persistLastSynced(now);
      state = SyncState(status: SyncStatus.idle, lastSyncedAt: now);
    } on Object catch (error) {
      state = state.copyWith(
        status: SyncStatus.error,
        message: error.toString(),
      );
    } finally {
      _busy = false;
      if (_pendingAfterBusy) {
        _pendingAfterBusy = false;
        Future<void>.microtask(
          () => syncNow(reason: SyncReason.manual),
        );
      }
    }
  }

  /// 本地数据变更后调用：防抖推送。
  void markDirty() {
    _debounce?.cancel();
    _debounce = Timer(_debounceDelay, () {
      Future<void>.microtask(
        () => syncNow(reason: SyncReason.dirtyFlush),
      );
    });
  }

  /// 离线标记：由 connectivity 监听方调用。
  void setOffline(bool offline) {
    if (offline && state.status != SyncStatus.error) {
      state = state.copyWith(status: SyncStatus.offline);
    }
  }

  Future<void> _pushDirty(DataApi api) async {
    final Database db = await ref.read(appDatabaseProvider).database;

    // 套餐：任一 dirty 即全集合推送。
    final List<Map<String, Object?>> periodRows = await db.query(
      'period_plans',
      where: 'dirty = 1',
    );
    if (periodRows.isNotEmpty) {
      final List<PeriodPlan> plans =
          periodRows.map(PeriodPlan.fromMap).toList(growable: false);
      await api.pushPeriods(plans);
      await db.update(
        'period_plans',
        <String, Object?>{'dirty': 0},
      );
    }

    // 应用明细：任一 dirty 即全集合推送。
    final List<Map<String, Object?>> appRows = await db.query(
      'app_usages',
      where: 'dirty = 1',
    );
    if (appRows.isNotEmpty) {
      final List<AppUsage> apps =
          appRows.map(AppUsage.fromMap).toList(growable: false);
      await api.pushApps(apps);
      await db.update('app_usages', <String, Object?>{'dirty': 0});
    }

    // 事件：逐条推送（含软删）。
    final List<Map<String, Object?>> eventRows = await db.query(
      'events',
      where: 'dirty = 1',
    );
    if (eventRows.isNotEmpty) {
      final List<EventItem> events =
          eventRows.map(EventItem.fromMap).toList(growable: false);
      await api.pushEvents(events);
      await db.update(
        'events',
        <String, Object?>{'dirty': 0},
        where: 'dirty = 1',
      );
    }

    // 自定义入口：逐条 upsert（服务端按 client_uuid 幂等）。
    final List<Map<String, Object?>> siteRows = await db.query(
      'custom_sites',
      where: 'dirty = 1',
    );
    for (final Map<String, Object?> row in siteRows) {
      final CustomSite site = CustomSite.fromMap(row);
      await api.pushCustomSite(site);
      await db.update(
        'custom_sites',
        <String, Object?>{'dirty': 0},
        where: 'client_uuid = ?',
        whereArgs: <Object?>[site.clientUuid],
      );
    }

    // 设置：单行。
    final List<Map<String, Object?>> settingRows = await db.query(
      'settings',
      where: 'id = 1 AND dirty = 1',
      limit: 1,
    );
    if (settingRows.isNotEmpty) {
      final Map<String, Object?> row = settingRows.first;
      await api.pushSettingsRaw(<String, Object?>{
        'updatedAt': row['updated_at'],
        'intervalSec': row['interval_sec'],
        'dataWarn': row['data_warn'],
        'battWarn': row['batt_warn'],
      });
      await db.update(
        'settings',
        <String, Object?>{'dirty': 0},
        where: 'id = 1',
      );
    }
  }

  /// 拉取快照并合并到本地（服务端为准；本地较新的数据已在推送阶段上传）。
  Future<void> _pullAndMerge(DataApi api) async {
    final Database db = await ref.read(appDatabaseProvider).database;
    final snapshot = await api.fetchSnapshot();

    await db.transaction((Transaction txn) async {
      // 套餐：整行覆盖（集合级 LWW 已由服务端保证）。
      // 本地示例行（demo=1）无条件让位服务端，防止新设备播种的
      // updated_at 较新而挡住真实数据。
      final Map<String, PeriodPlan> localPlans = await _localPlans(txn);
      for (final period in snapshot.periods) {
        final PeriodPlan? existing = localPlans[period.period.name];
        final bool localIsDemo = existing?.demo ?? false;
        if (existing == null ||
            localIsDemo ||
            !existing.updatedAt.isAfter(period.updatedAt)) {
          await txn.insert(
            'period_plans',
            period.copyWith(demo: false, dirty: false).toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }

      // 应用明细：按周期整组替换。
      final Map<String, Map<String, AppUsage>> localApps =
          await _localApps(txn);
      final Map<String, List<AppUsage>> byPeriod =
          <String, List<AppUsage>>{};
      for (final app in snapshot.apps) {
        byPeriod.putIfAbsent(app.period.name, () => <AppUsage>[]).add(app);
      }
      for (final entry in byPeriod.entries) {
        final List<AppUsage>? existingGroup = localApps[entry.key]
            ?.values
            .toList(growable: false);
        // 本地整组均为示例行时无条件让位服务端。
        final bool localGroupAllDemo =
            existingGroup != null &&
            existingGroup.isNotEmpty &&
            existingGroup.every((AppUsage a) => a.demo);
        final bool serverNewer = localGroupAllDemo ||
            _serverGroupNewer(existingGroup, entry.value);
        if (serverNewer) {
          await txn.delete(
            'app_usages',
            where: 'period = ?',
            whereArgs: <Object?>[entry.key],
          );
          for (int i = 0; i < entry.value.length; i++) {
            await txn.insert(
              'app_usages',
              entry.value[i]
                  .copyWith(sort: i, demo: false, dirty: false)
                  .toMap(),
            );
          }
        }
      }

      // 事件：逐条 LWW 合并（含软删行）。
      for (final event in snapshot.events) {
        final List<Map<String, Object?>> rows = await txn.query(
          'events',
          where: 'client_uuid = ?',
          whereArgs: <Object?>[event.clientUuid],
          limit: 1,
        );
        if (rows.isEmpty) {
          await txn.insert(
            'events',
            event.copyWith(dirty: false).toMap(),
          );
        } else {
          final EventItem local = EventItem.fromMap(rows.first);
          if (event.updatedAt.isAfter(local.updatedAt)) {
            await txn.update(
              'events',
              event.copyWith(dirty: false).toMap(),
              where: 'client_uuid = ?',
              whereArgs: <Object?>[event.clientUuid],
            );
          }
        }
      }

      // 自定义入口：逐条合并（含软删行，保证删除同步）。
      for (final site in snapshot.customSites) {
        final List<Map<String, Object?>> rows = await txn.query(
          'custom_sites',
          where: 'client_uuid = ?',
          whereArgs: <Object?>[site.clientUuid],
          limit: 1,
        );
        if (rows.isEmpty) {
          await txn.insert(
            'custom_sites',
            site.copyWith(dirty: false).toMap(),
          );
        } else {
          final CustomSite local = CustomSite.fromMap(rows.first);
          if (site.updatedAt.isAfter(local.updatedAt)) {
            await txn.update(
              'custom_sites',
              site.copyWith(dirty: false).toMap(),
              where: 'client_uuid = ?',
              whereArgs: <Object?>[site.clientUuid],
            );
          }
        }
      }

      // 设置：单行 LWW（本地示例/默认行无条件让位由 defaults 的固定
      // 过去时间戳保证，无需特判）。
      final settings = snapshot.settings;
      if (settings != null) {
        final List<Map<String, Object?>> rows = await txn.query(
          'settings',
          where: 'id = 1',
          limit: 1,
        );
        if (rows.isNotEmpty) {
          final DateTime localUpdated =
              DateTime.parse(rows.first['updated_at']! as String);
          if (settings.updatedAt.isAfter(localUpdated)) {
            // 仅更新服务端同步字段，保留界面状态列。
            await txn.update(
              'settings',
              <String, Object?>{
                'interval_sec': settings.intervalSec,
                'data_warn': settings.dataWarnPercent,
                'batt_warn': settings.batteryWarnPercent,
                'updated_at': formatIsoTimestamp(settings.updatedAt),
                'dirty': 0,
              },
              where: 'id = 1',
            );
          }
        }
      }
    });
  }

  Future<Map<String, PeriodPlan>> _localPlans(Transaction txn) async {
    final List<Map<String, Object?>> rows =
        await txn.query('period_plans');
    final Map<String, PeriodPlan> result = <String, PeriodPlan>{};
    for (final Map<String, Object?> row in rows) {
      final PeriodPlan plan = PeriodPlan.fromMap(row);
      result[plan.period.name] = plan;
    }
    return result;
  }

  Future<Map<String, Map<String, AppUsage>>> _localApps(Transaction txn) async {
    final List<Map<String, Object?>> rows = await txn.query('app_usages');
    final Map<String, Map<String, AppUsage>> result =
        <String, Map<String, AppUsage>>{};
    for (final Map<String, Object?> row in rows) {
      final AppUsage app = AppUsage.fromMap(row);
      result.putIfAbsent(app.period.name, () => <String, AppUsage>{})[app.name] =
          app;
    }
    return result;
  }

  bool _serverGroupNewer(List<AppUsage>? local, List<AppUsage> server) {
    if (local == null || local.isEmpty) {
      return server.isNotEmpty;
    }
    DateTime? localLatest;
    for (final AppUsage item in local) {
      localLatest = localLatest == null || item.updatedAt.isAfter(localLatest)
          ? item.updatedAt
          : localLatest;
    }
    DateTime? serverLatest;
    for (final AppUsage item in server) {
      serverLatest = serverLatest == null || item.updatedAt.isAfter(serverLatest)
          ? item.updatedAt
          : serverLatest;
    }
    return serverLatest!.isAfter(localLatest!);
  }
}

/// 同步触发原因（用于日志与调试）。
enum SyncReason { login, manual, dirtyFlush, connectivity }

final NotifierProvider<SyncController, SyncState> syncControllerProvider =
    NotifierProvider<SyncController, SyncState>(SyncController.new);
