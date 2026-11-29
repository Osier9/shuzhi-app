import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/utils/validators.dart';

class PasswordStrengthBar extends StatelessWidget {
  const PasswordStrengthBar({super.key, required this.strength});

  final PasswordStrength strength;

  static const int _segments = 4;

  Color get _color => switch (strength) {
        PasswordStrength.weak => AppColors.red,
        PasswordStrength.fair => AppColors.amber,
        PasswordStrength.good => AppColors.cyan,
        PasswordStrength.strong => AppColors.green,
      };

  @override
  Widget build(BuildContext context) {
    final int filled = strength.index + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            for (int i = 0; i < _segments; i++) ...<Widget>[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 4,
                  decoration: BoxDecoration(
                    color: i < filled ? _color : AppColors.track,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '密码强度：${strength.label}',
          style: AppTypography.caption.copyWith(color: _color),
        ),
      ],
    );
  }
}
