import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/constants/app_constants.dart';
import '../../../data/models/event_item.dart';
import 'event_scheduler.dart';
import 'reminder_rules.dart';

/// 基于 `flutter_local_notifications` 的后台提醒调度。
///
/// 全部插件调用均包 `try/catch`：插件缺失、权限被拒、时区初始化失败时
/// 静默降级（前台弹窗提醒不受影响），避免影响主流程。
///
/// 精确闹钟策略：优先 `exactAllowWhileIdle`；权限被拒（Android 14+
/// 默认拒绝精确闹钟）时自动降级为 `inexactAllowWhileIdle`。
class LocalNotificationScheduler implements EventReminderScheduler {
  LocalNotificationScheduler();

  FlutterLocalNotificationsPlugin? _plugin;
  bool _timezoneReady = false;
  void Function(String clientUuid)? _onTap;

  @override
  Future<bool> start({void Function(String clientUuid)? onTap}) async {
    _onTap = onTap;
    final FlutterLocalNotificationsPlugin? plugin = await _ensurePlugin();
    if (plugin == null) {
      return false;
    }
    return _requestNotificationsPermission();
  }

  @override
  Future<void> sync(List<EventItem> items) async {
    final FlutterLocalNotificationsPlugin? plugin = await _ensurePlugin();
    if (plugin == null) {
      return;
    }
    try {
      final DateTime now = DateTime.now();
      final Set<int> keep = <int>{};
      for (final EventItem item in items) {
        if (!ReminderRules.shouldScheduleNotification(item, now)) {
          continue;
        }
        final DateTime? fire = ReminderRules.fireAt(item);
        if (fire == null) {
          continue;
        }
        final int id = _idFor(item.clientUuid);
        keep.add(id);
        await _schedule(plugin, id, item, fire);
      }
      // 取消不再需要提醒的通知（完成 / 删除 / 关闭开关 / 已到点改前台弹窗）。
      final List<PendingNotificationRequest> pending =
          await plugin.pendingNotificationRequests();
      for (final PendingNotificationRequest request in pending) {
        if (!keep.contains(request.id)) {
          await plugin.cancel(id: request.id);
        }
      }
    } catch (_) {
      // 通知调度失败不影响 App 内提醒。
    }
  }

  @override
  Future<void> cancel(String clientUuid) async {
    final FlutterLocalNotificationsPlugin? plugin = _plugin;
    if (plugin == null) {
      return;
    }
    try {
      await plugin.cancel(id: _idFor(clientUuid));
    } catch (_) {
      // 取消失败无需处理。
    }
  }

  /// 排一条通知；精确闹钟被拒时降级为非精确重试一次。
  Future<void> _schedule(
    FlutterLocalNotificationsPlugin plugin,
    int id,
    EventItem item,
    DateTime fire,
  ) async {
    try {
      await plugin.zonedSchedule(
        id: id,
        title: AppConstants.appName,
        body: item.title,
        scheduledDate: tz.TZDateTime.from(fire, tz.local),
        notificationDetails: _eventDetails(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: item.clientUuid,
      );
    } catch (_) {
      try {
        await plugin.zonedSchedule(
          id: id,
          title: AppConstants.appName,
          body: item.title,
          scheduledDate: tz.TZDateTime.from(fire, tz.local),
          notificationDetails: _eventDetails(),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: item.clientUuid,
        );
      } catch (_) {
        // 通知完全不可用时仅保留前台提醒。
      }
    }
  }

  /// 初始化插件与时区；失败返回 null（后续调度全部跳过）。
  Future<FlutterLocalNotificationsPlugin?> _ensurePlugin() async {
    if (_plugin != null) {
      return _plugin;
    }
    try {
      final FlutterLocalNotificationsPlugin plugin =
          FlutterLocalNotificationsPlugin();
      const AndroidInitializationSettings androidInit =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      await plugin.initialize(
        settings: const InitializationSettings(android: androidInit),
        onDidReceiveNotificationResponse: _onNotificationResponse,
      );
      // 处理冷启动时由通知唤起的场景。
      try {
        final NotificationAppLaunchDetails? launch =
            await plugin.getNotificationAppLaunchDetails();
        if (launch != null && launch.didNotificationLaunchApp) {
          final String? payload = launch.notificationResponse?.payload;
          if (payload != null && payload.isNotEmpty) {
            _onTap?.call(payload);
          }
        }
      } catch (_) {
        // 启动详情不可用时忽略。
      }
      _plugin = plugin;
      await _initTimezone();
      return plugin;
    } catch (_) {
      return null;
    }
  }

  Future<void> _initTimezone() async {
    if (_timezoneReady) {
      return;
    }
    try {
      tz_data.initializeTimeZones();
      final TimezoneInfo local = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(local.identifier));
      _timezoneReady = true;
    } catch (_) {
      // 时区不可用时保持默认；通知时间可能偏移，前台提醒不受影响。
      _timezoneReady = false;
    }
  }

  /// Android 13+ 的 POST_NOTIFICATIONS；低版本与已授权返回 true。
  Future<bool> _requestNotificationsPermission() async {
    try {
      final bool? granted = await _plugin
          ?.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      return granted ?? true;
    } catch (_) {
      return false;
    }
  }

  NotificationDetails _eventDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        AppConstants.reminderChannelId,
        AppConstants.reminderChannelName,
        channelDescription: AppConstants.reminderChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
      ),
    );
  }

  void _onNotificationResponse(NotificationResponse response) {
    final String? payload = response.payload;
    if (payload != null && payload.isNotEmpty) {
      _onTap?.call(payload);
    }
  }

  /// 通知 id 由 clientUuid 稳定推导（31 位正整数）。
  int _idFor(String clientUuid) => clientUuid.hashCode & 0x7fffffff;
}
