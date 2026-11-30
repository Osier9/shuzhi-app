import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../data/models/event_item.dart';
import '../../../data/repositories/event_repository.dart';
import 'event_rules.dart';

/// 事件待办状态：列表 + 到点数量。
class EventState {
  const EventState({required this.items, required this.dueCount});

  final List<EventItem> items;
  final int dueCount;

  EventState copyWith({List<EventItem>? items, int? dueCount}) {
    return EventState(
      items: items ?? this.items,
      dueCount: dueCount ?? this.dueCount,
    );
  }
}

final NotifierProvider<EventController, EventState> eventControllerProvider =
    NotifierProvider<EventController, EventState>(EventController.new);

class EventController extends Notifier<EventState> {
  static const Uuid _uuid = Uuid();

  Timer? _tickTimer;
  bool _disposed = false;

  @override
  EventState build() {
    ref.onDispose(() {
      _disposed = true;
      _tickTimer?.cancel();
    });

    Future<void>.microtask(_reload);
    // 每分钟刷新到点状态（真正的弹窗提醒在 S6 接入）。
    _tickTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      _refreshDue();
    });
    return const EventState(items: <EventItem>[], dueCount: 0);
  }

  Future<void> _reload() async {
    try {
      final List<EventItem> items =
          await ref.read(eventRepositoryProvider).listActive();
      _set(_stateFor(items));
    } catch (_) {
      // 本地库不可用时保持空列表。
    }
  }

  EventState _stateFor(Iterable<EventItem> items) {
    final List<EventItem> sorted = EventRules.sortActive(items);
    final DateTime now = DateTime.now();
    final int due = sorted.where((EventItem item) => EventRules.isDue(item, now)).length;
    return EventState(items: sorted, dueCount: due);
  }

  void _refreshDue() {
    if (_disposed) {
      return;
    }
    _set(_stateFor(state.items));
  }

  void _set(EventState next) {
    if (!_disposed) {
      state = next;
    }
  }

  /// 新增事件；`time` 为空表示只记录不提醒。
  Future<void> add({
    required String title,
    required DateTime date,
    TimeOfDayInput? time,
    bool remindEnabled = true,
  }) async {
    final DateTime now = DateTime.now();
    final EventItem item = EventItem(
      clientUuid: _uuid.v4(),
      title: title.trim(),
      date: _formatDate(date),
      time: time == null ? null : '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
      remindEnabled: remindEnabled && time != null,
      createdAt: now,
      updatedAt: now,
    );
    await ref.read(eventRepositoryProvider).upsert(item);
    _set(_stateFor(<EventItem>[...state.items, item]));
  }

  /// 勾选/取消完成；取消完成时重置提醒状态。
  Future<void> toggleDone(String clientUuid) async {
    final EventItem? current = _find(clientUuid);
    if (current == null) {
      return;
    }
    final EventItem updated = EventRules.toggleDone(current, DateTime.now());
    await ref.read(eventRepositoryProvider).upsert(updated);
    _replace(updated);
  }

  Future<void> remove(String clientUuid) async {
    await ref.read(eventRepositoryProvider).softDelete(clientUuid);
    _set(
      _stateFor(
        state.items.where((EventItem item) => item.clientUuid != clientUuid),
      ),
    );
  }

  EventItem? _find(String clientUuid) {
    for (final EventItem item in state.items) {
      if (item.clientUuid == clientUuid) {
        return item;
      }
    }
    return null;
  }

  void _replace(EventItem updated) {
    _set(
      _stateFor(
        state.items
            .map((EventItem item) =>
                item.clientUuid == updated.clientUuid ? updated : item)
            .toList(growable: false),
      ),
    );
  }

  static String _formatDate(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-$month-$day';
  }
}

/// 时间输入（与 Flutter `TimeOfDay` 解耦，便于测试）。
class TimeOfDayInput {
  const TimeOfDayInput(this.hour, this.minute)
      : assert(hour >= 0 && hour <= 23),
        assert(minute >= 0 && minute <= 59);

  final int hour;
  final int minute;
}
