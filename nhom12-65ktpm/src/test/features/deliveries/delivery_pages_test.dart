import 'package:studyshare/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:studyshare/core/auth/auth_session_providers.dart';
import 'package:studyshare/core/contracts/command_inputs.dart';
import 'package:studyshare/core/contracts/command_result.dart';
import 'package:studyshare/core/contracts/domain_enums.dart';
import 'package:studyshare/core/contracts/models/delivery.dart';
import 'package:studyshare/core/contracts/models/handover.dart';
import 'package:studyshare/core/contracts/models/meeting.dart';
import 'package:studyshare/core/errors/app_error.dart';
import 'package:studyshare/core/mock/mock_fixtures.dart';
import 'package:studyshare/core/mock/mock_transaction_store.dart';
import 'package:studyshare/core/providers/mock_query_providers.dart';
import 'package:studyshare/features/deliveries/data/mock_delivery_repository.dart';
import 'package:studyshare/features/deliveries/domain/delivery_feature_repository.dart';
import 'package:studyshare/features/deliveries/presentation/create_delivery_page.dart';
import 'package:studyshare/features/deliveries/presentation/delivery_details_page.dart';
import 'package:studyshare/features/deliveries/presentation/delivery_list_page.dart';
import 'package:studyshare/features/deliveries/providers/delivery_providers.dart';
import 'package:studyshare/features/handovers/data/mock_handover_repository.dart';
import 'package:studyshare/features/handovers/providers/handover_providers.dart';

void main() {
  group('Delivery Repository & Logic Tests', () {
    test('Người gửi tạo nhiệm vụ giao hộ thành công', () async {
      final repo = MockDeliveryRepository(actorId: MockFixtures.userA);
      final result = await repo.createTask(
        const CreateDeliveryTaskInput(
          transactionId: 'txn-delivery-01',
          finalReceiverId: MockFixtures.userB,
        ),
        idempotencyKey: 'test-create-task',
      );

      expect(result, isA<CommandOk>());
      final task = (result as CommandOk).data;
      expect(task.status, equals(DeliveryTaskStatus.open));
      expect(task.senderId, equals(MockFixtures.userA));
    });

    test(
      'Courier ứng tuyển thành công; người gửi/người nhận bị cấm ứng tuyển',
      () async {
        final repo = MockDeliveryRepository(actorId: MockFixtures.outsider);
        final result = await repo.applyForTask(
          'task-donate-01',
          idempotencyKey: 'test-apply-outsider',
        );
        expect(result, isA<CommandOk>());

        // Người gửi A tự ứng tuyển task của mình -> Bị chặn
        final repoSender = MockDeliveryRepository(actorId: MockFixtures.userA);
        final senderResult = await repoSender.applyForTask(
          'task-donate-01',
          idempotencyKey: 'test-apply-sender',
        );
        expect(senderResult, isA<CommandError>());
        expect(
          (senderResult as CommandError).code,
          equals(DomainErrorCode.forbidden),
        );
      },
    );

    test(
      'Chọn Courier: Đúng 1 người ACCEPTED, các đơn còn lại REJECTED',
      () async {
        final repo = MockDeliveryRepository(actorId: MockFixtures.userA);

        // Thêm ứng viên thứ 2
        final repoOutsider = MockDeliveryRepository(
          actorId: MockFixtures.outsider,
        );
        await repoOutsider.applyForTask(
          'task-donate-01',
          idempotencyKey: 'test-apply-outsider',
        );

        final result = await repo.selectCourier(
          'task-donate-01',
          'app-demo-c-01',
          idempotencyKey: 'test-select-courier',
        );

        expect(result, isA<CommandOk>());
        final updatedTask = (result as CommandOk).data;
        expect(updatedTask.status, equals(DeliveryTaskStatus.assigned));
        expect(updatedTask.assignedCourierId, equals(MockFixtures.userC));

        final apps = await repo.getApplications('task-donate-01');
        final acceptedApps = apps.where(
          (a) => a.status == DeliveryApplicationStatus.accepted,
        );
        expect(acceptedApps.length, equals(1));
      },
    );

    test('MVP-D04 & INV-08: Rút đơn trước khi nhận và báo giao thất bại tạo hoàn trả', () async {
      final repoA = MockDeliveryRepository(actorId: MockFixtures.userA);
      final createRes = await repoA.createTaskWithDescriptions(
        transactionId: 'txn-delivery-01',
        finalReceiverId: MockFixtures.userB,
        pickupDescription: 'Cổng chính TLU',
        dropoffDescription: 'KTX P.304',
        idempotencyKey: 'test-create-edge',
      );
      final taskId = (createRes as CommandOk).data.id;

      // C ứng tuyển rồi rút đơn khi còn PENDING
      final repoC = MockDeliveryRepository(actorId: MockFixtures.userC);
      await repoC.applyForTask(taskId, idempotencyKey: 'test-c-apply-edge');
      final withdrawRes = await repoC.withdrawApplication(
        taskId,
        idempotencyKey: 'test-withdraw',
      );
      expect(withdrawRes, isA<CommandOk>());

      // Nếu chưa PICKED_UP thì không thể báo giao thất bại
      final failEarly = await repoC.failTask(
        taskId,
        'Lý do',
        idempotencyKey: 'test-fail-early',
      );
      expect(failEarly, isA<CommandError>());
    });
  });

  group('Delivery UI Widget Tests', () {
    Widget wrapWithRouter(Widget child) => ProviderScope(
      overrides: [sessionBoundaryProvider.overrideWithValue('demo')],
      child: MaterialApp.router(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,

        routerConfig: GoRouter(
          routes: [GoRoute(path: '/', builder: (_, _) => child)],
        ),
      ),
    );

    testWidgets('SCR-15 Danh sách giao hộ hiển thị 4 tab đầy đủ', (
      tester,
    ) async {
      await tester.pumpWidget(wrapWithRouter(const DeliveryListPage()));

      await tester.pumpAndSettle();

      expect(find.text('Nhiệm vụ giao hộ'), findsOneWidget);
      expect(find.text('Có thể nhận'), findsOneWidget);
      expect(find.text('Đã ứng tuyển'), findsOneWidget);
      expect(find.text('Đang giao'), findsOneWidget);
      expect(find.text('Lịch sử'), findsOneWidget);
    });

    testWidgets('SCR-16 Form tạo giao hộ yêu cầu nhập điểm lấy và giao', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWithRouter(
          const CreateDeliveryPage(transactionId: 'txn-delivery-01'),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Tạo nhiệm vụ giao hộ'), findsWidgets);
      expect(find.text('Điểm lấy tài liệu *'), findsOneWidget);
      expect(find.text('Điểm giao tài liệu *'), findsOneWidget);

      // Cuộn tới nút và nhấn tạo khi form trống -> Báo lỗi validation
      final submitButton = find.widgetWithText(
        FilledButton,
        'Tạo nhiệm vụ giao hộ',
      );
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      expect(find.text('Vui lòng nhập điểm hẹn.'), findsWidgets);
    });

    testWidgets('SCR-17 Chi tiết nhiệm vụ hiển thị tiến trình và ứng viên', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWithRouter(const DeliveryDetailsPage(taskId: 'task-donate-01')),
      );

      await tester.pumpAndSettle();

      expect(find.textContaining('task-donate-01'), findsNothing);
      expect(find.text('Chi tiết giao hộ'), findsOneWidget);
      expect(find.text('Điểm hẹn và tuyến đường'), findsOneWidget);
      expect(find.text('Tiến trình các chặng bàn giao'), findsOneWidget);
    });

    testWidgets(
      'SCR-17 bấm Bàn giao khi H2 đã tồn tại sẽ mở thẳng PrepareHandoverPage, không gọi createHandover lại',
      (tester) async {
        var createCalled = false;
        String? navigatedHandoverId;
        final fakeTask = DeliveryTask(
          id: 'task-h2-existing',
          transactionId: 'txn-donate-01',
          senderId: MockFixtures.userA,
          finalReceiverId: MockFixtures.userB,
          assignedCourierId: MockFixtures.userC,
          status: DeliveryTaskStatus.pickedUp,
        );
        final fakeBundle = DeliveryTaskBundle(
          task: fakeTask,
          applications: const [],
          pickupDescription: 'Thư viện',
          dropoffDescription: 'KTX',
          leg2HandoverId: 'handover-h2-existing',
        );
        final repo = _CountingCreateHandoverRepo(
          actorId: MockFixtures.userC,
          store: MockTransactionStore.fromFixtures(),
          onCreate: () => createCalled = true,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sessionBoundaryProvider.overrideWithValue('demo'),
              demoViewerIdProvider.overrideWithValue(MockFixtures.userC),
              deliveryTaskBundleProvider('task-h2-existing')
                  .overrideWith((_) async => fakeBundle),
              deliveryApplicationsProvider('task-h2-existing')
                  .overrideWith((_) async => const []),
              handoverRepositoryProvider.overrideWithValue(repo),
            ],
            child: MaterialApp.router(
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,

              routerConfig: GoRouter(
                routes: [
                  GoRoute(
                    path: '/',
                    builder: (_, _) =>
                        const DeliveryDetailsPage(taskId: 'task-h2-existing'),
                  ),
                  GoRoute(
                    path: '/handovers/:handoverId/prepare',
                    builder: (_, state) {
                      navigatedHandoverId = state.pathParameters['handoverId'];
                      return Scaffold(
                        body: Text(
                          'Prepare:${state.pathParameters['handoverId']}',
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        final handoverBtn = find.text('Bàn giao');
        expect(handoverBtn, findsOneWidget);
        await tester.ensureVisible(handoverBtn);
        await tester.tap(handoverBtn);
        await tester.pumpAndSettle();

        expect(createCalled, isFalse);
        expect(navigatedHandoverId, equals('handover-h2-existing'));
        expect(find.text('Prepare:handover-h2-existing'), findsOneWidget);
      },
    );
  });
}

class _CountingCreateHandoverRepo extends MockHandoverRepository {
  _CountingCreateHandoverRepo({
    required super.actorId,
    required super.store,
    required this.onCreate,
  });

  final VoidCallback onCreate;

  @override
  Future<CommandResult<Handover>> createHandover({
    required String transactionId,
    required String toUserId,
    String? deliveryTaskId,
    MeetingDetails? meeting,
    required String idempotencyKey,
  }) async {
    onCreate();
    return super.createHandover(
      transactionId: transactionId,
      toUserId: toUserId,
      deliveryTaskId: deliveryTaskId,
      meeting: meeting,
      idempotencyKey: idempotencyKey,
    );
  }
}
