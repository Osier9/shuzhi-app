import '../../core/constants/period_range.dart';
import 'model_utils.dart';

/// 单个应用在某个周期内的流量用量，日/周/月各存一套。
class AppUsage {
  const AppUsage({
    this.id,
    required this.period,
    required this.name,
    required this.gb,
    required this.label,
    required this.colorValue,
    this.hotspot = false,
    this.sort = 0,
    required this.updatedAt,
    this.demo = false,
    this.dirty = true,
  });

  final int? id;
  final PeriodRange period;
  final String name;
  final double gb;

  /// 图标字，最多 1 个字。
  final String label;

  /// ARGB 颜色值，落库时转 `#RRGGBB`。
  final int colorValue;
  final bool hotspot;
  final int sort;
  final bool demo;
  final DateTime updatedAt;
  final bool dirty;

  AppUsage copyWith({
    int? id,
    String? name,
    double? gb,
    String? label,
    int? colorValue,
    bool? hotspot,
    int? sort,
    bool? demo,
    bool? dirty,
    DateTime? updatedAt,
  }) {
    return AppUsage(
      id: id ?? this.id,
      period: period,
      name: name ?? this.name,
      gb: gb ?? this.gb,
      label: label ?? this.label,
      colorValue: colorValue ?? this.colorValue,
      hotspot: hotspot ?? this.hotspot,
      sort: sort ?? this.sort,
      demo: demo ?? this.demo,
      updatedAt: updatedAt ?? this.updatedAt,
      dirty: dirty ?? this.dirty,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
        if (id != null) 'id': id,
        'period': period.name,
        'app_name': name,
        'gb': gb,
        'color': colorToHex(colorValue),
        'label': label,
        'hotspot': boolToInt(hotspot),
        'sort': sort,
        'demo': boolToInt(demo),
        'updated_at': formatIsoTimestamp(updatedAt),
        'dirty': boolToInt(dirty),
      };

  factory AppUsage.fromMap(Map<String, Object?> map) {
    return AppUsage(
      id: map['id'] as int?,
      period: PeriodRange.values.byName(map['period']! as String),
      name: map['app_name']! as String,
      gb: asDouble(map['gb']),
      label: map['label']! as String,
      colorValue: colorFromHex(map['color']),
      hotspot: intToBool(map['hotspot']),
      sort: map['sort'] as int? ?? 0,
      demo: intToBool(map['demo']),
      updatedAt: parseIsoTimestamp(map['updated_at']),
      dirty: intToBool(map['dirty']),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'period': period.name,
        'appName': name,
        'gb': gb,
        'color': colorToHex(colorValue),
        'label': label,
        'hotspot': hotspot,
        'sort': sort,
        'updatedAt': formatIsoTimestamp(updatedAt),
      };

  factory AppUsage.fromJson(Map<String, Object?> json) {
    return AppUsage(
      id: json['id'] as int?,
      period: PeriodRange.values.byName(json['period']! as String),
      name: json['appName']! as String,
      gb: asDouble(json['gb']),
      label: json['label']! as String,
      colorValue: colorFromHex(json['color']),
      hotspot: json['hotspot'] as bool? ?? false,
      sort: json['sort'] as int? ?? 0,
      updatedAt: parseIsoTimestamp(json['updatedAt']),
      demo: false,
      dirty: false,
    );
  }
}
