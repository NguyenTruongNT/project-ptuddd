import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:studyshare/core/backend/workflow_rpc.dart';
import 'package:studyshare/core/contracts/command_result.dart';
import 'package:studyshare/core/contracts/models/notification_item.dart';
import 'package:studyshare/core/contracts/repositories/notification_repository.dart';
import 'package:studyshare/core/errors/app_error.dart';
import 'package:studyshare/core/mock/mock_fixtures.dart';
import 'package:studyshare/core/mock/mock_notification_query_repository.dart';
import 'package:studyshare/core/mock/mock_transaction_store.dart';
import 'package:studyshare/core/providers/mock_query_providers.dart';
import 'package:studyshare/features/notifications/presentation/notifications_page.dart';
import 'package:studyshare/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:studyshare/features/notifications/providers/notification_providers.dart';
import 'package:studyshare/l10n/app_localizations.dart';

const a = MockFixtures.userA;

MockTransactionStore _store() => MockTransactionStore.fromFixtures(
  clock: () => DateTime.utc(2026, 11, 23, 3),
);

// Router tối giản: hộp thư + màn đích giả để kiểm tra deep link.
Widget _app({
  required MockTransactionStore store,
  String viewer = a,
  String initial = '/notifications',
  List<Override> overrides = const [],
  Override? viewerOverride,
  ValueNotifier<Locale>? localeController,
}) {
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(
        path: '/home',
        builder: (context, state) =>
            Scaffold(appBar: AppBar(actions: const [NotificationBell()])),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsPage(),
      ),
      GoRoute(
        path: '/transactions/:transactionId',
        builder: (context, state) => Scaffold(
          body: Text('Giao dịch ${state.pathParameters['transactionId']}'),
        ),
      ),
      GoRoute(
        path: '/issues/:issueId',
        builder: (context, state) =>
            Scaffold(body: Text('Sự cố ${state.pathParameters['issueId']}')),
      ),
    ],
  );
  Widget app(Locale locale) => MaterialApp.router(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: router,
  );
  return ProviderScope(
    key: UniqueKey(),
    overrides: [
      workflowRpcProvider.overrideWithValue(null),
      viewerOverride ?? demoViewerIdProvider.overrideWith((ref) => viewer),
      mockTransactionStoreProvider.overrideWith((ref) => store),
      ...overrides,
    ],
    child: localeController == null
        ? app(const Locale('vi'))
        : ValueListenableBuilder<Locale>(
            valueListenable: localeController,
            builder: (_, locale, _) => app(locale),
          ),
  );
}

// Repository luôn lỗi mạng, để kiểm tra trạng thái lỗi + thử lại.
class _FailingQuery implements NotificationQueryRepository {
  int calls = 0;
  @override
  Future<List<AppNotification>> getMyNotifications({
    int offset = 0,
    int limit = 100,
  }) async {
    calls++;
    throw const AppError(
      DomainErrorCode.networkUnavailable,
      'Không thể tải dữ liệu. Kiểm tra kết nối và thử lại.',
    );
  }

  @override
  Future<int> getUnreadCount() async => 0;
}

void main() {
  testWidgets(
    'Đổi Việt/Anh cập nhật chuông, hộp thư và nội dung mà không sửa dữ liệu server',
    (tester) async {
      final store = _store();
      final request = store.appendNotification(
        recipientId: a,
        type: 'REQUEST_CREATED',
        entityType: NotificationEntityType.request,
        entityId: 'request-1',
        safePreview: 'Có yêu cầu mới cho tài liệu của bạn.',
      );
      final originalPreview = store.notification('notice-a-01')!.safePreview;
      final locale = ValueNotifier(const Locale('vi'));
      addTearDown(locale.dispose);
      await tester.pumpWidget(
        _app(store: store, initial: '/home', localeController: locale),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('Thông báo (2 chưa đọc)'), findsOneWidget);

      locale.value = const Locale('en');
      await tester.pumpAndSettle();
      expect(find.byTooltip('Notifications (2 unread)'), findsOneWidget);
      await tester.tap(find.byType(NotificationBell));
      await tester.pumpAndSettle();
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Unread (2)'), findsOneWidget);
      expect(find.text('New request'), findsOneWidget);
      expect(
        find.text('There is a new request for your material.'),
        findsOneWidget,
      );
      expect(find.text('Buyer reported a transfer'), findsOneWidget);
      expect(
        find.text(
          'The buyer reported a transfer. The seller needs to verify it outside the app.',
        ),
        findsOneWidget,
      );
      expect(find.text('Thông báo'), findsNothing);
      expect(find.text(originalPreview), findsNothing);
      expect(store.notification(request.id)!.isRead, isFalse);

      locale.value = const Locale('vi');
      await tester.pumpAndSettle();
      expect(find.text('Thông báo'), findsOneWidget);
      expect(find.text('Chưa đọc (2)'), findsOneWidget);
      expect(find.text(originalPreview), findsOneWidget);
      locale.value = const Locale('en');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Mark all as read'));
      await tester.pumpAndSettle();
      expect(find.text('Notifications marked as read: 2.'), findsOneWidget);
      expect(find.text('Read'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('notification-unread-dot')),
        findsNothing,
      );
      expect(store.notificationsFor(a).every((n) => n.isRead), isTrue);
      expect(store.notification('notice-a-01')!.safePreview, originalPreview);
      expect(store.notification(request.id)!.safePreview, request.safePreview);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Lỗi mạng và nút thử lại hiển thị bằng tiếng Anh', (
    tester,
  ) async {
    final failing = _FailingQuery();
    final locale = ValueNotifier(const Locale('en'));
    addTearDown(locale.dispose);
    await tester.pumpWidget(
      _app(
        store: _store(),
        localeController: locale,
        overrides: [
          notificationQueryRepositoryProvider.overrideWithValue(failing),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Could not load data. Check your connection and try again.'),
      findsOneWidget,
    );
    expect(
      find.text('Không thể tải dữ liệu. Kiểm tra kết nối và thử lại.'),
      findsNothing,
    );
    final before = failing.calls;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(failing.calls, greaterThan(before));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Mất ACK hiển thị lỗi tiếng Anh và vẫn mở nội dung', (
    tester,
  ) async {
    final locale = ValueNotifier(const Locale('en'));
    addTearDown(locale.dispose);
    await tester.pumpWidget(
      _app(
        store: _store(),
        localeController: locale,
        overrides: [
          notificationRepositoryProvider.overrideWithValue(_TimeoutCommands()),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buyer reported a transfer'));
    await tester.pumpAndSettle();
    expect(find.text('Giao dịch txn-sell-01'), findsOneWidget);
    expect(
      find.text(
        'The result is unknown. Retry the same action to check whether it was recorded.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Chưa rõ máy chủ'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Hiện nhóm chưa đọc, chạm vào thì đánh dấu đã đọc và mở giao dịch',
    (tester) async {
      final store = _store();
      await tester.pumpWidget(_app(store: store));
      await tester.pumpAndSettle();

      expect(find.text('Chưa đọc (1)'), findsOneWidget);
      expect(find.text('Người mua báo đã chuyển khoản'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('notification-unread-dot')),
        findsOneWidget,
      );

      await tester.tap(find.text('Người mua báo đã chuyển khoản'));
      await tester.pumpAndSettle();

      expect(find.text('Giao dịch txn-sell-01'), findsOneWidget);
      expect(store.notification('notice-a-01')!.isRead, isTrue);

      // Quay lại: thông báo nằm ở nhóm đã đọc, không còn chấm chưa đọc.
      final router = GoRouter.of(
        tester.element(find.text('Giao dịch txn-sell-01')),
      );
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('Đã đọc'), findsOneWidget);
      expect(find.textContaining('Chưa đọc'), findsNothing);
      expect(
        find.byKey(const ValueKey('notification-unread-dot')),
        findsNothing,
      );
    },
  );

  testWidgets('Thông báo Issue mở đúng màn sự cố', (tester) async {
    final store = _store()
      ..appendNotification(
        recipientId: a,
        type: 'ISSUE_OPENED',
        entityType: NotificationEntityType.issue,
        entityId: 'issue-mock-1',
        safePreview: 'Giáo trình Giải tích: Sự cố được mở.',
      );
    await tester.pumpWidget(_app(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Chưa đọc (2)'), findsOneWidget);
    await tester.tap(find.text('Có sự cố mới'));
    await tester.pumpAndSettle();
    expect(find.text('Sự cố issue-mock-1'), findsOneWidget);
  });

  testWidgets('Loại tài nguyên lạ: chỉ đánh dấu đã đọc, báo không mở được', (
    tester,
  ) async {
    final store = _store();
    final odd = store.appendNotification(
      recipientId: a,
      type: 'SOMETHING_NEW',
      entityType: NotificationEntityType.unknown,
      entityId: 'x',
      safePreview: 'Nội dung mới từ server.',
    );
    await tester.pumpWidget(_app(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nội dung mới từ server.'));
    await tester.pumpAndSettle();

    expect(find.text('Thông báo này không có nội dung để mở.'), findsOneWidget);
    expect(find.byType(NotificationsPage), findsOneWidget);
    expect(store.notification(odd.id)!.isRead, isTrue);
  });

  testWidgets('Đánh dấu tất cả đã đọc rồi nút bị tắt', (tester) async {
    final store = _store()
      ..appendNotification(
        recipientId: a,
        type: 'CANCELLATION_PROPOSED',
        entityType: NotificationEntityType.transaction,
        entityId: 'txn-sell-01',
        safePreview: 'Nhập môn Python: B đề nghị hủy giao dịch.',
      );
    await tester.pumpWidget(_app(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Đánh dấu tất cả đã đọc'));
    await tester.pumpAndSettle();

    expect(find.text('Đã đánh dấu 2 thông báo là đã đọc.'), findsOneWidget);
    expect(store.notificationsFor(a).every((n) => n.isRead), isTrue);
    final button = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.done_all),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('Hộp thư trống hiện trạng thái rỗng', (tester) async {
    await tester.pumpWidget(_app(store: _store(), viewer: MockFixtures.userC));
    await tester.pumpAndSettle();
    expect(find.textContaining('Chưa có thông báo nào.'), findsOneWidget);
  });

  testWidgets('Lỗi mạng hiện thông điệp an toàn và cho thử lại', (
    tester,
  ) async {
    final failing = _FailingQuery();
    await tester.pumpWidget(
      _app(
        store: _store(),
        overrides: [
          notificationQueryRepositoryProvider.overrideWithValue(failing),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Không thể tải dữ liệu. Kiểm tra kết nối và thử lại.'),
      findsOneWidget,
    );
    final before = failing.calls;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(failing.calls, greaterThan(before));
  });

  testWidgets('Chuông hiện số chưa đọc và mở hộp thư', (tester) async {
    final store = _store();
    await tester.pumpWidget(_app(store: store, initial: '/home'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Thông báo (1 chưa đọc)'), findsOneWidget);
    final badge = tester.widget<Badge>(find.byType(Badge));
    expect(badge.isLabelVisible, isTrue);

    await tester.tap(find.byType(NotificationBell));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsPage), findsOneWidget);

    // Đọc hết trong hộp thư rồi quay lại: badge biến mất.
    await tester.tap(find.byTooltip('Đánh dấu tất cả đã đọc'));
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(NotificationsPage))).pop();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Thông báo'), findsOneWidget);
    expect(tester.widget<Badge>(find.byType(Badge)).isLabelVisible, isFalse);
  });

  testWidgets('Lỗi đánh dấu đã đọc vẫn mở nội dung và báo cho người dùng', (
    tester,
  ) async {
    final store = _store();
    await tester.pumpWidget(
      _app(
        store: store,
        overrides: [
          notificationRepositoryProvider.overrideWithValue(_TimeoutCommands()),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Người mua báo đã chuyển khoản'));
    await tester.pumpAndSettle();
    expect(find.text('Giao dịch txn-sell-01'), findsOneWidget);
    expect(find.textContaining('Chưa rõ máy chủ'), findsOneWidget);
    expect(store.notification('notice-a-01')!.isRead, isFalse);
  });

  testWidgets(
    'Mở trực tiếp SCR-24 có nút Back quay về Home ở cả trạng thái lỗi/dữ liệu',
    (tester) async {
      await tester.pumpWidget(
        _app(
          store: _store(),
          overrides: [
            notificationQueryRepositoryProvider.overrideWithValue(
              _FailingQuery(),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(BackButton), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationBell), findsOneWidget);
    },
  );

  testWidgets(
    'Quá 100 thông báo: badge và nút đánh dấu tất cả vẫn thấy thông báo cũ chưa đọc',
    (tester) async {
      var tick = DateTime.utc(2026, 11, 20, 0);
      final store = MockTransactionStore.fromFixtures(
        clock: () {
          tick = tick.add(const Duration(minutes: 1));
          return tick;
        },
      );
      // Tạo 100 thông báo mới hơn đã đọc (fixture notice-a-01 lúc 2026-11-23 là cũ nhất, chưa đọc).
      for (var i = 0; i < 100; i++) {
        tick = DateTime.utc(2026, 11, 24).add(Duration(minutes: i));
        final item = store.appendNotification(
          recipientId: a,
          type: 'PAYMENT_CONFIRMED',
          entityType: NotificationEntityType.transaction,
          entityId: 'txn-sell-01',
          safePreview: 'Thông báo mới #$i',
        );
        store.markNotificationRead(item.id);
      }

      await tester.pumpWidget(_app(store: store, initial: '/home'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Thông báo (1 chưa đọc)'), findsOneWidget);

      await tester.tap(find.byType(NotificationBell));
      await tester.pumpAndSettle();

      expect(
        find.textContaining(
          'Còn 1 thông báo chưa đọc cũ hơn ngoài trang hiện tại.',
        ),
        findsOneWidget,
      );
      final markAllButton = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.done_all),
      );
      expect(markAllButton.onPressed, isNotNull);

      await tester.scrollUntilVisible(find.text('Tải thêm thông báo'), 400);
      await tester.tap(find.text('Tải thêm thông báo'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Chưa đọc (1)'), -400);
      expect(find.text('Chưa đọc (1)'), findsOneWidget);
      expect(find.text('Người mua báo đã chuyển khoản'), findsOneWidget);
    },
  );

  group('Đổi phiên khi hộp thư đang mở', _sessionTests);
}

// Người xem có thể đổi khi màn đang mở (đăng xuất A rồi đăng nhập B).
class _Viewer extends Notifier<String> {
  @override
  String build() => a;
  void change(String next) => state = next;
}

final _viewerProvider = NotifierProvider<_Viewer, String>(_Viewer.new);

// Hộp thư A quá 100 thông báo (preview riêng của A), B có một thông báo.
MockTransactionStore _twoInboxes() {
  var tick = DateTime.utc(2026, 11, 24);
  final store = MockTransactionStore.fromFixtures(clock: () => tick);
  for (var i = 0; i < 120; i++) {
    tick = DateTime.utc(2026, 11, 24).add(Duration(minutes: i));
    store.appendNotification(
      recipientId: a,
      type: 'PAYMENT_REPORTED',
      entityType: NotificationEntityType.transaction,
      entityId: 'txn-sell-01',
      safePreview: 'Riêng của A #$i',
    );
  }
  tick = DateTime.utc(2026, 11, 26);
  store.appendNotification(
    recipientId: MockFixtures.userB,
    type: 'SELLER_PAYMENT_CONFIRMED',
    entityType: NotificationEntityType.transaction,
    entityId: 'txn-sell-01',
    safePreview: 'Riêng của B',
  );
  return store;
}

// Bọc mock thật; trang sau (offset > 0) và trang đầu (khi delayFirstPage)
// chờ Completer để chủ động cho kết quả về muộn.
class _GatedQuery implements NotificationQueryRepository {
  _GatedQuery(this.inner, this.gates, {this.delayFirstPage = false});
  final NotificationQueryRepository inner;
  final _Gates gates;
  final bool delayFirstPage;

  @override
  Future<List<AppNotification>> getMyNotifications({
    int offset = 0,
    int limit = 100,
  }) async {
    final result = await inner.getMyNotifications(offset: offset, limit: limit);
    if (offset > 0) await gates.nextPage.future;
    if (offset == 0 && delayFirstPage) await gates.firstPage.future;
    return result;
  }

  @override
  Future<int> getUnreadCount() => inner.getUnreadCount();
}

class _Gates {
  final nextPage = Completer<void>();
  final firstPage = Completer<void>();
}

void _sessionTests() {
  Iterable<Text> aPreviews(WidgetTester tester) => tester
      .widgetList<Text>(find.byType(Text))
      .where((t) => (t.data ?? '').startsWith('Riêng của A'));

  testWidgets(
    'A tải trang 2 rồi đổi sang B khi màn đang mở: không còn dữ liệu A',
    (tester) async {
      final store = _twoInboxes();
      await tester.pumpWidget(
        _app(
          store: store,
          viewerOverride: demoViewerIdProvider.overrideWith(
            (ref) => ref.watch(_viewerProvider),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Tải thêm thông báo'), 400);
      await tester.tap(find.text('Tải thêm thông báo'));
      await tester.pumpAndSettle();
      // Trang 2 của A đã được ghép (thông báo cũ nhất của A).
      await tester.scrollUntilVisible(find.text('Riêng của A #0'), 400);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(NotificationsPage)),
      );
      container.read(_viewerProvider.notifier).change(MockFixtures.userB);
      await tester.pumpAndSettle();

      expect(aPreviews(tester), isEmpty);
      expect(find.text('Riêng của B'), findsOneWidget);
      expect(find.text('Tải thêm thông báo'), findsNothing);
    },
  );

  testWidgets('Đổi phiên lúc đang tải thêm: trang của A về muộn bị bỏ, '
      'không hiện A trong lúc B đang tải', (tester) async {
    final store = _twoInboxes();
    final gates = _Gates();
    await tester.pumpWidget(
      _app(
        store: store,
        viewerOverride: demoViewerIdProvider.overrideWith(
          (ref) => ref.watch(_viewerProvider),
        ),
        overrides: [
          notificationQueryRepositoryProvider.overrideWith((ref) {
            final viewer = ref.watch(demoViewerIdProvider);
            return _GatedQuery(
              MockNotificationQueryRepository(
                demoViewerId: viewer,
                store: store,
              ),
              gates,
              delayFirstPage: viewer == MockFixtures.userB,
            );
          }),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Tải thêm thông báo'), 400);
    await tester.tap(find.text('Tải thêm thông báo'));
    await tester.pump(); // Đang chờ trang 2 của A.

    final container = ProviderScope.containerOf(
      tester.element(find.byType(NotificationsPage)),
    );
    container.read(_viewerProvider.notifier).change(MockFixtures.userB);
    await tester.pump();
    await tester.pump();

    // B đang tải: hiện loading, không giữ danh sách của A.
    expect(aPreviews(tester), isEmpty);

    // Trang 2 của A về muộn, rồi B tải xong.
    gates.nextPage.complete();
    await tester.pump();
    gates.firstPage.complete();
    await tester.pumpAndSettle();

    expect(aPreviews(tester), isEmpty);
    expect(find.text('Riêng của B'), findsOneWidget);
    expect(find.text('Tải thêm thông báo'), findsNothing);
  });

  testWidgets('Đánh dấu tất cả: không kết luận hết chưa đọc từ count = 0', (
    tester,
  ) async {
    final store = _store();
    await tester.pumpWidget(
      _app(
        store: store,
        overrides: [
          // Retry ý định cũ trả 0 nhưng hộp thư vẫn còn thông báo chưa đọc.
          notificationRepositoryProvider.overrideWithValue(_ZeroMarkAll()),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Đánh dấu tất cả đã đọc'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Không còn thông báo chưa đọc'), findsNothing);
    expect(
      find.text(
        'Không có thông báo nào cần đánh dấu thêm. '
        'Vẫn còn 1 thông báo chưa đọc mới đến.',
      ),
      findsOneWidget,
    );
  });
}

class _ZeroMarkAll implements NotificationRepository {
  @override
  Future<CommandResult<AppNotification>> markRead(
    String notificationId, {
    required String idempotencyKey,
  }) async => const CommandError(DomainErrorCode.unexpectedError, 'x');

  @override
  Future<CommandResult<int>> markAllRead({
    required String idempotencyKey,
  }) async => const CommandOk(0, null);
}

class _TimeoutCommands implements NotificationRepository {
  @override
  Future<CommandResult<AppNotification>> markRead(
    String notificationId, {
    required String idempotencyKey,
  }) async => const CommandError(
    DomainErrorCode.timeoutUnknown,
    'Chưa rõ máy chủ đã ghi nhận hay chưa.',
  );

  @override
  Future<CommandResult<int>> markAllRead({
    required String idempotencyKey,
  }) async => const CommandError(
    DomainErrorCode.timeoutUnknown,
    'Chưa rõ máy chủ đã ghi nhận hay chưa.',
  );
}
