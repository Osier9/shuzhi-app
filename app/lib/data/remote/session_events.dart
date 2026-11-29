import 'dart:async';

/// 会话级事件总线：网络层检测到 401 时通知登录态控制器。
class SessionEvents {
  final StreamController<void> _unauthorized =
      StreamController<void>.broadcast();

  Stream<void> get onUnauthorized => _unauthorized.stream;

  void notifyUnauthorized() {
    if (!_unauthorized.isClosed) {
      _unauthorized.add(null);
    }
  }

  void dispose() {
    _unauthorized.close();
  }
}
