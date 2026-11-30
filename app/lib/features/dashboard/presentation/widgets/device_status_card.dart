import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/stat_row.dart';
import '../../application/device_status.dart';

/// 设备状态卡：网络与屏幕为真实值，存储在支持的设备上读取真实占用。
class DeviceStatusCard extends ConsumerWidget {
  const DeviceStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DeviceStatusInfo info = ref.watch(deviceStatusProvider);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SectionHeader(
            icon: Icons.devices_other_rounded,
            title: '设备状态',
            tag: info.networkDemo && info.storageDemo ? '示例' : null,
          ),
          const SizedBox(height: AppSpacing.xs),
          StatRow(
            icon: Icons.wifi_rounded,
            label: '网络',
            value: info.networkLabel,
            valueColor:
                info.networkOnline ? AppColors.green : AppColors.amber,
          ),
          StatRow(
            icon: Icons.smartphone_rounded,
            label: '屏幕',
            value: info.screenLabel,
          ),
          StatRow(
            icon: Icons.storage_rounded,
            label: '存储',
            value: info.storageLabel,
            valueColor:
                info.storageDemo ? AppColors.inkDim : AppColors.ink,
          ),
        ],
      ),
    );
  }
}
