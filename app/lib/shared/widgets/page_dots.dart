import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';

class PageDots extends StatelessWidget {
  const PageDots({
    super.key,
    required this.index,
    required this.onChanged,
    this.labels = const <String>['概览', '明细', '告警'],
  });

  final int index;
  final ValueChanged<int> onChanged;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (int i = 0; i < labels.length; i++)
          _PageDot(
            label: labels[i],
            selected: i == index,
            onTap: () => onChanged(i),
          ),
      ],
    );
  }
}

class _PageDot extends StatelessWidget {
  const _PageDot({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: selected ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    gradient: selected
                        ? const LinearGradient(
                            colors: <Color>[AppColors.blue, AppColors.cyan],
                          )
                        : null,
                    color: selected ? null : AppColors.inkFaint,
                    borderRadius: BorderRadius.circular(3),
                    boxShadow: selected
                        ? const <BoxShadow>[
                            BoxShadow(color: AppColors.glowBlue, blurRadius: 8),
                          ]
                        : null,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: AppTypography.caption.copyWith(
                    color: selected ? AppColors.ink : AppColors.inkFaint,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
