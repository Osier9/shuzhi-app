import 'package:material_ui/material_ui.dart';

import '../../core/constants/period_range.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';

class RangeTabs extends StatelessWidget {
  const RangeTabs({
    super.key,
    required this.selected,
    required this.onChanged,
    this.ranges = PeriodRange.values,
  });

  final PeriodRange selected;
  final ValueChanged<PeriodRange> onChanged;
  final List<PeriodRange> ranges;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int i = 0; i < ranges.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: _RangeTab(
              range: ranges[i],
              selected: ranges[i] == selected,
              onTap: () => onChanged(ranges[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _RangeTab extends StatelessWidget {
  const _RangeTab({
    required this.range,
    required this.selected,
    required this.onTap,
  });

  final PeriodRange range;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(AppRadius.button);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    colors: <Color>[
                      AppColors.tabSelectedStart,
                      AppColors.tabSelectedEnd,
                    ],
                  )
                : null,
            color: selected ? null : AppColors.inputFill,
            borderRadius: radius,
            border: Border.all(
              color: selected ? AppColors.lineStrong : AppColors.line,
            ),
          ),
          child: Text(
            range.label,
            style: AppTypography.bodySmall.copyWith(
              color: selected ? AppColors.ink : AppColors.inkDim,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
