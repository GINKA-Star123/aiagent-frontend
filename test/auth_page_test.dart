import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_client/api/api_client.dart';
import 'package:flutter_client/auth/auth_page.dart';
import 'package:flutter_client/identity/user_identity.dart';
import 'package:flutter_client/theme/app_theme.dart';

Future<UserIdentity> _unusedLogin({
  required String identifier,
  required String password,
  required String baseUrl,
}) {
  throw UnimplementedError();
}

Future<UserIdentity> _unusedRegister({
  required String email,
  required String username,
  required String password,
  required String baseUrl,
}) {
  throw UnimplementedError();
}

Future<UserIdentity> _failingLogin({
  required String identifier,
  required String password,
  required String baseUrl,
}) {
  throw AuthConnectionException('offline');
}

void main() {
  testWidgets('auth page keeps a local-mode entry without faking login', (
    tester,
  ) async {
    var enteredLocalMode = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: AuthPage(
          onLogin: _unusedLogin,
          onRegister: _unusedRegister,
          onContinueOffline: () {
            enteredLocalMode = true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final localEntry = find.text('不登录，先本地进入');
    expect(localEntry, findsOneWidget);
    await tester.ensureVisible(localEntry);
    await tester.tap(localEntry);
    await tester.pump();

    expect(enteredLocalMode, isTrue);
  });

  testWidgets('connection failure offers retry and local mode', (tester) async {
    var enteredLocalMode = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: AuthPage(
          onLogin: _failingLogin,
          onRegister: _unusedRegister,
          onContinueOffline: () {
            enteredLocalMode = true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '测试用户');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.enterText(fields.at(2), 'https://offline.invalid');
    await tester.tap(find.widgetWithText(FilledButton, '登录'));
    await tester.pumpAndSettle();

    expect(find.textContaining('服务器连接失败'), findsOneWidget);
    expect(find.text('重试连接'), findsOneWidget);
    final localEntry = find.text('继续进入聊天（本地模式）');
    expect(localEntry, findsOneWidget);
    await tester.ensureVisible(localEntry);
    await tester.tap(localEntry);
    await tester.pump();
    expect(enteredLocalMode, isTrue);
  });
}
