import 'package:material_ui/material_ui.dart';

import '../../../core/constants/period_range.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/battery_gauge.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/range_tabs.dart';
import '../../../shared/widgets/ring_progress.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stat_row.dart';

class OverviewPlaceholderPage extends StatelessWidget {
  const OverviewPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      children: <Widget>[
        const _PageTitleBar(number: '01', title: '概览', subtitle: 'OVERVIEW'),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SectionHeader(
                icon: Icons.wifi_tethering_rounded,
                title: '手机流量',
                tag: '本月',
              ),
              const SizedBox(height: AppSpacing.sm),
              RangeTabs(
                selected: PeriodRange.month,
                onChanged: (_) {},
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  RingProgress(
                    progress: 0.41,
                    center: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text('41%', style: AppTypography.metric),
                        Text('已使用', style: AppTypography.caption),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      children: <Widget>[
                        StatRow(
                          label: '套餐总量',
                          value: formatGb(30),
                          valueColor: AppColors.blue,
                        ),
                        StatRow(
                          label: '已使用',
                          value: formatGb(12.4),
                          valueColor: AppColors.amber,
                        ),
                        StatRow(
                          label: '剩余',
                          value: formatGb(17.6),
                          valueColor: AppColors.green,
                        ),
                        StatRow(
                          label: '今日用量',
                          value: formatGb(0.42),
                          valueColor: AppColors.cyan,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        GlassCard(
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
                  Text('76%', style: AppTypography.metricSmall),
                  const Spacer(),
                  Text(
                    '预计可用 6 小时',
                    style: AppTypography.caption.copyWith(color: AppColors.inkDim),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SectionHeader(
                icon: Icons.devices_other_rounded,
                title: '设备状态',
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
        ),
        const SizedBox(height: AppSpacing.sm),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SectionHeader(
                icon: Icons.event_note_rounded,
                title: '事件记录 / 待办',
                tag: 'S5 接入',
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '新增、完成、删除与到点提醒将在 S5/S6 接入。',
                style: AppTypography.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class DetailsPlaceholderPage extends StatelessWidget {
  const DetailsPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      children: <Widget>[
        const _PageTitleBar(number: '02', title: '明细', subtitle: 'DETAILS'),
        RangeTabs(selected: PeriodRange.month, onChanged: (_) {}),
        const SizedBox(height: AppSpacing.sm),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SectionHeader(
                icon: Icons.grid_view_rounded,
                title: '应用流量明细',
                tag: '本月 · 含热点',
              ),
              const SizedBox(height: AppSpacing.sm),
              _AppUsageRow(label: '抖音', value: '4.60 GB', progress: 1),
              _AppUsageRow(label: '微信', value: '2.10 GB', progress: 0.46),
              _AppUsageRow(
                label: '个人热点',
                value: '1.40 GB',
                progress: 0.3,
                hotspot: true,
              ),
              _AppUsageRow(label: '其他应用', value: '3.70 GB', progress: 0.8),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SectionHeader(
                icon: Icons.show_chart_rounded,
                title: '用量趋势',
                tag: 'S7 接入',
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                height: 96,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.inputFill,
                  borderRadius: BorderRadius.circular(AppRadius.button),
                  border: Border.all(color: AppColors.line),
                ),
                child: Text(
                  '设备流量 / 电量趋势将在 S7 接入',
                  style: AppTypography.caption,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AlertsPlaceholderPage extends StatelessWidget {
  const AlertsPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      children: <Widget>[
        const _PageTitleBar(number: '03', title: '告警与快捷', subtitle: 'ALERTS'),
        GlassCard(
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
                  color: AppColors.inputFill,
                  borderRadius: BorderRadius.circular(AppRadius.button),
                  border: Border.all(color: AppColors.line),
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
        ),
        const SizedBox(height: AppSpacing.sm),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SectionHeader(
                icon: Icons.bolt_rounded,
                title: '快捷启动',
                tag: 'S8 接入',
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  _QuickTile(label: '支付宝', icon: Icons.account_balance_wallet_outlined),
                  _QuickTile(label: '微信', icon: Icons.chat_bubble_outline_rounded),
                  _QuickTile(label: '地图', icon: Icons.map_outlined),
                  _QuickTile(label: '扫一扫', icon: Icons.qr_code_scanner_rounded),
                  _QuickTile(label: '编辑套餐', icon: Icons.edit_outlined),
                  _QuickTile(label: '设置', icon: Icons.settings_outlined),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PageTitleBar extends StatelessWidget {
  const _PageTitleBar({
    required this.number,
    required this.title,
    required this.subtitle,
  });

  final String number;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: <Widget>[
          Text(
            number,
            style: AppTypography.numeric.copyWith(color: AppColors.cyan),
          ),
          const SizedBox(width: 6),
          Text(title, style: AppTypography.pageTitle),
          const SizedBox(width: 6),
          Text(
            subtitle,
            style: AppTypography.caption.copyWith(letterSpacing: 1.1),
          ),
        ],
      ),
    );
  }
}

class _AppUsageRow extends StatelessWidget {
  const _AppUsageRow({
    required this.label,
    required this.value,
    required this.progress,
    this.hotspot = false,
  });

  final String label;
  final String value;
  final double progress;
  final bool hotspot;

  @override
  Widget build(BuildContext context) {
    final Color color = hotspot ? AppColors.amber : AppColors.cyan;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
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
                  label.characters.first,
                  style: AppTypography.caption.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.bodySmall.copyWith(color: AppColors.ink),
                ),
              ),
              if (hotspot)
                Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: AppColors.amber.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(color: AppColors.amber.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    '热点',
                    style: AppTypography.caption.copyWith(color: AppColors.amber),
                  ),
                ),
              Text(value, style: AppTypography.numeric),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 4,
              backgroundColor: AppColors.inputFill,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 76,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(AppRadius.button),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 18, color: AppColors.cyan),
          const SizedBox(height: 6),
          Text(
            label,
            style: AppTypography.caption.copyWith(color: AppColors.inkDim),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
