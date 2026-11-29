import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/period_range.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/period_selection.dart';
import '../../../data/repositories/settings_repository.dart';
import 'dashboard_data.dart';
import 'dashboard_data_controller.dart';
import '../models/dashboard_view_data.dart';

/// 概览与明细的周期筛选完全独立，并各自持久化。
final NotifierProvider<OverviewPeriodController, PeriodSelection>
    overviewPeriodProvider =
    NotifierProvider<OverviewPeriodController, PeriodSelection>(
  OverviewPeriodController.new,
);

final NotifierProvider<DetailPeriodController, PeriodSelection>
    detailPeriodProvider =
    NotifierProvider<DetailPeriodController, PeriodSelection>(
  DetailPeriodController.new,
);

final Provider<TrafficSummary> overviewTrafficProvider =
    Provider<TrafficSummary>((Ref ref) {
  final PeriodSelection selection = ref.watch(overviewPeriodProvider);
  final DashboardData? data = ref.watch(dashboardDataProvider).value;
  return data?.summaryFor(selection) ?? TrafficSummary.empty;
});

final Provider<AppUsageListData> detailAppsProvider =
    Provider<AppUsageListData>((Ref ref) {
  final PeriodSelection selection = ref.watch(detailPeriodProvider);
  final DashboardData? data = ref.watch(dashboardDataProvider).value;
  return data?.appsFor(selection) ?? AppUsageListData.empty;
});

abstract class PersistedPeriodController extends Notifier<PeriodSelection> {
  bool _touched = false;
  bool _disposed = false;

  Future<PeriodSelection> load(SettingsRepository repository);

  Future<void> save(
    SettingsRepository repository,
    PeriodSelection selection,
  );

  @override
  PeriodSelection build() {
    ref.onDispose(() => _disposed = true);
    Future<void>.microtask(_hydrate);
    return const PeriodSelection();
  }

  Future<void> _hydrate() async {
    try {
      final PeriodSelection saved =
          await load(ref.read(settingsRepositoryProvider));
      if (!_disposed && !_touched) {
        state = saved;
      }
    } catch (_) {
      // 本地库不可用时保持默认“月”，不阻塞界面。
    }
  }

  void selectRange(PeriodRange range) {
    _touched = true;
    final DateTime now = DateTime.now();
    final PeriodSelection next = state.copyWith(
      range: range,
      from: state.from ?? now.subtract(const Duration(days: 6)),
      to: state.to ?? now,
    );
    state = next;
    _persist(next);
  }

  void selectCustomRange(DateTime from, DateTime to) {
    _touched = true;
    final PeriodSelection next = state.copyWith(
      range: PeriodRange.custom,
      from: startOfDay(from),
      to: startOfDay(to),
    );
    state = next;
    _persist(next);
  }

  void _persist(PeriodSelection selection) {
    unawaited(
      save(ref.read(settingsRepositoryProvider), selection)
          .catchError((Object _) {}),
    );
  }
}

class OverviewPeriodController extends PersistedPeriodController {
  @override
  Future<PeriodSelection> load(SettingsRepository repository) {
    return repository.readOverviewSelection();
  }

  @override
  Future<void> save(
    SettingsRepository repository,
    PeriodSelection selection,
  ) {
    return repository.saveOverviewSelection(selection);
  }
}

class DetailPeriodController extends PersistedPeriodController {
  @override
  Future<PeriodSelection> load(SettingsRepository repository) {
    return repository.readDetailSelection();
  }

  @override
  Future<void> save(
    SettingsRepository repository,
    PeriodSelection selection,
  ) {
    return repository.saveDetailSelection(selection);
  }
}
