import 'package:flutter_test/flutter_test.dart';
import 'package:resource_sentinel/core/constants/app_constants.dart';
import 'package:resource_sentinel/core/constants/period_range.dart';
import 'package:resource_sentinel/data/local/app_database.dart';
import 'package:resource_sentinel/data/models/period_selection.dart';
import 'package:resource_sentinel/data/models/user_settings.dart';
import 'package:resource_sentinel/data/repositories/settings_repository.dart';

import '../../helpers/test_database.dart';

void main() {
  setUpAll(initTestDatabaseFactory);

  group('SettingsRepository', () {
    late AppDatabase database;
    late LocalSettingsRepository repository;

    setUp(() {
      database = inMemoryDatabase();
      repository = LocalSettingsRepository(database);
    });

    tearDown(() async {
      await database.close();
    });

    test('默认设置：刷新 5 秒、流量 75%、电量 40%、默认月', () async {
      final UserSettings settings = await repository.read();

      expect(settings.intervalSec, AppConstants.defaultRefreshSeconds);
      expect(settings.dataWarnPercent, AppConstants.defaultDataWarnPercent);
      expect(settings.batteryWarnPercent, AppConstants.defaultBatteryWarnPercent);
      expect(settings.overview.range, PeriodRange.month);
      expect(settings.detail.range, PeriodRange.month);
      expect(settings.lastPage, 0);
    });

    test('概览与明细的周期选择互相独立', () async {
      final DateTime from = DateTime(2026, 11, 20);
      final DateTime to = DateTime(2026, 11, 26);

      await repository.saveOverviewSelection(
        PeriodSelection(range: PeriodRange.custom, from: from, to: to),
      );
      await repository.saveDetailSelection(
        const PeriodSelection(range: PeriodRange.week),
      );

      final PeriodSelection overview = await repository.readOverviewSelection();
      final PeriodSelection detail = await repository.readDetailSelection();

      expect(overview.range, PeriodRange.custom);
      expect(overview.days, 7);
      expect(overview.start, from);
      expect(detail.range, PeriodRange.week);
    });

    test('上次页面可持久化并限制在 0–2', () async {
      await repository.saveLastPage(2);
      expect(await repository.readLastPage(), 2);

      await repository.saveLastPage(9);
      expect(await repository.readLastPage(), 2);
    });

    test('保存完整设置后重新读取', () async {
      final UserSettings defaults = await repository.read();
      await repository.save(
        defaults.copyWith(intervalSec: 15, dataWarnPercent: 60),
      );

      final UserSettings saved = await repository.read();
      expect(saved.intervalSec, 15);
      expect(saved.dataWarnPercent, 60);
      expect(saved.batteryWarnPercent, 40);
      expect(saved.dirty, isTrue);
    });
  });
}
