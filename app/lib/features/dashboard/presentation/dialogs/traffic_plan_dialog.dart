import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../shared/dialogs/app_modal.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/app_toast.dart';

const List<String> _carriers = <String>['中国移动', '中国联通', '中国电信', '其他'];

/// S3 静态套餐弹窗；保存逻辑在 S4 接入。
Future<void> showTrafficPlanDialog(BuildContext context) async {
  final bool? saved = await showAppModal<bool>(
    context: context,
    title: '设置流量套餐',
    subtitle: '运营商额度无法免授权自动获取，请手动填写。当前为静态预览，保存将在 S4 接入。',
    child: const _TrafficPlanForm(),
    actions: <Widget>[
      GhostButton(
        label: '取消',
        expand: true,
        onPressed: () => Navigator.of(context).pop(false),
      ),
      PrimaryButton(
        label: '保存',
        expand: true,
        onPressed: () => Navigator.of(context).pop(true),
      ),
    ],
  );
  if (saved == true && context.mounted) {
    showAppToast(context, '套餐数据将在 S4 接入后保存');
  }
}

class _TrafficPlanForm extends StatefulWidget {
  const _TrafficPlanForm();

  @override
  State<_TrafficPlanForm> createState() => _TrafficPlanFormState();
}

class _TrafficPlanFormState extends State<_TrafficPlanForm> {
  final TextEditingController _total = TextEditingController(text: '30');
  final TextEditingController _used = TextEditingController(text: '12.4');
  final TextEditingController _today = TextEditingController(text: '0.42');
  String _carrier = _carriers.first;

  @override
  void dispose() {
    _total.dispose();
    _used.dispose();
    _today.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('运营商', style: AppTypography.label),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: <Widget>[
            for (final String carrier in _carriers)
              _CarrierChip(
                label: carrier,
                selected: carrier == _carrier,
                onTap: () => setState(() => _carrier = carrier),
              ),
          ],
        ),
        const SizedBox(height: 12),
        AppTextField(
          label: '套餐总量（GB）',
          controller: _total,
          hint: '如：30',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 8),
        AppTextField(
          label: '本月已使用（GB）',
          controller: _used,
          hint: '如：12.4',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 8),
        AppTextField(
          label: '今日已用（GB）',
          controller: _today,
          hint: '留空则按平均值估算',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
      ],
    );
  }
}

class _CarrierChip extends StatelessWidget {
  const _CarrierChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.blue.withValues(alpha: 0.2)
                : AppColors.inputFill,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
              color: selected ? AppColors.lineStrong : AppColors.line,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: selected ? AppColors.ink : AppColors.inkDim,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
