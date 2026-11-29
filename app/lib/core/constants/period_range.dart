/// 统计周期。日/周/月各存一套数据，自定义按天数折算。
enum PeriodRange {
  day('日', '今日'),
  week('周', '本周'),
  month('月', '本月'),
  custom('自定义', '自定义');

  const PeriodRange(this.label, this.summary);

  final String label;
  final String summary;

  bool get isPreset => this != PeriodRange.custom;
}
