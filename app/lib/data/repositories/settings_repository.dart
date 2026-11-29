import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/utils/date_utils.dart';
import '../local/app_database.dart';
import '../models/period_selection.dart';
import '../models/user_settings.dart';

/// 设置与界面状态。周期筛选、上次页面属于设备本地状态，
/// 只更新对应列，不影响服务端同步的 `updated_at/dirty`。
abstract interface class SettingsRepository {
  Future<UserSettings> read();

  Future<void> save(UserSettings settings);

  Future<int> readLastPage();

  Future<void> saveLastPage(int index);

  Future<PeriodSelection> readOverviewSelection();

  Future<void> saveOverviewSelection(PeriodSelection selection);

  Future<PeriodSelection> readDetailSelection();

  Future<void> saveDetailSelection(PeriodSelection selection);
}

class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository(this._database);

  final AppDatabase _database;

  static const String _table = 'settings';

  Future<Map<String, Object?>> _row() async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query(
      _table,
      where: 'id = 1',
      limit: 1,
    );
    if (rows.isNotEmpty) {
      return rows.first;
    }
    final UserSettings defaults = UserSettings.defaults();
    await db.insert(_table, defaults.toMap());
    return defaults.toMap();
  }

  @override
  Future<UserSettings> read() async => UserSettings.fromMap(await _row());

  @override
  Future<void> save(UserSettings settings) async {
    final Database db = await _database.database;
    await db.insert(
      _table,
      settings.copyWith(updatedAt: DateTime.now(), dirty: true).toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<int> readLastPage() async {
    final Object? value = (await _row())['last_page'];
    return (value as int? ?? 0).clamp(0, 2);
  }

  @override
  Future<void> saveLastPage(int index) async {
    final Database db = await _database.database;
    await db.update(
      _table,
      <String, Object?>{'last_page': index.clamp(0, 2)},
      where: 'id = 1',
    );
  }

  @override
  Future<PeriodSelection> readOverviewSelection() async {
    return UserSettings.fromMap(await _row()).overview;
  }

  @override
  Future<void> saveOverviewSelection(PeriodSelection selection) {
    return _updateSelection('overview', selection);
  }

  @override
  Future<PeriodSelection> readDetailSelection() async {
    return UserSettings.fromMap(await _row()).detail;
  }

  @override
  Future<void> saveDetailSelection(PeriodSelection selection) {
    return _updateSelection('detail', selection);
  }

  Future<void> _updateSelection(
    String prefix,
    PeriodSelection selection,
  ) async {
    final Database db = await _database.database;
    await db.update(
      _table,
      <String, Object?>{
        '${prefix}_range': selection.range.name,
        '${prefix}_from':
            selection.from == null ? null : formatIsoDate(selection.from!),
        '${prefix}_to':
            selection.to == null ? null : formatIsoDate(selection.to!),
      },
      where: 'id = 1',
    );
  }
}

final Provider<SettingsRepository> settingsRepositoryProvider =
    Provider<SettingsRepository>((Ref ref) {
  return LocalSettingsRepository(ref.watch(appDatabaseProvider));
});
