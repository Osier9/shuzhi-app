import 'package:flutter_test/flutter_test.dart';
import 'package:resource_sentinel/data/models/battery_sample.dart';
import 'package:resource_sentinel/features/dashboard/application/battery_rules.dart';

BatterySample _sample(int level, bool charging, DateTime at) =>
    BatterySample(level: level, charging: charging, sampledAt: at);

void main() {
  final DateTime now = DateTime(2026, 11, 30, 12);

  group('estimateRemainingMinutes', () {
    test('样本不足返回 null', () {
      expect(
        BatteryRules.estimateRemainingMinutes(
          <BatterySample>[_sample(80, false, now)],
          now,
        ),
        isNull,
      );
    });

    test('跨度不足 10 分钟返回 null', () {
      expect(
        BatteryRules.estimateRemainingMinutes(
          <BatterySample>[
            _sample(80, false, now.subtract(const Duration(minutes: 5))),
            _sample(79, false, now),
          ],
          now,
        ),
        isNull,
      );
    });

    test('按下降速率估算剩余分钟', () {
      // 2 小时内 80 → 76，每小时 2%，剩余 76/2 = 38 小时，封顶 24 小时 = 1440 分钟。
      final int? minutes = BatteryRules.estimateRemainingMinutes(
        <BatterySample>[
          _sample(80, false, now.subtract(const Duration(hours: 2))),
          _sample(76, false, now),
        ],
        now,
      );
      expect(minutes, 24 * 60);
    });

    test('正常速率不受封顶影响', () {
      // 1 小时内 60 → 40，每小时 20%，剩余 40/20 = 2 小时 = 120 分钟。
      final int? minutes = BatteryRules.estimateRemainingMinutes(
        <BatterySample>[
          _sample(60, false, now.subtract(const Duration(hours: 1))),
          _sample(40, false, now),
        ],
        now,
      );
      expect(minutes, 120);
    });

    test('电量上升（充电中样本）返回 null', () {
      expect(
        BatteryRules.estimateRemainingMinutes(
          <BatterySample>[
            _sample(70, false, now.subtract(const Duration(hours: 1))),
            _sample(80, false, now),
          ],
          now,
        ),
        isNull,
      );
    });

    test('最新样本在充电中返回 null', () {
      expect(
        BatteryRules.estimateRemainingMinutes(
          <BatterySample>[
            _sample(80, false, now.subtract(const Duration(hours: 1))),
            _sample(80, true, now),
          ],
          now,
        ),
        isNull,
      );
    });

    test('窗口外样本被忽略', () {
      expect(
        BatteryRules.estimateRemainingMinutes(
          <BatterySample>[
            _sample(90, false, now.subtract(const Duration(hours: 5))),
            _sample(80, false, now.subtract(const Duration(minutes: 20))),
            _sample(79, false, now),
          ],
          now,
        ),
        isNotNull,
      );
    });
  });

  group('shouldRecordSample / trimSamples', () {
    test('空样本立即记录', () {
      expect(BatteryRules.shouldRecordSample(<BatterySample>[], 80, false, now),
          isTrue);
    });

    test('电量或充电状态变化立即记录', () {
      final List<BatterySample> samples = <BatterySample>[
        _sample(80, false, now),
      ];
      expect(
        BatteryRules.shouldRecordSample(samples, 79, false, now), isTrue,
      );
      expect(
        BatteryRules.shouldRecordSample(samples, 80, true, now), isTrue,
      );
    });

    test('未变化且未超过兜底间隔不记录', () {
      final List<BatterySample> samples = <BatterySample>[
        _sample(80, false, now),
      ];
      expect(
        BatteryRules.shouldRecordSample(
          samples,
          80,
          false,
          now.add(const Duration(minutes: 1)),
        ),
        isFalse,
      );
    });

    test('超过兜底间隔记录', () {
      final List<BatterySample> samples = <BatterySample>[
        _sample(80, false, now),
      ];
      expect(
        BatteryRules.shouldRecordSample(
          samples,
          80,
          false,
          now.add(BatteryRules.fallbackSampleInterval),
        ),
        isTrue,
      );
    });

    test('裁剪到最大保留数', () {
      final List<BatterySample> samples = List<BatterySample>.generate(
        BatteryRules.maxSamples + 10,
        (int i) => _sample(90 + (i % 10), false, now),
      );
      final List<BatterySample> trimmed = BatteryRules.trimSamples(samples);
      expect(trimmed.length, BatteryRules.maxSamples);
      // 裁剪保留最后 maxSamples 条：第一条是原列表第 10 条。
      expect(identical(trimmed.first, samples[10]), isTrue);
      expect(identical(trimmed.last, samples.last), isTrue);
    });
  });
}
