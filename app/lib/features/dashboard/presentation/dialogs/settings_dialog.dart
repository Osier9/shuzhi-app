// material_ui 提供 showDialog/AlertDialog（Material 3 弹窗）；本文件其余符号来自 material_ui。
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../data/models/user_settings.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../application/dashboard_data_controller.dart';
import '../../application/settings_controller.dart';

/// 设置弹窗：刷新间隔与告警阈值就地校验并持久化；
/// 「重置全部」二次确认后清业务数据（保留登录态）。
Future<void> showDashboardSettingsDialog(BuildContext context) async {
  await showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: AppColors.scrim,
    builder: (BuildContext dialogContext) => const _SettingsDialog(),
  );
}

class _SettingsDialog extends ConsumerStatefulWidget {
  const _SettingsDialog();

  @override
  ConsumerState<_SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends ConsumerState<_SettingsDialog> {
  late final TextEditingController _interval;
  late final TextEditingController _dataWarn;
  late final TextEditingController _battWarn;
  String? _intervalError;
  String? _dataWarnError;
  String? _battWarnError;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final UserSettings? settings =
        ref.read(settingsControllerProvider).settings;
    _interval =
        TextEditingController(text: settings?.intervalSec.toString() ?? '');
    _dataWarn =
        TextEditingController(text: settings?.dataWarnPercent.toString() ?? '');
    _battWarn = TextEditingController(
        text: settings?.batteryWarnPercent.toString() ?? '');
  }

  @override
  void dispose() {
    _interval.dispose();
    _dataWarn.dispose();
    _battWarn.dispose();
    super.dispose();
  }

  String? _validate(String? raw, int min, int max, String label) {
    final String text = raw?.trim() ?? '';
    if (text.isEmpty) {
      return '请输入$label';
    }
    final int? value = int.tryParse(text);
    if (value == null) {
      return '请输入整数';
    }
    if (value < min || value > max) {
      return '范围 $min–$max';
    }
    return null;
  }

  Future<void> _save() async {
    if (_busy) {
      return;
    }
    setState(() {
      _intervalError = _validate(_interval.text,
          AppConstantsInterval.min, AppConstantsInterval.max, '刷新间隔');
      _dataWarnError = _validate(_dataWarn.text, 1, 100, '流量阈值');
      _battWarnError = _validate(_battWarn.text, 1, 100, '电量阈值');
    });
    if (_intervalError != null ||
        _dataWarnError != null ||
        _battWarnError != null) {
      return;
    }
    setState(() => _busy = true);
    final SettingsController controller =
        ref.read(settingsControllerProvider.notifier);
    final bool ok = await controller.saveIntervalSec(
          int.parse(_interval.text.trim()),
        ) &&
        await controller.saveDataWarnPercent(
          int.parse(_dataWarn.text.trim()),
        ) &&
        await controller.saveBatteryWarnPercent(
          int.parse(_battWarn.text.trim()),
        );
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
    if (ok) {
      showAppToast(context, '设置已保存');
      Navigator.of(context).pop();
    } else {
      showAppToast(context, '保存失败，请稍后重试', isError: true);
    }
  }

  Future<void> _resetAll() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.scrim,
      builder: (BuildContext confirmContext) => AlertDialog(
        backgroundColor: AppColors.panelRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.dialog),
        ),
        title: Text('重置全部数据', style: AppTypography.pageTitle),
        content: Text(
          '将清空套餐、应用明细、事件、自定义入口并恢复默认设置；登录状态保留。此操作不可撤销。',
          style: AppTypography.bodySmall,
        ),
        actions: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: GhostButton(
                  label: '取消',
                  expand: true,
                  onPressed: () => Navigator.of(confirmContext).pop(false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DangerButton(
                  label: '确认重置',
                  expand: true,
                  onPressed: () => Navigator.of(confirmContext).pop(true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(dashboardDataProvider.notifier).resetAllData();
      if (mounted) {
        showAppToast(context, '已重置全部数据');
        Navigator.of(context).pop();
      }
    } on Object {
      if (mounted) {
        showAppToast(context, '重置失败，请稍后重试', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.panelRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.dialog),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('设置', style: AppTypography.pageTitle),
          const SizedBox(height: 6),
          Text(
            '保存后立即生效，重启仍保留。',
            style: AppTypography.bodySmall.copyWith(color: AppColors.inkDim),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('数据与告警参数', style: AppTypography.label),
          const SizedBox(height: 8),
          AppTextField(
            label: '刷新间隔（秒）',
            hint: '2–60',
            controller: _interval,
            keyboardType: TextInputType.number,
            errorText: _intervalError,
          ),
          const SizedBox(height: 8),
          AppTextField(
            label: '流量告警阈值（%）',
            hint: '默认 75',
            controller: _dataWarn,
            keyboardType: TextInputType.number,
            errorText: _dataWarnError,
          ),
          const SizedBox(height: 8),
          AppTextField(
            label: '电量告警阈值（%）',
            hint: '默认 40',
            controller: _battWarn,
            keyboardType: TextInputType.number,
            errorText: _battWarnError,
          ),
        ],
      ),
      actions: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: DangerButton(
                label: '重置全部',
                expand: true,
                onPressed: _busy ? null : _resetAll,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PrimaryButton(
                label: '保存',
                expand: true,
                onPressed: _busy ? null : _save,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

abstract final class AppConstantsInterval {
  static const int min = 2;
  static const int max = 60;
}
