import 'model_utils.dart';

/// 事件待办。日期用本地 `YYYY-MM-DD`，时间用 `HH:mm`，均可空时间表示只记录。
class EventItem {
  const EventItem({
    required this.clientUuid,
    required this.title,
    required this.date,
    this.time,
    this.done = false,
    this.fired = false,
    this.remindEnabled = true,
    this.snoozeUntil,
    this.remindedAt,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.dirty = true,
  });

  final String clientUuid;
  final String title;

  /// 本地日期 `YYYY-MM-DD`。
  final String date;

  /// 本地时间 `HH:mm`；为空表示不排提醒。
  final String? time;
  final bool done;

  /// 已提醒标记，持久化防止重开重复提醒。
  final bool fired;
  final bool remindEnabled;
  final DateTime? snoozeUntil;
  final DateTime? remindedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final bool dirty;

  bool get isDeleted => deletedAt != null;

  EventItem copyWith({
    String? title,
    String? date,
    String? time,
    bool? done,
    bool? fired,
    bool? remindEnabled,
    DateTime? snoozeUntil,
    DateTime? remindedAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool? dirty,
  }) {
    return EventItem(
      clientUuid: clientUuid,
      title: title ?? this.title,
      date: date ?? this.date,
      time: time ?? this.time,
      done: done ?? this.done,
      fired: fired ?? this.fired,
      remindEnabled: remindEnabled ?? this.remindEnabled,
      snoozeUntil: snoozeUntil ?? this.snoozeUntil,
      remindedAt: remindedAt ?? this.remindedAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      dirty: dirty ?? this.dirty,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
        'client_uuid': clientUuid,
        'title': title,
        'date': date,
        'time': time,
        'done': boolToInt(done),
        'fired': boolToInt(fired),
        'remind_enabled': boolToInt(remindEnabled),
        'snooze_until': formatNullableIsoTimestamp(snoozeUntil),
        'reminded_at': formatNullableIsoTimestamp(remindedAt),
        'created_at': formatIsoTimestamp(createdAt),
        'updated_at': formatIsoTimestamp(updatedAt),
        'deleted_at': formatNullableIsoTimestamp(deletedAt),
        'dirty': boolToInt(dirty),
      };

  factory EventItem.fromMap(Map<String, Object?> map) {
    return EventItem(
      clientUuid: map['client_uuid']! as String,
      title: map['title']! as String,
      date: map['date']! as String,
      time: map['time'] as String?,
      done: intToBool(map['done']),
      fired: intToBool(map['fired']),
      remindEnabled: intToBool(map['remind_enabled']),
      snoozeUntil: parseNullableIsoTimestamp(map['snooze_until']),
      remindedAt: parseNullableIsoTimestamp(map['reminded_at']),
      createdAt: parseIsoTimestamp(map['created_at']),
      updatedAt: parseIsoTimestamp(map['updated_at']),
      deletedAt: parseNullableIsoTimestamp(map['deleted_at']),
      dirty: intToBool(map['dirty']),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'clientUuid': clientUuid,
        'title': title,
        'date': date,
        'time': time,
        'done': done,
        'fired': fired,
        'remindEnabled': remindEnabled,
        'snoozeUntil': formatNullableIsoTimestamp(snoozeUntil),
        'remindedAt': formatNullableIsoTimestamp(remindedAt),
        'createdAt': formatIsoTimestamp(createdAt),
        'updatedAt': formatIsoTimestamp(updatedAt),
        'deletedAt': formatNullableIsoTimestamp(deletedAt),
      };

  factory EventItem.fromJson(Map<String, Object?> json) {
    return EventItem(
      clientUuid: json['clientUuid']! as String,
      title: json['title']! as String,
      date: json['date']! as String,
      time: json['time'] as String?,
      done: json['done'] as bool? ?? false,
      fired: json['fired'] as bool? ?? false,
      remindEnabled: json['remindEnabled'] as bool? ?? true,
      snoozeUntil: parseNullableIsoTimestamp(json['snoozeUntil']),
      remindedAt: parseNullableIsoTimestamp(json['remindedAt']),
      createdAt: parseIsoTimestamp(json['createdAt']),
      updatedAt: parseIsoTimestamp(json['updatedAt']),
      deletedAt: parseNullableIsoTimestamp(json['deletedAt']),
      dirty: false,
    );
  }
}
