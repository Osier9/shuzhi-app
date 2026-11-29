import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:resource_sentinel/data/local/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// 测试环境使用 FFI 版 SQLite（桌面 VM 无 sqflite 原生插件）。
void initTestDatabaseFactory() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
}

AppDatabase inMemoryDatabase() =>
    AppDatabase(path: inMemoryDatabasePath);

/// 文件库，用于验证关闭重开后数据仍在。
Future<(AppDatabase, Directory)> temporaryDatabase() async {
  final Directory dir =
      await Directory.systemTemp.createTemp('resource_sentinel_test_');
  final AppDatabase database =
      AppDatabase(path: p.join(dir.path, 'test.db'));
  return (database, dir);
}
