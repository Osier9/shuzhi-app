import 'dart:async';

import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/battery_sample.dart';
import '../../../data/repositories/battery_sample_repository.dart';
import 'battery_rules.dart';

export 'battery_rules.dart' show BatteryInfo;

/// 设备状态展示数据（网络 / 屏幕 / 存储）。`demo` 字段用于标注。
class DeviceStatusInfo {
  const DeviceStatusInfo({
    required this.networkLabel,
    required this.networkOnline,
    required this.screenLabel,
    required this.storageLabel,
    required this.networkDemo,
    required this.storageDemo,
  });

  final String networkLabel;
  final bool networkOnline;
  final String screenLabel;
  final String storageLabel;
  final bool networkDemo;
  final bool storageDemo;

  static const DeviceStatusInfo loading = DeviceStatusInfo(
    networkLabel: '检测中…',
    networkOnline: false,
    screenLabel: '--',
    storageLabel: '--',
    networkDemo: true,
    storageDemo: true,
  );
}

/// 电量状态（供电量卡与采样共用）。
final NotifierProvider<BatteryController, BatteryInfo> batteryControllerProvider =
    NotifierProvider<BatteryController, BatteryInfo>(BatteryController.new);

/// 设备状态（网络 / 屏幕 / 存储）。
final NotifierProvider<DeviceStatusController, DeviceStatusInfo>
    deviceStatusProvider =
    NotifierProvider<DeviceStatusController, DeviceStatusInfo>(
  DeviceStatusController.new,
);

class BatteryController extends Notifier<BatteryInfo> {
  StreamSubscription<BatteryState>? _stateSubscription;
  Timer? _pollTimer;
  List<BatterySample> _samples = <BatterySample>[];
  bool _disposed = false;

  @override
  BatteryInfo build() {
    ref.onDispose(() {
      _disposed = true;
      _stateSubscription?.cancel();
      _pollTimer?.cancel();
    });

    Future<void>.microtask(_start);
    return const BatteryInfo(
      level: 76,
      charging: false,
      full: false,
      demo: true,
      remainingMinutes: 390,
    );
  }

  Future<void> _start() async {
    final Battery battery = Battery();
    try {
      final int level = await battery.batteryLevel;
      final BatteryState batteryState = await battery.batteryState;
      if (_disposed) {
        return;
      }
      await _apply(level, _isCharging(batteryState));
      await _loadSamples();

      _stateSubscription = battery.onBatteryStateChanged.listen(
        (BatteryState next) async {
          final int level;
          try {
            level = await battery.batteryLevel;
          } on Object {
            return;
          }
          await _apply(level, _isCharging(next));
        },
      );

      // 按设置间隔兜底轮询，覆盖部分设备不回调的情况。
      _restartPollTimer();
    } on Object {
      // 插件不可用：保留示例值，界面标注“示例”。
    }
  }

  Future<void> _loadSamples() async {
    // S7：启动时从本地库恢复历史采样，保证重启后估算可用。
    try {
      final BatterySampleRepository repository =
          ref.read(batterySampleRepositoryProvider);
      final List<BatterySample> stored = await repository.listAll();
      if (_disposed) {
        return;
      }
      _samples = BatteryRules.trimSamples(stored);
      if (_samples.length >= 2) {
        _applyRemaining();
      }
    } on Object {
      // 本地库不可用时继续用内存采样。
    }
  }

  Future<void> _apply(int level, bool charging) async {
    final DateTime now = DateTime.now();
    final bool full = level >= 100 || charging;
    final bool changed =
        state.demo || state.level != level || state.charging != charging;

    if (BatteryRules.shouldRecordSample(_samples, level, charging, now)) {
      final BatterySample sample =
          BatterySample(level: level, charging: charging, sampledAt: now);
      _samples = BatteryRules.trimSamples(<BatterySample>[..._samples, sample]);
      // S7：采样落库，供电量趋势与重启后估算使用。
      unawaited(_persistSample(sample));
    }

    final int? remaining =
        full ? null : BatteryRules.estimateRemainingMinutes(_samples, now);

    if (_disposed) {
      return;
    }
    state = BatteryInfo(
      level: level.clamp(0, 100),
      charging: charging,
      full: full && !charging,
      demo: false,
      remainingMinutes: remaining,
    );
    if (changed) {
      _restartPollTimer();
    }
  }

  Future<void> _persistSample(BatterySample sample) async {
    try {
      final BatterySampleRepository repository =
          ref.read(batterySampleRepositoryProvider);
      await repository.add(sample);
      // 清理 7 天前的旧采样。
      await repository.deleteBefore(
        DateTime.now().subtract(const Duration(days: 7)),
      );
      // 通知趋势页刷新。
      ref.read(batterySamplesVersionProvider.notifier).bump();
    } on Object {
      // 落库失败不影响内存估算。
    }
  }

  void _applyRemaining() {
    final int? remaining = BatteryRules.estimateRemainingMinutes(
      _samples,
      DateTime.now(),
    );
    if (remaining != null && !_disposed) {
      state = BatteryInfo(
        level: state.level,
        charging: state.charging,
        full: state.full,
        demo: false,
        remainingMinutes: remaining,
      );
    }
  }

  void _restartPollTimer() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      try {
        final int level = await Battery().batteryLevel;
        final BatteryState batteryState = await Battery().batteryState;
        await _apply(level, _isCharging(batteryState));
      } on Object {
        // 忽略单次失败。
      }
    });
  }

  static bool _isCharging(BatteryState state) =>
      state == BatteryState.charging || state == BatteryState.connectedNotCharging;
}

class DeviceStatusController extends Notifier<DeviceStatusInfo> {
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _pollTimer;
  bool _disposed = false;
  AppLifecycleListener? _lifecycleListener;

  @override
  DeviceStatusInfo build() {
    ref.onDispose(() {
      _disposed = true;
      _connectivitySubscription?.cancel();
      _pollTimer?.cancel();
      _lifecycleListener?.dispose();
    });

    Future<void>.microtask(_start);
    return DeviceStatusInfo.loading;
  }

  Future<void> _start() async {
    await _refresh();
    try {
      _connectivitySubscription = Connectivity()
          .onConnectivityChanged
          .listen((List<ConnectivityResult> results) {
        _applyNetwork(results);
      });
    } on Object {
      // 部分平台无此流，靠轮询兜底。
    }
    _restartPollTimer();
    _setupLifecycle();
  }

  Future<void> _refresh() async {
    await _refreshNetwork();
    await _refreshScreen();
    await _refreshStorage();
  }

  Future<void> _refreshNetwork() async {
    try {
      final List<ConnectivityResult> results =
          await Connectivity().checkConnectivity();
      _applyNetwork(results);
    } on Object {
      if (!_disposed && state.networkDemo) {
        state = _copyWith(networkLabel: '未知 · 示例', networkDemo: true);
      }
    }
  }

  void _applyNetwork(List<ConnectivityResult> results) {
    if (_disposed) {
      return;
    }
    final String label;
    final bool online;
    if (results.contains(ConnectivityResult.wifi)) {
      label = 'Wi-Fi · 已连接';
      online = true;
    } else if (results.contains(ConnectivityResult.ethernet)) {
      label = '以太网 · 已连接';
      online = true;
    } else if (results.contains(ConnectivityResult.mobile) ||
        results.contains(ConnectivityResult.satellite)) {
      label = '移动数据 · 已连接';
      online = true;
    } else if (results.contains(ConnectivityResult.vpn)) {
      label = 'VPN · 已连接';
      online = true;
    } else {
      label = '离线';
      online = false;
    }
    state = _copyWith(
      networkLabel: label,
      networkOnline: online,
      networkDemo: false,
    );
  }

  Future<void> _refreshScreen() async {
    try {
      final double ratio =
          WidgetsBinding.instance.platformDispatcher.views.first.devicePixelRatio;
      final double width =
          WidgetsBinding.instance.platformDispatcher.views.first.physicalSize.width;
      final double height =
          WidgetsBinding.instance.platformDispatcher.views.first.physicalSize.height;
      if (!_disposed) {
        state = _copyWith(
          screenLabel:
              '${(width / ratio).round()} × ${(height / ratio).round()}（物理 ${width.round()} × ${height.round()}）',
        );
      }
    } on Object {
      if (!_disposed) {
        state = _copyWith(screenLabel: '示例');
      }
    }
  }

  Future<void> _refreshStorage() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final AndroidDeviceInfo info = await DeviceInfoPlugin().androidInfo;
        final int total = info.totalDiskSize;
        final int free = info.freeDiskSize;
        final double totalGb = total / 1024 / 1024 / 1024;
        if (total > 0 && totalGb >= 1 && !_disposed) {
          final double usedGb = (total - free) / 1024 / 1024 / 1024;
          state = _copyWith(
            storageLabel:
                '${usedGb.toStringAsFixed(1)} / ${totalGb.toStringAsFixed(0)} GB',
            storageDemo: false,
          );
        }
      }
    } on Object {
      if (!_disposed) {
        state = _copyWith(storageLabel: '示例', storageDemo: true);
      }
    }
  }

  void _restartPollTimer() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      unawaited(_refreshNetwork());
    });
  }

  void _setupLifecycle() {
    try {
      _lifecycleListener = AppLifecycleListener(
        onResume: () => unawaited(_refresh()),
        onPause: () => _pollTimer?.cancel(),
      );
    } on Object {
      // 测试环境可能没有 lifecycle。
    }
  }

  DeviceStatusInfo _copyWith({
    String? networkLabel,
    bool? networkOnline,
    String? screenLabel,
    String? storageLabel,
    bool? networkDemo,
    bool? storageDemo,
  }) {
    final DeviceStatusInfo current = state;
    return DeviceStatusInfo(
      networkLabel: networkLabel ?? current.networkLabel,
      networkOnline: networkOnline ?? current.networkOnline,
      screenLabel: screenLabel ?? current.screenLabel,
      storageLabel: storageLabel ?? current.storageLabel,
      networkDemo: networkDemo ?? current.networkDemo,
      storageDemo: storageDemo ?? current.storageDemo,
    );
  }
}
