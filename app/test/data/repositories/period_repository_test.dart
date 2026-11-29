import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:resource_sentinel/core/constants/period_range.dart';
import 'package:resource_sentinel/data/local/app_database.dart';
import 'package:resource_sentinel/data/models/period_plan.dart';
import 'package:resource_sentinel/data/repositories/period_repository.dart';

import '../../helpers/test_database.dart';

void main() {
  setUpAll(initTestDatabaseFactory);

  group('PeriodRepository', () {
    late AppDatabase database;
    late LocalPeriodRepository repository;

    setUp(() {
      database = inMemoryDatabase();
      repository = LocalPeriodRepository(database);
    });

    tearDown(() async {
      await database.close();
    });

    test('首次启动写入日/周/月三套演示套餐', () async {
      final Map<PeriodRange, PeriodPlan> plans = await repository.getAll();

      expect(plans.keys, containsAll(<PeriodRange>[
        PeriodRange.day,
        PeriodRange.week,
        PeriodRange.month,
      ]));
      expect(plans[PeriodRange.day]!.totalGb, 2);
      expect(plans[PeriodRange.week]!.totalGb, 10);
      expect(plans[PeriodRange.month]!.totalGb, 30);
      expect(plans[PeriodRange.month]!.usedGb, 12.4);
      expect(plans.values.every((PeriodPlan plan) => plan.demo), isTrue);
    });

    test('保存月套餐不影响日/周数据', () async {
      final PeriodPlan month = (await repository.get(PeriodRange.month))!;
      await repository.save(
        month.copyWith(totalGb: 50, usedGb: 20, demo: false, dirty: true),
      );

      final PeriodPlan savedMonth = (await repository.get(PeriodRange.month))!;
      final PeriodPlan day = (await repository.get(PeriodRange.day))!;
      final PeriodPlan week = (await repository.get(PeriodRange.week))!;

      expect(savedMonth.totalGb, 50);
      expect(savedMonth.usedGb, 20);
      expect(savedMonth.demo, isFalse);
      expect(day.totalGb, 2);
      expect(day.usedGb, 0.62);
      expect(week.totalGb, 10);
    });

    test('日/周/月分别读写互不覆盖', () async {
      for (final PeriodRange period in <PeriodRange>[
        PeriodRange.day,
        PeriodRange.week,
        PeriodRange.month,
      ]) {
        final PeriodPlan plan = (await repository.get(period))!;
        await repository.save(
          plan.copyWith(totalGb: plan.totalGb + period.index, demo: false),
        );
      }

      expect((await repository.get(PeriodRange.day))!.totalGb, 2);
      expect((await repository.get(PeriodRange.week))!.totalGb, 11);
      expect((await repository.get(PeriodRange.month))!.totalGb, 32);
    });

    test('自定义周期不单独存储', () async {
      expect(await repository.get(PeriodRange.custom), isNull);
      expect(
        () => repository.save(
          PeriodPlan(
            period: PeriodRange.custom,
            carrier: '中国移动',
            totalGb: 1,
            usedGb: 0,
            todayGb: 0,
            updatedAt: DateTime.now(),
          ),
        ),
        throwsArgumentError,
      );
    });

    test('关闭重开数据库后数据仍在', () async {
      final (AppDatabase fileDb, Directory dir) = await temporaryDatabase();
      try {
        final LocalPeriodRepository fileRepository =
            LocalPeriodRepository(fileDb);
        final PeriodPlan month =
            (await fileRepository.get(PeriodRange.month))!;
        await fileRepository.save(
          month.copyWith(totalGb: 88, demo: false, dirty: true),
        );
        await fileDb.close();

        final AppDatabase reopened = AppDatabase(path: fileDb.path);
        final PeriodPlan restored =
            (await LocalPeriodRepository(reopened).get(PeriodRange.month))!;
        expect(restored.totalGb, 88);
        await reopened.close();
      } finally {
        await dir.delete(recursive: true);
      }
    });
  });
}
