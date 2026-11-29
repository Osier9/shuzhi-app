import 'package:flutter_test/flutter_test.dart';
import 'package:resource_sentinel/core/constants/period_range.dart';
import 'package:resource_sentinel/data/local/app_database.dart';
import 'package:resource_sentinel/data/models/app_usage.dart';
import 'package:resource_sentinel/data/repositories/app_usage_repository.dart';

import '../../helpers/test_database.dart';

void main() {
  setUpAll(initTestDatabaseFactory);

  group('AppUsageRepository', () {
    late AppDatabase database;
    late LocalAppUsageRepository repository;

    setUp(() {
      database = inMemoryDatabase();
      repository = LocalAppUsageRepository(database);
    });

    tearDown(() async {
      await database.close();
    });

    test('三个周期各有一套演示明细且按 sort 排序', () async {
      final Map<PeriodRange, List<AppUsage>> grouped =
          await repository.getAllGrouped();

      expect(grouped[PeriodRange.day]!.length, 6);
      expect(grouped[PeriodRange.week]!.length, 6);
      expect(grouped[PeriodRange.month]!.length, 6);

      final List<AppUsage> month = grouped[PeriodRange.month]!;
      expect(month.first.name, '抖音');
      expect(month[1].name, '微信');
      expect(month[3].hotspot, isTrue);
      expect(month.every((AppUsage item) => item.demo), isTrue);
    });

    test('替换某周期明细不影响其他周期', () async {
      final DateTime now = DateTime.now();
      await repository.replaceFor(PeriodRange.day, <AppUsage>[
        AppUsage(
          period: PeriodRange.day,
          name: '抖音',
          gb: 0.3,
          label: '抖',
          colorValue: 0xFFEF4444,
          updatedAt: now,
        ),
        AppUsage(
          period: PeriodRange.day,
          name: '微信',
          gb: 0.1,
          label: '微',
          colorValue: 0xFF34D399,
          updatedAt: now,
        ),
      ]);

      final List<AppUsage> day = await repository.listFor(PeriodRange.day);
      final List<AppUsage> week = await repository.listFor(PeriodRange.week);

      expect(day.length, 2);
      expect(day.first.name, '抖音');
      expect(day.first.colorValue, 0xFFEF4444);
      expect(week.length, 6);
    });
  });
}
