import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/spacing.dart';
import '../../../shared/dialogs/app_modal.dart';
import '../../../shared/widgets/app_background.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/page_dots.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/application/auth_state.dart';
import 'dashboard_header.dart';
import 'dashboard_pages.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  late final PageController _pageController;
  Timer? _clockTimer;
  DateTime _now = DateTime.now();
  int _index = 0;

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
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: AppDurations.page,
      curve: Curves.easeOutCubic,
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

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.sm,
              AppSpacing.sm,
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
                const SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const ClampingScrollPhysics(),
                    onPageChanged: (int index) => setState(() => _index = index),
                    children: const <Widget>[
                      OverviewPlaceholderPage(),
                      DetailsPlaceholderPage(),
                      AlertsPlaceholderPage(),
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
    );
  }
}
