import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/period_range.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/utils/carrier_links.dart';
import '../../../../data/models/period_selection.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../application/period_controllers.dart';
import '../../models/dashboard_view_data.dart';
import '../dialogs/traffic_plan_action.dart';
import '../widgets/battery_status_card.dart';
import '../widgets/device_status_card.dart';
import '../widgets/page_title_bar.dart';
import '../widgets/todo_card.dart';
import '../widgets/traffic_card.dart';

class OverviewPage extends ConsumerWidget {
  const OverviewPage({super.key, this.eventInputFocus});

  /// 跨页“记录事件”聚焦输入框。
  final FocusNode? eventInputFocus;

  Future<void> _openCarrierHall(
    BuildContext context,
    String carrier,
  ) async {
    final String? url = carrierHallUrl(carrier);
    if (url == null) {
      showAppToast(context, '“其他”运营商请前往官方 App 或线下营业厅');
      return;
    }
    try {
      final bool launched = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        showAppToast(context, '无法打开运营商营业厅', isError: true);
      }
    } on Object {
      if (context.mounted) {
        showAppToast(context, '无法打开运营商营业厅', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PeriodSelection selection = ref.watch(overviewPeriodProvider);
    final TrafficSummary summary = ref.watch(overviewTrafficProvider);

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      children: <Widget>[
        const PageTitleBar(
          number: '01',
          title: '概览',
          subtitle: 'OVERVIEW',
        ),
        TrafficCard(
          summary: summary,
          range: selection.range,
          onRangeChanged: (PeriodRange range) {
            ref.read(overviewPeriodProvider.notifier).selectRange(range);
          },
          from: selection.start,
          to: selection.end,
          onCustomRangeChanged: (DateTime from, DateTime to) {
            ref
                .read(overviewPeriodProvider.notifier)
                .selectCustomRange(from, to);
          },
          onEditPlan: () => editMonthlyPlan(context, ref),
          onCarrierJump: () => _openCarrierHall(context, summary.carrier),
        ),
        const SizedBox(height: AppSpacing.sm),
        const BatteryStatusCard(),
        const SizedBox(height: AppSpacing.sm),
        const DeviceStatusCard(),
        const SizedBox(height: AppSpacing.sm),
        TodoCard(inputFocusNode: eventInputFocus),
      ],
    );
  }
}
