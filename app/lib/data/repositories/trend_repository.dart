import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/constants/period_range.dart';
import '../local/app_database.dart';
import '../models/trend_point.dart';

/// 设备本地趋势数据，S7 接入真实统计，不进入云端同步。
abstract interface class TrendRepository {
  Future<List<TrendPoint>> listFor(PeriodRange period);

  Future<void> replaceFor(PeriodRange period, List<TrendPoint> points);
}

class LocalTrendRepository implements TrendRepository {
  LocalTrendRepository(this._database);

  final AppDatabase _database;

  @override
  Future<List<TrendPoint>> listFor(PeriodRange period) async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query(
      'trend_points',
      where: 'period = ?',
      whereArgs: <Object?>[period.name],
      orderBy: 'recorded_at ASC, id ASC',
    );
    return rows.map(TrendPoint.fromMap).toList(growable: false);
  }

  @override
  Future<void> replaceFor(PeriodRange period, List<TrendPoint> points) async {
    final Database db = await _database.database;
    await db.transaction((Transaction txn) async {
      await txn.delete(
        'trend_points',
        where: 'period = ?',
        whereArgs: <Object?>[period.name],
      );
      for (final TrendPoint point in points) {
        await txn.insert('trend_points', point.toMap());
      }
    });
  }
}

final Provider<TrendRepository> trendRepositoryProvider =
    Provider<TrendRepository>((Ref ref) {
  return LocalTrendRepository(ref.watch(appDatabaseProvider));
});
