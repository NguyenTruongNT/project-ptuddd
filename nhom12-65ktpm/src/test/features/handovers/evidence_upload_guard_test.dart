import 'package:studyshare/l10n/app_localizations.dart';

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:studyshare/core/auth/auth_session_providers.dart';
import 'package:studyshare/core/mock/mock_fixtures.dart';
import 'package:studyshare/core/mock/mock_transaction_store.dart';
import 'package:studyshare/features/handovers/data/handover_evidence_storage.dart';
import 'package:studyshare/features/handovers/data/mock_handover_repository.dart';
import 'package:studyshare/features/handovers/presentation/prepare_handover_page.dart';
import 'package:studyshare/features/handovers/providers/handover_providers.dart';

import '../../support/workflow_rpc_fixture.dart';

class _DeniedPicker extends ImagePicker {
  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async => throw StateError('Camera permission denied');
}

void main() {
  test(
    'Có backend nhưng hết phiên không trả đường dẫn demo khi upload',
    () async {
      final backend = WorkflowTestBackend();
      addTearDown(backend.dispose);
      await expectLater(
        HandoverEvidenceStorage(
          backend.client,
        ).uploadEvidenceBytes(handoverId: 'h', bytes: Uint8List.fromList([1])),
        throwsStateError,
      );
      expect(backend.requests, isEmpty);
    },
  );

  test('Chặn ảnh rỗng/quá 5 MiB trước khi gọi Storage', () async {
    final backend = WorkflowTestBackend();
    addTearDown(backend.dispose);
    await backend.login();
    final storage = HandoverEvidenceStorage(backend.client);
    for (final bytes in [Uint8List(0), Uint8List(5 * 1024 * 1024 + 1)]) {
      await expectLater(
        storage.uploadEvidenceBytes(handoverId: 'h', bytes: bytes),
        throwsArgumentError,
      );
    }
    expect(backend.requests, isEmpty);
  });

  testWidgets('Phiên thật không tạo ảnh mô phỏng khi camera không mở được', (
    tester,
  ) async {
    final store = MockTransactionStore.fromFixtures();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) =>
              const PrepareHandoverPage(handoverId: 'handover-borrow-01'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionBoundaryProvider.overrideWithValue(workflowActorA),
          handoverImagePickerProvider.overrideWithValue(_DeniedPicker()),
          handoverRepositoryProvider.overrideWithValue(
            MockHandoverRepository(actorId: MockFixtures.userA, store: store),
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
    // Từ chối quyền camera phải theo luồng lỗi của phiên thật, không được coi
    // như vừa chụp thành công một ảnh.
    await tester.ensureVisible(find.text('Chụp thêm ảnh minh chứng'));
    await tester.tap(find.text('Chụp thêm ảnh minh chứng'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Không thể mở camera hoặc ảnh. Kiểm tra quyền truy cập và thử lại.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Đã lưu ảnh minh chứng'), findsNothing);
    expect(find.text('Ảnh 1'), findsNothing);
  });
}
