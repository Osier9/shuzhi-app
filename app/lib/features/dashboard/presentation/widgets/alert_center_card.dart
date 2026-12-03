import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../application/alert_controller.dart';
import '../../application/alert_rules.dart';

/// 告警中心卡：真实告警列表（流量/电量/到点待办），无告警显示「一切正常」。
class AlertCenterCard extends ConsumerWidget {
  const AlertCenterCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AlertState state = ref.watch(alertControllerProvider);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SectionHeader(
            icon: Icons.warning_amber_rounded,
            title: '告警中心',
            tag: '${state.count}',
          ),
          const SizedBox(height: AppSpacing.sm),
          if (state.items.isEmpty)
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(9),
                border: const Border(
                  left: BorderSide(color: AppColors.green, width: 3),
                ),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 16,
                    color: AppColors.green,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      '一切正常，资源使用均在安全范围',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.green,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            for (int i = 0; i < state.items.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(height: AppSpacing.xs),
              _AlertRow(item: state.items[i]),
            ],
        ],
      ),
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({required this.item});

  final AlertItem item;

  @override
  Widget build(BuildContext context) {
    final (Color color, IconData icon) = switch (item.level) {
      AlertLevel.danger => (AppColors.red, Icons.error_outline_rounded),
      AlertLevel.warning => (AppColors.amber, Icons.warning_amber_rounded),
      AlertLevel.none => (AppColors.green, Icons.check_circle_outline_rounded),
    };
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(9),
        border: Border(left: BorderSide(color: color, width: 3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 16, color: color),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.title,
                  style: AppTypography.bodySmall.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(item.message, style: AppTypography.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
