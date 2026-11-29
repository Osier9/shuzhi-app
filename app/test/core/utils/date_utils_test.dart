import 'package:flutter_test/flutter_test.dart';
import 'package:resource_sentinel/core/utils/date_utils.dart';

void main() {
  group('rangeDays', () {
    test('同一天算 1 天', () {
      expect(rangeDays(DateTime(2026, 11, 29), DateTime(2026, 11, 29)), 1);
    });

    test('起止日期均包含在内', () {
      expect(rangeDays(DateTime(2026, 11, 1), DateTime(2026, 11, 30)), 30);
    });

    test('超过上限时钳制为 366 天', () {
      expect(
        rangeDays(DateTime(2024, 1, 1), DateTime(2026, 12, 31)),
        366,
      );
    });
  });

  test('formatIsoDate 补零', () {
    expect(formatIsoDate(DateTime(2026, 1, 5)), '2026-01-05');
  });

  test('isSameDay 忽略时分秒', () {
    expect(
      isSameDay(
        DateTime(2026, 11, 29, 1, 2),
        DateTime(2026, 11, 29, 23, 59),
      ),
      isTrue,
    );
  });
}
