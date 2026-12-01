import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/event_item.dart';
import 'event_controller.dart';
import 'reminder_rules.dart';

/// 提醒弹窗状态：`pending` 为当前待展示（或正在展示）的事件。
class ReminderState {
  const ReminderState({this.pending});

  final EventItem? pending;
}

final NotifierProvider<ReminderController, ReminderState>
    reminderControllerProvider =
    NotifierProvider<ReminderController, ReminderState>(
  ReminderController.new,
);

/// 到点提醒队列：定时扫描事件，逐条弹出前台弹窗（S6）。
///
/// UI 层监听 `pending` 变化展示 `ReminderDialog`；
/// 弹出即调用 `EventController.markReminded` 持久化 `fired=1`。
class ReminderController extends Notifier<ReminderState> {
  Timer? _timer;
  bool _disposed = false;

  @override
  ReminderState build() {
    ref.onDispose(() {
      _disposed = true;
      _timer?.cancel();
    });

    // 事件列表变化（增删改/加载）立即重新扫描。
    ref.listen(eventControllerProvider, (EventState? _, EventState _) {
      _scan();
    });
    _timer = Timer.periodic(
      const Duration(seconds: AppConstants.reminderScanSeconds),
      (_) => _scan(),
    );
    Future<void>.microtask(_scan);
    return const ReminderState();
  }

  /// 扫描到点事件；多条同时到点时按列表顺序逐个弹出。
  Future<void> _scan() async {
    if (_disposed || state.pending != null) {
      return;
    }
    final DateTime now = DateTime.now();
    for (final EventItem item in ref.read(eventControllerProvider).items) {
      if (ReminderRules.isDue(item, now)) {
        state = ReminderState(pending: item);
        await ref
            .read(eventControllerProvider.notifier)
            .markReminded(item.clientUuid);
        return;
      }
    }
  }

  /// 用户选择「稍后提醒（5 分钟）」。
  Future<void> snooze() async {
    final EventItem? item = state.pending;
    if (item == null) {
      return;
    }
    state = const ReminderState();
    await ref.read(eventControllerProvider.notifier).snooze(item.clientUuid);
    _scan();
  }

  /// 用户选择「知道了」。
  Future<void> acknowledge() async {
    final EventItem? item = state.pending;
    if (item == null) {
      return;
    }
    state = const ReminderState();
    await ref
        .read(eventControllerProvider.notifier)
        .acknowledge(item.clientUuid);
    _scan();
  }

  /// 弹窗被系统关闭等兜底：仅清空待弹状态，不改变事件数据。
  void clear() {
    if (!_disposed) {
      state = const ReminderState();
      _scan();
    }
  }

  /// 点击后台通知回到 App：事件仍有效则直接弹出。
  Future<void> showByUuid(String clientUuid) async {
    if (_disposed) {
      return;
    }
    if (state.pending != null) {
      return;
    }
    for (final EventItem item in ref.read(eventControllerProvider).items) {
      if (item.clientUuid == clientUuid &&
          !item.done &&
          !item.isDeleted &&
          item.remindEnabled) {
        state = ReminderState(pending: item);
        await ref
            .read(eventControllerProvider.notifier)
            .markReminded(clientUuid);
        return;
      }
    }
  }
}
