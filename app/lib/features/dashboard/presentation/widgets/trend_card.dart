import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../data/remote/traffic_stats_channel.dart';
import '../../../../shared/widgets/demo_badge.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../application/trend_controller.dart';
import '../../application/trend_rules.dart';

/// 明细页趋势卡：流量（青色实线 + 面积）与电量（紫色虚线）。
///
/// 数据来自 [TrendController]：真实统计（`NetworkStatsManager` + 本地
/// 电量采样）或估算回退；`estimated` 时显示“估算”徽标与授权入口。
class TrendCard extends ConsumerWidget {
  const TrendCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TrendState state =
        ref.watch(trendProvider).value ?? const TrendState();

    final TrendSeries? series = state.validated;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SectionHeader(
            icon: Icons.show_chart_rounded,
            title: '用量趋势 · ${state.title}',
            tag: state.estimated ? '估算' : '真实统计',
            trailing: state.estimated
                ? const Padding(
                    padding: EdgeInsets.only(left: 6),
                    child: DemoBadge(),
                  )
                : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (state.loading)
            const SizedBox(
              height: 96,
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else if (series == null)
            const EmptyState(
              icon: Icons.insights_rounded,
              title: '暂无趋势数据',
              message: '使用设备一段时间后即可看到流量与电量趋势',
            )
          else
            RepaintBoundary(
              child: SizedBox(
                height: 96,
                child: CustomPaint(
                  painter: _TrendPainter(series: series),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          if (series != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xxs),
            // 时间轴标签：最多取 6 个，避免小屏拥挤。
            SizedBox(
              height: 12,
              child: _AxisLabels(labels: series.labels),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: <Widget>[
              const _LegendDot(color: AppColors.cyan, label: '流量 (MB)'),
              const SizedBox(width: AppSpacing.sm),
              const _LegendDot(color: AppColors.violet, label: '电量 (%)'),
              const Spacer(),
              if (state.estimated && !state.usageAccessGranted)
                _GrantAccessButton(onTap: () => _grantAccess(context, ref)),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _grantAccess(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(trafficStatsChannelProvider).openUsageAccessSettings();
    } on Object {
      // 非 Android 平台或唤起失败：提示手动前往。
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('请在系统设置中搜索“使用情况访问”手动授权')),
        );
      }
    }
  }
}

class _GrantAccessButton extends StatelessWidget {
  const _GrantAccessButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.blue.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: AppColors.blue.withValues(alpha: 0.45)),
          ),
          child: Text(
            '授权真实统计',
            style: AppTypography.caption.copyWith(color: AppColors.blue),
          ),
        ),
      ),
    );
  }
}

class _AxisLabels extends StatelessWidget {
  const _AxisLabels({required this.labels});

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final int count = labels.length;
    // 最多 6 个标签，均匀取样；首尾尽量保留。
    final int step = count <= 6 ? 1 : (count / 6).ceil();
    final List<Widget> children = <Widget>[];
    for (int i = 0; i < count; i += step) {
      children.add(
        Expanded(
          child: Text(
            labels[i],
            textAlign: i == 0
                ? TextAlign.left
                : (i + step >= count ? TextAlign.right : TextAlign.center),
            style: AppTypography.caption,
            maxLines: 1,
            overflow: TextOverflow.clip,
          ),
        ),
      );
      if (i + step < count) {
        // 为跳过的桶占位，保持比例。
        for (int j = 1; j < step; j++) {
          children.add(const Expanded(child: SizedBox()));
        }
      }
    }
    return Row(children: children);
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: AppTypography.caption),
      ],
    );
  }
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter({required this.series});

  final TrendSeries series;

  @override
  void paint(Canvas canvas, Size size) {
    final List<double> traffic = series.trafficMb;
    if (traffic.length < 2) {
      return;
    }
    final Paint grid = Paint()
      ..color = AppColors.line.withValues(alpha: 0.45)
      ..strokeWidth = 0.6;
    for (int i = 1; i <= 3; i++) {
      final double y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final double maxTraffic = traffic.reduce(math.max);
    final double maxBattery = 100;
    final double stepX = size.width / (traffic.length - 1);

    Offset trafficPoint(int index) {
      final double x = stepX * index;
      final double ratio = maxTraffic <= 0
          ? 0
          : (traffic[index] / maxTraffic).clamp(0.0, 1.0);
      return Offset(x, size.height - 6 - ratio * (size.height - 12));
    }

    Offset batteryPoint(int index) {
      final double x = stepX * index;
      final double ratio =
          (series.batteryPercent[index] / maxBattery).clamp(0.0, 1.0);
      return Offset(x, size.height - 6 - ratio * (size.height - 12));
    }

    final Path trafficPath = Path()..moveTo(0, size.height);
    final List<Offset> trafficPoints = <Offset>[];
    for (int i = 0; i < traffic.length; i++) {
      final Offset point = trafficPoint(i);
      trafficPoints.add(point);
      trafficPath.lineTo(point.dx, point.dy);
    }
    trafficPath
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      trafficPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            AppColors.cyan.withValues(alpha: 0.22),
            AppColors.cyan.withValues(alpha: 0),
          ],
        ).createShader(Offset.zero & size),
    );

    final Path trafficLine = Path()
      ..moveTo(trafficPoints.first.dx, trafficPoints.first.dy);
    for (int i = 1; i < trafficPoints.length; i++) {
      trafficLine.lineTo(trafficPoints[i].dx, trafficPoints[i].dy);
    }
    canvas.drawPath(
      trafficLine,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = AppColors.cyan,
    );

    // 电量线：全为 0（无采样）时不绘制。
    if (TrendSeriesHasBattery.check(series.batteryPercent)) {
      final Path batteryLine = Path();
      for (int i = 0; i < series.batteryPercent.length; i++) {
        final Offset point = batteryPoint(i);
        if (i == 0) {
          batteryLine.moveTo(point.dx, point.dy);
        } else {
          batteryLine.lineTo(point.dx, point.dy);
        }
      }
      canvas.drawPath(
        batteryLine,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round
          ..color = AppColors.violet.withValues(alpha: 0.85),
      );
    }

    canvas.drawCircle(
      trafficPoints.last,
      3,
      Paint()..color = AppColors.onAccent,
    );
    canvas.drawCircle(
      trafficPoints.last,
      5.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = AppColors.cyan,
    );
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) {
    return oldDelegate.series != series;
  }
}

/// 电量序列是否有真实数据（全 0 视为无采样）。
abstract final class TrendSeriesHasBattery {
  static bool check(List<double> series) =>
      series.any((double value) => value > 0);
}
