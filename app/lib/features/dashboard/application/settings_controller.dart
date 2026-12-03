import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/user_settings.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/sync/sync_controller.dart';

/// 设置状态：包含服务端同步的偏好（间隔/阈值）与纯本地状态。
class SettingsState {
  const SettingsState({this.settings, this.loading = true});

  /// null 表示尚未从本地库加载。
  final UserSettings? settings;
  final bool loading;

  SettingsState copyWith({UserSettings? settings, bool? loading}) {
    return SettingsState(
      settings: settings ?? this.settings,
      loading: loading ?? this.loading,
    );
  }
}

/// 偏好设置控制器：加载与保存刷新间隔、告警阈值。
class SettingsController extends Notifier<SettingsState> {
  @override
  SettingsState build() {
    Future<void>.microtask(_load);
    return const SettingsState();
  }

  Future<void> _load() async {
    try {
      final UserSettings settings =
          await ref.read(settingsRepositoryProvider).read();
      state = SettingsState(settings: settings, loading: false);
    } on Object {
      // 本地库不可用时保持默认值。
      state = SettingsState(settings: UserSettings.defaults(), loading: false);
    }
  }

  /// 保存刷新间隔（2–60 秒）。
  Future<bool> saveIntervalSec(int seconds) async {
    return _save((UserSettings s) => s.copyWith(
          intervalSec: seconds.clamp(
            AppConstants.minRefreshSeconds,
            AppConstants.maxRefreshSeconds,
          ),
        ));
  }

  /// 保存流量告警阈值（1–100%）。
  Future<bool> saveDataWarnPercent(int percent) async {
    return _save((UserSettings s) => s.copyWith(
          dataWarnPercent: percent.clamp(
            AppRefreshLimits.minWarnPercent,
            AppRefreshLimits.maxWarnPercent,
          ),
        ));
  }

  /// 保存电量告警阈值（1–100%）。
  Future<bool> saveBatteryWarnPercent(int percent) async {
    return _save((UserSettings s) => s.copyWith(
          batteryWarnPercent: percent.clamp(
            AppRefreshLimits.minWarnPercent,
            AppRefreshLimits.maxWarnPercent,
          ),
        ));
  }

  Future<bool> _save(UserSettings Function(UserSettings) mutate) async {
    final UserSettings? current = state.settings;
    if (current == null) {
      return false;
    }
    final UserSettings next = mutate(current);
    state = SettingsState(settings: next, loading: false);
    try {
      await ref.read(settingsRepositoryProvider).save(next);
      ref.read(syncControllerProvider.notifier).markDirty();
      return true;
    } on Object {
      // 回滚内存状态，提示失败。
      state = SettingsState(settings: current, loading: false);
      return false;
    }
  }
}

final NotifierProvider<SettingsController, SettingsState>
    settingsControllerProvider =
    NotifierProvider<SettingsController, SettingsState>(
  SettingsController.new,
);

abstract final class AppRefreshLimits {
  static const int minIntervalSec = 2;
  static const int maxIntervalSec = 60;
  static const int minWarnPercent = 1;
  static const int maxWarnPercent = 100;
}
