/// 全局常量。禁止在业务代码中散落魔法数字。
abstract final class AppConstants {
  static const String appName = '资源哨兵';
  static const String appSubtitle = 'Resource Sentinel';

  static const int defaultRefreshSeconds = 5;
  static const int minRefreshSeconds = 2;
  static const int maxRefreshSeconds = 60;

  static const int defaultDataWarnPercent = 75;
  static const int defaultBatteryWarnPercent = 40;
  static const int dangerDataPercent = 90;
  static const int dangerBatteryPercent = 20;

  static const int maxCustomSiteNameLength = 6;
  static const int maxEventTitleLength = 60;
  static const int maxCustomRangeDays = 366;
  static const int daysPerMonth = 30;

  /// 事件提醒扫描间隔（前台到点弹窗）。
  static const int reminderScanSeconds = 5;

  /// 「稍后提醒」延后分钟数。
  static const int snoozeMinutes = 5;

  /// 后台提醒通知渠道。
  static const String reminderChannelId = 'event_reminders';
  static const String reminderChannelName = '事件提醒';
  static const String reminderChannelDescription = '事件到点的后台提醒通知';
}

abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard';
}
