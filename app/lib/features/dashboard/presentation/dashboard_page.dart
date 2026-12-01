import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/spacing.dart';
import '../../../data/models/event_item.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../shared/dialogs/app_modal.dart';
import '../../../shared/dialogs/reminder_dialog.dart';
import '../../../shared/widgets/app_background.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../../shared/widgets/page_dots.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/application/auth_state.dart';
import '../application/event_scheduler.dart';
import '../application/event_rules.dart';
import '../application/reminder_controller.dart';
import 'dashboard_header.dart';
import 'pages/alerts_page.dart';
import 'pages/details_page.dart';
import 'pages/overview_page.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  static const int _pageCount = 3;

  late final PageController _pageController;
  final FocusNode _focusNode = FocusNode(debugLabel: 'dashboard');

  /// 事件输入框焦点，跨页“记录事件”使用。
  final FocusNode _eventInputFocus = FocusNode(debugLabel: 'event-input');

  Timer? _clockTimer;
  DateTime _now = DateTime.now();
  int _index = 0;

  /// 提醒弹窗互斥：同一时间只展示一条。
  bool _reminderDialogOpen = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        return;
      }
      setState(() => _now = DateTime.now());
    });
    _restoreLastPage();
    _startReminderSystem();
  }

  Future<void> _restoreLastPage() async {
    final int page;
    try {
      page = await ref.read(settingsRepositoryProvider).readLastPage();
    } catch (_) {
      return;
    }
    if (!mounted || page == 0) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pageController.hasClients) {
        return;
      }
      _pageController.jumpToPage(page);
      setState(() => _index = page);
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _pageController.dispose();
    _focusNode.dispose();
    _eventInputFocus.dispose();
    super.dispose();
  }

  /// 启动提醒系统：监听到点状态弹窗 + 初始化后台通知。
  void _startReminderSystem() {
    ref.listenManual<ReminderState>(
      reminderControllerProvider,
      (ReminderState? _, ReminderState next) {
        _showReminder(next.pending);
      },
    );
    unawaited(
      () async {
        final bool granted =
            await ref.read(eventSchedulerProvider).start(
                  onTap: (String uuid) => ref
                      .read(reminderControllerProvider.notifier)
                      .showByUuid(uuid),
                );
        if (!mounted) {
          return;
        }
        if (!granted) {
          showAppToast(context, '未授予通知权限，App 在后台时将收不到到点提醒');
        }
      }(),
    );
  }

  /// 展示到点提醒弹窗；强制二选一：稍后 5 分钟 / 知道了标记完成。
  Future<void> _showReminder(EventItem? item) async {
    if (item == null || _reminderDialogOpen || !mounted) {
      return;
    }
    _reminderDialogOpen = true;
    try {
      final String? result = await showReminderDialog(
        context: context,
        content: ReminderContent(
          kind: ReminderKind.event,
          title: item.title,
          message: '你设置的事件到点啦',
          timeLabel: EventRowData(item: item, overdue: false)
              .timeLabelFor(DateTime.now()),
          snoozeLabel: '稍后提醒（5 分钟）',
          acknowledgeLabel: '知道了（标记完成）',
        ),
      );
      if (!mounted) {
        return;
      }
      final ReminderController controller =
          ref.read(reminderControllerProvider.notifier);
      if (result == 'snooze') {
        await controller.snooze();
      } else if (result == 'acknowledge') {
        await controller.acknowledge();
      } else {
        // 理论不可达（弹窗强制选择）；兜底仅清空待弹状态。
        controller.clear();
      }
    } finally {
      _reminderDialogOpen = false;
    }
  }

  /// 快捷功能“记录事件”：切回概览页并聚焦输入框。
  void _gotoEventInput() {
    _goToPage(0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _eventInputFocus.requestFocus();
    });
  }

  void _goToPage(int index) {
    final int next = index.clamp(0, _pageCount - 1);
    if (next == _index) {
      return;
    }
    final bool reduceMotion = MediaQuery.of(context).disableAnimations;
    _pageController.animateToPage(
      next,
      duration: reduceMotion ? Duration.zero : AppDurations.page,
      curve: Curves.easeOutCubic,
    );
  }

  void _step(int delta) {
    _goToPage(_index + delta);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      _step(-1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      _step(1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _onPageChanged(int index) {
    setState(() => _index = index);
    unawaited(
      ref
          .read(settingsRepositoryProvider)
          .saveLastPage(index)
          .catchError((Object _) {}),
    );
  }

  Future<void> _confirmLogout() async {
    final bool? confirmed = await showAppModal<bool>(
      context: context,
      title: '退出登录',
      subtitle: '退出后需要重新输入密码，已记住的密码会保留。',
      child: const SizedBox.shrink(),
      actions: <Widget>[
        GhostButton(
          label: '取消',
          expand: true,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        DangerButton(
          label: '退出登录',
          expand: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
    if (confirmed != true) {
      return;
    }
    await ref.read(authControllerProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context) {
    final AuthState auth = ref.watch(authControllerProvider);
    final String username = auth.user?.username ?? '访客';

    return Focus(
      autofocus: true,
      focusNode: _focusNode,
      onKeyEvent: _onKey,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: AppBackground(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                AppSpacing.xs,
                AppSpacing.sm,
                0,
              ),
              child: Column(
                children: <Widget>[
                  DashboardHeader(
                    now: _now,
                    username: username,
                    onLogout: _confirmLogout,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      physics: const ClampingScrollPhysics(),
                      onPageChanged: _onPageChanged,
                      children: <Widget>[
                        OverviewPage(eventInputFocus: _eventInputFocus),
                        const DetailsPage(),
                        AlertsPage(onRecordEvent: _gotoEventInput),
                      ],
                    ),
                  ),
                  PageDots(index: _index, onChanged: _goToPage),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
