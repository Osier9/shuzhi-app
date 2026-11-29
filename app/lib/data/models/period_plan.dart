import '../../core/constants/period_range.dart';
import 'model_utils.dart';

/// 日/周/月各自独立的一套套餐数据，单位统一为 GB。
class PeriodPlan {
  const PeriodPlan({
    required this.period,
    required this.carrier,
    required this.totalGb,
    required this.usedGb,
    required this.todayGb,
    required this.updatedAt,
    this.demo = false,
    this.dirty = true,
  });

  /// 仅预设周期（日/周/月），自定义不单独存套餐。
  final PeriodRange period;
  final String carrier;
  final double totalGb;
  final double usedGb;

  /// 周期内最近一天用量。
  final double todayGb;

  /// 首次启动写入的演示数据，用户保存套餐后清除。
  final bool demo;
  final DateTime updatedAt;
  final bool dirty;

  double get remainingGb => (totalGb - usedGb).clamp(0, totalGb).toDouble();

  double get ratio => totalGb <= 0 ? 0 : (usedGb / totalGb).clamp(0.0, 1.0);

  PeriodPlan copyWith({
    String? carrier,
    double? totalGb,
    double? usedGb,
    double? todayGb,
    DateTime? updatedAt,
    bool? demo,
    bool? dirty,
  }) {
    return PeriodPlan(
      period: period,
      carrier: carrier ?? this.carrier,
      totalGb: totalGb ?? this.totalGb,
      usedGb: usedGb ?? this.usedGb,
      todayGb: todayGb ?? this.todayGb,
      demo: demo ?? this.demo,
      updatedAt: updatedAt ?? this.updatedAt,
      dirty: dirty ?? this.dirty,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
        'period': period.name,
        'carrier': carrier,
        'total': totalGb,
        'used': usedGb,
        'today': todayGb,
        'demo': boolToInt(demo),
        'updated_at': formatIsoTimestamp(updatedAt),
        'dirty': boolToInt(dirty),
      };

  factory PeriodPlan.fromMap(Map<String, Object?> map) {
    return PeriodPlan(
      period: PeriodRange.values.byName(map['period']! as String),
      carrier: map['carrier']! as String,
      totalGb: asDouble(map['total']),
      usedGb: asDouble(map['used']),
      todayGb: asDouble(map['today']),
      demo: intToBool(map['demo']),
      updatedAt: parseIsoTimestamp(map['updated_at']),
      dirty: intToBool(map['dirty']),
    );
  }

  /// 服务端接口字段与本地表字段一致，仅省略 `demo/dirty`。
  Map<String, Object?> toJson() => <String, Object?>{
        'period': period.name,
        'carrier': carrier,
        'total': totalGb,
        'used': usedGb,
        'today': todayGb,
        'updatedAt': formatIsoTimestamp(updatedAt),
      };

  factory PeriodPlan.fromJson(Map<String, Object?> json) {
    return PeriodPlan(
      period: PeriodRange.values.byName(json['period']! as String),
      carrier: json['carrier']! as String,
      totalGb: asDouble(json['total']),
      usedGb: asDouble(json['used']),
      todayGb: asDouble(json['today']),
      updatedAt: parseIsoTimestamp(json['updatedAt']),
      demo: false,
      dirty: false,
    );
  }
}
