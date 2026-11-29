import 'dart:convert';

/// 表单校验与密码强度。纯函数，便于单元测试。
enum PasswordStrength {
  weak('弱'),
  fair('一般'),
  good('较强'),
  strong('很强');

  const PasswordStrength(this.label);

  final String label;
}

abstract final class Validators {
  static final RegExp _usernamePattern =
      RegExp(r'^[一-龥A-Za-z0-9_]{3,20}$');

  static const int usernameMinLength = 3;
  static const int usernameMaxLength = 20;
  static const int passwordMinLength = 6;

  /// 返回 null 表示通过。
  static String? username(String? value) {
    final String name = value?.trim() ?? '';
    if (name.isEmpty) {
      return '请输入用户名';
    }
    if (name.length < usernameMinLength) {
      return '用户名至少 $usernameMinLength 位';
    }
    if (name.length > usernameMaxLength) {
      return '用户名最多 $usernameMaxLength 位';
    }
    if (!_usernamePattern.hasMatch(name)) {
      return '只能包含中文、字母、数字和下划线';
    }
    return null;
  }

  static String? password(String? value) {
    final String text = value ?? '';
    if (text.isEmpty) {
      return '请输入密码';
    }
    if (text.length < passwordMinLength) {
      return '密码至少 $passwordMinLength 位';
    }
    if (text.length > 64) {
      return '密码最多 64 位';
    }
    // 与服务端一致：bcrypt 仅处理前 72 字节。
    if (utf8.encode(text).length > 72) {
      return '密码过长';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return '请再次输入密码';
    }
    if (value != password) {
      return '两次输入的密码不一致';
    }
    return null;
  }

  static PasswordStrength passwordStrength(String value) {
    if (value.isEmpty) {
      return PasswordStrength.weak;
    }
    int score = 0;
    if (value.length >= 8) {
      score++;
    }
    if (value.length >= 12) {
      score++;
    }
    final bool hasLetter = RegExp('[A-Za-z]').hasMatch(value);
    final bool hasDigit = RegExp(r'\d').hasMatch(value);
    final bool hasSymbol = RegExp(r'[^A-Za-z0-9]').hasMatch(value);
    if (hasLetter && hasDigit) {
      score++;
    }
    if (hasSymbol) {
      score++;
    }
    return switch (score) {
      0 || 1 => PasswordStrength.weak,
      2 => PasswordStrength.fair,
      3 => PasswordStrength.good,
      _ => PasswordStrength.strong,
    };
  }
}
