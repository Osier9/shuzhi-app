import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null && !loading;
    final Widget content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (loading)
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.onAccent,
            ),
          )
        else if (icon != null)
          Icon(icon, size: 16, color: AppColors.onAccent),
        if (loading || icon != null) const SizedBox(width: 8),
        Text(
          label,
          style: AppTypography.body.copyWith(
            color: AppColors.onAccent,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );

    final Widget surface = Ink(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[AppColors.blue, AppColors.primaryGradientEnd],
        ),
        borderRadius: BorderRadius.circular(AppRadius.button),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: AppColors.glowBlue, blurRadius: 14, offset: Offset(0, 6)),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.button),
        onTap: enabled ? onPressed : null,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          // 小屏（如 720×1600）双按钮并排时文案可能超出可用宽度，
          // 允许内容等比缩小，保证不溢出。
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[content]),
            ),
          ),
        ),
      ),
    );

    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: SizedBox(
        width: expand ? double.infinity : null,
        child: Material(color: Colors.transparent, child: surface),
      ),
    );
  }
}

class GhostButton extends StatelessWidget {
  const GhostButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.expand = false,
    this.foreground = AppColors.ink,
    this.borderColor,
    this.height = 44,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;
  final Color foreground;
  final Color? borderColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null;
    final Widget content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (icon != null) Icon(icon, size: 16, color: foreground),
        if (icon != null) const SizedBox(width: 8),
        Text(
          label,
          style: AppTypography.body.copyWith(
            color: foreground,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );

    final Widget surface = Ink(
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(AppRadius.button),
        border: Border.all(color: borderColor ?? AppColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.button),
        onTap: enabled ? onPressed : null,
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          // 小屏（如 720×1600）双按钮并排时文案可能超出可用宽度，
          // 允许内容等比缩小，保证不溢出。
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[content]),
            ),
          ),
        ),
      ),
    );

    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: SizedBox(
        width: expand ? double.infinity : null,
        child: Material(color: Colors.transparent, child: surface),
      ),
    );
  }
}

class DangerButton extends StatelessWidget {
  const DangerButton({
    super.key,
    required this.label,
    this.onPressed,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null;
    final Widget surface = Ink(
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(AppRadius.button),
        border: Border.all(color: AppColors.red),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.button),
        onTap: enabled ? onPressed : null,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          // 同上：小屏双按钮并排防溢出。
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: AppTypography.body.copyWith(
                  color: AppColors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: SizedBox(
        width: expand ? double.infinity : null,
        child: Material(color: Colors.transparent, child: surface),
      ),
    );
  }
}
