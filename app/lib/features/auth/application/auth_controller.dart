import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/auth_user.dart';
import '../../../data/remote/api_client.dart';
import '../../../data/remote/session_events.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/sync/sync_controller.dart';
import 'auth_state.dart';

final NotifierProvider<AuthController, AuthState> authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);

class AuthController extends Notifier<AuthState> {
  bool _disposed = false;

  @override
  AuthState build() {
    ref.onDispose(() => _disposed = true);

    final SessionEvents events = ref.watch(sessionEventsProvider);
    final StreamSubscription<void> subscription =
        events.onUnauthorized.listen((_) => _handleUnauthorized());
    ref.onDispose(subscription.cancel);

    Future<void>.microtask(_restoreSession);
    return const AuthState.checking();
  }

  Future<void> _restoreSession() async {
    final AuthRepository repository = ref.read(authRepositoryProvider);
    try {
      final AuthUser? user = await repository.restoreSession();
      if (user != null) {
        _set(AuthState.authenticated(user));
        // 恢复会话后同步：推 dirty 数据、拉云端快照。
        unawaited(
          ref
              .read(syncControllerProvider.notifier)
              .syncNow(reason: SyncReason.login)
              .catchError((Object _) {}),
        );
      } else {
        _set(const AuthState.unauthenticated());
      }
    } catch (_) {
      // 令牌失效或网络异常都回登录页；网络异常时保留令牌，下次启动重试。
      _set(const AuthState.unauthenticated());
    }
  }

  Future<AuthUser> login({
    required String username,
    required String password,
    required bool remember,
  }) async {
    final AuthUser user = await ref.read(authRepositoryProvider).login(
          username: username,
          password: password,
          remember: remember,
        );
    _set(AuthState.authenticated(user));
    // 登录成功后同步：先推本地 dirty，再拉云端快照。
    unawaited(
      ref
          .read(syncControllerProvider.notifier)
          .syncNow(reason: SyncReason.login)
          .catchError((Object _) {}),
    );
    return user;
  }

  Future<void> register({
    required String username,
    required String password,
  }) {
    return ref.read(authRepositoryProvider).register(
          username: username,
          password: password,
        );
  }

  Future<void> logout() async {
    try {
      await ref.read(authRepositoryProvider).logout();
    } finally {
      _set(const AuthState.unauthenticated());
    }
  }

  void _handleUnauthorized() {
    if (_disposed) {
      return;
    }
    _set(const AuthState.unauthenticated());
    unawaited(
      ref.read(authRepositoryProvider).clearSession().catchError((_) {}),
    );
  }

  void _set(AuthState next) {
    if (!_disposed) {
      state = next;
    }
  }
}
