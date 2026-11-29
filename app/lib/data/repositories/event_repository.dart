import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../local/app_database.dart';
import '../models/event_item.dart';
import '../models/model_utils.dart';

/// 事件待办的本地读写，S5 接入交互，S9 接入逐条同步。
abstract interface class EventRepository {
  Future<List<EventItem>> listActive();

  Future<EventItem?> find(String clientUuid);

  Future<void> upsert(EventItem item);

  Future<void> softDelete(String clientUuid);
}

class LocalEventRepository implements EventRepository {
  LocalEventRepository(this._database);

  final AppDatabase _database;

  @override
  Future<List<EventItem>> listActive() async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query(
      'events',
      where: 'deleted_at IS NULL',
      orderBy: 'done ASC, date ASC, time ASC',
    );
    return rows.map(EventItem.fromMap).toList(growable: false);
  }

  @override
  Future<EventItem?> find(String clientUuid) async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query(
      'events',
      where: 'client_uuid = ?',
      whereArgs: <Object?>[clientUuid],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return EventItem.fromMap(rows.first);
  }

  @override
  Future<void> upsert(EventItem item) async {
    final Database db = await _database.database;
    await db.insert(
      'events',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> softDelete(String clientUuid) async {
    final Database db = await _database.database;
    await db.update(
      'events',
      <String, Object?>{
        'deleted_at': isoNow(),
        'updated_at': isoNow(),
        'dirty': 1,
      },
      where: 'client_uuid = ?',
      whereArgs: <Object?>[clientUuid],
    );
  }
}

final Provider<EventRepository> eventRepositoryProvider =
    Provider<EventRepository>((Ref ref) {
  return LocalEventRepository(ref.watch(appDatabaseProvider));
});
