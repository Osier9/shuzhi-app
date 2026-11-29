import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/utils/date_utils.dart';

/// 自定义区间选择：点击日期唤起系统日期选择器。
class CustomRangeRow extends StatelessWidget {
  const CustomRangeRow({
    super.key,
    required this.from,
    required this.to,
    required this.onChanged,
  });

  final DateTime from;
  final DateTime to;
  final void Function(DateTime from, DateTime to) onChanged;

  Future<void> _pick(BuildContext context, {required bool isStart}) async {
    final DateTime now = DateTime.now();
    final DateTime initial = isStart ? from : to;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now.subtract(const Duration(days: 366)),
      lastDate: now.add(const Duration(days: 366)),
      helpText: isStart ? '选择开始日期' : '选择结束日期',
      cancelText: '取消',
      confirmText: '确定',
    );
    if (picked == null) {
      return;
    }
    DateTime nextFrom = isStart ? picked : from;
    DateTime nextTo = isStart ? to : picked;
    if (nextFrom.isAfter(nextTo)) {
      final DateTime swap = nextFrom;
      nextFrom = nextTo;
      nextTo = swap;
    }
    onChanged(nextFrom, nextTo);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: _DateChip(
                label: formatIsoDate(from),
                onTap: () => _pick(context, isStart: true),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text('→', style: AppTypography.caption),
            ),
            Expanded(
              child: _DateChip(
                label: formatIsoDate(to),
                onTap: () => _pick(context, isStart: false),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          '共 ${rangeDays(from, to)} 天 · 按天数折算',
          style: AppTypography.caption.copyWith(letterSpacing: 0.4),
        ),
      ],
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.button),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.inputFill,
            borderRadius: BorderRadius.circular(AppRadius.button),
            border: Border.all(color: AppColors.line),
          ),
          child: Text(
            label,
            style: AppTypography.caption.copyWith(
              color: AppColors.ink,
              letterSpacing: 0.5,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}
