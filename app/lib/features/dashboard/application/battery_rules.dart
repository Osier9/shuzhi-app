import '../../../data/models/battery_sample.dart';

/// 电量展示信息。`demo` 表示插件不可用时的示例数据，界面必须标注。
class BatteryInfo {
  const BatteryInfo({
    required this.level,
    required this.charging,
    required this.full,
    this.demo = false,
    this.remainingMinutes,
  });

  final int level;
  final bool charging;

  /// 充电已满（charging 为 false 时也用于区分“已充满”文案）。
  final bool full;
  final bool demo;

  /// 预估剩余可用分钟数；采样不足为 null（界面显示 `--`）。
  final int? remainingMinutes;
}

/// 电量颜色/文案分级等纯函数，便于单元测试。
abstract final class BatteryRules {
  /// 采样估算窗口：只统计最近 2 小时的样本。
  static const Duration estimateWindow = Duration(hours: 2);

  /// 估算要求样本跨度至少 10 分钟，避免抖动。
  static const Duration minEstimateSpan = Duration(minutes: 10);

  /// 采样间隔：电量或充电状态变化时记录，另外每 15 分钟兜底记录一条。
  static const Duration fallbackSampleInterval = Duration(minutes: 15);

  /// 保留最近 200 条采样。
  static const int maxSamples = 200;

  /// 依据采样列表估算剩余可用分钟数。
  ///
  /// 条件：至少 2 条样本、跨度 ≥ [minEstimateSpan]、期间电量下降 ≥ 1。
  /// 返回 null 表示样本不足。
  static int? estimateRemainingMinutes(List<BatterySample> samples, DateTime now) {
    if (samples.length < 2) {
      return null;
    }
    final BatterySample latest = samples.last;
    if (latest.charging) {
      return null;
    }

    final DateTime windowStart = now.subtract(estimateWindow);
    final List<BatterySample> recent = samples
        .where(
          (BatterySample sample) =>
              sample.sampledAt.isAfter(windowStart) ||
              sample.sampledAt.isAtSameMomentAs(windowStart),
        )
        .toList(growable: false);
    if (recent.length < 2) {
      return null;
    }

    final BatterySample first = recent.first;
    final BatterySample last = recent.last;
    final double spanHours =
        last.sampledAt.difference(first.sampledAt).inMilliseconds /
            Duration.millisecondsPerHour;
    if (spanHours <= 0 ||
        last.sampledAt.difference(first.sampledAt) < minEstimateSpan) {
      return null;
    }

    final double dropPerHour = (first.level - last.level) / spanHours;
    if (dropPerHour <= 0) {
      return null;
    }

    final double hours = last.level / dropPerHour;
    return (hours * 60).round().clamp(0, 24 * 60);
  }

  /// 只保留最近 [maxSamples] 条。
  static List<BatterySample> trimSamples(List<BatterySample> samples) {
    if (samples.length <= maxSamples) {
      return samples;
    }
    return samples.sublist(samples.length - maxSamples);
  }

  /// 是否需要写入新采样：电量或充电状态变化，或距上次采样超过兜底间隔。
  static bool shouldRecordSample(
    List<BatterySample> samples,
    int level,
    bool charging,
    DateTime now,
  ) {
    if (samples.isEmpty) {
      return true;
    }
    final BatterySample last = samples.last;
    if (last.level != level || last.charging != charging) {
      return true;
    }
    return now.difference(last.sampledAt) >= fallbackSampleInterval;
  }
}
