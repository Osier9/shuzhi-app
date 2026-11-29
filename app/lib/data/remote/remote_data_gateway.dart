import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/custom_site.dart';
import '../models/dashboard_snapshot.dart';
import '../models/event_item.dart';
import '../models/period_plan.dart';

/// 云端数据网关。S9 实现 `/api/data/*` 后替换 [UnimplementedRemoteGateway]，
/// Repository 与 UI 无需改动。
abstract interface class RemoteDataGateway {
  Future<DashboardSnapshot> fetchSnapshot();

  Future<void> pushPeriods(List<PeriodPlan> plans, DateTime updatedAt);

  Future<void> pushEvents(List<EventItem> events);

  Future<void> pushCustomSites(List<CustomSite> sites);
}

class UnimplementedRemoteGateway implements RemoteDataGateway {
  const UnimplementedRemoteGateway();

  Never _notReady() {
    throw UnimplementedError('云端数据接口将在 S9 接入');
  }

  @override
  Future<DashboardSnapshot> fetchSnapshot() async => _notReady();

  @override
  Future<void> pushPeriods(List<PeriodPlan> plans, DateTime updatedAt) async =>
      _notReady();

  @override
  Future<void> pushEvents(List<EventItem> events) async => _notReady();

  @override
  Future<void> pushCustomSites(List<CustomSite> sites) async => _notReady();
}

final Provider<RemoteDataGateway> remoteDataGatewayProvider =
    Provider<RemoteDataGateway>((Ref ref) => const UnimplementedRemoteGateway());
