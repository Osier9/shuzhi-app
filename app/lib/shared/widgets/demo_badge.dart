import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';

/// 演示数据标记，避免用户把示例值当成真实统计。
class DemoBadge extends StatelessWidget {
  const DemoBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.amber.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.amber.withValues(alpha: 0.5)),
      ),
      child: Text(
        '示例',
        style: AppTypography.caption.copyWith(color: AppColors.amber),
      ),
    );
  }
}
