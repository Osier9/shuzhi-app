import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/app_buttons.dart';
import 'app_modal.dart';

/// 提醒类型：事件提醒 / 资源告警（S8 接入告警数据）。
enum ReminderKind {
  event('事件提醒', Icons.event_note_rounded, AppColors.cyan),
  resourceAlert('资源告警', Icons.warning_amber_rounded, AppColors.amber);

  const ReminderKind(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

/// 弹窗展示内容，由调用方从事件 / 告警数据派生。
class ReminderContent {
  const ReminderContent({
    required this.kind,
    required this.title,
    required this.message,
    this.timeLabel,
    this.snoozeLabel,
    this.acknowledgeLabel = '知道了',
  });

  final ReminderKind kind;
  final String title;

  /// 主体说明，如「你设置的事件到点啦」。
  final String message;

  /// 提醒时间说明，如「今天 20:00」。
  final String? timeLabel;

  /// 「稍后提醒」按钮文案；为空则不显示该按钮（如告警无稍后语义）。
  final String? snoozeLabel;

  final String acknowledgeLabel;
}

/// 提醒弹窗：禁止点遮罩与返回键关闭，必须明确选择按钮。
Future<String?> showReminderDialog({
  required BuildContext context,
  required ReminderContent content,
}) {
  return showAppModal<String>(
    context: context,
    title: content.kind.label,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: content.kind.color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: content.kind.color.withValues(alpha: 0.4),
                ),
              ),
              child: Icon(content.kind.icon, size: 20, color: content.kind.color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                content.title,
                style: AppTypography.body.copyWith(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(content.message, style: AppTypography.bodySmall),
        if (content.timeLabel != null) ...<Widget>[
          const SizedBox(height: 4),
          Text(
            content.timeLabel!,
            style: AppTypography.caption.copyWith(color: AppColors.cyan),
          ),
        ],
      ],
    ),
    actions: <Widget>[
      if (content.snoozeLabel != null)
        GhostButton(
          label: content.snoozeLabel!,
          expand: true,
          onPressed: () => Navigator.of(context).pop('snooze'),
        ),
      PrimaryButton(
        label: content.acknowledgeLabel,
        expand: true,
        onPressed: () => Navigator.of(context).pop('acknowledge'),
      ),
    ],
    dismissible: false,
    canPop: false,
  ).then((String? value) => value);
}
