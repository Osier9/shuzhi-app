import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../shared/widgets/battery_gauge.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../application/device_status.dart';

/// 电量卡：真实电量 + 采样估算剩余时间；插件不可用时保留示例并标注。
class BatteryStatusCard extends ConsumerWidget {
  const BatteryStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final BatteryInfo battery = ref.watch(batteryControllerProvider);

    final String stateLabel;
    if (battery.charging) {
      stateLabel = '正在充电';
    } else if (battery.level >= 100) {
      stateLabel = '已充满';
    } else {
      stateLabel = '正在放电';
    }

    final String remainingLabel;
    if (battery.charging) {
      remainingLabel = '充电中';
    } else if (battery.remainingMinutes case final int minutes) {
      remainingLabel = '${minutes ~/ 60} 小时 ${minutes % 60} 分';
    } else {
      remainingLabel = '--';
    }

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SectionHeader(
            icon: Icons.battery_charging_full_rounded,
            title: '设备电量',
            tag: battery.demo ? '示例' : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              BatteryGauge(
                percent: battery.level.toDouble(),
                charging: battery.charging,
              ),
              const SizedBox(width: AppSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('${battery.level}%', style: AppTypography.metricSmall),
                  Text(
                    stateLabel,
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
                  battery.charging ? '充电状态' : '剩余可用时间（估）',
                  style:
                      AppTypography.caption.copyWith(color: AppColors.inkDim),
                ),
              ),
              Text(
                remainingLabel,
                style: AppTypography.numeric.copyWith(color: AppColors.cyan),
              ),
            ],
          ),
          if (!battery.demo &&
              battery.remainingMinutes == null &&
              !battery.charging) ...<Widget>[
            const SizedBox(height: AppSpacing.xxs),
            Text('采样不足，持续使用后自动估算', style: AppTypography.caption),
          ],
        ],
      ),
    );
  }
}
