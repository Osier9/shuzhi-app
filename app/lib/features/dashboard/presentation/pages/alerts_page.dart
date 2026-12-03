import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/period_range.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/utils/carrier_links.dart';
import '../../../../data/models/custom_site.dart';
import '../../../../shared/dialogs/reminder_dialog.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../../../core/theme/colors.dart';
import '../../../../data/models/period_plan.dart';
import '../../application/alert_controller.dart';
import '../../application/alert_rules.dart';
import '../../application/app_launcher.dart';
import '../../application/custom_sites_controller.dart';
import '../../application/dashboard_data.dart';
import '../../application/dashboard_data_controller.dart';
import '../../models/dashboard_view_data.dart';
import '../dialogs/settings_dialog.dart';
import '../dialogs/site_dialog.dart';
import '../dialogs/traffic_plan_action.dart';
import '../widgets/alert_center_card.dart';
import '../widgets/page_title_bar.dart';
import '../widgets/quick_launch_card.dart';

/// 告警与快捷页：告警中心、快捷启动（真实唤起）、自定义入口。
class AlertsPage extends ConsumerStatefulWidget {
  const AlertsPage({super.key, required this.onRecordEvent});

  /// 快捷功能“记录事件”：切回概览并聚焦输入框。
  final VoidCallback onRecordEvent;

  @override
  ConsumerState<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends ConsumerState<AlertsPage> {
  @override
  void initState() {
    super.initState();
    // 告警升级弹窗：监听 pendingDialog。
    ref.listenManual<AlertState>(alertControllerProvider,
        (AlertState? _, AlertState next) {
      _maybeShowAlertDialog();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeShowAlertDialog();
    });
  }

  /// 展示资源告警升级弹窗（复用 ReminderDialog 的资源告警类型）。
  Future<void> _maybeShowAlertDialog() async {
    final AlertItem? pending =
        ref.read(alertControllerProvider.notifier).takePendingDialog();
    if (pending == null || !mounted) {
      return;
    }
    // 复用提醒弹窗（资源告警类型，无稍后按钮）。
    final String? result = await showReminderDialog(
      context: context,
      content: ReminderContent(
        kind: ReminderKind.resourceAlert,
        title: pending.title,
        message: pending.message,
        acknowledgeLabel: '知道了',
      ),
    );
    if (result == 'snooze' && mounted) {
      ref.read(alertControllerProvider.notifier).snoozeDialog(pending);
    }
  }

  void _handleEntry(QuickEntryData entry) {
    switch (entry.label) {
      case '编辑套餐':
        editMonthlyPlan(context, ref);
      case '设置':
        showDashboardSettingsDialog(context);
      case '记录事件':
        widget.onRecordEvent();
      case '刷新':
        // 重新加载套餐与明细。
        ref.invalidate(dashboardDataProvider);
        showAppToast(context, '已刷新');
      case '支付宝':
        _launch(AppLauncher.alipay(), '支付宝');
      case '微信':
        _launch(AppLauncher.wechat(), '微信');
      case '地图导航':
        _launch(AppLauncher.mapNavigation(), '地图应用');
      case '扫一扫':
        _launchScan();
      case '流量开关':
        _launch(AppLauncher.dataUsageSettings(), '系统设置');
      case '省电设置':
        _launch(AppLauncher.batterySaverSettings(), '系统设置');
      case '日历':
        _launch(AppLauncher.calendar(), '日历');
      case '计算器':
        _launch(AppLauncher.calculator(), '计算器');
      case '中国移动':
        _openUrl(carrierHallUrl('中国移动')!, '中国移动营业厅');
      case '中国联通':
        _openUrl(carrierHallUrl('中国联通')!, '中国联通营业厅');
      case '中国电信':
        _openUrl(carrierHallUrl('中国电信')!, '中国电信营业厅');
      case '话费充值':
      case '流量包':
        _openCarrierRecharge();
      default:
        // 自定义入口：浏览器打开。
        final CustomSite? site = ref
            .read(customSitesProvider)
            .sites
            .where((CustomSite site) => site.name == entry.label)
            .firstOrNull;
        if (site != null) {
          _openUrl(site.url, site.name);
        }
    }
  }

  void _launchScan() async {
    final LaunchResult result = await AppLauncher.wechatScan();
    if (!mounted) {
      return;
    }
    if (result != LaunchResult.ok) {
      final LaunchResult fallback = await AppLauncher.alipayScan();
      if (!mounted) {
        return;
      }
      if (fallback != LaunchResult.ok) {
        showAppToast(context, '未检测到微信或支付宝，请先安装', isError: true);
      }
    }
  }

  void _openCarrierRecharge() async {
    // 充值页按当前套餐运营商选择，默认移动。
    final DashboardData? data = ref.read(dashboardDataProvider).value;
    final PeriodPlan? plan = data?.plans[PeriodRange.month];
    final String carrier = plan?.carrier ?? '中国移动';
    if (carrier == '其他') {
      showAppToast(context, '请前往运营商官方 App/网站充值');
      return;
    }
    final String url = carrierRechargeUrl(carrier);
    if (url.isEmpty) {
      showAppToast(context, '请前往运营商官方 App/网站充值');
      return;
    }
    _openUrl(url, '$carrier充值');
  }

  void _launch(Future<LaunchResult> action, String target) async {
    final LaunchResult result = await action;
    if (!mounted) {
      return;
    }
    switch (result) {
      case LaunchResult.ok:
        break;
      case LaunchResult.appMissing:
        showAppToast(context, '未检测到 $target，请先安装', isError: true);
      case LaunchResult.failed:
        showAppToast(context, '无法打开 $target，请手动前往', isError: true);
    }
  }

  void _openUrl(String url, String target) async {
    final LaunchResult result = await AppLauncher.openUrl(url);
    if (!mounted) {
      return;
    }
    if (result != LaunchResult.ok) {
      showAppToast(context, '无法打开 $target，请检查网络后重试', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<QuickGroupData> groups = _buildGroupsWithSites();
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      children: <Widget>[
        const PageTitleBar(
          number: '03',
          title: '告警与快捷',
          subtitle: 'ALERTS',
        ),
        const AlertCenterCard(),
        const SizedBox(height: AppSpacing.sm),
        QuickLaunchCard(
          groups: groups,
          onEntryTap: _handleEntry,
          onAddSite: () => showSiteDialog(context),
          onSiteLongPress: (QuickEntryData entry) {
            final CustomSite? site = ref
                .read(customSitesProvider)
                .sites
                .where((CustomSite site) => site.name == entry.label)
                .firstOrNull;
            if (site != null) {
              _confirmDeleteSite(site);
            }
          },
        ),
      ],
    );
  }

  List<QuickGroupData> _buildGroupsWithSites() {
    final List<QuickGroupData> groups =
        List<QuickGroupData>.from(DashboardDemo.quickGroups);
    final List<CustomSite> sites = ref.watch(customSitesProvider).sites;
    if (sites.isEmpty) {
      return groups;
    }
    final List<QuickEntryData> siteEntries = sites
        .map(
          (CustomSite site) => QuickEntryData(
            label: site.name,
            icon: Icons.public_rounded,
            color: AppColors.blue,
          ),
        )
        .toList(growable: false);
    groups[0] = QuickGroupData(
      title: groups[0].title,
      entries: <QuickEntryData>[...groups[0].entries, ...siteEntries],
    );
    return groups;
  }

  Future<void> _confirmDeleteSite(CustomSite site) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        backgroundColor: AppColors.panelRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.dialog),
        ),
        title: Text('删除「${site.name}」', style: AppTypography.pageTitle),
        content: Text('删除后该入口将从快捷启动移除。', style: AppTypography.bodySmall),
        actions: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: GhostButton(
                  label: '取消',
                  expand: true,
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DangerButton(
                  label: '删除',
                  expand: true,
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref
          .read(customSitesProvider.notifier)
          .remove(site.clientUuid);
      if (mounted) {
        showAppToast(context, '已删除「${site.name}」');
      }
    }
  }
}
