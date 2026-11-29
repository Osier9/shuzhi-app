import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/period_range.dart';
import '../../../../data/models/period_plan.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../application/dashboard_data.dart';
import '../../application/dashboard_data_controller.dart';
import 'traffic_plan_dialog.dart';

/// 概览页与告警页共用的“编辑套餐”流程。
Future<void> editMonthlyPlan(BuildContext context, WidgetRef ref) async {
  final DashboardData? data =
      ref.read(dashboardDataProvider).value;
  final PeriodPlan? plan = data?.plans[PeriodRange.month];
  if (plan == null) {
    showAppToast(context, '数据加载中，请稍后重试', isError: true);
    return;
  }

  final TrafficPlanInput? input = await showTrafficPlanDialog(
    context,
    monthPlan: plan,
  );
  if (input == null || !context.mounted) {
    return;
  }

  try {
    await ref.read(dashboardDataProvider.notifier).savePlan(
          plan.copyWith(
            carrier: input.carrier,
            totalGb: input.totalGb,
            usedGb: input.usedGb,
            todayGb: input.todayGb,
          ),
        );
    if (context.mounted) {
      showAppToast(context, '套餐已保存');
    }
  } catch (_) {
    if (context.mounted) {
      showAppToast(context, '保存失败，请稍后重试', isError: true);
    }
  }
}
