import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_background.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_check_row.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/logo_mark.dart';
import '../application/auth_controller.dart';
import 'widgets/password_strength_bar.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  bool _obscure = true;
  bool _agreed = false;
  bool _submitting = false;
  String? _usernameError;
  String? _passwordError;
  String? _confirmError;
  String? _termsError;
  String? _formError;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String name = _username.text.trim();
    final String password = _password.text;
    final String? usernameError = Validators.username(name);
    final String? passwordError = Validators.password(password);
    final String? confirmError = Validators.confirmPassword(_confirm.text, password);
    final String? termsError = _agreed ? null : '请先阅读并同意用户协议与隐私政策';

    setState(() {
      _usernameError = usernameError;
      _passwordError = passwordError;
      _confirmError = confirmError;
      _termsError = termsError;
      _formError = null;
    });
    if (usernameError != null ||
        passwordError != null ||
        confirmError != null ||
        termsError != null) {
      return;
    }

    setState(() => _submitting = true);
    try {
      await ref.read(authControllerProvider.notifier).register(
            username: name,
            password: password,
          );
      if (!mounted) {
        return;
      }
      showAppToast(context, '注册成功，请登录');
      context.go(
        '${AppRoutes.login}?username=${Uri.encodeQueryComponent(name)}',
      );
    } on AppException catch (error) {
      if (mounted) {
        setState(() => _formError = error.message);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _formError = '注册失败，请稍后重试');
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
                              _TabPill(
                                label: '登录',
                                selected: false,
                                onTap: () => context.go(AppRoutes.login),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              const _TabPill(label: '注册', selected: true),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            label: '用户名',
                            controller: _username,
                            hint: '3–20 位，中文/字母/数字/下划线',
                            errorText: _usernameError,
                            textInputAction: TextInputAction.next,
                            enabled: !_submitting,
                            autofillHints: const <String>[
                              AutofillHints.newUsername,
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
                            hint: '至少 6 位',
                            errorText: _passwordError,
                            obscureText: _obscure,
                            enabled: !_submitting,
                            textInputAction: TextInputAction.next,
                            autofillHints: const <String>[
                              AutofillHints.newPassword,
                            ],
                            onChanged: (_) => setState(() {
                              _passwordError = null;
                            }),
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
                          if (_password.text.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 6),
                            PasswordStrengthBar(
                              strength:
                                  Validators.passwordStrength(_password.text),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.sm),
                          AppTextField(
                            label: '确认密码',
                            controller: _confirm,
                            hint: '请再次输入密码',
                            errorText: _confirmError,
                            obscureText: _obscure,
                            enabled: !_submitting,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _submit(),
                            onChanged: (_) {
                              if (_confirmError != null) {
                                setState(() => _confirmError = null);
                              }
                            },
                          ),
                          const SizedBox(height: 4),
                          AppCheckRow(
                            value: _agreed,
                            onChanged: (bool value) => setState(() {
                              _agreed = value;
                              if (value) {
                                _termsError = null;
                              }
                            }),
                            label: '我已阅读并同意《用户协议》与《隐私政策》',
                            errorText: _termsError,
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
                            label: _submitting ? '注册中…' : '注册',
                            icon: _submitting
                                ? null
                                : Icons.person_add_alt_1_rounded,
                            loading: _submitting,
                            expand: true,
                            onPressed: _submitting ? null : _submit,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      '注册后数据将加密存储并同步到云端。',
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
