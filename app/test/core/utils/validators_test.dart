import 'package:flutter_test/flutter_test.dart';
import 'package:resource_sentinel/core/utils/validators.dart';

void main() {
  group('用户名校验', () {
    test('合法用户名通过', () {
      expect(Validators.username('demo_user'), isNull);
      expect(Validators.username('张三123'), isNull);
      expect(Validators.username('abc'), isNull);
    });

    test('空值、过短、过长、非法字符被拒绝', () {
      expect(Validators.username(null), isNotNull);
      expect(Validators.username('  '), isNotNull);
      expect(Validators.username('ab'), isNotNull);
      expect(Validators.username('a' * 21), isNotNull);
      expect(Validators.username('bad-name'), isNotNull);
      expect(Validators.username('空格 名'), isNotNull);
    });
  });

  group('密码校验', () {
    test('至少 6 位', () {
      expect(Validators.password('123456'), isNull);
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password(''), isNotNull);
    });

    test('确认密码必须一致', () {
      expect(Validators.confirmPassword('123456', '123456'), isNull);
      expect(Validators.confirmPassword('123457', '123456'), isNotNull);
      expect(Validators.confirmPassword('', '123456'), isNotNull);
    });
  });

  group('密码强度', () {
    test('按长度与字符种类分级', () {
      expect(Validators.passwordStrength('123456'), PasswordStrength.weak);
      expect(Validators.passwordStrength('abcdef12'), PasswordStrength.fair);
      expect(Validators.passwordStrength('abcdef123456'), PasswordStrength.good);
      expect(
        Validators.passwordStrength('Abcdef123456!'),
        PasswordStrength.strong,
      );
    });
  });
}
