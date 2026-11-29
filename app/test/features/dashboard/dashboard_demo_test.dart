import 'package:flutter_test/flutter_test.dart';
import 'package:resource_sentinel/core/constants/period_range.dart';
import 'package:resource_sentinel/features/dashboard/models/dashboard_view_data.dart';

void main() {
  group('流量演示数据', () {
    test('日/周/月各自独立', () {
      expect(
        DashboardDemo.trafficFor(PeriodRange.day, null, null).totalGb,
        2,
      );
      expect(
        DashboardDemo.trafficFor(PeriodRange.week, null, null).totalGb,
        10,
      );
      expect(
        DashboardDemo.trafficFor(PeriodRange.month, null, null).totalGb,
        30,
      );
    });

    test('自定义区间按 30 天折算', () {
      final DateTime to = DateTime(2026, 11, 29);
      final DateTime from30 = DateTime(2026, 10, 31);
      final TrafficSummary full =
          DashboardDemo.trafficFor(PeriodRange.custom, from30, to);
      expect(full.totalGb, closeTo(30, 0.001));
      expect(full.usedGb, closeTo(12.4, 0.001));

      final TrafficSummary week = DashboardDemo.trafficFor(
        PeriodRange.custom,
        DateTime(2026, 11, 23),
        to,
      );
      expect(week.totalGb, closeTo(30 / 30 * 7, 0.001));
      expect(week.usedGb, closeTo(12.4 / 30 * 7, 0.001));
    });

    test('剩余流量不为负', () {
      const TrafficSummary summary = TrafficSummary(
        carrier: '中国移动',
        totalGb: 1,
        usedGb: 1.5,
        todayGb: 0,
      );
      expect(summary.remainingGb, 0);
      expect(summary.ratio, 1);
    });

    test('应用明细随周期缩放', () {
      final List<AppUsageItemData> day =
          DashboardDemo.appsFor(PeriodRange.day, null, null);
      final List<AppUsageItemData> month =
          DashboardDemo.appsFor(PeriodRange.month, null, null);
      expect(day.first.gb, closeTo(month.first.gb * 0.05, 0.0001));
      expect(day.length, month.length);
    });

    test('趋势序列长度与标签一致', () {
      for (final PeriodRange range in PeriodRange.values) {
        final TrendSeriesData series = DashboardDemo.trendFor(range);
        expect(series.labels.length, series.trafficMb.length);
        expect(series.labels.length, series.batteryPercent.length);
      }
    });
  });
}
