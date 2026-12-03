import '../../../core/constants/period_range.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/battery_sample.dart';
import '../../../data/models/trend_point.dart';

/// 趋势序列：标签 + 流量（MB）+ 电量（%），供趋势图渲染。
class TrendSeries {
  const TrendSeries({
    required this.labels,
    required this.trafficMb,
    required this.batteryPercent,
    required this.estimated,
  });

  final List<String> labels;
  final List<double> trafficMb;
  final List<double> batteryPercent;

  /// true 表示流量趋势来自手动套餐折算（未授权 / 设备不支持）。
  final bool estimated;

  /// 供趋势卡直接消费的等长序列；空数据返回 null。
  TrendSeries? get validated {
    if (trafficMb.length < 2 ||
        labels.length != trafficMb.length ||
        batteryPercent.length != trafficMb.length) {
      return null;
    }
    return this;
  }
}

/// 趋势桶聚合与降采样等纯函数。
abstract final class TrendRules {
  /// 日视图：近 24 小时，按小时分桶，标签为整点 `H` 时。
  static const int dayBucketCount = 24;

  /// 周视图：近 7 天，按天分桶。
  static const int weekBucketCount = 7;

  /// 月视图：近 4 周（28 天），按周分桶。
  static const int monthBucketCount = 4;

  /// 自定义区间超过 31 天时按周聚合，否则按天。
  static const int customDailyThreshold = 31;

  /// 趋势采样保留窗口：电量采样最多保留 7 天。
  static const Duration batterySampleRetention = Duration(days: 7);

  /// 周期对应的趋势窗口起点（含）与分桶方式。
  static ({DateTime start, Duration bucket}) windowFor(
    PeriodRange range,
    DateTime now,
    DateTime? customStart,
  ) {
    switch (range) {
      case PeriodRange.day:
        final DateTime hourStart = DateTime(now.year, now.month, now.day, now.hour);
        return (
          start: hourStart.subtract(const Duration(hours: dayBucketCount - 1)),
          bucket: const Duration(hours: 1),
        );
      case PeriodRange.week:
        final DateTime dayStart = startOfDay(now);
        return (
          start: dayStart.subtract(const Duration(days: weekBucketCount - 1)),
          bucket: const Duration(days: 1),
        );
      case PeriodRange.month:
        final DateTime dayStart = startOfDay(now);
        return (
          start: dayStart.subtract(const Duration(days: monthBucketCount * 7 - 1)),
          bucket: const Duration(days: 7),
        );
      case PeriodRange.custom:
        final DateTime dayStart = startOfDay(customStart ?? now);
        final bool weekly = rangeDays(dayStart, startOfDay(now)) > customDailyThreshold;
        return (
          start: dayStart,
          bucket: weekly ? const Duration(days: 7) : const Duration(days: 1),
        );
    }
  }

  /// 周期对应的坐标轴标签样式。
  static String labelFor(PeriodRange range, DateTime bucketStart, DateTime now) {
    switch (range) {
      case PeriodRange.day:
        return '${bucketStart.hour}';
      case PeriodRange.week:
        const List<String> weekdays = <String>['一', '二', '三', '四', '五', '六', '日'];
        return '周${weekdays[bucketStart.weekday - 1]}';
      case PeriodRange.month:
        final int index = startOfDay(now).difference(bucketStart).inDays ~/ 7;
        return '第 ${monthBucketCount - index} 周';
      case PeriodRange.custom:
        return '${bucketStart.month}/${bucketStart.day}';
    }
  }

  /// 周期对应的趋势卡标题。
  static String titleFor(PeriodRange range, int customDays) {
    switch (range) {
      case PeriodRange.day:
        return '近 24 小时';
      case PeriodRange.week:
        return '近 7 日';
      case PeriodRange.month:
        return '近 4 周';
      case PeriodRange.custom:
        return '区间趋势（${customDays.clamp(1, 366)} 天）';
    }
  }

  /// 把原始流量桶（字节）聚合成固定 [bucketCount] 个展示桶（MB）。
  ///
  /// [buckets] 按 start 升序；每个展示桶覆盖 window 内等宽的
  /// `windowMs / bucketCount` 区间，原始桶按重叠时长加权折算。
  static List<double> aggregateTraffic({
    required List<({int startMs, int endMs, int bytes})> buckets,
    required int windowStartMs,
    required int windowEndMs,
    required int bucketCount,
  }) {
    final double windowMs =
        (windowEndMs - windowStartMs).clamp(1, 1 << 40).toDouble();
    final double bucketMs = windowMs / bucketCount;
    final List<double> result = List<double>.filled(bucketCount, 0);

    for (final ({int startMs, int endMs, int bytes}) raw in buckets) {
      final double spanMs =
          (raw.endMs - raw.startMs).clamp(1, 1 << 40).toDouble();
      final double mbPerMs = raw.bytes / 1048576 / spanMs;
      final int start = raw.startMs.clamp(windowStartMs, windowEndMs);
      final int end = raw.endMs.clamp(windowStartMs, windowEndMs);
      if (end <= start) {
        continue;
      }
      int cursor = start;
      while (cursor < end) {
        final int index =
            ((cursor - windowStartMs) / bucketMs).floor().clamp(0, bucketCount - 1);
        final double bucketEnd =
            windowStartMs + bucketMs * (index + 1);
        final double sliceEnd = end < bucketEnd ? end.toDouble() : bucketEnd;
        final double slice = sliceEnd - cursor;
        if (slice > 0) {
          result[index] += mbPerMs * slice;
        }
        cursor += slice.toInt();
        if (slice < 1) {
          break;
        }
      }
    }
    return result;
  }

  /// 电量采样按展示桶聚合：每桶取桶内最后一次采样，无采样沿用前一桶，全空为 0。
  static List<double> aggregateBattery({
    required List<BatterySample> samples,
    required DateTime windowStart,
    required DateTime windowEnd,
    required int bucketCount,
    required Duration bucket,
  }) {
    if (samples.isEmpty) {
      return List<double>.filled(bucketCount, 0);
    }
    final List<double> result = List<double>.filled(bucketCount, 0);
    final DateTime start = startOfDay(windowStart);
    int sampleIndex = 0;
    DateTime cursor = start;
    for (int i = 0; i < bucketCount; i++) {
      final DateTime bucketEnd = cursor.add(bucket);
      double? value;
      while (sampleIndex < samples.length &&
          samples[sampleIndex].sampledAt.isBefore(bucketEnd)) {
        final BatterySample sample = samples[sampleIndex];
        if (!sample.sampledAt.isBefore(cursor)) {
          value = sample.level.toDouble();
        }
        sampleIndex++;
      }
      result[i] = value ?? (i == 0 ? 0 : result[i - 1]);
      cursor = bucketEnd;
    }
    return result;
  }

  /// 生成展示桶的时间起点列表（供标签绘制）。
  static List<DateTime> bucketStarts(
    DateTime windowStart,
    Duration bucket,
    int count,
  ) {
    return List<DateTime>.generate(
      count,
      (int i) => windowStart.add(bucket * i),
      growable: false,
    );
  }

  /// 电量采样保留窗口过滤。
  static List<BatterySample> trimBatterySamples(
    List<BatterySample> samples,
    DateTime now,
  ) {
    final DateTime cutoff = now.subtract(batterySampleRetention);
    return samples
        .where((BatterySample sample) => sample.sampledAt.isAfter(cutoff))
        .toList(growable: false);
  }

  /// 把展示桶序列转成落库的 [TrendPoint] 列表。
  static List<TrendPoint> toTrendPoints({
    required PeriodRange period,
    required List<String> labels,
    required List<double> trafficMb,
    required List<double> batteryPercent,
    required List<DateTime> starts,
  }) {
    final DateTime now = DateTime.now();
    final List<TrendPoint> points = <TrendPoint>[];
    for (int i = 0; i < labels.length && i < trafficMb.length; i++) {
      points.add(
        TrendPoint(
          period: period,
          bucket: labels[i],
          trafficMb: trafficMb[i],
          batteryPercent: i < batteryPercent.length ? batteryPercent[i] : null,
          recordedAt: i < starts.length ? starts[i] : now,
        ),
      );
    }
    return points;
  }
}
