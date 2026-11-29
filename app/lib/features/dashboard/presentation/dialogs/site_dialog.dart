import 'package:material_ui/material_ui.dart';

import '../../../../shared/dialogs/app_modal.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/app_toast.dart';

/// S3 静态自定义入口弹窗；保存与跳转在 S8 接入。
Future<void> showSiteDialog(BuildContext context) async {
  final bool? saved = await showAppModal<bool>(
    context: context,
    title: '添加自定义网站',
    subtitle: '输入名称和网址即可加入快捷启动。当前为静态预览，保存将在 S8 接入。',
    child: const _SiteForm(),
    actions: <Widget>[
      GhostButton(
        label: '取消',
        expand: true,
        onPressed: () => Navigator.of(context).pop(false),
      ),
      PrimaryButton(
        label: '添加',
        expand: true,
        onPressed: () => Navigator.of(context).pop(true),
      ),
    ],
  );
  if (saved == true && context.mounted) {
    showAppToast(context, '自定义入口将在 S8 接入');
  }
}

class _SiteForm extends StatelessWidget {
  const _SiteForm();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const AppTextField(
          label: '名称（1–6 字）',
          hint: '如：抖音',
          maxLength: 6,
        ),
        const SizedBox(height: 8),
        const AppTextField(
          label: '网址',
          hint: '如：www.douyin.com',
          keyboardType: TextInputType.url,
        ),
      ],
    );
  }
}
