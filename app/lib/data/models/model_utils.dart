/// 数据模型与本地库共用的序列化辅助。
library;

/// 统一时间戳格式：UTC ISO 8601。
String isoNow() => DateTime.now().toUtc().toIso8601String();

String formatIsoTimestamp(DateTime value) => value.toUtc().toIso8601String();

DateTime parseIsoTimestamp(Object? value) {
  if (value is DateTime) {
    return value;
  }
  return DateTime.parse(value! as String);
}

DateTime? parseNullableIsoTimestamp(Object? value) {
  if (value == null || value == '') {
    return null;
  }
  if (value is DateTime) {
    return value;
  }
  return DateTime.tryParse(value as String);
}

String? formatNullableIsoTimestamp(DateTime? value) =>
    value == null ? null : formatIsoTimestamp(value);

bool intToBool(Object? value) => (value as int? ?? 0) != 0;

int boolToInt(bool value) => value ? 1 : 0;

double asDouble(Object? value) => (value as num).toDouble();

/// 颜色按 `#RRGGBB` 存储，与服务端 `VARCHAR(10)` 保持一致。
String colorToHex(int argb) {
  final String rgb = (argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
  return '#${rgb.toUpperCase()}';
}

int colorFromHex(Object? value) {
  final String hex = (value as String? ?? '#8EA3C4')
      .replaceFirst('#', '')
      .padLeft(6, '0');
  return 0xFF000000 | int.parse(hex, radix: 16);
}
