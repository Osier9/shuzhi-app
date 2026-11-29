/// 间距、圆角与动效时长令牌。间距统一使用 4 的倍数。
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

abstract final class AppRadius {
  static const double button = 10;
  static const double input = 11;
  static const double card = 14;
  static const double dialog = 18;
  static const double pill = 999;
}

abstract final class AppDurations {
  static const Duration page = Duration(milliseconds: 380);
  static const Duration value = Duration(milliseconds: 650);
  static const Duration dialog = Duration(milliseconds: 320);
  static const Duration breath = Duration(milliseconds: 1800);
}
