import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/router/app_router.dart';
import 'core/constants/app_constants.dart';
import 'core/network/connectivity_watcher.dart';
import 'core/theme/app_theme.dart';

class ResourceSentinelApp extends ConsumerStatefulWidget {
  const ResourceSentinelApp({super.key});

  @override
  ConsumerState<ResourceSentinelApp> createState() =>
      _ResourceSentinelAppState();
}

class _ResourceSentinelAppState extends ConsumerState<ResourceSentinelApp> {
  @override
  void initState() {
    super.initState();
    // 启动网络连通性监听：离线标记同步状态、恢复在线自动同步。
    ref.read(connectivityWatcherProvider);
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      routerConfig: router,
    );
  }
}
