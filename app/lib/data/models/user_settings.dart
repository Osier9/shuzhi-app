import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import 'model_utils.dart';
import 'period_selection.dart';

/// 设置与界面状态，本地 `settings` 表固定只有 id=1 一行。
class UserSettings {
  const UserSettings({
    required this.intervalSec,
    required this.dataWarnPercent,
    required this.batteryWarnPercent,
    required this.lastPage,
    required this.overview,
    required this.detail,
    required this.updatedAt,
    this.dirty = false,
  });

  final int intervalSec;
  final int dataWarnPercent;
  final int batteryWarnPercent;
  final int lastPage;
  final PeriodSelection overview;
  final PeriodSelection detail;
  final DateTime updatedAt;
  final bool dirty;

  factory UserSettings.defaults() {
    return UserSettings(
      intervalSec: AppConstants.defaultRefreshSeconds,
      dataWarnPercent: AppConstants.defaultDataWarnPercent,
      batteryWarnPercent: AppConstants.defaultBatteryWarnPercent,
      lastPage: 0,
      overview: const PeriodSelection(),
      detail: const PeriodSelection(),
      // 固定过去时间：保证服务端同步来的设置在 LWW 中必胜出。
      updatedAt: DateTime.utc(2020, 1, 1),
      dirty: false,
    );
  }

  UserSettings copyWith({
    int? intervalSec,
    int? dataWarnPercent,
    int? batteryWarnPercent,
    int? lastPage,
    PeriodSelection? overview,
    PeriodSelection? detail,
    DateTime? updatedAt,
    bool? dirty,
  }) {
    return UserSettings(
      intervalSec: intervalSec ?? this.intervalSec,
      dataWarnPercent: dataWarnPercent ?? this.dataWarnPercent,
      batteryWarnPercent: batteryWarnPercent ?? this.batteryWarnPercent,
      lastPage: lastPage ?? this.lastPage,
      overview: overview ?? this.overview,
      detail: detail ?? this.detail,
      updatedAt: updatedAt ?? this.updatedAt,
      dirty: dirty ?? this.dirty,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
        'id': 1,
        'interval_sec': intervalSec,
        'data_warn': dataWarnPercent,
        'batt_warn': batteryWarnPercent,
        'last_page': lastPage,
        'overview_range': overview.range.name,
        'overview_from':
            overview.from == null ? null : formatIsoDate(overview.from!),
        'overview_to': overview.to == null ? null : formatIsoDate(overview.to!),
        'detail_range': detail.range.name,
        'detail_from':
            detail.from == null ? null : formatIsoDate(detail.from!),
        'detail_to': detail.to == null ? null : formatIsoDate(detail.to!),
        'updated_at': formatIsoTimestamp(updatedAt),
        'dirty': boolToInt(dirty),
      };

  factory UserSettings.fromMap(Map<String, Object?> map) {
    return UserSettings(
      intervalSec: map['interval_sec'] as int? ?? AppConstants.defaultRefreshSeconds,
      dataWarnPercent:
          map['data_warn'] as int? ?? AppConstants.defaultDataWarnPercent,
      batteryWarnPercent:
          map['batt_warn'] as int? ?? AppConstants.defaultBatteryWarnPercent,
      lastPage: map['last_page'] as int? ?? 0,
      overview: PeriodSelection.parse(
        range: map['overview_range'] as String?,
        from: map['overview_from'] as String?,
        to: map['overview_to'] as String?,
      ),
      detail: PeriodSelection.parse(
        range: map['detail_range'] as String?,
        from: map['detail_from'] as String?,
        to: map['detail_to'] as String?,
      ),
      updatedAt: parseIsoTimestamp(map['updated_at']),
      dirty: intToBool(map['dirty']),
    );
  }

}
