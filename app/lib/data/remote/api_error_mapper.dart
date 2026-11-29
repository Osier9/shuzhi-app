import 'package:dio/dio.dart';

import '../../core/errors/app_exception.dart';

/// 将 Dio 异常转换为统一的 AppException，保证界面拿到可读中文提示。
AppException mapDioException(DioException error) {
  final Response<dynamic>? response = error.response;
  final dynamic body = response?.data;
  if (body is Map<String, dynamic>) {
    final dynamic message = body['message'];
    final dynamic code = body['code'];
    if (message is String && message.isNotEmpty) {
      return AppException(
        message,
        code: code is int ? code : null,
        cause: error,
      );
    }
  }

  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return NetworkException('连接超时，请检查网络后重试', cause: error);
    case DioExceptionType.connectionError:
      return NetworkException('无法连接服务器，请检查网络', cause: error);
    case DioExceptionType.cancel:
      return const AppException('请求已取消');
    case DioExceptionType.badCertificate:
      return const NetworkException('服务器证书校验失败');
    case DioExceptionType.badResponse:
      final int? status = response?.statusCode;
      return AppException(
        status == null ? '请求失败，请稍后重试' : '请求失败（$status）',
        cause: error,
      );
    case DioExceptionType.unknown:
      return NetworkException('网络异常，请稍后重试', cause: error);
  }
}
