import 'model_utils.dart';

/// 用户自定义快捷入口。
class CustomSite {
  const CustomSite({
    required this.clientUuid,
    required this.name,
    required this.url,
    this.sort = 0,
    required this.updatedAt,
    this.deletedAt,
    this.dirty = true,
  });

  final String clientUuid;
  final String name;
  final String url;
  final int sort;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final bool dirty;

  bool get isDeleted => deletedAt != null;

  CustomSite copyWith({
    String? name,
    String? url,
    int? sort,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool? dirty,
  }) {
    return CustomSite(
      clientUuid: clientUuid,
      name: name ?? this.name,
      url: url ?? this.url,
      sort: sort ?? this.sort,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      dirty: dirty ?? this.dirty,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
        'client_uuid': clientUuid,
        'name': name,
        'url': url,
        'sort': sort,
        'updated_at': formatIsoTimestamp(updatedAt),
        'deleted_at': formatNullableIsoTimestamp(deletedAt),
        'dirty': boolToInt(dirty),
      };

  factory CustomSite.fromMap(Map<String, Object?> map) {
    return CustomSite(
      clientUuid: map['client_uuid']! as String,
      name: map['name']! as String,
      url: map['url']! as String,
      sort: map['sort'] as int? ?? 0,
      updatedAt: parseIsoTimestamp(map['updated_at']),
      deletedAt: parseNullableIsoTimestamp(map['deleted_at']),
      dirty: intToBool(map['dirty']),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'clientUuid': clientUuid,
        'name': name,
        'url': url,
        'sort': sort,
        'updatedAt': formatIsoTimestamp(updatedAt),
        'deletedAt': formatNullableIsoTimestamp(deletedAt),
      };

  factory CustomSite.fromJson(Map<String, Object?> json) {
    return CustomSite(
      clientUuid: json['clientUuid']! as String,
      name: json['name']! as String,
      url: json['url']! as String,
      sort: json['sort'] as int? ?? 0,
      updatedAt: parseIsoTimestamp(json['updatedAt']),
      deletedAt: parseNullableIsoTimestamp(json['deletedAt']),
      dirty: false,
    );
  }
}
