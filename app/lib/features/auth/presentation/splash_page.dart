import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../shared/widgets/app_background.dart';
import '../../../shared/widgets/logo_mark.dart';

/// 启动时恢复登录态的过渡页。
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const LogoMark(size: 60),
                const SizedBox(height: AppSpacing.md),
                Text(
                  AppConstants.appName,
                  style: AppTypography.pageTitle.copyWith(fontSize: 20),
                ),
                const SizedBox(height: 4),
                Text(
                  AppConstants.appSubtitle,
                  style: AppTypography.caption.copyWith(letterSpacing: 1.6),
                ),
                const SizedBox(height: AppSpacing.xl),
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.cyan,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text('正在恢复登录状态…', style: AppTypography.caption),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
