/// 应用运行配置。
///
/// 默认指向 Android 模拟器访问宿主机的地址；真机调试时通过
/// `--dart-define=API_BASE_URL=http://<局域网 IP>:3000/api` 覆盖。
/// 生产环境必须使用 HTTPS。
abstract final class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/api',
  );

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);

  /// 服务端错误码，与 docs/api.md 保持一致。
  static const int codeOk = 0;
  static const int codeInvalidParams = 1001;
  static const int codeUnauthorized = 1002;
  static const int codeForbidden = 1003;
  static const int codeUsernameTaken = 1004;
  static const int codeBadCredentials = 1005;
  static const int codeTooManyRequests = 1006;
}
