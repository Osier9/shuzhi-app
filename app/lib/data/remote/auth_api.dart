import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/errors/app_exception.dart';
import '../models/auth_user.dart';
import 'api_client.dart';
import 'api_error_mapper.dart';

class LoginResult {
  const LoginResult({required this.token, required this.user});

  final String token;
  final AuthUser user;
}

class AuthApi {
  AuthApi(this._dio);

  final Dio _dio;

  Future<AuthUser> register({
    required String username,
    required String password,
  }) async {
    final Map<String, dynamic> data = await _post(
      '/auth/register',
      data: <String, dynamic>{'username': username, 'password': password},
    );
    return AuthUser.fromJson(data);
  }

  Future<LoginResult> login({
    required String username,
    required String password,
  }) async {
    final Map<String, dynamic> data = await _post(
      '/auth/login',
      data: <String, dynamic>{'username': username, 'password': password},
    );
    return LoginResult(
      token: data['token'] as String,
      user: AuthUser.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  Future<AuthUser> me() async {
    try {
      final Response<dynamic> response = await _dio.get<dynamic>(
        '/auth/me',
        options: Options(extra: <String, dynamic>{requiresAuthKey: true}),
      );
      return AuthUser.fromJson(_unwrap(response));
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> deleteAccount(String password) async {
    try {
      await _dio.delete<dynamic>(
        '/auth/me',
        data: <String, dynamic>{'password': password},
        options: Options(extra: <String, dynamic>{requiresAuthKey: true}),
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<Map<String, dynamic>> _post(
    String path, {
    required Map<String, dynamic> data,
  }) async {
    try {
      final Response<dynamic> response = await _dio.post<dynamic>(
        path,
        data: data,
      );
      return _unwrap(response);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Map<String, dynamic> _unwrap(Response<dynamic> response) {
    final dynamic body = response.data;
    if (body is Map<String, dynamic>) {
      final dynamic code = body['code'];
      if (code == AppConfig.codeOk) {
        final dynamic data = body['data'];
        if (data is Map<String, dynamic>) {
          return data;
        }
        return const <String, dynamic>{};
      }
      final dynamic message = body['message'];
      throw AppException(
        message is String && message.isNotEmpty ? message : '请求失败，请稍后重试',
        code: code is int ? code : null,
      );
    }
    throw const AppException('服务器响应格式异常');
  }
}

final Provider<AuthApi> authApiProvider = Provider<AuthApi>((Ref ref) {
  return AuthApi(ref.watch(dioProvider));
});
