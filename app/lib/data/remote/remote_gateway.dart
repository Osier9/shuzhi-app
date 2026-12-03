import '../models/app_usage.dart';
import '../models/custom_site.dart';
import '../models/dashboard_snapshot.dart';
import '../models/event_item.dart';
import '../models/period_plan.dart';
import 'data_api.dart';

/// 云端数据网关：基于 `DataApi` 的 HTTP 实现。
/// 快照拉取与逐集合推送；结果由 `SyncController` 消费。
class HttpRemoteGateway {
  HttpRemoteGateway(this._api);

  final DataApi _api;

  Future<DashboardSnapshot> fetchSnapshot() => _api.fetchSnapshot();

  Future<void> pushPeriods(List<PeriodPlan> plans) async {
    if (plans.isEmpty) {
      return;
    }
    await _api.pushPeriods(plans);
  }

  Future<void> pushApps(List<AppUsage> apps) async {
    if (apps.isEmpty) {
      return;
    }
    await _api.pushApps(apps);
  }

  Future<void> pushEvents(List<EventItem> events) async {
    if (events.isEmpty) {
      return;
    }
    await _api.pushEvents(events);
  }

  Future<void> pushSettings(Map<String, Object?> settingsJson) async {
    if (settingsJson.isEmpty) {
      return;
    }
    await _api.pushSettingsRaw(settingsJson);
  }

  Future<void> pushCustomSites(List<CustomSite> sites) async {
    for (final CustomSite site in sites) {
      await _api.pushCustomSite(site);
    }
  }
}
