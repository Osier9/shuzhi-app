import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';

class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        gradient: const LinearGradient(
          colors: <Color>[AppColors.logoGradientStart, AppColors.blue, AppColors.cyan],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: AppColors.lineStrong),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: AppColors.glowBlue, blurRadius: 16, spreadRadius: 1),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(size * 0.2),
        child: const CustomPaint(painter: _PulsePainter()),
      ),
    );
  }
}

class _PulsePainter extends CustomPainter {
  const _PulsePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path()
      ..moveTo(0, size.height * 0.55)
      ..lineTo(size.width * 0.22, size.height * 0.55)
      ..lineTo(size.width * 0.34, size.height * 0.16)
      ..lineTo(size.width * 0.52, size.height * 0.84)
      ..lineTo(size.width * 0.66, size.height * 0.4)
      ..lineTo(size.width * 0.78, size.height * 0.55)
      ..lineTo(size.width, size.height * 0.55);

    final Paint paint = Paint()
      ..color = AppColors.onAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PulsePainter oldDelegate) => false;
}
