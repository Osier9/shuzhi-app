import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resource_sentinel/core/errors/app_exception.dart';
import 'package:resource_sentinel/data/models/auth_user.dart';
import 'package:resource_sentinel/data/remote/auth_api.dart';

/// 真机/本地联调用例：需要 `server` 已启动并执行过迁移。
///
/// 运行：
/// flutter test --dart-define=LIVE_API=1 test/live/auth_api_live_test.dart
const bool _live = bool.fromEnvironment('LIVE_API');

void main() {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'http://127.0.0.1:3000/api',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      contentType: Headers.jsonContentType,
    ),
  );
  final AuthApi api = AuthApi(dio);
  final String username = 'live_${DateTime.now().millisecondsSinceEpoch}';
  const String password = 'live_pass_123';

  test(
    '注册 → 登录 → 当前用户 → 注销 全链路',
    () async {
      // 注册
      final AuthUser registered = await api.register(
        username: username,
        password: password,
      );
      expect(registered.username, username);
      expect(registered.id, greaterThan(0));

      // 重复注册 → 1004
      await expectLater(
        api.register(username: username, password: password),
        throwsA(
          isA<AppException>().having(
            (AppException e) => e.code,
            'code',
            1004,
          ),
        ),
      );

      // 错误密码 → 1005
      await expectLater(
        api.login(username: username, password: 'wrong_pass'),
        throwsA(
          isA<AppException>().having(
            (AppException e) => e.code,
            'code',
            1005,
          ),
        ),
      );

      // 登录
      final LoginResult result = await api.login(
        username: username,
        password: password,
      );
      expect(result.token, isNotEmpty);
      expect(result.user.username, username);

      // 当前用户
      dio.options.headers['Authorization'] = 'Bearer ${result.token}';
      final AuthUser me = await api.me();
      expect(me.id, registered.id);

      // 注销（密码错误 → 1005，再正确注销）
      await expectLater(
        api.deleteAccount('wrong_pass'),
        throwsA(isA<AppException>()),
      );
      await api.deleteAccount(password);

      // 注销后令牌失效 → 1002
      await expectLater(
        api.me(),
        throwsA(
          isA<AppException>().having(
            (AppException e) => e.code,
            'code',
            1002,
          ),
        ),
      );
    },
    skip: _live ? false : '需要本地服务：--dart-define=LIVE_API=1',
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
