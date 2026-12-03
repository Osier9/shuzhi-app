import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/constants/period_range.dart';
import '../../../data/local/app_database.dart';
import '../../../data/local/demo_seed.dart';
import '../../../data/models/app_usage.dart';
import '../../../data/models/period_plan.dart';
import '../../../data/models/user_settings.dart';
import '../../../data/repositories/app_usage_repository.dart';
import '../../../data/repositories/period_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/sync/sync_controller.dart';
import 'dashboard_data.dart';

/// 大屏本地数据：日/周/月套餐与应用明细，从 sqflite 加载。
final AsyncNotifierProvider<DashboardDataController, DashboardData>
    dashboardDataProvider =
    AsyncNotifierProvider<DashboardDataController, DashboardData>(
  DashboardDataController.new,
);

class DashboardDataController extends AsyncNotifier<DashboardData> {
  @override
  Future<DashboardData> build() async {
    final PeriodRepository periods = ref.watch(periodRepositoryProvider);
    final AppUsageRepository apps = ref.watch(appUsageRepositoryProvider);
    final Map<PeriodRange, PeriodPlan> plans = await periods.getAll();
    final Map<PeriodRange, List<AppUsage>> grouped = await apps.getAllGrouped();
    return DashboardData(plans: plans, apps: grouped);
  }

  /// 保存“月”套餐（自定义区间编辑也作用于月套餐）。
  Future<void> savePlan(PeriodPlan plan) async {
    final PeriodPlan saved = plan.copyWith(
      updatedAt: DateTime.now(),
      demo: false,
      dirty: true,
    );
    await ref.read(periodRepositoryProvider).save(saved);
    ref.read(syncControllerProvider.notifier).markDirty();
    final DashboardData? current = state.value;
    if (current != null) {
      state = AsyncData(current.withPlan(saved));
    }
  }

  /// 重置全部业务数据（保留登录态与设备本地状态）：
  /// 清空套餐、应用明细、事件、自定义入口、趋势/电量采样，
  /// 恢复默认设置，并重新写入演示数据。
  Future<void> resetAllData() async {
    final AppDatabase appDatabase = ref.read(appDatabaseProvider);
    final Database db = await appDatabase.database;
    await db.transaction((Transaction txn) async {
      await txn.delete('period_plans');
      await txn.delete('app_usages');
      await txn.delete('events');
      await txn.delete('custom_sites');
      await txn.delete('trend_points');
      await txn.delete('battery_samples');
      await txn.delete('sync_meta');
    });
    // 恢复默认设置（覆盖现有行）。
    await ref
        .read(settingsRepositoryProvider)
        .save(UserSettings.defaults());
    // 重新写入演示数据（与首次启动一致）。
    await seedDemoData(db);
    // 重新加载数据。
    state = const AsyncLoading<DashboardData>();
    state = await AsyncValue.guard(() async {
      final PeriodRepository periods = ref.read(periodRepositoryProvider);
      final AppUsageRepository apps = ref.read(appUsageRepositoryProvider);
      final Map<PeriodRange, PeriodPlan> plans = await periods.getAll();
      final Map<PeriodRange, List<AppUsage>> grouped = await apps.getAllGrouped();
      return DashboardData(plans: plans, apps: grouped);
    });
  }
}
