import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/period_range.dart';
import '../../../core/theme/colors.dart';
import '../../../data/models/app_usage.dart';
import '../../../data/models/period_plan.dart';

/// 流量卡展示数据。自定义区间以“月”套餐为基准按天数折算。
class TrafficSummary {
  const TrafficSummary({
    required this.carrier,
    required this.totalGb,
    required this.usedGb,
    required this.todayGb,
    this.demo = false,
  });

  final String carrier;
  final double totalGb;
  final double usedGb;
  final double todayGb;
  final bool demo;

  static const TrafficSummary empty = TrafficSummary(
    carrier: '未设置',
    totalGb: 0,
    usedGb: 0,
    todayGb: 0,
  );

  factory TrafficSummary.fromPlan(PeriodPlan? plan, {int? days}) {
    if (plan == null) {
      return empty;
    }
    final int clampedDays =
        (days ?? AppConstants.daysPerMonth).clamp(1, AppConstants.maxCustomRangeDays);
    final double factor =
        days == null ? 1 : clampedDays / AppConstants.daysPerMonth;
    return TrafficSummary(
      carrier: plan.carrier,
      totalGb: plan.totalGb * factor,
      usedGb: plan.usedGb * factor,
      todayGb: plan.todayGb * factor,
      demo: plan.demo,
    );
  }

  double get remainingGb => (totalGb - usedGb).clamp(0, totalGb).toDouble();

  double get ratio => totalGb <= 0 ? 0 : (usedGb / totalGb).clamp(0.0, 1.0);
}

class AppUsageItemData {
  const AppUsageItemData({
    required this.name,
    required this.gb,
    required this.label,
    required this.color,
    this.hotspot = false,
  });

  final String name;
  final double gb;
  final String label;
  final Color color;
  final bool hotspot;

  factory AppUsageItemData.fromModel(AppUsage usage, {double factor = 1}) {
    return AppUsageItemData(
      name: usage.name,
      gb: usage.gb * factor,
      label: usage.label,
      color: Color(usage.colorValue),
      hotspot: usage.hotspot,
    );
  }
}

class TodoItemData {
  const TodoItemData({
    required this.title,
    required this.time,
    required this.done,
    this.remindEnabled = true,
  });

  final String title;
  final String time;
  final bool done;
  final bool remindEnabled;
}

class TrendSeriesData {
  const TrendSeriesData({
    required this.labels,
    required this.trafficMb,
    required this.batteryPercent,
  });

  final List<String> labels;
  final List<double> trafficMb;
  final List<double> batteryPercent;
}

class QuickEntryData {
  const QuickEntryData({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;
}

class QuickGroupData {
  const QuickGroupData({required this.title, required this.entries});

  final String title;
  final List<QuickEntryData> entries;
}

/// 尚未接入真实数据的演示内容：趋势（S7）、待办（S5）、快捷入口（S8）。
abstract final class DashboardDemo {
  static const List<TodoItemData> todos = <TodoItemData>[
    TodoItemData(title: '缴纳本月话费', time: '09:00', done: true),
    TodoItemData(title: '检查流量使用情况', time: '20:00', done: false),
  ];

  static const List<QuickGroupData> quickGroups = <QuickGroupData>[
    QuickGroupData(
      title: '常用入口',
      entries: <QuickEntryData>[
        QuickEntryData(
          label: '支付宝',
          icon: Icons.account_balance_wallet_outlined,
          color: AppColors.blue,
        ),
        QuickEntryData(
          label: '微信',
          icon: Icons.chat_bubble_outline_rounded,
          color: AppColors.green,
        ),
        QuickEntryData(
          label: '地图导航',
          icon: Icons.map_outlined,
          color: AppColors.cyan,
        ),
        QuickEntryData(
          label: '扫一扫',
          icon: Icons.qr_code_scanner_rounded,
          color: AppColors.cyan,
        ),
        QuickEntryData(
          label: '流量开关',
          icon: Icons.wifi_tethering_rounded,
          color: AppColors.amber,
        ),
        QuickEntryData(
          label: '省电设置',
          icon: Icons.battery_saver_rounded,
          color: AppColors.green,
        ),
        QuickEntryData(
          label: '日历',
          icon: Icons.calendar_month_rounded,
          color: AppColors.violet,
        ),
        QuickEntryData(
          label: '计算器',
          icon: Icons.calculate_outlined,
          color: AppColors.inkFaint,
        ),
      ],
    ),
    QuickGroupData(
      title: '运营商自查 / 充值',
      entries: <QuickEntryData>[
        QuickEntryData(
          label: '中国移动',
          icon: Icons.storefront_outlined,
          color: AppColors.blue,
        ),
        QuickEntryData(
          label: '中国联通',
          icon: Icons.storefront_outlined,
          color: AppColors.red,
        ),
        QuickEntryData(
          label: '中国电信',
          icon: Icons.storefront_outlined,
          color: AppColors.cyan,
        ),
        QuickEntryData(
          label: '话费充值',
          icon: Icons.payments_outlined,
          color: AppColors.amber,
        ),
      ],
    ),
    QuickGroupData(
      title: '功能',
      entries: <QuickEntryData>[
        QuickEntryData(
          label: '记录事件',
          icon: Icons.add_rounded,
          color: AppColors.cyan,
        ),
        QuickEntryData(
          label: '刷新',
          icon: Icons.refresh_rounded,
          color: AppColors.violet,
        ),
        QuickEntryData(
          label: '编辑套餐',
          icon: Icons.edit_outlined,
          color: AppColors.amber,
        ),
        QuickEntryData(
          label: '设置',
          icon: Icons.settings_outlined,
          color: AppColors.inkFaint,
        ),
      ],
    ),
  ];

  static TrendSeriesData trendFor(PeriodRange range) {
    switch (range) {
      case PeriodRange.day:
        return const TrendSeriesData(
          labels: <String>['0', '4', '8', '12', '16', '20', '23'],
          trafficMb: <double>[12, 8, 40, 180, 320, 260, 60],
          batteryPercent: <double>[88, 86, 83, 79, 74, 70, 68],
        );
      case PeriodRange.week:
      case PeriodRange.custom:
        return const TrendSeriesData(
          labels: <String>['一', '二', '三', '四', '五', '六', '日'],
          trafficMb: <double>[320, 480, 210, 560, 390, 720, 430],
          batteryPercent: <double>[86, 82, 80, 76, 72, 69, 66],
        );
      case PeriodRange.month:
        return const TrendSeriesData(
          labels: <String>['1周', '2周', '3周', '4周'],
          trafficMb: <double>[2100, 3400, 2800, 3900],
          batteryPercent: <double>[84, 77, 71, 66],
        );
    }
  }
}
