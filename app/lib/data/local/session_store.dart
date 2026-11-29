import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class RememberedCredentials {
  const RememberedCredentials({required this.username, required this.password});

  final String username;
  final String password;
}

/// 安全存储：JWT 与“记住密码”凭据。密码只存于系统密钥库，不落明文文件。
class SessionStore {
  SessionStore(this._storage);

  final FlutterSecureStorage _storage;

  static const String _tokenKey = 'auth_token';
  static const String _rememberedUsernameKey = 'remembered_username';
  static const String _rememberedPasswordKey = 'remembered_password';

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  Future<void> clearToken() => _storage.delete(key: _tokenKey);

  Future<RememberedCredentials?> readRemembered() async {
    final String? username = await _storage.read(key: _rememberedUsernameKey);
    final String? password = await _storage.read(key: _rememberedPasswordKey);
    if (username == null || username.isEmpty || password == null) {
      return null;
    }
    return RememberedCredentials(username: username, password: password);
  }

  Future<void> saveRemembered(String username, String password) async {
    await _storage.write(key: _rememberedUsernameKey, value: username);
    await _storage.write(key: _rememberedPasswordKey, value: password);
  }

  Future<void> clearRemembered() async {
    await _storage.delete(key: _rememberedUsernameKey);
    await _storage.delete(key: _rememberedPasswordKey);
  }

  Future<void> clearAll() async {
    await _storage.delete(key: _tokenKey);
    await clearRemembered();
  }
}
