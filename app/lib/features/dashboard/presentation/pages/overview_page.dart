import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/period_range.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../models/dashboard_view_data.dart';
import '../dialogs/traffic_plan_dialog.dart';
import '../widgets/battery_status_card.dart';
import '../widgets/device_status_card.dart';
import '../widgets/page_title_bar.dart';
import '../widgets/todo_card.dart';
import '../widgets/traffic_card.dart';

class OverviewPage extends StatefulWidget {
  const OverviewPage({super.key});

  @override
  State<OverviewPage> createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage> {
  PeriodRange _range = PeriodRange.month;
  DateTime _from = DateTime.now().subtract(const Duration(days: 6));
  DateTime _to = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final TrafficSummary summary =
        DashboardDemo.trafficFor(_range, _from, _to);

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
          range: _range,
          onRangeChanged: (PeriodRange range) => setState(() => _range = range),
          from: _from,
          to: _to,
          onCustomRangeChanged: (DateTime from, DateTime to) {
            setState(() {
              _from = from;
              _to = to;
            });
          },
          onEditPlan: () => showTrafficPlanDialog(context),
          onCarrierJump: () => showAppToast(context, '运营商营业厅将在 S8 接入'),
        ),
        const SizedBox(height: AppSpacing.sm),
        const BatteryStatusCard(),
        const SizedBox(height: AppSpacing.sm),
        const DeviceStatusCard(),
        const SizedBox(height: AppSpacing.sm),
        const TodoCard(),
      ],
    );
  }
}
