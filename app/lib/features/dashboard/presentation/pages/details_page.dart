import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/period_range.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../data/models/period_selection.dart';
import '../../../../shared/widgets/range_tabs.dart';
import '../../application/dashboard_data.dart';
import '../../application/period_controllers.dart';
import '../../models/dashboard_view_data.dart';
import '../widgets/app_usage_card.dart';
import '../widgets/custom_range_row.dart';
import '../widgets/page_title_bar.dart';
import '../widgets/trend_card.dart';

class DetailsPage extends ConsumerWidget {
  const DetailsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PeriodSelection selection = ref.watch(detailPeriodProvider);
    final AppUsageListData usage = ref.watch(detailAppsProvider);

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      children: <Widget>[
        const PageTitleBar(
          number: '02',
          title: '明细',
          subtitle: 'DETAILS',
        ),
        RangeTabs(
          selected: selection.range,
          onChanged: (PeriodRange range) {
            ref.read(detailPeriodProvider.notifier).selectRange(range);
          },
        ),
        if (selection.range == PeriodRange.custom) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          CustomRangeRow(
            from: selection.start,
            to: selection.end,
            onChanged: (DateTime from, DateTime to) {
              ref
                  .read(detailPeriodProvider.notifier)
                  .selectCustomRange(from, to);
            },
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        AppUsageCard(
          items: usage.items,
          range: selection.range,
          demo: usage.demo,
        ),
        const SizedBox(height: AppSpacing.sm),
        TrendCard(series: DashboardDemo.trendFor(selection.range)),
      ],
    );
  }
}
