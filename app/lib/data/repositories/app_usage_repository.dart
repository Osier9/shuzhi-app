import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/constants/period_range.dart';
import '../local/app_database.dart';
import '../models/app_usage.dart';

abstract interface class AppUsageRepository {
  Future<Map<PeriodRange, List<AppUsage>>> getAllGrouped();

  Future<List<AppUsage>> listFor(PeriodRange period);

  /// 覆盖某周期的全部应用明细（S7 设备统计或 S9 快照写入）。
  Future<void> replaceFor(PeriodRange period, List<AppUsage> items);
}

class LocalAppUsageRepository implements AppUsageRepository {
  LocalAppUsageRepository(this._database);

  final AppDatabase _database;

  @override
  Future<Map<PeriodRange, List<AppUsage>>> getAllGrouped() async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query(
      'app_usages',
      orderBy: 'sort ASC, id ASC',
    );
    final Map<PeriodRange, List<AppUsage>> result =
        <PeriodRange, List<AppUsage>>{};
    for (final Map<String, Object?> row in rows) {
      final AppUsage usage = AppUsage.fromMap(row);
      result.putIfAbsent(usage.period, () => <AppUsage>[]).add(usage);
    }
    return result;
  }

  @override
  Future<List<AppUsage>> listFor(PeriodRange period) async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query(
      'app_usages',
      where: 'period = ?',
      whereArgs: <Object?>[period.name],
      orderBy: 'sort ASC, id ASC',
    );
    return rows.map(AppUsage.fromMap).toList(growable: false);
  }

  @override
  Future<void> replaceFor(PeriodRange period, List<AppUsage> items) async {
    final Database db = await _database.database;
    await db.transaction((Transaction txn) async {
      await txn.delete(
        'app_usages',
        where: 'period = ?',
        whereArgs: <Object?>[period.name],
      );
      for (int i = 0; i < items.length; i++) {
        final AppUsage item = items[i];
        await txn.insert(
          'app_usages',
          AppUsage(
            period: period,
            name: item.name,
            gb: item.gb,
            label: item.label,
            colorValue: item.colorValue,
            hotspot: item.hotspot,
            sort: i,
            updatedAt: item.updatedAt,
            demo: item.demo,
            dirty: item.dirty,
          ).toMap(),
        );
      }
    });
  }
}

final Provider<AppUsageRepository> appUsageRepositoryProvider =
    Provider<AppUsageRepository>((Ref ref) {
  return LocalAppUsageRepository(ref.watch(appDatabaseProvider));
});
