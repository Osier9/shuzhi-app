import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';

Future<T?> showAppModal<T>({
  required BuildContext context,
  required String title,
  String? subtitle,
  required Widget child,
  required List<Widget> actions,
  bool dismissible = true,
  bool canPop = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: dismissible,
    barrierColor: AppColors.scrim,
    builder: (BuildContext dialogContext) {
      final Widget body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(title, style: AppTypography.pageTitle),
          if (subtitle != null) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: AppTypography.bodySmall.copyWith(color: AppColors.inkDim),
            ),
          ],
          const SizedBox(height: 16),
          child,
          if (actions.isNotEmpty) ...<Widget>[
            const SizedBox(height: 20),
            Row(
              children: <Widget>[
                for (int i = 0; i < actions.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(child: actions[i]),
                ],
              ],
            ),
          ],
        ],
      );

      return PopScope(
        // 提醒类弹窗必须明确选择按钮，禁止返回键关闭。
        canPop: canPop,
        child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 420,
            maxHeight: MediaQuery.of(dialogContext).size.height * 0.82,
          ),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.panelRaised,
              borderRadius: BorderRadius.circular(AppRadius.dialog),
              border: Border.all(color: AppColors.lineStrong),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: AppColors.modalShadow,
                  blurRadius: 32,
                  offset: Offset(0, 16),
                ),
              ],
            ),
            child: SingleChildScrollView(child: body),
          ),
        ),
        ),
      );
    },
  );
}
