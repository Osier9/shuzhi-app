import 'package:flutter_test/flutter_test.dart';
import 'package:resource_sentinel/data/local/app_database.dart';
import 'package:resource_sentinel/data/models/battery_sample.dart';
import 'package:resource_sentinel/data/repositories/battery_sample_repository.dart';

import '../../helpers/test_database.dart';

void main() {
  setUpAll(initTestDatabaseFactory);

  group('BatterySampleRepository', () {
    late AppDatabase database;
    late LocalBatterySampleRepository repository;

    setUp(() {
      database = inMemoryDatabase();
      repository = LocalBatterySampleRepository(database);
    });

    tearDown(() async {
      await database.close();
    });

    test('写入后按时间升序读取', () async {
      final DateTime base = DateTime(2026, 12, 3, 10);
      await repository.add(
        BatterySample(level: 80, charging: false, sampledAt: base),
      );
      await repository.add(
        BatterySample(level: 75, charging: false, sampledAt: base.add(const Duration(minutes: 10))),
      );

      final List<BatterySample> samples = await repository.listAll();
      expect(samples.length, 2);
      expect(samples.first.level, 80);
      expect(samples.last.level, 75);
    });

    test('deleteBefore 删除截止时间前的采样', () async {
      final DateTime base = DateTime(2026, 12, 3, 10);
      await repository.add(
        BatterySample(level: 90, charging: false, sampledAt: base.subtract(const Duration(days: 8))),
      );
      await repository.add(
        BatterySample(level: 80, charging: false, sampledAt: base),
      );

      await repository.deleteBefore(base.subtract(const Duration(days: 7)));
      final List<BatterySample> samples = await repository.listAll();
      expect(samples.length, 1);
      expect(samples.first.level, 80);
    });
  });
}
