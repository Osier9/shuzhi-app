import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/typography.dart';
import '../../../../shared/dialogs/app_modal.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/app_toast.dart';

/// S3 静态设置弹窗；持久化在 S8 接入。
Future<void> showDashboardSettingsDialog(BuildContext context) async {
  final int? action = await showAppModal<int>(
    context: context,
    title: '设置',
    subtitle: '刷新间隔与告警阈值将在 S8 接入，当前为静态预览。',
    child: const _SettingsForm(),
    actions: <Widget>[
      DangerButton(
        label: '重置全部',
        expand: true,
        onPressed: () => Navigator.of(context).pop(2),
      ),
      PrimaryButton(
        label: '保存',
        expand: true,
        onPressed: () => Navigator.of(context).pop(1),
      ),
    ],
  );
  if (!context.mounted) {
    return;
  }
  if (action == 1) {
    showAppToast(context, '设置将在 S8 接入后保存');
  } else if (action == 2) {
    showAppToast(context, '重置功能将在 S8 接入', isError: true);
  }
}

class _SettingsForm extends StatelessWidget {
  const _SettingsForm();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('数据与告警参数', style: AppTypography.label),
        const SizedBox(height: 8),
        const AppTextField(
          label: '刷新间隔（秒）',
          hint: '2–60',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 8),
        const AppTextField(
          label: '流量告警阈值（%）',
          hint: '默认 75',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 8),
        const AppTextField(
          label: '电量告警阈值（%）',
          hint: '默认 40',
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }
}
