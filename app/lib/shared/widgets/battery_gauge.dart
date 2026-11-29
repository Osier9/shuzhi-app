import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';

class BatteryGauge extends StatelessWidget {
  const BatteryGauge({
    super.key,
    required this.percent,
    this.charging = false,
    this.width = 52,
    this.height = 24,
  });

  final double percent;
  final bool charging;
  final double width;
  final double height;

  Color get _color {
    if (charging) {
      return AppColors.cyan;
    }
    if (percent <= 20) {
      return AppColors.red;
    }
    if (percent <= 40) {
      return AppColors.amber;
    }
    return AppColors.green;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Container(
          width: width,
          height: height,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.inkDim, width: 1.4),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: (percent / 100).clamp(0.0, 1.0),
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: _color,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: <BoxShadow>[
                    BoxShadow(color: _color.withValues(alpha: 0.38), blurRadius: 8),
                  ],
                ),
              ),
            ),
          ),
        ),
        Container(
          width: 3,
          height: height * 0.4,
          margin: const EdgeInsets.only(left: 2),
          decoration: BoxDecoration(
            color: AppColors.inkDim,
            borderRadius: const BorderRadius.horizontal(right: Radius.circular(2)),
          ),
        ),
      ],
    );
  }
}
