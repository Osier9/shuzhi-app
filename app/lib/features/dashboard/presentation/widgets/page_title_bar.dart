import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';

class PageTitleBar extends StatelessWidget {
  const PageTitleBar({
    super.key,
    required this.number,
    required this.title,
    required this.subtitle,
  });

  final String number;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[AppColors.cyan, AppColors.blue],
              ),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              number,
              style: AppTypography.caption.copyWith(
                color: AppColors.bg,
                fontWeight: FontWeight.w700,
                fontFeatures: const <FontFeature>[
                  FontFeature.tabularFigures(),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            title,
            style: AppTypography.pageTitle.copyWith(
              fontSize: 14,
              letterSpacing: 0.5,
            ),
          ),
          const Spacer(),
          Text(
            subtitle,
            style: AppTypography.caption.copyWith(
              letterSpacing: 2,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
