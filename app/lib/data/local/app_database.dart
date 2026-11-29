import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/user_settings.dart';
import 'demo_seed.dart';

/// 本地 SQLite 库（全项目唯一本地库）。
///
/// 表结构见 `docs/schema.md`；同步字段 `updated_at`、`dirty`、
/// `deleted_at`、`client_uuid` 在 S4 预留，S9 接入云同步。
class AppDatabase {
  AppDatabase({this.path});

  static const String fileName = 'resource_sentinel.db';
  static const int schemaVersion = 1;

  /// 测试可传入 `inMemoryDatabasePath`。
  final String? path;

  Database? _database;

  Future<Database> get database async {
    return _database ??= await _open();
  }

  Future<Database> _open() async {
    final String dbPath =
        path ?? p.join(await getDatabasesPath(), fileName);
    return openDatabase(
      dbPath,
      version: schemaVersion,
      onCreate: (Database db, int version) async {
        final Batch batch = db.batch();
        for (final String statement in _schemaStatements) {
          batch.execute(statement);
        }
        await batch.commit(noResult: true);
        await db.insert('settings', UserSettings.defaults().toMap());
        await seedDemoData(db);
      },
    );
  }

  Future<void> close() async {
    final Database? db = _database;
    _database = null;
    await db?.close();
  }

  static const List<String> _schemaStatements = <String>[
    '''
    CREATE TABLE period_plans (
      period TEXT PRIMARY KEY,
      carrier TEXT NOT NULL,
      total REAL NOT NULL,
      used REAL NOT NULL,
      today REAL NOT NULL,
      demo INTEGER NOT NULL DEFAULT 0,
      updated_at TEXT NOT NULL,
      dirty INTEGER NOT NULL DEFAULT 0
    )
    ''',
    '''
    CREATE TABLE app_usages (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      period TEXT NOT NULL,
      app_name TEXT NOT NULL,
      gb REAL NOT NULL,
      color TEXT NOT NULL,
      label TEXT NOT NULL,
      hotspot INTEGER NOT NULL DEFAULT 0,
      sort INTEGER NOT NULL DEFAULT 0,
      demo INTEGER NOT NULL DEFAULT 0,
      updated_at TEXT NOT NULL,
      dirty INTEGER NOT NULL DEFAULT 0
    )
    ''',
    'CREATE INDEX idx_app_usages_period ON app_usages(period, sort)',
    '''
    CREATE TABLE events (
      client_uuid TEXT PRIMARY KEY,
      title TEXT NOT NULL,
      date TEXT NOT NULL,
      time TEXT,
      done INTEGER NOT NULL DEFAULT 0,
      fired INTEGER NOT NULL DEFAULT 0,
      remind_enabled INTEGER NOT NULL DEFAULT 1,
      snooze_until TEXT,
      reminded_at TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      deleted_at TEXT,
      dirty INTEGER NOT NULL DEFAULT 1
    )
    ''',
    'CREATE INDEX idx_events_date ON events(date, time)',
    '''
    CREATE TABLE custom_sites (
      client_uuid TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      url TEXT NOT NULL,
      sort INTEGER NOT NULL DEFAULT 0,
      updated_at TEXT NOT NULL,
      deleted_at TEXT,
      dirty INTEGER NOT NULL DEFAULT 1
    )
    ''',
    '''
    CREATE TABLE settings (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      interval_sec INTEGER NOT NULL,
      data_warn INTEGER NOT NULL,
      batt_warn INTEGER NOT NULL,
      last_page INTEGER NOT NULL DEFAULT 0,
      overview_range TEXT NOT NULL DEFAULT 'month',
      overview_from TEXT,
      overview_to TEXT,
      detail_range TEXT NOT NULL DEFAULT 'month',
      detail_from TEXT,
      detail_to TEXT,
      updated_at TEXT NOT NULL,
      dirty INTEGER NOT NULL DEFAULT 0
    )
    ''',
    '''
    CREATE TABLE trend_points (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      period TEXT NOT NULL,
      bucket TEXT NOT NULL,
      traffic_mb REAL NOT NULL,
      battery_percent REAL,
      recorded_at TEXT NOT NULL
    )
    ''',
    'CREATE INDEX idx_trend_points_period ON trend_points(period, recorded_at)',
    '''
    CREATE TABLE battery_samples (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      level INTEGER NOT NULL,
      charging INTEGER NOT NULL DEFAULT 0,
      sampled_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE sync_meta (
      key TEXT PRIMARY KEY,
      value TEXT
    )
    ''',
  ];
}

final Provider<AppDatabase> appDatabaseProvider = Provider<AppDatabase>(
  (Ref ref) {
    final AppDatabase appDatabase = AppDatabase();
    ref.onDispose(() {
      unawaited(appDatabase.close());
    });
    return appDatabase;
  },
);
