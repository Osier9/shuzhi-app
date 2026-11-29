import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/errors/app_exception.dart';
import '../local/session_store.dart';
import '../models/auth_user.dart';
import '../remote/api_client.dart';
import '../remote/auth_api.dart';

abstract interface class AuthRepository {
  Future<AuthUser?> restoreSession();

  Future<AuthUser> login({
    required String username,
    required String password,
    required bool remember,
  });

  Future<void> register({
    required String username,
    required String password,
  });

  Future<void> logout();

  Future<void> deleteAccount(String password);

  Future<RememberedCredentials?> readRemembered();

  Future<void> clearSession();
}

class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._api, this._store);

  final AuthApi _api;
  final SessionStore _store;

  @override
  Future<AuthUser?> restoreSession() async {
    final String? token = await _store.readToken();
    if (token == null || token.isEmpty) {
      return null;
    }
    try {
      return await _api.me();
    } on AppException catch (error) {
      if (error.code == AppConfig.codeUnauthorized) {
        await _store.clearToken();
      }
      rethrow;
    }
  }

  @override
  Future<AuthUser> login({
    required String username,
    required String password,
    required bool remember,
  }) async {
    final LoginResult result = await _api.login(
      username: username,
      password: password,
    );
    await _store.saveToken(result.token);
    if (remember) {
      await _store.saveRemembered(username, password);
    } else {
      await _store.clearRemembered();
    }
    return result.user;
  }

  @override
  Future<void> register({
    required String username,
    required String password,
  }) async {
    await _api.register(username: username, password: password);
  }

  @override
  Future<void> logout() => _store.clearToken();

  @override
  Future<void> deleteAccount(String password) async {
    await _api.deleteAccount(password);
    await _store.clearAll();
  }

  @override
  Future<RememberedCredentials?> readRemembered() => _store.readRemembered();

  @override
  Future<void> clearSession() => _store.clearToken();
}

final Provider<AuthRepository> authRepositoryProvider =
    Provider<AuthRepository>((Ref ref) {
  return HttpAuthRepository(
    ref.watch(authApiProvider),
    ref.watch(sessionStoreProvider),
  );
});
