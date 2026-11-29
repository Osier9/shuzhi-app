import 'package:flutter_test/flutter_test.dart';
import 'package:resource_sentinel/core/constants/period_range.dart';
import 'package:resource_sentinel/data/models/period_plan.dart';
import 'package:resource_sentinel/features/dashboard/models/dashboard_view_data.dart';

PeriodPlan _plan({
  PeriodRange period = PeriodRange.month,
  double totalGb = 30,
  double usedGb = 12.4,
  bool demo = true,
}) {
  return PeriodPlan(
    period: period,
    carrier: '中国移动',
    totalGb: totalGb,
    usedGb: usedGb,
    todayGb: 0.42,
    updatedAt: DateTime(2026, 11, 29),
    demo: demo,
  );
}

void main() {
  group('流量展示数据', () {
    test('预设周期原样展示', () {
      final TrafficSummary summary =
          TrafficSummary.fromPlan(_plan(period: PeriodRange.week, totalGb: 10));
      expect(summary.totalGb, 10);
      expect(summary.usedGb, 12.4);
      expect(summary.todayGb, 0.42);
      expect(summary.demo, isTrue);
    });

    test('自定义区间按 30 天折算', () {
      final TrafficSummary full = TrafficSummary.fromPlan(
        _plan(),
        days: 30,
      );
      expect(full.totalGb, closeTo(30, 0.001));
      expect(full.usedGb, closeTo(12.4, 0.001));

      final TrafficSummary week = TrafficSummary.fromPlan(
        _plan(),
        days: 7,
      );
      expect(week.totalGb, closeTo(30 / 30 * 7, 0.001));
      expect(week.usedGb, closeTo(12.4 / 30 * 7, 0.001));
    });

    test('自定义天数限制在 1–366 天', () {
      expect(TrafficSummary.fromPlan(_plan(), days: 0).totalGb, closeTo(1, 0.001));
      expect(
        TrafficSummary.fromPlan(_plan(), days: 999).totalGb,
        closeTo(30 * 366 / 30, 0.001),
      );
    });

    test('未设置套餐返回空数据', () {
      expect(TrafficSummary.fromPlan(null), TrafficSummary.empty);
    });

    test('剩余流量不为负，进度封顶 100%', () {
      const TrafficSummary summary = TrafficSummary(
        carrier: '中国移动',
        totalGb: 1,
        usedGb: 1.5,
        todayGb: 0,
      );
      expect(summary.remainingGb, 0);
      expect(summary.ratio, 1);
    });
  });

  group('演示内容', () {
    test('趋势序列长度与标签一致', () {
      for (final PeriodRange range in PeriodRange.values) {
        final TrendSeriesData series = DashboardDemo.trendFor(range);
        expect(series.labels.length, series.trafficMb.length);
        expect(series.labels.length, series.batteryPercent.length);
      }
    });
  });
}
