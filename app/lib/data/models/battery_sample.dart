import 'model_utils.dart';

/// 本机电量采样，用于估算剩余可用时间；不进入云端同步。
class BatterySample {
  const BatterySample({
    this.id,
    required this.level,
    required this.charging,
    required this.sampledAt,
  });

  final int? id;
  final int level;
  final bool charging;
  final DateTime sampledAt;

  Map<String, Object?> toMap() => <String, Object?>{
        if (id != null) 'id': id,
        'level': level,
        'charging': boolToInt(charging),
        'sampled_at': formatIsoTimestamp(sampledAt),
      };

  factory BatterySample.fromMap(Map<String, Object?> map) {
    return BatterySample(
      id: map['id'] as int?,
      level: map['level']! as int,
      charging: intToBool(map['charging']),
      sampledAt: parseIsoTimestamp(map['sampled_at']),
    );
  }
}
