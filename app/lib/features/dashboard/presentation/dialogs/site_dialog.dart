import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/dialogs/app_modal.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../application/custom_sites_controller.dart';

/// 添加自定义网站：名称 1–6 字 + 网址（自动补全协议），保存后写入本地库。
Future<void> showSiteDialog(BuildContext context) async {
  await showAppModal<void>(
    context: context,
    title: '添加自定义网站',
    subtitle: '输入名称和网址即可加入快捷启动；无 http/https 时自动补全。',
    child: const _SiteForm(),
    actions: <Widget>[
      GhostButton(
        label: '取消',
        expand: true,
        onPressed: () => Navigator.of(context).pop(),
      ),
      PrimaryButton(
        label: '添加',
        expand: true,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ],
  );
}

class _SiteForm extends ConsumerStatefulWidget {
  const _SiteForm();

  @override
  ConsumerState<_SiteForm> createState() => _SiteFormState();
}

class _SiteFormState extends ConsumerState<_SiteForm> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _urlController = TextEditingController();
  String? _nameError;
  String? _urlError;
  // 保存中标记：防止重复提交。
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    setState(() {
      _nameError = null;
      _urlError = null;
    });

    final String name = _nameController.text.trim();
    final String rawUrl = _urlController.text.trim();
    // 就近校验。
    if (name.isEmpty) {
      setState(() => _nameError = '请输入名称');
      return;
    }
    if (name.length > 6) {
      setState(() => _nameError = '名称最多 6 字');
      return;
    }
    if (rawUrl.isEmpty) {
      setState(() => _urlError = '请输入网址');
      return;
    }
    final String url = CustomSitesController.normalizeUrl(rawUrl);
    if (!CustomSitesController.isValidUrl(url)) {
      setState(() => _urlError = '网址格式不正确');
      return;
    }

    setState(() => _saving = true);
    final bool ok =
        await ref.read(customSitesProvider.notifier).add(name, rawUrl);
    if (!mounted) {
      return;
    }
    setState(() => _saving = false);
    if (ok) {
      Navigator.of(context).pop();
      showAppToast(context, '已添加「$name」');
    } else {
      showAppToast(context, '保存失败，请稍后重试', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppTextField(
          label: '名称（1–6 字）',
          hint: '如：抖音',
          controller: _nameController,
          maxLength: 6,
          errorText: _nameError,
        ),
        const SizedBox(height: 8),
        AppTextField(
          label: '网址',
          hint: '如：www.douyin.com',
          controller: _urlController,
          keyboardType: TextInputType.url,
          errorText: _urlError,
          onSubmitted: (_) => _save(),
        ),
      ],
    );
  }
}
