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
}

abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard';
}
