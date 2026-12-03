import 'package:sqflite/sqflite.dart';

import '../../core/constants/period_range.dart';
import '../models/app_usage.dart';
import '../models/period_plan.dart';

/// 示例数据统一使用的固定过去时间戳：保证任何真实数据
/// （用户保存或服务端同步来的）在 LWW 合并中都能胜出。
final DateTime kDemoSeedTime = DateTime.utc(2020, 1, 1);

/// 首次启动写入的演示数据：`demo=1` 且 `dirty=0`。
///
/// 界面会标注“示例”，用户保存套餐后该周期自动转为真实数据；
/// 演示数据不参与告警，也不会在 S9 首次同步时上传。
Future<void> seedDemoData(Database db) async {
  final DateTime now = kDemoSeedTime;

  final List<PeriodPlan> plans = <PeriodPlan>[
    PeriodPlan(
      period: PeriodRange.day,
      carrier: '中国移动',
      totalGb: 2,
      usedGb: 0.62,
      todayGb: 0.62,
      updatedAt: now,
      demo: true,
      dirty: false,
    ),
    PeriodPlan(
      period: PeriodRange.week,
      carrier: '中国移动',
      totalGb: 10,
      usedGb: 4.2,
      todayGb: 0.68,
      updatedAt: now,
      demo: true,
      dirty: false,
    ),
    PeriodPlan(
      period: PeriodRange.month,
      carrier: '中国移动',
      totalGb: 30,
      usedGb: 12.4,
      todayGb: 0.42,
      updatedAt: now,
      demo: true,
      dirty: false,
    ),
  ];
  for (final PeriodPlan plan in plans) {
    await db.insert('period_plans', plan.toMap());
  }

  const List<({String name, double gb, String label, int color, bool hotspot})>
      monthApps = <({String name, double gb, String label, int color, bool hotspot})>[
    (name: '抖音', gb: 4.6, label: '抖', color: 0xFFEF4444, hotspot: false),
    (name: '微信', gb: 2.1, label: '微', color: 0xFF34D399, hotspot: false),
    (name: '哔哩哔哩', gb: 1.9, label: 'B', color: 0xFF22D3EE, hotspot: false),
    (name: '个人热点', gb: 1.4, label: '热', color: 0xFFFBBF24, hotspot: true),
    (name: '地图导航', gb: 0.8, label: '图', color: 0xFFA78BFA, hotspot: false),
    (name: '其他应用', gb: 1.6, label: '其', color: 0xFF5B6C8A, hotspot: false),
  ];

  const Map<PeriodRange, double> factors = <PeriodRange, double>{
    PeriodRange.day: 0.05,
    PeriodRange.week: 0.34,
    PeriodRange.month: 1,
  };

  for (final MapEntry<PeriodRange, double> entry in factors.entries) {
    for (int i = 0; i < monthApps.length; i++) {
      final ({String name, double gb, String label, int color, bool hotspot})
          app = monthApps[i];
      await db.insert(
        'app_usages',
        AppUsage(
          period: entry.key,
          name: app.name,
          gb: app.gb * entry.value,
          label: app.label,
          colorValue: app.color,
          hotspot: app.hotspot,
          sort: i,
          updatedAt: now,
          demo: true,
          dirty: false,
        ).toMap(),
      );
    }
  }
}
