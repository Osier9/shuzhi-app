import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/period_range.dart';
import '../../../data/models/app_usage.dart';
import '../../../data/models/period_plan.dart';
import '../../../data/repositories/app_usage_repository.dart';
import '../../../data/repositories/period_repository.dart';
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
    final DashboardData? current = state.value;
    if (current != null) {
      state = AsyncData(current.withPlan(saved));
    }
  }
}
