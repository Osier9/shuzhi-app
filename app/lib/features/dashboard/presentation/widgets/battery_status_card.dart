import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../shared/widgets/battery_gauge.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/section_header.dart';

/// S3 静态电量卡；真实电量在 S5 接入。
class BatteryStatusCard extends StatelessWidget {
  const BatteryStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SectionHeader(
            icon: Icons.battery_charging_full_rounded,
            title: '设备电量',
            tag: '示例',
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              const BatteryGauge(percent: 76),
              const SizedBox(width: AppSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('76%', style: AppTypography.metricSmall),
                  Text(
                    '正在放电',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.inkDim,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '剩余可用时间（估）',
                  style: AppTypography.caption.copyWith(color: AppColors.inkDim),
                ),
              ),
              Text(
                '6 小时 30 分',
                style: AppTypography.numeric.copyWith(color: AppColors.cyan),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
