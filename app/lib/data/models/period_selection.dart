import '../../core/constants/period_range.dart';
import '../../core/utils/date_utils.dart';

/// 概览页/明细页各自的周期筛选状态，互不影响。
class PeriodSelection {
  const PeriodSelection({
    this.range = PeriodRange.month,
    this.from,
    this.to,
  });

  final PeriodRange range;

  /// 自定义区间起止日期（含当天）；非自定义时保留上次选择。
  final DateTime? from;
  final DateTime? to;

  DateTime get start =>
      startOfDay(from ?? DateTime.now().subtract(const Duration(days: 6)));

  DateTime get end => startOfDay(to ?? DateTime.now());

  /// 自定义区间天数，限制在 1–366 天。
  int get days => rangeDays(start, end);

  PeriodSelection copyWith({
    PeriodRange? range,
    DateTime? from,
    DateTime? to,
  }) {
    return PeriodSelection(
      range: range ?? this.range,
      from: from ?? this.from,
      to: to ?? this.to,
    );
  }

  /// 从设置行恢复；无法解析时回退“月”。
  factory PeriodSelection.parse({
    String? range,
    String? from,
    String? to,
  }) {
    PeriodRange parsed = PeriodRange.month;
    if (range != null) {
      for (final PeriodRange value in PeriodRange.values) {
        if (value.name == range) {
          parsed = value;
          break;
        }
      }
    }
    final DateTime? parsedFrom = from == null ? null : DateTime.tryParse(from);
    final DateTime? parsedTo = to == null ? null : DateTime.tryParse(to);
    return PeriodSelection(
      range: parsed,
      from: parsedFrom == null ? null : startOfDay(parsedFrom),
      to: parsedTo == null ? null : startOfDay(parsedTo),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PeriodSelection &&
        other.range == range &&
        other.from == from &&
        other.to == to;
  }

  @override
  int get hashCode => Object.hash(range, from, to);
}
