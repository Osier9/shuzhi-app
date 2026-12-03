import 'package:flutter_test/flutter_test.dart';
import 'package:resource_sentinel/core/constants/period_range.dart';
import 'package:resource_sentinel/data/models/battery_sample.dart';
import 'package:resource_sentinel/features/dashboard/application/trend_rules.dart';

void main() {
  group('TrendRules.windowFor', () {
    test('日视图：近 24 小时按小时分桶', () {
      final DateTime now = DateTime(2026, 12, 3, 15, 30);
      final (:DateTime start, :Duration bucket) =
          TrendRules.windowFor(PeriodRange.day, now, null);
      expect(start, DateTime(2026, 12, 2, 16));
      expect(bucket, const Duration(hours: 1));
    });

    test('周视图：近 7 天按天分桶', () {
      final DateTime now = DateTime(2026, 12, 3, 10);
      final (:DateTime start, :Duration bucket) =
          TrendRules.windowFor(PeriodRange.week, now, null);
      expect(start, DateTime(2026, 11, 27));
      expect(bucket, const Duration(days: 1));
    });

    test('月视图：近 4 周按周分桶', () {
      final DateTime now = DateTime(2026, 12, 3, 10);
      final (:DateTime start, :Duration bucket) =
          TrendRules.windowFor(PeriodRange.month, now, null);
      expect(start, DateTime(2026, 11, 6));
      expect(bucket, const Duration(days: 7));
    });

    test('自定义 ≤31 天按天分桶', () {
      final DateTime now = DateTime(2026, 12, 3, 10);
      final (:DateTime start, :Duration bucket) = TrendRules.windowFor(
        PeriodRange.custom,
        now,
        DateTime(2026, 12, 1),
      );
      expect(start, DateTime(2026, 12, 1));
      expect(bucket, const Duration(days: 1));
    });

    test('自定义 >31 天按周分桶', () {
      final DateTime now = DateTime(2026, 12, 3, 10);
      final (:DateTime start, :Duration bucket) = TrendRules.windowFor(
        PeriodRange.custom,
        now,
        DateTime(2026, 10, 1),
      );
      expect(start, DateTime(2026, 10, 1));
      expect(bucket, const Duration(days: 7));
    });
  });

  group('TrendRules.aggregateTraffic', () {
    test('原始桶与展示桶一一对应时直接汇总', () {
      final List<double> result = TrendRules.aggregateTraffic(
        buckets: <({int startMs, int endMs, int bytes})>[
          (startMs: 0, endMs: 1000, bytes: 1048576), // 1 MB
          (startMs: 1000, endMs: 2000, bytes: 2 * 1048576), // 2 MB
        ],
        windowStartMs: 0,
        windowEndMs: 2000,
        bucketCount: 2,
      );
      expect(result[0], closeTo(1, 0.001));
      expect(result[1], closeTo(2, 0.001));
    });

    test('原始桶跨越展示桶时按重叠时长加权', () {
      // 一个 2 MB 均匀分布在 0–2000ms 的桶，落到 2 个展示桶各 1 MB。
      final List<double> result = TrendRules.aggregateTraffic(
        buckets: <({int startMs, int endMs, int bytes})>[
          (startMs: 0, endMs: 2000, bytes: 2 * 1048576),
        ],
        windowStartMs: 0,
        windowEndMs: 2000,
        bucketCount: 2,
      );
      expect(result[0], closeTo(1, 0.01));
      expect(result[1], closeTo(1, 0.01));
    });

    test('窗口外的字节被裁剪', () {
      final List<double> result = TrendRules.aggregateTraffic(
        buckets: <({int startMs, int endMs, int bytes})>[
          (startMs: -1000, endMs: 1000, bytes: 2 * 1048576), // 窗口内只占一半
        ],
        windowStartMs: 0,
        windowEndMs: 1000,
        bucketCount: 1,
      );
      expect(result[0], closeTo(1, 0.01));
    });

    test('空桶序列返回全 0', () {
      final List<double> result = TrendRules.aggregateTraffic(
        buckets: const <({int startMs, int endMs, int bytes})>[],
        windowStartMs: 0,
        windowEndMs: 1000,
        bucketCount: 4,
      );
      expect(result, <double>[0, 0, 0, 0]);
    });

    test('汇总不丢字节：任意分桶总量等于输入总量', () {
      final List<double> result = TrendRules.aggregateTraffic(
        buckets: <({int startMs, int endMs, int bytes})>[
          (startMs: 500, endMs: 1700, bytes: 3 * 1048576),
        ],
        windowStartMs: 0,
        windowEndMs: 3000,
        bucketCount: 3,
      );
      final double sum = result.fold<double>(0, (double a, double b) => a + b);
      // 窗口 0–3000，桶覆盖 500–1700，被裁剪到窗口内的部分全部计入。
      expect(sum, closeTo(3, 0.01));
    });
  });

  group('TrendRules.aggregateBattery', () {
    BatterySample sample(int level, DateTime at) =>
        BatterySample(level: level, charging: false, sampledAt: at);

    test('无采样返回全 0', () {
      final List<double> result = TrendRules.aggregateBattery(
        samples: const <BatterySample>[],
        windowStart: DateTime(2026, 12, 3),
        windowEnd: DateTime(2026, 12, 4),
        bucketCount: 4,
        bucket: const Duration(hours: 6),
      );
      expect(result, <double>[0, 0, 0, 0]);
    });

    test('每桶取桶内最后一次采样', () {
      final List<double> result = TrendRules.aggregateBattery(
        samples: <BatterySample>[
          sample(80, DateTime(2026, 12, 3, 1)),
          sample(75, DateTime(2026, 12, 3, 5)),
          sample(70, DateTime(2026, 12, 3, 7)),
          sample(65, DateTime(2026, 12, 3, 13)),
        ],
        windowStart: DateTime(2026, 12, 3),
        windowEnd: DateTime(2026, 12, 4),
        bucketCount: 4,
        bucket: const Duration(hours: 6),
      );
      // 桶 0: 0–6 时 → 最后 75；桶 1: 6–12 时 → 70；桶 2: 12–18 → 65；桶 3: 沿用 65。
      expect(result, <double>[75, 70, 65, 65]);
    });

    test('窗口前的采样不参与', () {
      final List<double> result = TrendRules.aggregateBattery(
        samples: <BatterySample>[
          sample(90, DateTime(2026, 12, 2, 20)),
          sample(50, DateTime(2026, 12, 3, 2)),
        ],
        windowStart: DateTime(2026, 12, 3),
        windowEnd: DateTime(2026, 12, 4),
        bucketCount: 2,
        bucket: const Duration(hours: 12),
      );
      expect(result, <double>[50, 50]);
    });
  });

  group('TrendRules 标签与标题', () {
    test('日视图标签为小时数', () {
      expect(
        TrendRules.labelFor(PeriodRange.day, DateTime(2026, 12, 3, 8), DateTime(2026, 12, 3, 15)),
        '8',
      );
    });

    test('周视图标签为周几', () {
      // 2026-12-03 是周四。
      expect(
        TrendRules.labelFor(PeriodRange.week, DateTime(2026, 12, 3), DateTime(2026, 12, 3)),
        '周四',
      );
    });

    test('月视图标签为第 N 周', () {
      // now=12-03，窗口起点 11-06 → 差 27 天 → 27 ~/ 7 = 3 → 第 4-3=第 1 周。
      final String label = TrendRules.labelFor(
        PeriodRange.month,
        DateTime(2026, 11, 6),
        DateTime(2026, 12, 3),
      );
      expect(label, '第 1 周');
      // 当前周（起点与 now 同周）→ 第 4 周。
      final String current = TrendRules.labelFor(
        PeriodRange.month,
        DateTime(2026, 11, 27),
        DateTime(2026, 12, 3),
      );
      expect(current, '第 4 周');
    });

    test('自定义标题带天数', () {
      expect(
        TrendRules.titleFor(PeriodRange.custom, 15),
        '区间趋势（15 天）',
      );
    });

    test('预设周期标题', () {
      expect(TrendRules.titleFor(PeriodRange.day, 0), '近 24 小时');
      expect(TrendRules.titleFor(PeriodRange.week, 0), '近 7 日');
      expect(TrendRules.titleFor(PeriodRange.month, 0), '近 4 周');
    });
  });

  group('TrendRules.trimBatterySamples', () {
    test('过滤 7 天前的采样', () {
      final DateTime now = DateTime(2026, 12, 3, 12);
      final List<BatterySample> result = TrendRules.trimBatterySamples(
        <BatterySample>[
          BatterySample(level: 90, charging: false, sampledAt: now.subtract(const Duration(days: 8))),
          BatterySample(level: 80, charging: false, sampledAt: now.subtract(const Duration(days: 6))),
          BatterySample(level: 70, charging: false, sampledAt: now),
        ],
        now,
      );
      expect(result.length, 2);
      expect(result.first.level, 80);
    });
  });

  group('TrendRules.toTrendPoints', () {
    test('生成等长点位并保留标签', () {
      final List<DateTime> starts = <DateTime>[
        DateTime(2026, 12, 3),
        DateTime(2026, 12, 4),
      ];
      final points = TrendRules.toTrendPoints(
        period: PeriodRange.week,
        labels: const <String>['周三', '周四'],
        trafficMb: const <double>[10, 20],
        batteryPercent: const <double>[80, 75],
        starts: starts,
      );
      expect(points.length, 2);
      expect(points[0].bucket, '周三');
      expect(points[0].trafficMb, 10);
      expect(points[0].batteryPercent, 80);
      expect(points[1].recordedAt, DateTime(2026, 12, 4));
    });
  });
}
