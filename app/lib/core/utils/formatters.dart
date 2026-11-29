/// 展示层格式化工具。所有流量值以 GB 存储，展示时自动换算。
String formatGb(num gb) {
  if (gb <= 0) {
    return '0 MB';
  }
  if (gb >= 1) {
    return '${gb.toStringAsFixed(2)} GB';
  }
  return '${(gb * 1024).round()} MB';
}

String formatPercent(num value) => '${value.round()}%';

String twoDigits(int value) => value.toString().padLeft(2, '0');

String formatClock(DateTime time) =>
    '${twoDigits(time.hour)}:${twoDigits(time.minute)}';

String formatChineseDate(DateTime date) {
  const List<String> weekdays = <String>['一', '二', '三', '四', '五', '六', '日'];
  return '${date.month}月${date.day}日 周${weekdays[date.weekday - 1]}';
}

String formatSignedPercent(num value) {
  final String sign = value >= 0 ? '+' : '';
  return '$sign${value.round()}%';
}
