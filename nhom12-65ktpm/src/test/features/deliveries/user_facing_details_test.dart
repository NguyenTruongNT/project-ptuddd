import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:studyshare/core/contracts/domain_enums.dart';
import 'package:studyshare/core/contracts/models/delivery.dart';
import 'package:studyshare/core/contracts/models/handover.dart';
import 'package:studyshare/core/providers/mock_query_providers.dart';
import 'package:studyshare/design_system/theme/studyshare_theme.dart';
import 'package:studyshare/features/deliveries/domain/delivery_feature_repository.dart';
import 'package:studyshare/features/deliveries/presentation/delivery_details_page.dart';
import 'package:studyshare/features/deliveries/providers/delivery_providers.dart';
import 'package:studyshare/features/handovers/presentation/handover_summary_card.dart';
import 'package:studyshare/l10n/app_localizations.dart';

void main() {
  const taskId = 'b29915c8-def0-5839-a598-f2601a8dc6e7';
  const task = DeliveryTask(
    id: taskId,
    transactionId: 'transaction-private',
    senderId: 'sender-private',
    finalReceiverId: 'receiver-private',
    status: DeliveryTaskStatus.open,
    title: 'Phát triển ứng dụng di động',
    senderName: 'Trường',
    receiverName: 'Khánh',
  );
  const apps = [
    DeliveryApplication(
      id: 'application-private',
      taskId: taskId,
      applicantId: 'courier-private',
      status: DeliveryApplicationStatus.pending,
      applicantName: 'Đăng',
    ),
  ];
  Future<void> open(
    WidgetTester t,
    String viewer, {
    double scale = 1,
    String localeCode = 'vi',
  }) async {
    t.view.physicalSize = const Size(360, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const DeliveryDetailsPage(taskId: taskId),
        ),
      ],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          demoViewerIdProvider.overrideWithValue(viewer),
          deliveryTaskBundleProvider(task.id).overrideWith(
            (_) async =>
                const DeliveryTaskBundle(task: task, applications: apps),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: StudyShareTheme.build(Brightness.light),
          locale: Locale(localeCode),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (c, w) => MediaQuery(
            data: MediaQuery.of(c)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: w!,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets(
    'Tên/vai trò thay UUID; trạng thái đơn được dịch và chỉ chủ gửi chọn',
    (t) async {
      await open(t, 'sender-private');
      expect(find.text('Trường (Bạn)'), findsOneWidget);
      expect(find.text(task.id), findsNothing);
      final candidate = find.text('Đăng');
      await t.ensureVisible(candidate);
      expect(candidate, findsOneWidget);
      expect(find.text('Đang chờ người gửi duyệt'), findsOneWidget);
      expect(find.text('pending'), findsNothing);
      expect(find.text('Chọn người này'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
  testWidgets('Người nhận không thấy đơn của người khác dù DTO thừa dữ liệu', (
    t,
  ) async {
    await open(t, 'receiver-private');
    expect(find.text('Đăng'), findsNothing);
    expect(find.text('Chọn người này'), findsNothing);
    expect(find.text('receiver-private'), findsNothing);
  });
  testWidgets('Mobile chữ lớn: nội dung và nút không tràn chiều ngang', (
    t,
  ) async {
    await open(t, 'sender-private', scale: 1.6);
    await t.drag(find.byType(Scrollable).first, const Offset(0, -480));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
  testWidgets(
    'English mobile layout supports large text and preserves participant names',
    (t) async {
      await open(t, 'sender-private', scale: 1.6, localeCode: 'en');
      expect(find.text('Trường (You)'), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        await t.drag(find.byType(Scrollable).first, const Offset(0, -480));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      }
      expect(find.text('Select this person'), findsOneWidget);
    },
  );
  testWidgets('Mã bàn giao chỉ có trong mục hỗ trợ mở theo yêu cầu', (t) async {
    const h = Handover(
      id: 'handover-private',
      transactionId: 'transaction-private',
      fromUserId: 'sender-private',
      toUserId: 'receiver-private',
      status: HandoverStatus.pending,
      fromName: 'Trường',
      toName: 'Khánh',
    );
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,

        home: Scaffold(
          body: SingleChildScrollView(
            child: HandoverSummaryCard(
              handover: h,
              viewer: 'receiver-private',
              statusLabel: 'Đang chuẩn bị',
              statusColor: Colors.blue,
            ),
          ),
        ),
      ),
    );
    expect(find.textContaining('Khánh (Bạn)'), findsOneWidget);
    expect(find.text('handover-private'), findsNothing);
    await t.tap(find.text('Thông tin hỗ trợ'));
    await t.pumpAndSettle();
    expect(find.text('handover-private'), findsOneWidget);
  });
}
