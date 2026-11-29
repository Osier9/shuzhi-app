import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../models/dashboard_view_data.dart';

/// S3 静态待办卡；增删改与提醒在 S5/S6 接入。
class TodoCard extends StatefulWidget {
  const TodoCard({super.key});

  @override
  State<TodoCard> createState() => _TodoCardState();
}

class _TodoCardState extends State<TodoCard> {
  final TextEditingController _input = TextEditingController();
  late final List<bool> _done = DashboardDemo.todos
      .map((TodoItemData item) => item.done)
      .toList(growable: false);

  DateTime? _date;
  TimeOfDay? _time;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now.subtract(const Duration(days: 366)),
      lastDate: now.add(const Duration(days: 366)),
      helpText: '提醒日期',
      cancelText: '取消',
      confirmText: '确定',
    );
    if (picked != null && mounted) {
      setState(() => _date = picked);
    }
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 20, minute: 0),
      helpText: '提醒时间',
      cancelText: '取消',
      confirmText: '确定',
    );
    if (picked != null && mounted) {
      setState(() => _time = picked);
    }
  }

  void _notImplemented(String message) {
    showAppToast(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final List<TodoItemData> items = DashboardDemo.todos;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SectionHeader(
            icon: Icons.event_note_rounded,
            title: '事件记录 / 待办',
            tag: '${items.length} 项',
          ),
          const SizedBox(height: AppSpacing.xs),
          for (int i = 0; i < items.length; i++)
            _TodoRow(
              item: items[i],
              done: _done[i],
              onToggle: () => setState(() => _done[i] = !_done[i]),
              onDelete: () => _notImplemented('删除事件将在 S5 接入'),
            ),
          Container(
            margin: const EdgeInsets.only(top: AppSpacing.xs),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.inputFill,
              borderRadius: BorderRadius.circular(AppRadius.button),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _input,
                    maxLength: 60,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.ink,
                    ),
                    cursorColor: AppColors.cyan,
                    decoration: InputDecoration(
                      counterText: '',
                      border: InputBorder.none,
                      hintText: '记录一件事，如：提交周报',
                      hintStyle: AppTypography.bodySmall.copyWith(
                        color: AppColors.inkFaint,
                      ),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _notImplemented('新增事件将在 S5 接入'),
                  child: Text(
                    '添加',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.cyan,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: <Widget>[
              Expanded(
                child: _MetaChip(
                  icon: Icons.calendar_month_rounded,
                  label: _date == null ? '提醒日期' : formatIsoDate(_date!),
                  onTap: _pickDate,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _MetaChip(
                  icon: Icons.schedule_rounded,
                  label: _time == null ? '时间' : _time!.format(context),
                  onTap: _pickTime,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            '填了时间即会在到点时弹窗提醒；不填则只记录（提醒在 S6 接入）',
            style: AppTypography.caption,
          ),
        ],
      ),
    );
  }
}

class _TodoRow extends StatelessWidget {
  const _TodoRow({
    required this.item,
    required this.done,
    required this.onToggle,
    required this.onDelete,
  });

  final TodoItemData item;
  final bool done;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.inkDim.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: onToggle,
            child: SizedBox(
              width: 30,
              height: 30,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 17,
                  height: 17,
                  decoration: BoxDecoration(
                    color: done ? AppColors.green : Colors.transparent,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: done ? AppColors.green : AppColors.lineStrong,
                      width: 1.5,
                    ),
                  ),
                  child: done
                      ? const Icon(
                          Icons.check_rounded,
                          size: 11,
                          color: AppColors.bg,
                        )
                      : null,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.title,
                  style: AppTypography.bodySmall.copyWith(
                    color: done ? AppColors.inkFaint : AppColors.ink,
                    decoration: done ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: <Widget>[
                    Text(
                      '今日 ${item.time}',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.cyan,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (item.remindEnabled)
                      Text(
                        '提醒开启',
                        style: AppTypography.caption,
                      ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: '删除',
            onPressed: onDelete,
            icon: const Icon(Icons.close_rounded, size: 14),
            color: AppColors.inkFaint,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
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
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.inputFill,
            borderRadius: BorderRadius.circular(AppRadius.button),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: <Widget>[
              Icon(icon, size: 13, color: AppColors.inkDim),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.inkDim,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
