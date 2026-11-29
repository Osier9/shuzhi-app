import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/spacing.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../models/dashboard_view_data.dart';
import '../dialogs/settings_dialog.dart';
import '../dialogs/site_dialog.dart';
import '../dialogs/traffic_plan_dialog.dart';
import '../widgets/alert_center_card.dart';
import '../widgets/page_title_bar.dart';
import '../widgets/quick_launch_card.dart';

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  void _handleEntry(BuildContext context, QuickEntryData entry) {
    switch (entry.label) {
      case '编辑套餐':
        showTrafficPlanDialog(context);
      case '设置':
        showDashboardSettingsDialog(context);
      case '记录事件':
        showAppToast(context, '事件功能将在 S5 接入');
      case '刷新':
        showAppToast(context, '实时刷新将在 S7 接入');
      case '流量开关':
      case '省电设置':
        showAppToast(context, '请使用手机系统设置调整');
      case '日历':
      case '计算器':
        showAppToast(context, '请使用手机自带应用');
      default:
        showAppToast(context, '${entry.label} 跳转将在 S8 接入');
    }
  }

  @override
  Widget build(BuildContext context) {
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
          onEntryTap: (QuickEntryData entry) => _handleEntry(context, entry),
          onAddSite: () => showSiteDialog(context),
        ),
      ],
    );
  }
}
