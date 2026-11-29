import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:studyshare/core/auth/auth_repository.dart';
import 'package:studyshare/core/auth/auth_session_providers.dart';
import 'package:studyshare/design_system/theme/studyshare_theme.dart';
import 'package:studyshare/features/auth/presentation/change_password_page.dart';
import 'package:studyshare/l10n/app_localizations.dart';

import '../../support/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository auth;
  setUp(() {
    auth = FakeAuthRepository();
    auth.emit(
      const AuthSnapshot.signedIn(
        AuthIdentity(id: 'real-user-a', email: 'a@example.test'),
      ),
    );
  });
  tearDown(() => auth.close());
  Future<void> open(WidgetTester tester, {double scale = 1}) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(
      initialLocation: '/account/change-password',
      routes: [
        GoRoute(
          path: '/account/change-password',
          builder: (_, _) => const ChangePasswordPage(),
        ),
        GoRoute(
          path: '/profile',
          builder: (_, _) => const Scaffold(body: Text('Trang cá nhân')),
        ),
        GoRoute(
          path: '/login',
          builder: (_, _) => const Scaffold(body: Text('Đăng nhập lại')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(auth)],
        child: MaterialApp.router(
          routerConfig: router,
          theme: StudyShareTheme.build(Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (c, child) => MediaQuery(
            data: MediaQuery.of(c)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> fill(
    WidgetTester t, {
    String current = 'legacy',
    String next = 'NewPass2!',
    String repeat = 'NewPass2!',
  }) async {
    for (final (i, value) in [(0, current), (1, next), (2, repeat)]) {
      final f = find.byKey(ValueKey('change-password-$i'));
      await t.ensureVisible(f);
      await t.enterText(f, value);
    }
  }

  Future<void> send(WidgetTester t) async {
    final b = find.byKey(const ValueKey('change-password-submit'));
    await t.ensureVisible(b);
    await t.tap(b);
    await t.pumpAndSettle();
  }

  testWidgets('Chặn rỗng/yếu/không khớp; không áp policy mới cho mật khẩu cũ', (
    t,
  ) async {
    await open(t);
    await send(t);
    expect(auth.passwordChangeCalls, 0);
    await fill(t, next: 'weak', repeat: 'weak');
    await send(t);
    expect(auth.passwordChangeCalls, 0);
    await fill(t, repeat: 'OtherPass3!');
    await send(t);
    expect(auth.passwordChangeCalls, 0);
    await fill(t);
    await send(t);
    expect(auth.passwordChangeCalls, 1);
    expect(find.text('Đăng nhập lại'), findsOneWidget);
  });
  testWidgets('Lỗi mật khẩu cũ được dịch; xóa cả ba ô sau gửi', (t) async {
    auth.passwordChangeError = const AuthException(
      'raw server text',
      code: 'current_password_mismatch',
    );
    await open(t);
    await fill(t);
    await send(t);
    expect(find.textContaining('Mật khẩu hiện tại chưa đúng'), findsOneWidget);
    expect(find.text('raw server text'), findsNothing);
    for (final f in t.widgetList<TextFormField>(find.byType(TextFormField))) {
      expect(f.controller!.text, isEmpty);
    }
  });
  testWidgets(
    'Kết quả chưa rõ chỉ cho kết thúc phiên, không gửi lại đổi mật khẩu',
    (t) async {
      auth.passwordOutcome = PasswordChangeOutcome.unknown;
      await open(t);
      await fill(t);
      await send(t);
      expect(
        find.byKey(const ValueKey('change-password-submit')),
        findsNothing,
      );
      final b = find.text('Kết thúc phiên và đăng nhập lại');
      await t.ensureVisible(b);
      await t.tap(b);
      await t.pumpAndSettle();
      expect(auth.passwordChangeCalls, 1);
      expect(auth.passwordSignOutCalls, 1);
    },
  );
  testWidgets('Khôi phục từ tài khoản hiện tại không bị điều hướng về Home', (
    t,
  ) async {
    await open(t);
    final b = find.text('Quên mật khẩu hiện tại?');
    await t.ensureVisible(b);
    await t.tap(b);
    await t.pumpAndSettle();
    expect(auth.resetCalls, 1);
    expect(find.text('Đổi mật khẩu'), findsWidgets);
    await t.pumpWidget(const SizedBox.shrink()); // Hủy cooldown khi rời màn.
  });
  testWidgets('Mobile chữ lớn không tràn; nút bị khóa trong lúc gửi', (
    t,
  ) async {
    auth.passwordChangePending = Completer<void>();
    await open(t, scale: 1.6);
    await fill(t);
    final b = find.byKey(const ValueKey('change-password-submit'));
    await t.ensureVisible(b);
    await t.tap(b);
    await t.pump();
    expect(t.widget<FilledButton>(b).onPressed, isNull);
    expect(t.takeException(), isNull);
    auth.passwordChangePending!.complete();
    await t.pumpAndSettle();
    expect(auth.passwordChangeCalls, 1);
  });
}
