import '../../core/constants/period_range.dart';
import 'model_utils.dart';

/// 流量/电量趋势桶，设备本地数据，不进入云端同步。
class TrendPoint {
  const TrendPoint({
    this.id,
    required this.period,
    required this.bucket,
    required this.trafficMb,
    this.batteryPercent,
    required this.recordedAt,
  });

  final int? id;
  final PeriodRange period;

  /// 展示标签，如 `08`、`周一`、`第 1 周`。
  final String bucket;
  final double trafficMb;
  final double? batteryPercent;
  final DateTime recordedAt;

  Map<String, Object?> toMap() => <String, Object?>{
        if (id != null) 'id': id,
        'period': period.name,
        'bucket': bucket,
        'traffic_mb': trafficMb,
        'battery_percent': batteryPercent,
        'recorded_at': formatIsoTimestamp(recordedAt),
      };

  factory TrendPoint.fromMap(Map<String, Object?> map) {
    return TrendPoint(
      id: map['id'] as int?,
      period: PeriodRange.values.byName(map['period']! as String),
      bucket: map['bucket']! as String,
      trafficMb: asDouble(map['traffic_mb']),
      batteryPercent:
          map['battery_percent'] == null ? null : asDouble(map['battery_percent']),
      recordedAt: parseIsoTimestamp(map['recorded_at']),
    );
  }
}
