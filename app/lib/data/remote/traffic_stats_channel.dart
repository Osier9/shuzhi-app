import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 单个趋势数据桶。
class TrafficBucket {
  const TrafficBucket({required this.startMs, required this.endMs, required this.bytes});

  final int startMs;
  final int endMs;
  final int bytes;
}

/// Android 原生流量统计通道封装（MethodChannel）。
///
/// 仅 Android 实现；其他平台调用任意方法都会抛 [PlatformException]，
/// 由调用方捕获并回退为估算趋势。
class TrafficStatsChannel {
  TrafficStatsChannel();

  static const MethodChannel _channel =
      MethodChannel('resource_sentinel/traffic_stats');

  Future<bool> hasUsageAccess() async {
    try {
      return await _channel.invokeMethod<bool>('hasUsageAccess') ?? false;
    } on MissingPluginException {
      // 非 Android 平台或测试环境。
      return false;
    }
  }

  Future<void> openUsageAccessSettings() async {
    await _channel.invokeMethod<void>('openUsageAccessSettings');
  }

  /// 按 [bucketMs] 步长查询 [start]–[end] 的移动数据用量。
  ///
  /// 未授予“使用情况访问”权限时抛 [PlatformException]（code=permission_denied）。
  Future<List<TrafficBucket>> queryMobileTraffic(
    DateTime start,
    DateTime end,
    Duration bucket,
  ) async {
    final List<Object?> raw = await _channel.invokeListMethod<Object?>(
          'queryMobileTraffic',
          <String, Object?>{
            'startMs': start.millisecondsSinceEpoch,
            'endMs': end.millisecondsSinceEpoch,
            'bucketMs': bucket.inMilliseconds,
          },
        ) ??
        const <Object?>[];
    return raw
        .map((Object? item) {
          final Map<Object?, Object?> map = item! as Map<Object?, Object?>;
          return TrafficBucket(
            startMs: (map['start']! as num).toInt(),
            endMs: (map['end']! as num).toInt(),
            bytes: (map['bytes']! as num).toInt(),
          );
        })
        .toList(growable: false);
  }
}

/// 全局单例；测试可替换。
TrafficStatsChannel trafficStatsChannel = TrafficStatsChannel();

/// Riverpod 注入点；测试可用 ProviderScope overrides 替换。
final Provider<TrafficStatsChannel> trafficStatsChannelProvider =
    Provider<TrafficStatsChannel>((Ref ref) => trafficStatsChannel);
