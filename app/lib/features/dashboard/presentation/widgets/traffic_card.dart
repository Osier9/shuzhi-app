import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/period_range.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../../shared/widgets/demo_badge.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/range_tabs.dart';
import '../../../../shared/widgets/ring_progress.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/stat_row.dart';
import '../../models/dashboard_view_data.dart';
import 'custom_range_row.dart';

class TrafficCard extends StatelessWidget {
  const TrafficCard({
    super.key,
    required this.summary,
    required this.range,
    required this.onRangeChanged,
    required this.from,
    required this.to,
    required this.onCustomRangeChanged,
    required this.onEditPlan,
    required this.onCarrierJump,
  });

  final TrafficSummary summary;
  final PeriodRange range;
  final ValueChanged<PeriodRange> onRangeChanged;
  final DateTime from;
  final DateTime to;
  final void Function(DateTime from, DateTime to) onCustomRangeChanged;
  final VoidCallback onEditPlan;
  final VoidCallback onCarrierJump;

  @override
  Widget build(BuildContext context) {
    final String usedLabel =
        range == PeriodRange.custom ? '区间用量' : '今日用量';
    final double usedValue =
        range == PeriodRange.custom ? summary.usedGb : summary.todayGb;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SectionHeader(
            icon: Icons.wifi_tethering_rounded,
            title: '手机流量',
            tag: summary.carrier,
            trailing: summary.demo
                ? const Padding(
                    padding: EdgeInsets.only(left: 6),
                    child: DemoBadge(),
                  )
                : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          RangeTabs(selected: range, onChanged: onRangeChanged),
          if (range == PeriodRange.custom) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            CustomRangeRow(
              from: from,
              to: to,
              onChanged: onCustomRangeChanged,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              RepaintBoundary(
                child: RingProgress(
                  progress: summary.ratio,
                  center: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        '${(summary.ratio * 100).round()}%',
                        style: AppTypography.metric,
                      ),
                      Text('已使用', style: AppTypography.caption),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  children: <Widget>[
                    StatRow(
                      label: '套餐总量',
                      value: formatGb(summary.totalGb),
                      valueColor: AppColors.blue,
                    ),
                    StatRow(
                      label: '已使用',
                      value: formatGb(summary.usedGb),
                      valueColor: AppColors.amber,
                    ),
                    StatRow(
                      label: '剩余',
                      value: formatGb(summary.remainingGb),
                      valueColor: AppColors.green,
                    ),
                    StatRow(
                      label: usedLabel,
                      value: formatGb(usedValue),
                      valueColor: AppColors.cyan,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: GhostButton(
                  label: '编辑套餐',
                  icon: Icons.edit_outlined,
                  height: 34,
                  onPressed: onEditPlan,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: GhostButton(
                  label: '运营商营业厅',
                  icon: Icons.open_in_new_rounded,
                  height: 34,
                  onPressed: onCarrierJump,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
