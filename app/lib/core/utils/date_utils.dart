import '../constants/app_constants.dart';

DateTime startOfDay(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// 起止日期均包含在内，限制在 1–366 天。
int rangeDays(DateTime from, DateTime to) {
  final int diff = startOfDay(to).difference(startOfDay(from)).inDays + 1;
  return diff.clamp(1, AppConstants.maxCustomRangeDays);
}

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

bool isBeforeDay(DateTime a, DateTime b) =>
    startOfDay(a).isBefore(startOfDay(b));

String formatIsoDate(DateTime date) {
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '${date.year.toString().padLeft(4, '0')}-$month-$day';
}

String formatHm(DateTime date) =>
    '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

DateTime? parseIsoDateTime(String? value) {
  if (value == null || value.isEmpty) {
    return null;
  }
  return DateTime.tryParse(value);
}
