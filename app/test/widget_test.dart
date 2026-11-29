import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:resource_sentinel/app.dart';
import 'package:resource_sentinel/core/errors/app_exception.dart';
import 'package:resource_sentinel/data/local/app_database.dart';
import 'package:resource_sentinel/data/local/session_store.dart';
import 'package:resource_sentinel/data/models/auth_user.dart';
import 'package:resource_sentinel/data/repositories/auth_repository.dart';
import 'package:resource_sentinel/shared/widgets/app_buttons.dart';

import 'helpers/test_database.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.restoredUser, this.remembered});

  final AuthUser? restoredUser;
  final RememberedCredentials? remembered;

  int loginCount = 0;
  bool loggedOut = false;

  @override
  Future<AuthUser?> restoreSession() async => restoredUser;

  @override
  Future<AuthUser> login({
    required String username,
    required String password,
    required bool remember,
  }) async {
    loginCount++;
    if (password != '123456') {
      throw const AppException('用户名或密码错误', code: 1005);
    }
    return AuthUser(id: 1, username: username);
  }

  @override
  Future<void> register({
    required String username,
    required String password,
  }) async {}

  @override
  Future<void> logout() async {
    loggedOut = true;
  }

  @override
  Future<void> deleteAccount(String password) async {}

  @override
  Future<RememberedCredentials?> readRemembered() async => remembered;

  @override
  Future<void> clearSession() async {}
}

Future<void> _pumpApp(WidgetTester tester, FakeAuthRepository repository) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        appDatabaseProvider.overrideWithValue(inMemoryDatabase()),
      ],
      child: const ResourceSentinelApp(),
    ),
  );
  // 启动 → 恢复登录态微任务 → 登录页。
  await tester.pump();
  await tester.pump();
}

void main() {
  setUpAll(initTestDatabaseFactory);

  testWidgets('空表单提交时就近提示错误', (WidgetTester tester) async {
    final FakeAuthRepository repository = FakeAuthRepository();
    await _pumpApp(tester, repository);

    await tester.tap(find.widgetWithText(PrimaryButton, '登录'));
    await tester.pump();

    expect(find.text('请输入用户名'), findsOneWidget);
    expect(find.text('请输入密码'), findsOneWidget);
    expect(repository.loginCount, 0);
  });

  testWidgets('密码错误时展示服务端提示', (WidgetTester tester) async {
    final FakeAuthRepository repository = FakeAuthRepository();
    await _pumpApp(tester, repository);

    await tester.enterText(find.byType(TextField).at(0), 'demo_user');
    await tester.enterText(find.byType(TextField).at(1), '000000');
    await tester.tap(find.widgetWithText(PrimaryButton, '登录'));
    await tester.pump();
    await tester.pump();

    expect(find.text('用户名或密码错误'), findsOneWidget);
    expect(repository.loginCount, 1);
  });

  testWidgets('登录成功进入大屏并展示用户名', (WidgetTester tester) async {
    final FakeAuthRepository repository = FakeAuthRepository();
    await _pumpApp(tester, repository);

    await tester.enterText(find.byType(TextField).at(0), 'demo_user');
    await tester.enterText(find.byType(TextField).at(1), '123456');
    await tester.tap(find.widgetWithText(PrimaryButton, '登录'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('手机流量'), findsOneWidget);
    expect(find.text('demo_user'), findsOneWidget);

    // 卸载页面，释放时钟与呼吸灯定时器。
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('记住密码自动填充用户名与密码', (WidgetTester tester) async {
    final FakeAuthRepository repository = FakeAuthRepository(
      remembered: const RememberedCredentials(
        username: 'saved_user',
        password: '123456',
      ),
    );
    await _pumpApp(tester, repository);

    final TextField usernameField =
        tester.widget<TextField>(find.byType(TextField).at(0));
    final TextField passwordField =
        tester.widget<TextField>(find.byType(TextField).at(1));

    expect(usernameField.controller?.text, 'saved_user');
    expect(passwordField.controller?.text, '123456');
  });
}
