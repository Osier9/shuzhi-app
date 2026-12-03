import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/period_range.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/battery_sample.dart';
import '../../../data/models/period_plan.dart';
import '../../../data/models/period_selection.dart';
import '../../../data/remote/traffic_stats_channel.dart';
import '../../../data/repositories/battery_sample_repository.dart';
import '../../../data/repositories/period_repository.dart';
import '../../../data/repositories/trend_repository.dart';
import 'period_controllers.dart';
import 'trend_rules.dart';

/// 明细页趋势状态：真实统计或估算回退。
class TrendState {
  const TrendState({
    this.series,
    this.title = '',
    this.loading = true,
    this.estimated = false,
    this.usageAccessGranted = false,
  });

  final TrendSeries? series;
  final String title;
  final bool loading;

  /// true：流量按套餐折算估算（未授权 / 设备不支持 / 查询失败），界面标注“估算”。
  final bool estimated;

  /// “使用情况访问”权限是否已授予（仅 Android 有意义）。
  final bool usageAccessGranted;

  /// 供趋势卡消费；数据不足时为 null（卡片显示空态）。
  TrendSeries? get validated => series?.validated;
}

/// 明细页趋势控制器：按 `detailPeriodProvider` 的周期加载趋势。
///
/// 流量：Android 上尝试 `NetworkStatsManager` 真实统计（需“使用情况访问”
/// 权限），未授权或不支持时回退为按“月”套餐折算并标注“估算”。
/// 电量：读本地 `battery_samples`（由电量控制器采样落库），按周期分桶；
/// 无采样时电量线为平线。
class TrendController extends AsyncNotifier<TrendState> {
  @override
  Future<TrendState> build() async {
    final PeriodSelection selection = ref.watch(detailPeriodProvider);
    // 电量采样落库后版本号变化，趋势随之刷新。
    ref.watch(batterySamplesVersionProvider);
    return _compute(selection);
  }

  Future<TrendState> _compute(PeriodSelection selection) async {
    final DateTime now = DateTime.now();
    final PeriodRange range = selection.range;
    // 自定义区间以所选起止为准；预设周期以当前时刻为窗口终点。
    final bool isCustom = range == PeriodRange.custom;
    final DateTime windowEnd =
        isCustom ? startOfDay(selection.end).add(const Duration(days: 1)) : now;
    final DateTime customStart = isCustom ? selection.start : selection.start;
    final (:DateTime start, :Duration bucket) =
        TrendRules.windowFor(range, windowEnd, customStart);
    final int count = _bucketCount(range, start, windowEnd);
    final List<DateTime> starts = TrendRules.bucketStarts(start, bucket, count);
    final List<String> labels = starts
        .map((DateTime value) => TrendRules.labelFor(range, value, windowEnd))
        .toList(growable: false);
    final String title = TrendRules.titleFor(range, selection.days);

    // 电量趋势：本地采样分桶。
    final List<double> battery = await _batterySeries(
      start: start,
      bucket: bucket,
      count: count,
      now: windowEnd,
    );

    // 流量趋势：真实统计优先，失败回退估算。
    // 自定义区间的“未来”时段（终点晚于现在）无真实数据可查，走估算。
    final TrafficStatsChannel channel = ref.read(trafficStatsChannelProvider);
    final bool canQuery = !isCustom && await channel.hasUsageAccess();
    List<double>? traffic;
    if (canQuery) {
      traffic = await _queryTraffic(channel, start, windowEnd, bucket, count);
    }
    final bool estimated = traffic == null;
    traffic ??= await _estimateTraffic(range, selection, count);

    // 真实统计成功时落库缓存（失败不影响展示）。
    if (!estimated) {
      unawaited(_persist(range, labels, traffic, battery, starts));
    }

    return TrendState(
      series: TrendSeries(
        labels: labels,
        trafficMb: traffic,
        batteryPercent: battery,
        estimated: estimated,
      ),
      title: title,
      loading: false,
      estimated: estimated,
      usageAccessGranted: canQuery,
    );
  }

  Future<List<double>?> _queryTraffic(
    TrafficStatsChannel channel,
    DateTime start,
    DateTime end,
    Duration bucket,
    int count,
  ) async {
    try {
      final List<TrafficBucket> raw =
          await channel.queryMobileTraffic(start, end, bucket);
      return TrendRules.aggregateTraffic(
        buckets: raw
            .map(
              (TrafficBucket item) => (
                startMs: item.startMs,
                endMs: item.endMs,
                bytes: item.bytes,
              ),
            )
            .toList(growable: false),
        windowStartMs: start.millisecondsSinceEpoch,
        windowEndMs: end.millisecondsSinceEpoch,
        bucketCount: count,
      );
    } on Object {
      // 权限被拒 / 设备不支持 / 查询异常：回退估算。
      return null;
    }
  }

  /// 估算流量：以“月”套餐已用为基准按天数折算，均摊到各展示桶并保留
  /// 平滑钟形形态（手动录入的套餐无法给出真实日内分布）。
  Future<List<double>> _estimateTraffic(
    PeriodRange range,
    PeriodSelection selection,
    int count,
  ) async {
    final double factor;
    switch (range) {
      case PeriodRange.day:
        factor = 1 / AppConstants.daysPerMonth;
      case PeriodRange.week:
        factor = 7 / AppConstants.daysPerMonth;
      case PeriodRange.month:
        factor = 1;
      case PeriodRange.custom:
        factor = selection.days / AppConstants.daysPerMonth;
    }

    double monthUsedMb = 0;
    try {
      final PeriodPlan? plan =
          await ref.read(periodRepositoryProvider).get(PeriodRange.month);
      monthUsedMb = (plan?.usedGb ?? 0) * 1024;
    } on Object {
      // 本地库不可用时按 0 估算。
    }

    final List<double> shape = _bellShape(count);
    final double shapeSum = shape.fold<double>(0, (double a, double b) => a + b);
    final double totalMb = monthUsedMb * factor;
    return shape
        .map((double value) => shapeSum <= 0 ? 0.0 : totalMb * value / shapeSum)
        .toList(growable: false);
  }

  /// 平滑钟形分布：中段高、两端低。
  static List<double> _bellShape(int count) {
    if (count <= 0) {
      return const <double>[];
    }
    return List<double>.generate(count, (int i) {
      final double x = count == 1 ? 0.5 : i / (count - 1);
      final double sine = math.sin(math.pi * x);
      return 0.35 + 0.65 * sine * sine;
    }, growable: false);
  }

  Future<List<double>> _batterySeries({
    required DateTime start,
    required Duration bucket,
    required int count,
    required DateTime now,
  }) async {
    try {
      final BatterySampleRepository repository =
          ref.read(batterySampleRepositoryProvider);
      final List<BatterySample> samples =
          TrendRules.trimBatterySamples(await repository.listAll(), now);
      return TrendRules.aggregateBattery(
        samples: samples,
        windowStart: start,
        windowEnd: now,
        bucketCount: count,
        bucket: bucket,
      );
    } on Object {
      // 本地库不可用：电量线为平线。
      return List<double>.filled(count, 0);
    }
  }

  int _bucketCount(PeriodRange range, DateTime start, DateTime windowEnd) {
    switch (range) {
      case PeriodRange.day:
        return TrendRules.dayBucketCount;
      case PeriodRange.week:
        return TrendRules.weekBucketCount;
      case PeriodRange.month:
        return TrendRules.monthBucketCount;
      case PeriodRange.custom:
        // windowEnd 已含当天（end+1 天 0 点），天数 = 起止差。
        final int days =
            startOfDay(windowEnd).difference(startOfDay(start)).inDays;
        // ≤31 天按天分桶（每桶 1 天）；>31 天按周分桶，桶数 = ceil(days / 7)。
        final bool weekly = days > TrendRules.customDailyThreshold;
        return weekly ? (days / 7).ceil().clamp(1, 53) : days.clamp(1, 366);
    }
  }

  Future<void> _persist(
    PeriodRange range,
    List<String> labels,
    List<double> traffic,
    List<double> battery,
    List<DateTime> starts,
  ) async {
    try {
      await ref.read(trendRepositoryProvider).replaceFor(
            range,
            TrendRules.toTrendPoints(
              period: range,
              labels: labels,
              trafficMb: traffic,
              batteryPercent: battery,
              starts: starts,
            ),
          );
    } on Object {
      // 落库失败不影响展示。
    }
  }
}

final AsyncNotifierProvider<TrendController, TrendState> trendProvider =
    AsyncNotifierProvider<TrendController, TrendState>(TrendController.new);
