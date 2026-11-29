import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/spacing.dart';

/// 半透明卡片。所有业务卡片统一使用此组件。
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin,
    this.onTap,
    this.borderColor,
    this.radius = AppRadius.card,
    this.gradient,
    this.showCorner = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? borderColor;
  final double radius;
  final Gradient? gradient;
  final bool showCorner;

  @override
  Widget build(BuildContext context) {
    final BorderRadius borderRadius = BorderRadius.circular(radius);
    final BoxDecoration decoration = BoxDecoration(
      gradient: gradient ??
          const LinearGradient(
            colors: <Color>[
              AppColors.cardGradientTop,
              AppColors.panel,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
      borderRadius: borderRadius,
      border: Border.all(color: borderColor ?? AppColors.line),
      boxShadow: const <BoxShadow>[
        BoxShadow(
          color: AppColors.cardShadow,
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ],
    );

    Widget content = Padding(padding: padding, child: child);
    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onTap,
          child: content,
        ),
      );
    }

    return Container(
      margin: margin,
      decoration: decoration,
      child: Stack(
        children: <Widget>[
          content,
          if (showCorner)
            Positioned(
              top: 8,
              right: 8,
              child: IgnorePointer(
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: AppColors.lineStrong, width: 1.2),
                      right: BorderSide(color: AppColors.lineStrong, width: 1.2),
                    ),
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
