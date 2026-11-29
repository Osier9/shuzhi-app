import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/period_range.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../shared/widgets/range_tabs.dart';
import '../../models/dashboard_view_data.dart';
import '../widgets/app_usage_card.dart';
import '../widgets/custom_range_row.dart';
import '../widgets/page_title_bar.dart';
import '../widgets/trend_card.dart';

class DetailsPage extends StatefulWidget {
  const DetailsPage({super.key});

  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  PeriodRange _range = PeriodRange.month;
  DateTime _from = DateTime.now().subtract(const Duration(days: 6));
  DateTime _to = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      children: <Widget>[
        const PageTitleBar(
          number: '02',
          title: '明细',
          subtitle: 'DETAILS',
        ),
        RangeTabs(
          selected: _range,
          onChanged: (PeriodRange range) => setState(() => _range = range),
        ),
        if (_range == PeriodRange.custom) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          CustomRangeRow(
            from: _from,
            to: _to,
            onChanged: (DateTime from, DateTime to) {
              setState(() {
                _from = from;
                _to = to;
              });
            },
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        AppUsageCard(
          items: DashboardDemo.appsFor(_range, _from, _to),
          range: _range,
        ),
        const SizedBox(height: AppSpacing.sm),
        TrendCard(series: DashboardDemo.trendFor(_range)),
      ],
    );
  }
}
