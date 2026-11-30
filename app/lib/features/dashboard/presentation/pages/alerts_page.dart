import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/spacing.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../models/dashboard_view_data.dart';
import '../dialogs/settings_dialog.dart';
import '../dialogs/site_dialog.dart';
import '../dialogs/traffic_plan_action.dart';
import '../widgets/alert_center_card.dart';
import '../widgets/page_title_bar.dart';
import '../widgets/quick_launch_card.dart';

class AlertsPage extends ConsumerWidget {
  const AlertsPage({super.key, required this.onRecordEvent});

  /// 快捷功能“记录事件”：切回概览并聚焦输入框。
  final VoidCallback onRecordEvent;

  void _handleEntry(
    BuildContext context,
    WidgetRef ref,
    QuickEntryData entry,
  ) {
    switch (entry.label) {
      case '编辑套餐':
        editMonthlyPlan(context, ref);
      case '设置':
        showDashboardSettingsDialog(context);
      case '记录事件':
        onRecordEvent();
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
  Widget build(BuildContext context, WidgetRef ref) {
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
          onEntryTap: (QuickEntryData entry) =>
              _handleEntry(context, ref, entry),
          onAddSite: () => showSiteDialog(context),
        ),
      ],
    );
  }
}
