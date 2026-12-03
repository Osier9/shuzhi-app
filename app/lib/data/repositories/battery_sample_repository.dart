import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../local/app_database.dart';
import '../models/battery_sample.dart';

/// 本机电量采样仓库；仅本地，不进入云端同步。
abstract interface class BatterySampleRepository {
  Future<List<BatterySample>> listAll();

  Future<void> add(BatterySample sample);

  Future<void> deleteBefore(DateTime cutoff);
}

class LocalBatterySampleRepository implements BatterySampleRepository {
  LocalBatterySampleRepository(this._database);

  final AppDatabase _database;

  @override
  Future<List<BatterySample>> listAll() async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query(
      'battery_samples',
      orderBy: 'sampled_at ASC, id ASC',
    );
    return rows.map(BatterySample.fromMap).toList(growable: false);
  }

  @override
  Future<void> add(BatterySample sample) async {
    final Database db = await _database.database;
    await db.insert('battery_samples', sample.toMap());
  }

  @override
  Future<void> deleteBefore(DateTime cutoff) async {
    final Database db = await _database.database;
    await db.delete(
      'battery_samples',
      where: 'sampled_at < ?',
      whereArgs: <Object?>[cutoff.toUtc().toIso8601String()],
    );
  }
}

final Provider<BatterySampleRepository> batterySampleRepositoryProvider =
    Provider<BatterySampleRepository>((Ref ref) {
  return LocalBatterySampleRepository(ref.watch(appDatabaseProvider));
});

/// 电量采样版本号：每次落库自增，趋势页监听它刷新。
final NotifierProvider<BatterySamplesVersionNotifier, int>
    batterySamplesVersionProvider =
    NotifierProvider<BatterySamplesVersionNotifier, int>(
  BatterySamplesVersionNotifier.new,
);

class BatterySamplesVersionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state = state + 1;
}
