import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:studyshare/core/auth/auth_session_providers.dart';
import 'package:studyshare/core/contracts/command_result.dart';
import 'package:studyshare/core/contracts/models/handover.dart';
import 'package:studyshare/core/contracts/models/transaction.dart';
import 'package:studyshare/core/contracts/models/notification_item.dart';
import 'package:studyshare/core/contracts/repositories/notification_repository.dart';
import 'package:studyshare/core/contracts/repositories/transaction_repository.dart';
import 'package:studyshare/core/providers/mock_query_providers.dart';
import 'package:studyshare/features/handovers/domain/handover_feature_repository.dart';
import 'package:studyshare/features/handovers/presentation/prepare_handover_page.dart';
import 'package:studyshare/features/handovers/presentation/receiver_ack_page.dart';
import 'package:studyshare/features/handovers/providers/handover_providers.dart';
import 'package:studyshare/features/transactions/data/supabase_transaction_repository.dart';
import 'package:studyshare/features/transactions/presentation/transaction_details_page.dart';
import 'package:studyshare/features/transactions/providers/transaction_providers.dart';
import 'package:studyshare/features/notifications/presentation/notifications_page.dart';
import 'package:studyshare/features/notifications/providers/notification_providers.dart';
import 'package:studyshare/l10n/app_localizations.dart';

import '../../support/workflow_rpc_fixture.dart';

Map<String, dynamic> _dto({
  bool owner = false,
  bool returning = false,
  bool pending = false,
}) {
  final dto = transactionRpcFixture();
  (dto['transaction'] as Map<String, dynamic>).addAll({
    'type': 'BORROW',
    'status': returning ? 'RETURN_IN_PROGRESS' : 'HANDOVER_IN_PROGRESS',
    'agreedPriceVnd': null,
    'agreedBorrowDays': 7,
  });
  dto.addAll({
    'viewerRole': owner ? 'OWNER' : 'RECEIVER',
    'allowedActions': <String>[],
    'directHandover': {
      'id': 'handover-actual',
      'transaction_id': 'transaction-1',
      'from_user_id': returning ? workflowActorB : workflowActorA,
      'to_user_id': returning ? workflowActorA : workflowActorB,
      'delivery_task_id': null,
      'evidence_photo_count': pending ? 0 : 1,
      'status': pending ? 'PENDING' : 'AWAITING_RECEIVER_CONFIRMATION',
      'qr_mismatch_blocked': false,
    },
    'canPrepareDirectHandover': pending && (returning ? !owner : owner),
    'canReviewDirectHandover': !pending && (returning ? owner : !owner),
  });
  return dto;
}

class _Queries extends Fake implements TransactionQueryRepository {
  _Queries(this.dto);
  Map<String, dynamic>? dto;
  int reads = 0;
  @override
  Future<TransactionDetails?> getTransactionDetails(String id) async {
    reads++;
    return dto == null ? null : transactionDetailsFromRpc(dto);
  }

  @override
  Future<List<TransactionEventItem>> getTimeline(String id) async => [];
  @override
  Future<List<TransactionDetails>> getMyTransactions() async => [];
}

class _Notices extends Fake implements NotificationQueryRepository {
  @override
  Future<int> getUnreadCount() async => 0;
  @override
  Future<List<AppNotification>> getMyNotifications({
    int offset = 0,
    int limit = 100,
  }) async => [
    AppNotification(
      id: 'notice-direct',
      recipientId: workflowActorB,
      type: 'HANDOVER_EVIDENCE_SUBMITTED',
      entityType: NotificationEntityType.transaction,
      entityId: 'transaction-1',
      safePreview: 'Kiểm tra minh chứng trực tiếp',
      createdAt: DateTime.utc(2026, 11, 29),
      readAt: DateTime.utc(2026, 11, 29),
    ),
  ];
}

class _Handovers extends Fake implements HandoverFeatureRepository {
  _Handovers(this.query, this.handover);
  final _Queries query;
  final Handover handover;
  int confirmations = 0;
  @override
  Future<Handover?> getHandover(String id) async => handover;
  @override
  Future<CommandResult<StudyTransaction>> confirmReceipt(
    String id, {
    required String idempotencyKey,
  }) async {
    expect(id, handover.id);
    confirmations++;
    // ACK giả lập của repository cho widget; server thật được kiểm tra riêng
    // bằng pgTAP và harness HTTP, UI không tự chuyển holder/trạng thái.
    (query.dto!['transaction'] as Map<String, dynamic>)['status'] =
        handover.toUserId == workflowActorA ? 'COMPLETED' : 'BORROWING';
    query.dto!.addAll({
      'directHandover': null,
      'canPrepareDirectHandover': false,
      'canReviewDirectHandover': false,
    });
    return CommandOk(
      transactionDetailsFromRpc(query.dto).transaction,
      'server-ack',
    );
  }
}

Future<_Handovers> _mount(WidgetTester tester, Map<String, dynamic> dto) async {
  final details = transactionDetailsFromRpc(dto);
  final query = _Queries(dto);
  final handovers = _Handovers(query, details.directHandover!);
  final actor = details.viewerRole == TransactionViewerRole.owner
      ? workflowActorA
      : workflowActorB;
  final router = GoRouter(
    initialLocation: '/transactions/transaction-1',
    routes: [
      GoRoute(
        path: '/transactions/:id',
        builder: (_, state) =>
            TransactionDetailsPage(transactionId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, _) => const NotificationsPage(),
      ),
      GoRoute(
        path: '/handovers/:id/ack',
        builder: (_, state) =>
            ReceiverAckPage(handoverId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/handovers/:id/prepare',
        builder: (_, state) =>
            PrepareHandoverPage(handoverId: state.pathParameters['id']!),
      ),
    ],
  );
  addTearDown(router.dispose);
  tester.view.physicalSize = const Size(1080, 3200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        transactionReadRepositoryProvider.overrideWithValue(query),
        demoViewerIdProvider.overrideWithValue(actor),
        sessionBoundaryProvider.overrideWithValue(actor),
        handoverRepositoryProvider.overrideWithValue(handovers),
        notificationQueryRepositoryProvider.overrideWithValue(_Notices()),
        handoverEvidenceSignedUrlsProvider.overrideWith(
          (ref, id) async =>
              const HandoverEvidenceUrls(urls: [], isDemoMode: true),
        ),
      ],
      child: MaterialApp.router(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return handovers;
}

void main() {
  test('DTO server cũ vẫn đọc được, không tự suy ra quyền nhận', () {
    final d = transactionDetailsFromRpc(transactionRpcFixture());
    expect(d.directHandover, isNull);
    expect(d.canReviewDirectHandover, isFalse);
  });
  test('DTO sai người, sai Transaction/chặng, sai trạng thái hoặc quyền sai kiểu bị chặn', () {
    final variants = <Map<String, dynamic>>[];
    final wrongActor = _dto(owner: true)..['canReviewDirectHandover'] = true;
    variants.add(wrongActor);
    for (final pair in [
      ('transaction_id', 'another'),
      ('delivery_task_id', 'task-1'),
      ('status', 'CONFIRMED'),
      ('to_user_id', 'outsider'),
    ]) {
      final dto = _dto();
      (dto['directHandover'] as Map<String, dynamic>)[pair.$1] = pair.$2;
      variants.add(dto);
    }
    variants.add(_dto()..['canReviewDirectHandover'] = 'true');
    variants.add(_dto()..['directHandover'] = null);
    for (final dto in variants) {
      expect(() => transactionDetailsFromRpc(dto), throwsFormatException);
    }
  });
  testWidgets('A đã nộp chỉ thấy trạng thái chờ, không có nút nhận thay B', (
    tester,
  ) async {
    await _mount(tester, _dto(owner: true));
    expect(find.text('Đang chờ người nhận xác nhận.'), findsOneWidget);
    expect(find.byKey(const Key('review-direct-handover')), findsNothing);
    expect(find.byKey(const Key('prepare-direct-handover')), findsNothing);
  });
  testWidgets('Người giao mở tiếp đúng SCR-18 khi lượt còn PENDING', (
    tester,
  ) async {
    await _mount(tester, _dto(owner: true, pending: true));
    await tester.tap(find.byKey(const Key('prepare-direct-handover')));
    await tester.pumpAndSettle();
    expect(find.text('Chuẩn bị bàn giao'), findsOneWidget);
    expect(find.byKey(const Key('review-direct-handover')), findsNothing);
  });
  testWidgets('B chưa được mở bước nhận khi người giao còn chuẩn bị', (
    tester,
  ) async {
    await _mount(tester, _dto(pending: true));
    expect(find.byKey(const Key('review-direct-handover')), findsNothing);
    expect(find.byKey(const Key('prepare-direct-handover')), findsNothing);
  });
  testWidgets('Mở thông báo bỏ snapshot giao dịch cũ trước khi A nộp ảnh', (
    tester,
  ) async {
    final repo = await _mount(tester, _dto(pending: true));
    final router = GoRouter.of(
      tester.element(find.byType(TransactionDetailsPage)),
    );
    router.push<void>('/notifications');
    await tester.pumpAndSettle();
    final before = repo.query.reads;
    repo.query.dto = _dto(); // Server đã có minh chứng, cache SCR-14 vẫn cũ.
    await tester.tap(find.text('Kiểm tra minh chứng trực tiếp'));
    await tester.pumpAndSettle();
    expect(repo.query.reads, greaterThan(before));
    expect(find.byKey(const Key('review-direct-handover')), findsOneWidget);
  });
  testWidgets('Nút nhận hiển thị và điều hướng được trên màn mobile 360px', (
    tester,
  ) async {
    await _mount(tester, _dto());
    tester.view.physicalSize = const Size(360, 900);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byKey(const Key('review-direct-handover')));
    await tester.tap(find.byKey(const Key('review-direct-handover')));
    await tester.pumpAndSettle();
    expect(find.text('Xác nhận nhận tài liệu'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  for (final returning in [false, true]) {
    testWidgets(
      '${returning ? 'A nhận trả' : 'B nhận mượn'}: SCR-14 -> SCR-20 -> ACK -> quay lại dữ liệu mới',
      (tester) async {
        final repo = await _mount(
          tester,
          _dto(owner: returning, returning: returning),
        );
        final readsBefore = repo.query.reads;
        await tester.tap(find.byKey(const Key('review-direct-handover')));
        await tester.pumpAndSettle();
        expect(find.text('Xác nhận nhận tài liệu'), findsOneWidget);
        expect(repo.confirmations, 0);
        await tester.ensureVisible(find.text('Xác nhận đã nhận tài liệu'));
        await tester.tap(find.text('Xác nhận đã nhận tài liệu'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Xác nhận đã nhận'));
        await tester.pumpAndSettle();
        expect(repo.confirmations, 1);
        expect(repo.query.reads, greaterThan(readsBefore));
        expect(find.text('Chi tiết giao dịch'), findsOneWidget);
        expect(find.byKey(const Key('direct-handover-card')), findsNothing);
        expect(find.text(returning ? 'Hoàn tất' : 'Đang mượn'), findsWidgets);
      },
    );
  }
}
