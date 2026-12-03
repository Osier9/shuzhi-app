import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/errors/app_exception.dart';
import '../models/app_usage.dart';
import '../models/custom_site.dart';
import '../models/dashboard_snapshot.dart';
import '../models/event_item.dart';
import '../models/period_plan.dart';
import '../models/user_settings.dart';
import 'api_client.dart';
import 'api_error_mapper.dart';

/// `PUT /api/data/*` 集合级写入结果。
class PushResult {
  const PushResult({required this.applied, required this.updatedAt});

  /// false 表示服务端已有更新版本，本次写入被忽略（LWW）。
  final bool applied;
  final DateTime updatedAt;
}

/// `/api/data/*` 网络接口封装。
class DataApi {
  DataApi(this._dio);

  final Dio _dio;

  Future<DashboardSnapshot> fetchSnapshot() async {
    final Map<String, dynamic> data = await _get('/data/snapshot');
    return DashboardSnapshot.fromJson(data);
  }

  Future<PushResult> pushPeriods(List<PeriodPlan> plans) async {
    final Map<String, dynamic> data = await _put('/data/periods', <String, dynamic>{
      'updatedAt': _latest(plans.map((PeriodPlan p) => p.updatedAt)),
      'items': plans.map((PeriodPlan p) => p.toJson()).toList(),
    });
    return PushResult(
      applied: data['applied'] as bool? ?? true,
      updatedAt: DateTime.parse(data['updatedAt'] as String),
    );
  }

  Future<PushResult> pushApps(List<AppUsage> apps) async {
    final Map<String, dynamic> data = await _put('/data/apps', <String, dynamic>{
      'updatedAt': _latest(apps.map((AppUsage a) => a.updatedAt)),
      'items': apps.map((AppUsage a) => a.toJson()).toList(),
    });
    return PushResult(
      applied: data['applied'] as bool? ?? true,
      updatedAt: DateTime.parse(data['updatedAt'] as String),
    );
  }

  Future<void> pushEvents(List<EventItem> events) async {
    await _put('/data/events', <String, dynamic>{
      'items': events.map((EventItem e) => e.toJson()).toList(),
    });
  }

  Future<PushResult> pushSettings(UserSettings settings) async {
    final Map<String, dynamic> data = await _put('/data/settings', <String, dynamic>{
      'updatedAt': _format(settings.updatedAt),
      'intervalSec': settings.intervalSec,
      'dataWarn': settings.dataWarnPercent,
      'battWarn': settings.batteryWarnPercent,
    });
    return PushResult(
      applied: data['applied'] as bool? ?? true,
      updatedAt: DateTime.parse(data['updatedAt'] as String),
    );
  }

  /// 同步引擎直接以 JSON 形式推送设置（避免依赖 UI 层模型）。
  Future<void> pushSettingsRaw(Map<String, Object?> settingsJson) async {
    await _put('/data/settings', settingsJson);
  }

  Future<void> pushCustomSite(CustomSite site) async {
    await _post('/data/custom-sites', site.toJson());
  }

  /// [siteRef] 为服务端自增 id 或 clientUuid。
  Future<void> deleteCustomSite(String siteRef) async {
    try {
      await _dio.delete<dynamic>(
        '/data/custom-sites/$siteRef',
        options: Options(extra: <String, dynamic>{requiresAuthKey: true}),
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  String _format(DateTime time) => time.toUtc().toIso8601String();

  String _latest(Iterable<DateTime> times) {
    DateTime latest = DateTime.now().toUtc();
    for (final DateTime time in times) {
      final DateTime utc = time.toUtc();
      if (utc.isAfter(latest)) {
        latest = utc;
      }
    }
    return _format(latest);
  }

  Future<Map<String, dynamic>> _get(String path) async {
    try {
      final Response<dynamic> response = await _dio.get<dynamic>(
        path,
        options: Options(extra: <String, dynamic>{requiresAuthKey: true}),
      );
      return _unwrap(response);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<Map<String, dynamic>> _put(
    String path,
    Map<String, dynamic> data,
  ) async {
    try {
      final Response<dynamic> response = await _dio.put<dynamic>(
        path,
        data: data,
        options: Options(extra: <String, dynamic>{requiresAuthKey: true}),
      );
      return _unwrap(response);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> data,
  ) async {
    try {
      final Response<dynamic> response = await _dio.post<dynamic>(
        path,
        data: data,
        options: Options(extra: <String, dynamic>{requiresAuthKey: true}),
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

final Provider<DataApi> dataApiProvider = Provider<DataApi>((Ref ref) {
  return DataApi(ref.watch(dioProvider));
});
