import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// 轻量界面状态存储。
///
/// TODO(S4): 迁入 sqflite 的 `settings` 表，与页面筛选状态统一管理。
class UiStateStore {
  UiStateStore(this._storage);

  final FlutterSecureStorage _storage;

  static const String _lastPageKey = 'ui_dashboard_last_page';

  Future<int> readLastPage() async {
    final String? raw = await _storage.read(key: _lastPageKey);
    final int? value = int.tryParse(raw ?? '');
    if (value == null) {
      return 0;
    }
    return value.clamp(0, 2);
  }

  Future<void> saveLastPage(int index) {
    return _storage.write(key: _lastPageKey, value: index.toString());
  }
}

final Provider<UiStateStore> uiStateStoreProvider = Provider<UiStateStore>(
  (Ref ref) => UiStateStore(const FlutterSecureStorage()),
);
