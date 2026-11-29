import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyshare/app/app_router.dart';
import 'package:studyshare/app/studyshare_app.dart';
import 'package:studyshare/core/auth/auth_session_providers.dart';
import 'package:studyshare/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:studyshare/features/profile_settings/profile_page.dart';
import 'package:studyshare/features/transactions/presentation/my_transactions_page.dart';

import '../auth/auth_flow_test.dart' show frames;

Future<ProviderContainer> _start(WidgetTester tester, String location) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        demoModeProvider.overrideWith(() => DemoModeController(initial: true)),
      ],
      child: const StudyShareApp(),
    ),
  );
  await frames(tester);
  final container = ProviderScope.containerOf(
    tester.element(find.byType(StudyShareApp)),
  );
  container.read(appRouterProvider).go(location);
  await frames(tester);
  return container;
}

String _path(ProviderContainer c) => c
    .read(appRouterProvider)
    .routerDelegate
    .currentConfiguration
    .uri
    .toString();

void main() {
  testWidgets(
    'Tab Giao dịch từ navbar: không có chữ StudyShare, không có Back',
    (tester) async {
      await _start(tester, '/transactions');
      expect(find.byType(MyTransactionsPage), findsOneWidget);
      expect(find.text('StudyShare'), findsNothing);
      expect(find.byType(BackButton), findsNothing);
      // Từ navbar: "Giao dịch" cùng hàng chuông trên AppBar, không lặp trong trang.
      expect(find.byType(NotificationBell), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Giao dịch'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(MyTransactionsPage),
          matching: find.text('Giao dịch'),
        ),
        findsNothing,
      );
    },
  );

  testWidgets(
    'Mở từ Hồ sơ: có mũi tên, bấm quay về Hồ sơ, tab sau đó sạch cờ',
    (tester) async {
      final container = await _start(tester, '/profile');
      final link = find.byIcon(Icons.swap_horiz).first;
      await tester.ensureVisible(link);
      await tester.tap(link);
      await frames(tester);
      expect(find.byType(MyTransactionsPage), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);
      // Tiêu đề "Giao dịch" cùng hàng mũi tên, không chuông, không tiêu đề lớn lặp lại.
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Giao dịch'),
        ),
        findsOneWidget,
      );
      expect(find.byType(NotificationBell), findsNothing);
      expect(
        find.descendant(
          of: find.byType(MyTransactionsPage),
          matching: find.text('Giao dịch'),
        ),
        findsNothing,
      );

      await tester.tap(find.byType(BackButton));
      await frames(tester);
      expect(find.byType(ProfilePage), findsOneWidget);
      expect(_path(container), '/profile');

      // Bấm tab Giao dịch trên navbar sau đó: không còn mũi tên.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byIcon(Icons.swap_horiz),
        ),
      );
      await frames(tester);
      expect(_path(container), '/transactions');
      expect(find.byType(BackButton), findsNothing);
    },
  );

  testWidgets('Mở từ Hồ sơ: nút Back hệ thống quay về Hồ sơ', (tester) async {
    final container = await _start(tester, '/transactions?from=profile');
    expect(find.byType(BackButton), findsOneWidget);
    await tester.binding.handlePopRoute();
    await frames(tester);
    expect(_path(container), '/profile');
  });

  testWidgets('AppBar Trang chủ có logo bên trái chữ StudyShare', (
    tester,
  ) async {
    await _start(tester, '/home');
    final appBar = find.byType(AppBar);
    final logo = find.descendant(of: appBar, matching: find.byType(Image));
    final title = find.descendant(
      of: appBar,
      matching: find.text('StudyShare'),
    );
    expect(logo, findsOneWidget);
    expect(title, findsOneWidget);
    expect(tester.getCenter(logo).dx, lessThan(tester.getCenter(title).dx));
  });
}
