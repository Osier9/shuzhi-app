import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/application/auth_state.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/register_page.dart';
import '../../features/auth/presentation/splash_page.dart';
import '../../features/dashboard/presentation/dashboard_page.dart';
import '../../shared/widgets/app_background.dart';
import '../../shared/widgets/app_buttons.dart';

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((Ref ref) {
  final AuthState auth = ref.watch(authControllerProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    redirect: (BuildContext context, GoRouterState state) {
      final String location = state.matchedLocation;
      final bool isAuthRoute =
          location == AppRoutes.login || location == AppRoutes.register;

      if (auth.isChecking) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }
      if (auth.isAuthenticated) {
        if (isAuthRoute || location == AppRoutes.splash) {
          return AppRoutes.dashboard;
        }
        return null;
      }
      return isAuthRoute ? null : AppRoutes.login;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (BuildContext context, GoRouterState state) =>
            const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (BuildContext context, GoRouterState state) =>
            const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (BuildContext context, GoRouterState state) =>
            const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        name: 'dashboard',
        builder: (BuildContext context, GoRouterState state) =>
            const DashboardPage(),
      ),
    ],
    errorBuilder: (BuildContext context, GoRouterState state) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: AppBackground(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.explore_off_outlined,
                    size: 40,
                    color: AppColors.inkFaint,
                  ),
                  const SizedBox(height: 12),
                  Text('页面不存在', style: AppTypography.pageTitle),
                  const SizedBox(height: 6),
                  Text(state.uri.toString(), style: AppTypography.caption),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: '返回登录',
                    onPressed: () => context.go(AppRoutes.login),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
});
