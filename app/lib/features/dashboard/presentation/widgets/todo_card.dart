import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../data/models/event_item.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../application/event_controller.dart';
import '../../application/event_rules.dart';

/// 事件待办卡：增删改、完成勾选、提醒开关；持久化在本地库。
class TodoCard extends ConsumerStatefulWidget {
  const TodoCard({super.key, this.inputFocusNode});

  /// 跨页“记录事件”聚焦输入框用；可空。
  final FocusNode? inputFocusNode;

  @override
  ConsumerState<TodoCard> createState() => _TodoCardState();
}

class _TodoCardState extends ConsumerState<TodoCard> {
  final TextEditingController _input = TextEditingController();
  final FocusNode _internalFocus = FocusNode();

  FocusNode get _focusNode => widget.inputFocusNode ?? _internalFocus;

  DateTime _date = EventRules.defaultReminderDate(DateTime.now());
  TimeOfDayInput? _time;
  bool _remindEnabled = true;

  @override
  void initState() {
    super.initState();
    _input.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _input.dispose();
    _internalFocus.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: now.subtract(const Duration(days: 366)),
      lastDate: now.add(const Duration(days: 366)),
      helpText: '提醒日期',
      cancelText: '取消',
      confirmText: '确定',
    );
    if (picked != null && mounted) {
      setState(() => _date = startOfDay(picked));
    }
  }

  Future<void> _pickTime() async {
    final TimeOfDay initial = _time == null
        ? const TimeOfDay(hour: 20, minute: 0)
        : TimeOfDay(hour: _time!.hour, minute: _time!.minute);
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initial,
      helpText: '提醒时间',
      cancelText: '取消',
      confirmText: '确定',
    );
    if (picked != null && mounted) {
      setState(() => _time = TimeOfDayInput(picked.hour, picked.minute));
    }
  }

  Future<void> _add() async {
    final String title = _input.text.trim();
    if (!EventRules.isValidTitle(title)) {
      showAppToast(context, '请输入内容（最多 ${AppConstants.maxEventTitleLength} 字）',
          isError: true);
      return;
    }
    try {
      await ref.read(eventControllerProvider.notifier).add(
            title: title,
            date: _date,
            time: _time,
            remindEnabled: _remindEnabled,
          );
      _input.clear();
      if (!mounted) {
        return;
      }
      showAppToast(context, _time == null || !_remindEnabled
          ? '事件已记录（未排提醒）'
          : '事件已添加，到点提醒已排');
    } catch (_) {
      if (mounted) {
        showAppToast(context, '保存失败，请稍后重试', isError: true);
      }
    }
  }

  Future<void> _toggle(EventItem item) async {
    try {
      await ref.read(eventControllerProvider.notifier).toggleDone(
            item.clientUuid,
          );
    } catch (_) {
      if (mounted) {
        showAppToast(context, '操作失败，请稍后重试', isError: true);
      }
    }
  }

  Future<void> _remove(EventItem item) async {
    try {
      await ref.read(eventControllerProvider.notifier).remove(item.clientUuid);
    } catch (_) {
      if (mounted) {
        showAppToast(context, '删除失败，请稍后重试', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final EventState eventState = ref.watch(eventControllerProvider);
    final List<EventItem> items = eventState.items;
    final DateTime now = DateTime.now();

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
          if (items.isEmpty)
            const EmptyState(
              icon: Icons.task_alt_rounded,
              title: '还没有事件',
              message: '记录一件事，到点会在 App 内弹窗提醒',
            )
          else
            for (final EventItem item in items)
              _TodoRow(
                item: item,
                overdue: EventRules.isDue(item, now),
                timeLabel: EventRowData(item: item, overdue: false)
                    .timeLabelFor(now),
                onToggle: () => _toggle(item),
                onDelete: () => _remove(item),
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
                    focusNode: _focusNode,
                    maxLength: AppConstants.maxEventTitleLength,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.ink,
                    ),
                    cursorColor: AppColors.cyan,
                    onSubmitted: (_) => _add(),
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
                  onPressed: _add,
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
                  label: formatIsoDate(_date),
                  onTap: _pickDate,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _MetaChip(
                  icon: Icons.schedule_rounded,
                  label: _time == null
                      ? '时间'
                      : '${_time!.hour.toString().padLeft(2, '0')}:${_time!.minute.toString().padLeft(2, '0')}',
                  onTap: _pickTime,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          _RemindToggle(
            enabled: _remindEnabled,
            // 无时间时开关无效，界面提示。
            active: _time != null,
            onChanged: (bool value) => setState(() => _remindEnabled = value),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            _time == null
                ? '不填时间则只记录、不提醒；到点弹窗在 S6 接入'
                : '将按所选时间到点弹窗提醒（弹窗在 S6 接入）',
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
    required this.overdue,
    required this.timeLabel,
    required this.onToggle,
    required this.onDelete,
  });

  final EventItem item;
  final bool overdue;
  final String timeLabel;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final bool done = item.done;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: overdue
            ? AppColors.amber.withValues(alpha: 0.08)
            : AppColors.inkDim.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(9),
        border: overdue ? Border.all(color: AppColors.amber.withValues(alpha: 0.4)) : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Tooltip(
            message: '切换完成',
            child: InkWell(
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
                      timeLabel,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.cyan,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (overdue)
                      Text(
                        '待提醒',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.amber,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    else if (item.remindEnabled && item.time != null && !done)
                      Text('提醒开启', style: AppTypography.caption)
                    else if (!item.remindEnabled && !done)
                      Text('不提醒', style: AppTypography.caption),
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

class _RemindToggle extends StatelessWidget {
  const _RemindToggle({
    required this.enabled,
    required this.active,
    required this.onChanged,
  });

  final bool enabled;
  final bool active;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text('到点提醒', style: AppTypography.caption.copyWith(color: AppColors.inkDim)),
        const SizedBox(width: 8),
        Switch(
          value: enabled && active,
          onChanged: active ? onChanged : null,
          activeThumbColor: AppColors.cyan,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        if (!active)
          Expanded(
            child: Text(
              '未设置时间，仅记录',
              style: AppTypography.caption,
            ),
          ),
      ],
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
          constraints: const BoxConstraints(minHeight: 40, minWidth: 44),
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
