import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/constants/period_range.dart';
import '../local/app_database.dart';
import '../models/period_plan.dart';

/// 日/周/月三套套餐数据，服务端同步在 S9 通过同一接口扩展。
abstract interface class PeriodRepository {
  Future<Map<PeriodRange, PeriodPlan>> getAll();

  Future<PeriodPlan?> get(PeriodRange period);

  Future<void> save(PeriodPlan plan);
}

class LocalPeriodRepository implements PeriodRepository {
  LocalPeriodRepository(this._database);

  final AppDatabase _database;

  @override
  Future<Map<PeriodRange, PeriodPlan>> getAll() async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query('period_plans');
    final Map<PeriodRange, PeriodPlan> result =
        <PeriodRange, PeriodPlan>{};
    for (final Map<String, Object?> row in rows) {
      final PeriodPlan plan = PeriodPlan.fromMap(row);
      result[plan.period] = plan;
    }
    return result;
  }

  @override
  Future<PeriodPlan?> get(PeriodRange period) async {
    if (!period.isPreset) {
      return null;
    }
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query(
      'period_plans',
      where: 'period = ?',
      whereArgs: <Object?>[period.name],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return PeriodPlan.fromMap(rows.first);
  }

  @override
  Future<void> save(PeriodPlan plan) async {
    if (!plan.period.isPreset) {
      throw ArgumentError('自定义区间不单独存储套餐');
    }
    final Database db = await _database.database;
    await db.insert(
      'period_plans',
      plan.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}

final Provider<PeriodRepository> periodRepositoryProvider =
    Provider<PeriodRepository>((Ref ref) {
  return LocalPeriodRepository(ref.watch(appDatabaseProvider));
});
