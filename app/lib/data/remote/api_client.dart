import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/config/app_config.dart';
import '../local/session_store.dart';
import 'session_events.dart';

/// 请求标记：为 true 时自动附加 Authorization，并在 401 时触发全局登出。
const String requiresAuthKey = 'requiresAuth';

final Provider<SessionEvents> sessionEventsProvider =
    Provider<SessionEvents>((Ref ref) {
  final SessionEvents events = SessionEvents();
  ref.onDispose(events.dispose);
  return events;
});

final Provider<SessionStore> sessionStoreProvider =
    Provider<SessionStore>((Ref ref) {
  return SessionStore(const FlutterSecureStorage());
});

final Provider<Dio> dioProvider = Provider<Dio>((Ref ref) {
  final SessionStore store = ref.watch(sessionStoreProvider);
  final SessionEvents events = ref.watch(sessionEventsProvider);

  final Dio dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) async {
        if (options.extra[requiresAuthKey] == true) {
          final String? token = await store.readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        }
        handler.next(options);
      },
      onError: (DioException error, ErrorInterceptorHandler handler) {
        final bool authenticatedRequest =
            error.requestOptions.extra[requiresAuthKey] == true;
        if (authenticatedRequest && error.response?.statusCode == 401) {
          events.notifyUnauthorized();
        }
        handler.next(error);
      },
    ),
  );

  return dio;
});
