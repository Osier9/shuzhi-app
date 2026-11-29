import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/period_range.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/demo_badge.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../models/dashboard_view_data.dart';

class AppUsageCard extends StatelessWidget {
  const AppUsageCard({
    super.key,
    required this.items,
    required this.range,
    this.demo = false,
  });

  final List<AppUsageItemData> items;
  final PeriodRange range;
  final bool demo;

  @override
  Widget build(BuildContext context) {
    final double maxGb = items.fold<double>(
      0,
      (double max, AppUsageItemData item) => item.gb > max ? item.gb : max,
    );

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SectionHeader(
            icon: Icons.grid_view_rounded,
            title: '应用流量明细',
            tag: '${range.summary} · 含热点',
            trailing: demo
                ? const Padding(
                    padding: EdgeInsets.only(left: 6),
                    child: DemoBadge(),
                  )
                : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          for (int i = 0; i < items.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: AppSpacing.xs),
            _AppUsageRow(item: items[i], maxGb: maxGb),
          ],
        ],
      ),
    );
  }
}

class _AppUsageRow extends StatelessWidget {
  const _AppUsageRow({required this.item, required this.maxGb});

  final AppUsageItemData item;
  final double maxGb;

  @override
  Widget build(BuildContext context) {
    final Color color = item.hotspot ? AppColors.amber : item.color;
    final double progress =
        maxGb <= 0 ? 0 : (item.gb / maxGb).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: color.withValues(alpha: 0.4)),
              ),
              child: Text(
                item.label,
                style: AppTypography.caption.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall.copyWith(color: AppColors.ink),
              ),
            ),
            if (item.hotspot)
              Container(
                margin: const EdgeInsets.only(right: 6),
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.amber.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(
                    color: AppColors.amber.withValues(alpha: 0.5),
                  ),
                ),
                child: Text(
                  '热点',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.amber,
                  ),
                ),
              ),
            Text(
              formatGb(item.gb),
              style: AppTypography.numeric.copyWith(color: AppColors.inkDim),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 4,
            backgroundColor: AppColors.track,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
