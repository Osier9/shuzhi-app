/// 统一业务异常。错误码与接口文档保持一致。
class AppException implements Exception {
  const AppException(this.message, {this.code, this.cause});

  final String message;
  final int? code;
  final Object? cause;

  @override
  String toString() => 'AppException(code: $code, message: $message)';
}

class ValidationException extends AppException {
  const ValidationException(super.message, {super.cause});
}

class AuthException extends AppException {
  const AuthException(super.message, {super.code = 1002, super.cause});
}

class NetworkException extends AppException {
  const NetworkException(super.message, {super.cause});
}
