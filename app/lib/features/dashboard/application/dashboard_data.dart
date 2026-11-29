import '../../../core/constants/app_constants.dart';
import '../../../core/constants/period_range.dart';
import '../../../data/models/app_usage.dart';
import '../../../data/models/period_plan.dart';
import '../../../data/models/period_selection.dart';
import '../models/dashboard_view_data.dart';

/// 明细页应用列表 + 是否为演示数据。
class AppUsageListData {
  const AppUsageListData({required this.items, required this.demo});

  final List<AppUsageItemData> items;
  final bool demo;

  static const AppUsageListData empty =
      AppUsageListData(items: <AppUsageItemData>[], demo: false);
}

/// 大屏所需的本地数据快照。
class DashboardData {
  const DashboardData({required this.plans, required this.apps});

  final Map<PeriodRange, PeriodPlan> plans;
  final Map<PeriodRange, List<AppUsage>> apps;

  TrafficSummary summaryFor(PeriodSelection selection) {
    if (selection.range == PeriodRange.custom) {
      return TrafficSummary.fromPlan(
        plans[PeriodRange.month],
        days: selection.days,
      );
    }
    return TrafficSummary.fromPlan(plans[selection.range]);
  }

  AppUsageListData appsFor(PeriodSelection selection) {
    if (selection.range == PeriodRange.custom) {
      final List<AppUsage> monthApps =
          apps[PeriodRange.month] ?? const <AppUsage>[];
      final double factor =
          selection.days / AppConstants.daysPerMonth;
      return AppUsageListData(
        items: monthApps
            .map((AppUsage item) =>
                AppUsageItemData.fromModel(item, factor: factor))
            .toList(growable: false),
        demo: monthApps.any((AppUsage item) => item.demo),
      );
    }
    final List<AppUsage> list = apps[selection.range] ?? const <AppUsage>[];
    return AppUsageListData(
      items: list
          .map((AppUsage item) => AppUsageItemData.fromModel(item))
          .toList(growable: false),
      demo: list.any((AppUsage item) => item.demo),
    );
  }

  DashboardData withPlan(PeriodPlan plan) {
    return DashboardData(
      plans: <PeriodRange, PeriodPlan>{...plans, plan.period: plan},
      apps: apps,
    );
  }
}
