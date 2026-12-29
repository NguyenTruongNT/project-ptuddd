import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyshare/app/studyshare_app.dart';
import 'package:studyshare/core/auth/auth_session_providers.dart';
import 'package:studyshare/app/app_router.dart';
import 'package:studyshare/core/preferences/app_preferences.dart';

Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<ProviderContainer> _open(WidgetTester tester, String route) async {
  tester.view.physicalSize = const Size(1000, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        demoModeProvider.overrideWith(() => DemoModeController(initial: true)),
      ],
      child: const StudyShareApp(),
    ),
  );
  await _frames(tester);
  final container = ProviderScope.containerOf(
    tester.element(find.byType(StudyShareApp)),
  );
  await container.read(appPreferencesProvider.notifier).setLeaves(false);
  container.read(appRouterProvider).go(route);
  await _frames(tester);
  return container;
}

void main() {
  testWidgets('A QR mismatch stays blocked while its error changes language', (
    tester,
  ) async {
    final container = await _open(tester, '/handovers/handover-borrow-01/scan');
    await tester.tap(find.text('Mã sai: mat-wrong-isbn'));
    await _frames(tester);
    expect(find.text('CẢNH BÁO: QR_MISMATCH'), findsOneWidget);
    await container.read(appPreferencesProvider.notifier).setLocale('en');
    await _frames(tester);
    expect(find.text('WARNING: QR_MISMATCH'), findsOneWidget);
    expect(
      find.text(
        'The QR code does not match this material or handover leg. Please check the physical material.',
      ),
      findsOneWidget,
    );
    expect(find.text('Confirm code and continue'), findsNothing);
    final manual = tester.widget<TextButton>(
      find.ancestor(
        of: find.text('QR code too faint or damaged to scan?'),
        matching: find.byType(TextButton),
      ),
    );
    expect(manual.onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  final routes = <String, List<String>>{
    '/explore': ['Explore materials', 'All', 'Borrow', 'Donate', 'Sell'],
    '/transactions': [
      'Active',
      'Closed',
      'Has issues',
      'Awaiting payment confirmation',
    ],
    '/transactions/txn-sell-01': [
      'Transaction details',
      'Seller',
      'Buyer',
      'Payment (outside the app)',
      '90.000 VND',
    ],
    '/deliveries': [
      'Delivery tasks',
      'Available',
      'Applied',
      'In progress',
      'History',
      'Material delivery',
    ],
    '/deliveries/task-donate-01': [
      'Delivery details',
      'Task status',
      'Meeting points and route',
    ],
    '/deliveries/new?transactionId=txn-delivery-01': [
      'Choose delivery method and meeting point',
      'Courier',
      'Direct handover',
      'Pickup point *',
    ],
    '/handovers/handover-borrow-01/prepare': [
      'Prepare handover',
      'Receipt confirmed',
      'Handover details',
    ],
    '/handovers/handover-borrow-01/ack': [
      'Confirm material receipt',
      'Receipt confirmed',
      'Handover details',
    ],
    '/handovers/handover-borrow-01/scan': [
      'Scan material QR code',
      'Enter QR contents manually',
    ],
    '/issues': ['Issues', 'Open', 'Resolved'],
    '/issues/new?transactionId=txn-borrow-01': [
      'Report an issue',
      'Issue type',
      'Wrong material',
      'Describe the issue',
    ],
    '/requests': [
      'Request center',
      'Retry',
      'Could not load requests. Check your sign-in and connection, then retry.',
    ],
    '/listings/list-donate-01': [
      'Listing details',
      'Owner',
      'About the material',
      'Information from the owner',
    ],
    '/dev/screens': [
      '26-screen catalog (demo)',
      'SCR-02 • Sign in',
      'SCR-06 • Listing details',
    ],
  };
  for (final entry in routes.entries) {
    testWidgets('Locale changes on the open page: ${entry.key}', (
      tester,
    ) async {
      final container = await _open(tester, entry.key);
      final router = container.read(appRouterProvider);
      final routeBefore = router.routerDelegate.currentConfiguration.uri;
      final preferences = container.read(appPreferencesProvider.notifier);
      await preferences.setLocale('en');
      await _frames(tester);
      for (final text in entry.value) {
        expect(
          find.text(text),
          findsWidgets,
          reason:
              '${entry.key}: $text; rendered: ${tester.widgetList<Text>(find.byType(Text)).map((widget) => widget.data).toList()}',
        );
      }
      expect(router.routerDelegate.currentConfiguration.uri, routeBefore);
      expect(tester.takeException(), isNull);
      await preferences.setLocale('vi');
      await _frames(tester);
      expect(
        Localizations.localeOf(tester.element(find.byType(Scaffold).last))
            .languageCode,
        'vi',
      );
      expect(router.routerDelegate.currentConfiguration.uri, routeBefore);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'An existing validation error changes language and preserves the form',
    (tester) async {
      final container = await _open(
        tester,
        '/issues/new?transactionId=txn-borrow-01',
      );
      await tester.tap(find.text('Gửi báo cáo'));
      await _frames(tester);
      expect(find.text('Vui lòng mô tả sự cố.'), findsOneWidget);
      await container.read(appPreferencesProvider.notifier).setLocale('en');
      await _frames(tester);
      expect(find.text('Please describe the issue.'), findsOneWidget);
      expect(find.text('Vui lòng mô tả sự cố.'), findsNothing);
      await tester.enterText(
        find.byKey(const Key('issue-reason')),
        'Bìa sách bị rách.',
      );
      await container.read(appPreferencesProvider.notifier).setLocale('vi');
      await _frames(tester);
      expect(find.text('Bìa sách bị rách.'), findsOneWidget);
      expect(find.text('Vui lòng mô tả sự cố.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('StudyShare shows five tabs in Vietnamese', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          demoModeProvider.overrideWith(
            () => DemoModeController(initial: true),
          ),
        ],
        child: const StudyShareApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Trang chủ'), findsWidgets);
    expect(find.text('Khám phá'), findsOneWidget);
    expect(find.text('Đăng tin'), findsOneWidget);
    expect(find.text('Giao dịch'), findsOneWidget);
    expect(find.text('Cá nhân'), findsOneWidget);
  });
}
