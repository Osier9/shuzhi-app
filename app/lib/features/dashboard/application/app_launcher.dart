import 'package:android_intent_plus/android_intent.dart';
import 'package:android_intent_plus/flag.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:url_launcher/url_launcher.dart';

/// 快捷入口唤起结果。
enum LaunchResult { ok, appMissing, failed }

/// 外部唤起封装：微信/支付宝 Intent、系统设置页、浏览器。
/// 所有失败必须返回明确结果，由调用方 toast 提示，禁止静默失败。
abstract final class AppLauncher {
  // 微信 / 支付宝包名（Android 11+ 需 Manifest <queries> 声明）。
  static const String wechatPackage = 'com.tencent.mm';
  static const String alipayPackage = 'com.eg.android.AlipayGphone';

  /// 唤起微信主入口。
  static Future<LaunchResult> wechat() => _launchApp(wechatPackage);

  /// 唤起支付宝主入口。
  static Future<LaunchResult> alipay() => _launchApp(alipayPackage);

  /// 微信扫一扫深链；失败回主入口。
  static Future<LaunchResult> wechatScan() async {
    final LaunchResult deep = await _launch(
      const AndroidIntent(
        action: 'android.intent.action.VIEW',
        data: 'weixin://dl/scan',
        package: wechatPackage,
      ),
    );
    if (deep == LaunchResult.ok) {
      return deep;
    }
    return wechat();
  }

  /// 支付宝扫一扫深链；失败回主入口。
  static Future<LaunchResult> alipayScan() async {
    final LaunchResult deep = await _launch(
      const AndroidIntent(
        action: 'android.intent.action.VIEW',
        data: 'alipays://platformapi/startapp?appId=10000007',
        package: alipayPackage,
      ),
    );
    if (deep == LaunchResult.ok) {
      return deep;
    }
    return alipay();
  }

  /// 地图导航：geo: 协议由系统分发。
  static Future<LaunchResult> mapNavigation() => _launch(
        const AndroidIntent(
          action: 'android.intent.action.VIEW',
          data: 'geo:0,0?q=导航',
        ),
      );

  /// 流量开关：系统设置的数据使用页。
  static Future<LaunchResult> dataUsageSettings() => _launch(const AndroidIntent(
        action: 'android.settings.DATA_USAGE_SETTINGS',
      ));

  /// 省电设置。
  static Future<LaunchResult> batterySaverSettings() =>
      _launch(const AndroidIntent(
        action: 'android.settings.BATTERY_SAVER_SETTINGS',
      ));

  /// 日历：插入事件视图。
  static Future<LaunchResult> calendar() => _launch(const AndroidIntent(
        action: 'android.intent.action.INSERT',
        data: 'content://calendar/events',
      ));

  /// 计算器：尝试常见系统计算器入口。
  static Future<LaunchResult> calculator() async {
    final LaunchResult app = await _launch(const AndroidIntent(
      action: 'android.intent.action.MAIN',
      category: 'android.intent.category.APP_CALCULATOR',
    ));
    return app;
  }

  /// 运营商营业厅 / 充值页：系统浏览器打开官网。
  static Future<LaunchResult> openUrl(String url) async {
    try {
      final Uri uri = Uri.parse(
        url.startsWith('http') ? url : 'https://$url',
      );
      final bool ok = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      return ok ? LaunchResult.ok : LaunchResult.failed;
    } on Object {
      return LaunchResult.failed;
    }
  }

  static Future<LaunchResult> _launchApp(String packageName) => _launch(
        AndroidIntent(
          action: 'android.intent.action.MAIN',
          category: 'android.intent.category.LAUNCHER',
          package: packageName,
          flags: <int>[Flag.FLAG_ACTIVITY_NEW_TASK],
        ),
      );

  static Future<LaunchResult> _launch(AndroidIntent intent) async {
    try {
      await intent.launch();
      return LaunchResult.ok;
    } on Exception catch (e) {
      // activity_not_found 等异常归一为未安装；其余为失败。
      debugPrint('AppLauncher: $e');
      final bool missing = e.toString().contains('not_found') ||
          e.toString().contains('ActivityNotFound');
      return missing ? LaunchResult.appMissing : LaunchResult.failed;
    } on Object {
      return LaunchResult.failed;
    }
  }
}
