import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../data/models/period_plan.dart';
import '../../../../shared/dialogs/app_modal.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../../shared/widgets/app_text_field.dart';

const List<String> _carriers = <String>['中国移动', '中国联通', '中国电信', '其他'];

/// 编辑套餐的表单结果，由页面写入 Repository。
class TrafficPlanInput {
  const TrafficPlanInput({
    required this.carrier,
    required this.totalGb,
    required this.usedGb,
    required this.todayGb,
  });

  final String carrier;
  final double totalGb;
  final double usedGb;
  final double todayGb;
}

/// 套餐弹窗始终作用于“月”套餐；自定义区间编辑时同样如此。
Future<TrafficPlanInput?> showTrafficPlanDialog(
  BuildContext context, {
  required PeriodPlan monthPlan,
}) {
  return showAppModal<TrafficPlanInput>(
    context: context,
    title: '设置流量套餐',
    subtitle: '运营商额度无法免授权自动获取，请手动填写。保存后作用于“月”套餐，不影响日/周。',
    child: _TrafficPlanForm(plan: monthPlan),
    actions: const <Widget>[],
  );
}

class _TrafficPlanForm extends StatefulWidget {
  const _TrafficPlanForm({required this.plan});

  final PeriodPlan plan;

  @override
  State<_TrafficPlanForm> createState() => _TrafficPlanFormState();
}

class _TrafficPlanFormState extends State<_TrafficPlanForm> {
  late final TextEditingController _total;
  late final TextEditingController _used;
  late final TextEditingController _today;
  String _carrier = _carriers.first;

  String? _totalError;
  String? _usedError;
  String? _todayError;

  @override
  void initState() {
    super.initState();
    _total = TextEditingController(text: _format(widget.plan.totalGb));
    _used = TextEditingController(text: _format(widget.plan.usedGb));
    _today = TextEditingController(text: _format(widget.plan.todayGb));
    if (_carriers.contains(widget.plan.carrier)) {
      _carrier = widget.plan.carrier;
    }
  }

  @override
  void dispose() {
    _total.dispose();
    _used.dispose();
    _today.dispose();
    super.dispose();
  }

  static String _format(double value) {
    final String text = value.toStringAsFixed(2);
    return text.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  void _submit() {
    final double? total = _parse(_total.text);
    final double? used = _parse(_used.text);
    final bool todayEmpty = _today.text.trim().isEmpty;
    final double? today = todayEmpty ? null : _parse(_today.text);

    final String? totalError =
        total == null || total <= 0 ? '请输入大于 0 的套餐总量' : null;
    final String? usedError =
        used == null || used < 0 ? '请输入不小于 0 的已用流量' : null;
    final String? todayError = !todayEmpty && (today == null || today < 0)
        ? '请输入不小于 0 的今日用量'
        : null;

    if (totalError != null || usedError != null || todayError != null) {
      setState(() {
        _totalError = totalError;
        _usedError = usedError;
        _todayError = todayError;
      });
      return;
    }

    final double safeUsed = used!;
    Navigator.of(context).pop(
      TrafficPlanInput(
        carrier: _carrier,
        totalGb: total!,
        usedGb: safeUsed,
        todayGb: today ?? safeUsed / AppConstants.daysPerMonth,
      ),
    );
  }

  static double? _parse(String text) {
    final String normalized = text.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      return null;
    }
    return double.tryParse(normalized);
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
          errorText: _totalError,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) {
            if (_totalError != null) {
              setState(() => _totalError = null);
            }
          },
        ),
        const SizedBox(height: 8),
        AppTextField(
          label: '本月已使用（GB）',
          controller: _used,
          hint: '如：12.4',
          errorText: _usedError,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) {
            if (_usedError != null) {
              setState(() => _usedError = null);
            }
          },
        ),
        const SizedBox(height: 8),
        AppTextField(
          label: '今日已用（GB）',
          controller: _today,
          hint: '留空则按已用 / 30 估算',
          errorText: _todayError,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) {
            if (_todayError != null) {
              setState(() => _todayError = null);
            }
          },
        ),
        const SizedBox(height: 20),
        Row(
          children: <Widget>[
            Expanded(
              child: GhostButton(
                label: '取消',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PrimaryButton(label: '保存', onPressed: _submit),
            ),
          ],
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
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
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
