import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/stat_row.dart';

/// S3 静态设备状态卡；真实设备信息在 S5 接入。
class DeviceStatusCard extends StatelessWidget {
  const DeviceStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SectionHeader(
            icon: Icons.devices_other_rounded,
            title: '设备状态',
            tag: '示例',
          ),
          const SizedBox(height: AppSpacing.xs),
          const StatRow(
            icon: Icons.wifi_rounded,
            label: '网络',
            value: 'Wi-Fi · 已连接',
            valueColor: AppColors.green,
          ),
          const StatRow(
            icon: Icons.smartphone_rounded,
            label: '屏幕',
            value: '1080 × 2400',
          ),
          const StatRow(
            icon: Icons.storage_rounded,
            label: '存储',
            value: '示例',
            valueColor: AppColors.inkDim,
          ),
        ],
      ),
    );
  }
}
