import 'package:flutter_test/flutter_test.dart';
import 'package:resource_sentinel/core/constants/period_range.dart';
import 'package:resource_sentinel/data/models/app_usage.dart';
import 'package:resource_sentinel/data/models/period_plan.dart';
import 'package:resource_sentinel/data/models/period_selection.dart';
import 'package:resource_sentinel/features/dashboard/application/dashboard_data.dart';

PeriodPlan _plan(PeriodRange period, double totalGb, double usedGb) {
  return PeriodPlan(
    period: period,
    carrier: '中国移动',
    totalGb: totalGb,
    usedGb: usedGb,
    todayGb: 0,
    updatedAt: DateTime(2026, 11, 29),
    demo: true,
  );
}

AppUsage _app({
  required PeriodRange period,
  required String name,
  required double gb,
  bool demo = true,
}) {
  return AppUsage(
    period: period,
    name: name,
    gb: gb,
    label: name.substring(0, 1),
    colorValue: 0xFFEF4444,
    updatedAt: DateTime(2026, 11, 29),
    demo: demo,
  );
}

void main() {
  final DashboardData data = DashboardData(
    plans: <PeriodRange, PeriodPlan>{
      PeriodRange.day: _plan(PeriodRange.day, 2, 0.62),
      PeriodRange.week: _plan(PeriodRange.week, 10, 4.2),
      PeriodRange.month: _plan(PeriodRange.month, 30, 12.4),
    },
    apps: <PeriodRange, List<AppUsage>>{
      PeriodRange.day: <AppUsage>[
        _app(period: PeriodRange.day, name: '抖音', gb: 0.23),
      ],
      PeriodRange.week: <AppUsage>[
        _app(period: PeriodRange.week, name: '抖音', gb: 1.56),
      ],
      PeriodRange.month: <AppUsage>[
        _app(period: PeriodRange.month, name: '抖音', gb: 4.6),
        _app(period: PeriodRange.month, name: '微信', gb: 2.1),
      ],
    },
  );

  group('DashboardData', () {
    test('日/周/月分别取各自套餐', () {
      expect(
        data
            .summaryFor(const PeriodSelection(range: PeriodRange.day))
            .totalGb,
        2,
      );
      expect(
        data
            .summaryFor(const PeriodSelection(range: PeriodRange.week))
            .totalGb,
        10,
      );
      expect(
        data
            .summaryFor(const PeriodSelection(range: PeriodRange.month))
            .totalGb,
        30,
      );
    });

    test('自定义区间以月套餐按 7/30 折算', () {
      final PeriodSelection selection = PeriodSelection(
        range: PeriodRange.custom,
        from: DateTime(2026, 11, 23),
        to: DateTime(2026, 11, 29),
      );
      expect(selection.days, 7);

      final summary = data.summaryFor(selection);
      expect(summary.totalGb, closeTo(7, 0.001));
      expect(summary.usedGb, closeTo(12.4 / 30 * 7, 0.001));
      expect(summary.demo, isTrue);
    });

    test('自定义区间应用明细按月数据折算', () {
      final PeriodSelection selection = PeriodSelection(
        range: PeriodRange.custom,
        from: DateTime(2026, 11, 23),
        to: DateTime(2026, 11, 29),
      );

      final AppUsageListData apps = data.appsFor(selection);
      expect(apps.items.length, 2);
      expect(apps.items.first.name, '抖音');
      expect(apps.items.first.gb, closeTo(4.6 * 7 / 30, 0.0001));
      expect(apps.demo, isTrue);
    });

    test('保存套餐后仅替换对应周期', () {
      final DashboardData updated = data.withPlan(
        _plan(PeriodRange.month, 50, 20).copyWith(demo: false),
      );

      expect(updated.plans[PeriodRange.month]!.totalGb, 50);
      expect(updated.plans[PeriodRange.month]!.demo, isFalse);
      expect(updated.plans[PeriodRange.day]!.totalGb, 2);
      expect(identical(updated.apps, data.apps), isTrue);
    });

    test('明细周期独立取数', () {
      expect(
        data
            .appsFor(const PeriodSelection(range: PeriodRange.day))
            .items
            .single
            .gb,
        0.23,
      );
      expect(
        data
            .appsFor(const PeriodSelection(range: PeriodRange.week))
            .items
            .single
            .gb,
        1.56,
      );
    });
  });
}
