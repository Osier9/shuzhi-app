import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../models/dashboard_view_data.dart';

/// S3 静态趋势卡；真实趋势数据在 S7 接入。
class TrendCard extends StatelessWidget {
  const TrendCard({super.key, required this.series});

  final TrendSeriesData series;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SectionHeader(
            icon: Icons.show_chart_rounded,
            title: '用量趋势',
            tag: '示例 · S7 接入',
          ),
          const SizedBox(height: AppSpacing.sm),
          RepaintBoundary(
            child: SizedBox(
              height: 96,
              child: CustomPaint(
                painter: _TrendPainter(series: series),
                child: const SizedBox.expand(),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: <Widget>[
              const _LegendDot(color: AppColors.cyan, label: '流量 (MB)'),
              const SizedBox(width: AppSpacing.sm),
              const _LegendDot(color: AppColors.violet, label: '电量 (%)'),
            ],
          ),
        ],
      ),
    );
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

  final TrendSeriesData series;

  @override
  void paint(Canvas canvas, Size size) {
    if (series.trafficMb.length < 2) {
      return;
    }
    final Paint grid = Paint()
      ..color = AppColors.line.withValues(alpha: 0.45)
      ..strokeWidth = 0.6;
    for (int i = 1; i <= 3; i++) {
      final double y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final double maxTraffic = series.trafficMb.reduce(math.max);
    final double maxBattery = 100;
    final double stepX = size.width / (series.trafficMb.length - 1);

    Offset trafficPoint(int index) {
      final double x = stepX * index;
      final double ratio = maxTraffic <= 0
          ? 0
          : (series.trafficMb[index] / maxTraffic).clamp(0.0, 1.0);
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
    for (int i = 0; i < series.trafficMb.length; i++) {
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
