import 'package:flutter_test/flutter_test.dart';
import 'package:resource_sentinel/core/utils/formatters.dart';

void main() {
  group('formatGb', () {
    test('零值显示 0 MB', () {
      expect(formatGb(0), '0 MB');
    });

    test('小于 1 GB 换算为 MB', () {
      expect(formatGb(0.5), '512 MB');
    });

    test('大于等于 1 GB 保留两位小数', () {
      expect(formatGb(2), '2.00 GB');
    });
  });

  group('时间格式化', () {
    test('formatClock 补零', () {
      expect(formatClock(DateTime(2026, 1, 1, 9, 5)), '09:05');
    });

    test('formatChineseDate 输出月日与星期', () {
      expect(formatChineseDate(DateTime(2026, 11, 29)), '11月29日 周日');
    });
  });
}
