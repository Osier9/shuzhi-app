import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../local/app_database.dart';
import '../models/custom_site.dart';
import '../models/model_utils.dart';

abstract interface class CustomSiteRepository {
  Future<List<CustomSite>> listActive();

  Future<void> upsert(CustomSite site);

  Future<void> softDelete(String clientUuid);
}

class LocalCustomSiteRepository implements CustomSiteRepository {
  LocalCustomSiteRepository(this._database);

  final AppDatabase _database;

  @override
  Future<List<CustomSite>> listActive() async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query(
      'custom_sites',
      where: 'deleted_at IS NULL',
      orderBy: 'sort ASC, updated_at ASC',
    );
    return rows.map(CustomSite.fromMap).toList(growable: false);
  }

  @override
  Future<void> upsert(CustomSite site) async {
    final Database db = await _database.database;
    await db.insert(
      'custom_sites',
      site.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> softDelete(String clientUuid) async {
    final Database db = await _database.database;
    await db.update(
      'custom_sites',
      <String, Object?>{'deleted_at': isoNow(), 'updated_at': isoNow(), 'dirty': 1},
      where: 'client_uuid = ?',
      whereArgs: <Object?>[clientUuid],
    );
  }
}

final Provider<CustomSiteRepository> customSiteRepositoryProvider =
    Provider<CustomSiteRepository>((Ref ref) {
  return LocalCustomSiteRepository(ref.watch(appDatabaseProvider));
});
