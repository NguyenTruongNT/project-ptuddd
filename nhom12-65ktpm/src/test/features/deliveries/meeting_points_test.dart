import 'package:studyshare/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:studyshare/core/auth/auth_session_providers.dart';
import 'package:studyshare/core/backend/workflow_rpc.dart';
import 'package:studyshare/core/contracts/command_inputs.dart';
import 'package:studyshare/core/contracts/command_result.dart';
import 'package:studyshare/core/contracts/domain_enums.dart';
import 'package:studyshare/core/contracts/models/handover.dart';
import 'package:studyshare/core/contracts/models/meeting.dart';
import 'package:studyshare/core/contracts/models/transaction.dart';
import 'package:studyshare/core/contracts/repositories/transaction_repository.dart';
import 'package:studyshare/core/errors/app_error.dart';
import 'package:studyshare/core/meeting/meeting_services.dart';
import 'package:studyshare/core/meeting/meeting_widgets.dart';
import 'package:studyshare/features/deliveries/presentation/create_delivery_page.dart';
import 'package:studyshare/features/deliveries/data/supabase_delivery_repository.dart';
import 'package:studyshare/features/handovers/data/supabase_handover_repository.dart';
import 'package:studyshare/features/handovers/domain/handover_feature_repository.dart';
import 'package:studyshare/features/handovers/providers/handover_providers.dart';
import 'package:studyshare/features/transactions/data/supabase_transaction_repository.dart';
import 'package:studyshare/features/transactions/providers/transaction_providers.dart';

import '../../support/workflow_rpc_fixture.dart';

class _Read extends Fake implements TransactionQueryRepository {
  _Read(this.returning);
  final bool returning;
  @override
  Future<TransactionDetails?> getTransactionDetails(String id) async {
    final dto = transactionRpcFixture();
    dto['viewerRole'] = returning ? 'RECEIVER' : 'OWNER';
    return transactionDetailsFromRpc(dto);
  }
}

class _NeverRpc extends Fake implements WorkflowRpc {}

class _Write extends Fake implements HandoverFeatureRepository {
  final calls = <(String, MeetingDetails, String)>[];
  bool loseAck = false;
  @override
  Future<CommandResult<Handover>> createHandover({
    required String transactionId,
    required String toUserId,
    String? deliveryTaskId,
    MeetingDetails? meeting,
    required String idempotencyKey,
  }) async {
    calls.add((toUserId, meeting!, idempotencyKey));
    if (loseAck) {
      return const CommandError(DomainErrorCode.timeoutUnknown, 'Mất ACK');
    }
    return CommandOk(
      Handover(
        id: 'real-id',
        transactionId: transactionId,
        fromUserId: workflowActorA,
        toUserId: toUserId,
        status: HandoverStatus.pending,
        meeting: meeting,
      ),
      'event',
    );
  }
}

void main() {
  test(
    'Shared input thiếu hai điểm không tự sinh địa chỉ giả khi gọi Supabase',
    () async {
      final result = await SupabaseDeliveryRepository(_NeverRpc()).createTask(
        const CreateDeliveryTaskInput(
          transactionId: 'txn',
          finalReceiverId: 'B',
        ),
        idempotencyKey: 'key',
      );
      expect((result as CommandError).code, DomainErrorCode.invalidInput);
    },
  );
  test(
    'Không âm thầm bỏ Task khi truyền điểm trực tiếp cho chặng giao hộ',
    () async {
      final result = await SupabaseHandoverRepository(_NeverRpc())
          .createHandover(
            transactionId: 'txn',
            toUserId: 'B',
            deliveryTaskId: 'task',
            meeting: const MeetingDetails(
              pickup: MeetingPoint(description: 'Gate'),
            ),
            idempotencyKey: 'key',
          );
      expect((result as CommandError).code, DomainErrorCode.invalidInput);
    },
  );
  test('Giới hạn địa điểm, cặp tọa độ, Unicode và ghi chú cùng server', () {
    for (final point in [
      const MeetingPoint(description: ' '),
      MeetingPoint(description: 'x' * 501),
      const MeetingPoint(description: 'Gate', latitude: 91, longitude: 105),
      const MeetingPoint(description: 'Gate', latitude: 21),
      MeetingPoint(description: 'Gate', latitude: double.nan, longitude: 105),
    ]) {
      expect(point.isValid, isFalse);
    }
    expect(
      MeetingDetails(
        pickup: const MeetingPoint(description: 'Cổng trường'),
        note: 'x' * 501,
      ).isValid,
      isFalse,
    );
    expect(
      () => MeetingPoint.fromJson({
        'description': 'Gate',
        'latitude': '21',
        'longitude': 105,
      }),
      throwsFormatException,
    );
    final plan = MeetingDetails(
      pickup: const MeetingPoint(
        description: ' Cổng trường ',
        latitude: 21,
        longitude: 105,
      ),
      note: ' 17h ',
    );
    expect(MeetingDetails.fromJson(plan.toJson())!.note, '17h');
    expect(MeetingDetails.fromJson(null), isNull);
  });
  test('Maps nhận địa chỉ hoặc cặp tọa độ được encode bằng Uri', () {
    final uri = meetingDirectionsUri(
      const MeetingPoint(description: 'Cổng A & B, 175 Tây Sơn'),
    );
    expect(uri.scheme, 'https');
    expect(uri.host, 'www.google.com');
    expect(uri.queryParameters['destination'], 'Cổng A & B, 175 Tây Sơn');
    expect(
      meetingDirectionsUri(
        const MeetingPoint(description: 'Gate', latitude: 21, longitude: 105),
      ).queryParameters['destination'],
      '21.0,105.0',
    );
  });
  testWidgets('GPS bị từ chối vẫn nhập và xác thực địa chỉ thủ công', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    MeetingPoint? point;
    final form = GlobalKey<FormState>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          meetingLocationProvider.overrideWithValue(() async {
            throw const MeetingLocationException(
              'Chưa được cấp quyền vị trí. Hãy nhập địa chỉ thủ công.',
            );
          }),
        ],
        child: MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,

          home: Scaffold(
            body: Form(
              key: form,
              child: MeetingPointInput(
                controller: controller,
                label: 'Điểm gặp',
                onChanged: (p) => point = p,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Dùng vị trí của tôi'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Chưa được cấp quyền vị trí'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Cổng trường');
    expect(form.currentState!.validate(), isTrue);
    expect(point!.latitude, isNull);
  });
  testWidgets('GPS phải được xác nhận; sửa địa chỉ bỏ tọa độ cũ', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'Cổng trường');
    addTearDown(controller.dispose);
    MeetingPoint? point;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          meetingLocationProvider.overrideWithValue(() async => (21.0, 105.0)),
        ],
        child: MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,

          home: Scaffold(
            body: MeetingPointInput(
              controller: controller,
              label: 'Điểm gặp',
              onChanged: (p) => point = p,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Dùng vị trí của tôi'));
    await tester.pumpAndSettle();
    expect(point, isNull);
    await tester.tap(find.text('Dùng vị trí này'));
    await tester.pumpAndSettle();
    expect(point!.latitude, 21);
    await tester.enterText(find.byType(TextFormField), 'Thư viện');
    await tester.pump();
    expect(point!.latitude, isNull);
    expect(point!.description, 'Thư viện');
  });
  testWidgets(
    'Mở chỉ đường gọi launcher thật qua provider; lỗi vẫn sao chép được',
    (tester) async {
      Uri? launched;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            meetingDirectionsProvider.overrideWithValue((uri) async {
              launched = uri;
              return false;
            }),
          ],
          child: const MaterialApp(
            locale: Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,

            home: Scaffold(
              body: MeetingDetailsCard(
                meeting: MeetingDetails(
                  pickup: MeetingPoint(description: 'Thư viện'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Mở chỉ đường'));
      await tester.pumpAndSettle();
      expect(launched!.queryParameters['destination'], 'Thư viện');
      expect(find.textContaining('Không mở được bản đồ'), findsOneWidget);
      expect(find.text('Sao chép địa chỉ'), findsOneWidget);
    },
  );
  for (final returning in [false, true]) {
    testWidgets(
      'Giao trực tiếp ${returning ? 'B-A' : 'A-B'} lưu đúng điểm/người, retry giữ payload và key',
      (tester) async {
        final write = _Write()..loseAck = true;
        final router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) =>
                  const CreateDeliveryPage(transactionId: 'transaction-1'),
            ),
            GoRoute(
              path: '/handovers/:id/prepare',
              builder: (_, _) => const Scaffold(body: Text('Chuẩn bị real-id')),
            ),
          ],
        );
        addTearDown(router.dispose);
        tester.view.physicalSize = const Size(360, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sessionBoundaryProvider.overrideWithValue(
                returning ? workflowActorB : workflowActorA,
              ),
              transactionReadRepositoryProvider.overrideWithValue(
                _Read(returning),
              ),
              handoverRepositoryProvider.overrideWithValue(write),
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
        await tester.tap(find.text('Giao trực tiếp'));
        await tester.pumpAndSettle();
        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'Cổng A, cạnh bảo vệ');
        await tester.enterText(fields.at(1), 'Hẹn 17h');
        final submit = find.widgetWithText(
          FilledButton,
          'Bắt đầu chuẩn bị bàn giao trực tiếp',
        );
        await tester.ensureVisible(submit);
        await tester.tap(submit);
        await tester.pumpAndSettle();
        expect(
          write.calls.single.$1,
          returning ? workflowActorA : workflowActorB,
        );
        expect(write.calls.single.$2.pickup.description, 'Cổng A, cạnh bảo vệ');
        expect(write.calls.single.$2.note, 'Hẹn 17h');
        write.loseAck = false;
        await tester.tap(submit);
        await tester.pumpAndSettle();
        expect(write.calls[1].$3, write.calls[0].$3);
        expect(write.calls[1].$2.toJson(), write.calls[0].$2.toJson());
        expect(find.text('Chuẩn bị real-id'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
