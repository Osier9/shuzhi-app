import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/section_header.dart';

/// S3 静态告警中心；真实告警在 S6/S7 接入。
class AlertCenterCard extends StatelessWidget {
  const AlertCenterCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SectionHeader(
            icon: Icons.warning_amber_rounded,
            title: '告警中心',
            tag: '0',
          ),
          const SizedBox(height: AppSpacing.sm),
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
          ),
        ],
      ),
    );
  }
}
