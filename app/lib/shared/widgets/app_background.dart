import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';

/// 全局背景：深色径向渐变 + 网格纹理 + 光晕。
class AppBackground extends StatelessWidget {
  const AppBackground({
    super.key,
    required this.child,
    this.showGrid = true,
  });

  final Widget child;
  final bool showGrid;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0.55, -0.85),
          radius: 1.25,
          colors: <Color>[AppColors.bgGlow, AppColors.bg, AppColors.bgDeep],
          stops: <double>[0, 0.55, 1],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (showGrid)
            const RepaintBoundary(child: CustomPaint(painter: _GridPainter())),
          const Positioned(
            top: -130,
            right: -90,
            child: _Glow(color: AppColors.glowBlue, size: 300),
          ),
          const Positioned(
            bottom: -150,
            left: -110,
            child: _Glow(color: AppColors.glowCyan, size: 340),
          ),
          child,
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: <Color>[color, color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = AppColors.gridLine
      ..strokeWidth = 0.6;
    const double step = 32;

    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) => false;
}
