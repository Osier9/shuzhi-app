import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/validators.dart';
import '../../../data/local/session_store.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../shared/widgets/app_background.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_check_row.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/logo_mark.dart';
import '../application/auth_controller.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();

  bool _obscure = true;
  bool _remember = false;
  bool _submitting = false;
  bool _prefilled = false;
  String? _usernameError;
  String? _passwordError;
  String? _formError;

  @override
  void initState() {
    super.initState();
    _loadRemembered();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) {
      return;
    }
    _prefilled = true;
    final String? username =
        GoRouterState.of(context).uri.queryParameters['username'];
    if (username != null && username.isNotEmpty) {
      _username.text = username;
    }
  }

  Future<void> _loadRemembered() async {
    final RememberedCredentials? credentials =
        await ref.read(authRepositoryProvider).readRemembered();
    if (!mounted || credentials == null) {
      return;
    }
    setState(() {
      if (_username.text.isEmpty) {
        _username.text = credentials.username;
      }
      _password.text = credentials.password;
      _remember = true;
    });
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String name = _username.text.trim();
    final String password = _password.text;
    final String? usernameError = Validators.username(name);
    final String? passwordError = Validators.password(password);

    setState(() {
      _usernameError = usernameError;
      _passwordError = passwordError;
      _formError = null;
    });
    if (usernameError != null || passwordError != null) {
      return;
    }

    setState(() => _submitting = true);
    try {
      await ref.read(authControllerProvider.notifier).login(
            username: name,
            password: password,
            remember: _remember,
          );
    } on AppException catch (error) {
      if (mounted) {
        setState(() => _formError = error.message);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _formError = '登录失败，请稍后重试');
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xl,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const _BrandHeader(),
                      const SizedBox(height: AppSpacing.lg),
                      GlassCard(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                const _TabPill(label: '登录', selected: true),
                                const SizedBox(width: AppSpacing.xs),
                                _TabPill(
                                  label: '注册',
                                  selected: false,
                                  onTap: () => context.go(AppRoutes.register),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              label: '用户名',
                              controller: _username,
                              hint: '请输入用户名（3–20 位）',
                              errorText: _usernameError,
                              textInputAction: TextInputAction.next,
                              enabled: !_submitting,
                              autofillHints: const <String>[
                                AutofillHints.username,
                              ],
                              onChanged: (_) {
                                if (_usernameError != null) {
                                  setState(() => _usernameError = null);
                                }
                              },
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            AppTextField(
                              label: '密码',
                              controller: _password,
                              hint: '请输入密码（至少 6 位）',
                              errorText: _passwordError,
                              obscureText: _obscure,
                              enabled: !_submitting,
                              textInputAction: TextInputAction.done,
                              autofillHints: const <String>[
                                AutofillHints.password,
                              ],
                              onSubmitted: (_) => _submit(),
                              onChanged: (_) {
                                if (_passwordError != null) {
                                  setState(() => _passwordError = null);
                                }
                              },
                              suffix: IconButton(
                                tooltip: _obscure ? '显示密码' : '隐藏密码',
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 18,
                                  color: AppColors.inkDim,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            AppCheckRow(
                              value: _remember,
                              onChanged: (bool value) =>
                                  setState(() => _remember = value),
                              label: '记住密码',
                            ),
                            if (_formError != null) ...<Widget>[
                              const SizedBox(height: 4),
                              Text(
                                _formError!,
                                textAlign: TextAlign.center,
                                style: AppTypography.caption
                                    .copyWith(color: AppColors.red),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.sm),
                            PrimaryButton(
                              label: _submitting ? '登录中…' : '登录',
                              icon:
                                  _submitting ? null : Icons.login_rounded,
                              loading: _submitting,
                              expand: true,
                              onPressed: _submitting ? null : _submit,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              '首次使用请先注册账号，数据将同步到云端。',
                              textAlign: TextAlign.center,
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Resource Sentinel · 资源使用总览',
                        textAlign: TextAlign.center,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.inkFaint,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        const LogoMark(size: 52),
        const SizedBox(height: AppSpacing.sm),
        Text(
          AppConstants.appName,
          style: AppTypography.pageTitle.copyWith(fontSize: 22),
        ),
        const SizedBox(height: 2),
        Text(
          AppConstants.appSubtitle,
          style: AppTypography.caption.copyWith(letterSpacing: 1.6),
        ),
      ],
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.selected,
    this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.blue.withValues(alpha: 0.2) : null,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
              color: selected ? AppColors.lineStrong : Colors.transparent,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: selected ? AppColors.ink : AppColors.inkFaint,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
