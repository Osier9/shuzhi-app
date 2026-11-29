import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/live_dot.dart';
import '../../../shared/widgets/logo_mark.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    required this.now,
    required this.username,
    required this.onLogout,
  });

  final DateTime now;
  final String username;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            const LogoMark(size: 34),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(AppConstants.appName, style: AppTypography.pageTitle),
                  Text(
                    AppConstants.appSubtitle,
                    style: AppTypography.caption.copyWith(letterSpacing: 1.2),
                  ),
                ],
              ),
            ),
            _UserChip(username: username, onLogout: onLogout),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: <Widget>[
            Text(
              formatClock(now),
              style: AppTypography.metricSmall.copyWith(color: AppColors.cyan),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              formatChineseDate(now),
              style: AppTypography.caption.copyWith(color: AppColors.inkDim),
            ),
            const Spacer(),
            const LiveDot(),
            const SizedBox(width: 6),
            Text(
              '实时监测中',
              style: AppTypography.caption.copyWith(color: AppColors.green),
            ),
          ],
        ),
      ],
    );
  }
}

class _UserChip extends StatelessWidget {
  const _UserChip({required this.username, required this.onLogout});

  final String username;
  final VoidCallback onLogout;

  String get _initial {
    if (username.isEmpty) {
      return '?';
    }
    return String.fromCharCode(username.runes.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: <Color>[AppColors.blue, AppColors.cyan],
            ),
            border: Border.all(color: AppColors.lineStrong),
          ),
          child: Text(
            _initial,
            style: AppTypography.caption.copyWith(
              color: AppColors.onAccent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 6),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 72),
          child: Text(
            username,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(color: AppColors.inkDim),
          ),
        ),
        IconButton(
          tooltip: '退出登录',
          onPressed: onLogout,
          icon: const Icon(Icons.logout_rounded, size: 18),
          color: AppColors.inkDim,
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}
