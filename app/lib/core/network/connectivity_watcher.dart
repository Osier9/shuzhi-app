import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/sync/sync_controller.dart';

/// 网络连通性监听：
/// - 恢复在线时自动触发一次同步（推送离线期间的 dirty 数据）；
/// - 断网时把同步状态标记为「当前离线」。
class ConnectivityWatcher {
  ConnectivityWatcher(this._ref) {
    _subscription = Connectivity().onConnectivityChanged.listen(
      _onChanged,
      onError: (Object _) => _ref.read(syncControllerProvider.notifier),
    );
  }

  final Ref _ref;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _wasOffline = true; // 首个事件到来前视为离线，避免启动期误同步。

  void _onChanged(List<ConnectivityResult> results) {
    final bool offline = results.isEmpty ||
        results.every(
          (ConnectivityResult r) =>
              r == ConnectivityResult.none || r == ConnectivityResult.other,
        );
    final SyncController sync = _ref.read(syncControllerProvider.notifier);
    if (offline) {
      _wasOffline = true;
      sync.setOffline(true);
    } else if (_wasOffline) {
      _wasOffline = false;
      sync.setOffline(false);
      // 网络恢复：推送离线期间的修改。
      sync.syncNow(reason: SyncReason.connectivity);
    }
  }

  void dispose() {
    _subscription?.cancel();
  }
}

final Provider<ConnectivityWatcher> connectivityWatcherProvider =
    Provider<ConnectivityWatcher>((Ref ref) {
  final ConnectivityWatcher watcher = ConnectivityWatcher(ref);
  ref.onDispose(watcher.dispose);
  return watcher;
});
