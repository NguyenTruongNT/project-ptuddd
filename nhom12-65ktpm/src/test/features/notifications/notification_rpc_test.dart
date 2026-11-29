import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:studyshare/core/backend/workflow_rpc.dart';
import 'package:studyshare/core/contracts/command_result.dart';
import 'package:studyshare/core/contracts/models/notification_item.dart';
import 'package:studyshare/core/errors/app_error.dart';
import 'package:studyshare/features/notifications/data/supabase_notification_repository.dart';

import '../../support/workflow_rpc_fixture.dart';

const _id = '0b9a2f3e-1111-4c2d-9e8f-000000000001';
Map<String, Object?> _notice() => {
  'id': _id,
  'recipient_id': workflowActorA,
  'type': 'REQUEST_CREATED',
  'entity_type': 'REQUEST',
  'entity_id': _id,
  'preview_safe': 'Có yêu cầu mới.',
  'created_at': '2026-11-29T03:00:00Z',
  'read_at': '2026-11-29T04:00:00Z',
};
Map<String, Object?> _receipt(Object data) => {
  'ok': true,
  'command_id': 'receipt-1',
  'server_revision': 1,
  'data': data,
};

Future<(WorkflowTestBackend, WorkflowRpc)> _world() async {
  final backend = WorkflowTestBackend();
  await backend.login();
  addTearDown(backend.dispose);
  return (backend, WorkflowRpc(backend.client, workflowActorA));
}

void main() {
  test(
    'Cloud cũ: mutation chưa phát hành chuyển tiếp PATCH có RLS đúng actor',
    () async {
      final (backend, rpc) = await _world();
      backend.allowedTables.add('notifications');
      backend.onRpc = (request) {
        if (request.url.path.contains('/rpc/')) {
          return workflowResponse({
            'code': 'PGRST202',
            'message': 'not deployed',
          }, status: 404);
        }
        expect(
          request.url.queryParameters['recipient_id'],
          'eq.$workflowActorA',
        );
        return workflowResponse([_notice()]);
      };
      final repo = SupabaseNotificationRepository(rpc);
      expect(
        await repo.markRead(_id, idempotencyKey: 'legacy-one'),
        isA<CommandOk<AppNotification>>(),
      );
      expect(
        ((await repo.markAllRead(
          idempotencyKey: 'legacy-all',
        )) as CommandOk<int>).data,
        1,
      );
      expect(backend.requests.map((r) => r.method), [
        'POST',
        'PATCH',
        'POST',
        'GET',
        'PATCH',
      ]);
    },
  );
  test('Thiếu bảng/cột bên trong RPC không kích hoạt adapter legacy', () async {
    final (backend, rpc) = await _world();
    for (final code in ['42P01', '42703', '42883', 'PGRST203']) {
      backend.onRpc = (_) => workflowResponse({
        'code': code,
        'message': 'schema fault',
      }, status: 500);
      final result = await SupabaseNotificationRepository(rpc)
          .markAllRead(idempotencyKey: 'schema-$code');
      expect(
        (result as CommandError<int>).code,
        DomainErrorCode.backendUnavailable,
      );
    }
    expect(backend.requests.length, 4);
    expect(backend.requests.every((r) => r.url.path.contains('/rpc/')), isTrue);
  });
  test(
    'RPC phân trang giữ DTO hiện có, không đọc bảng hoặc gửi actor',
    () async {
      final (backend, rpc) = await _world();
      backend.onRpc = (_) => workflowResponse({
        'items': [_notice()],
        'unreadCount': 305,
        'hasMore': true,
      });
      final items = await SupabaseNotificationQueryRepository(rpc)
          .getMyNotifications(offset: 100);
      expect(items.single.entityType, NotificationEntityType.request);
      final request = backend.requests.single;
      expect(request.method, 'POST');
      expect(request.url.path, '/rest/v1/rpc/get_my_notifications');
      expect(jsonDecode(request.body), {'p_limit': 100, 'p_offset': 100});
    },
  );

  test('Badge lấy tổng toàn hộp thư, không suy từ trang rỗng', () async {
    final (backend, rpc) = await _world();
    backend.onRpc = (_) =>
        workflowResponse({'items': [], 'unreadCount': 305, 'hasMore': true});
    expect(
      await SupabaseNotificationQueryRepository(rpc).getUnreadCount(),
      305,
    );
    expect(jsonDecode(backend.requests.single.body), {
      'p_limit': 1,
      'p_offset': 0,
    });
  });

  test(
    'Đánh dấu một thông báo dùng ACK receipt, không gửi giờ client',
    () async {
      final (backend, rpc) = await _world();
      backend.onRpc = (_) => workflowResponse(_receipt(_notice()));
      final result = await SupabaseNotificationRepository(rpc)
          .markRead(_id, idempotencyKey: 'read-1');
      expect((result as CommandOk<AppNotification>).data.isRead, isTrue);
      expect(result.serverEventId, isNull);
      expect(result.commandId, 'receipt-1');
      expect(jsonDecode(backend.requests.single.body), {
        'p_notification_id': _id,
        'p_idempotency_key': 'read-1',
      });
    },
  );

  test('Mark all nhận 450 từ receipt, không bị giới hạn trang 100', () async {
    final (backend, rpc) = await _world();
    backend.onRpc = (_) => workflowResponse(_receipt({'count': 450}));
    expect(
      ((await SupabaseNotificationRepository(
        rpc,
      ).markAllRead(idempotencyKey: 'all-1')) as CommandOk<int>).data,
      450,
    );
    expect(
      backend.requests.single.url.path,
      '/rest/v1/rpc/mark_all_notifications_read',
    );
  });

  test(
    'Mất ACK: repository mới retry cùng key qua server, không fallback PATCH',
    () async {
      final (backend, rpc) = await _world();
      final receipts = <String, Map<String, Object?>>{};
      var writes = 0;
      var loseAck = true;
      backend.onRpc = (request) {
        final key =
            (jsonDecode(request.body) as Map)['p_idempotency_key'] as String;
        final result = receipts.putIfAbsent(key, () {
          writes++;
          return _receipt({'count': 2});
        });
        // Server đã ghi receipt trước khi đường truyền mất: không giữ ý định ở
        // repository để chứng minh retry sau khởi tạo lại vẫn đối soát server.
        if (loseAck) {
          loseAck = false;
          throw http.ClientException('lost ack');
        }
        return workflowResponse(result);
      };
      final first = await SupabaseNotificationRepository(rpc)
          .markAllRead(idempotencyKey: 'stable');
      expect((first as CommandError<int>).code, DomainErrorCode.timeoutUnknown);
      final retry = await SupabaseNotificationRepository(rpc)
          .markAllRead(idempotencyKey: 'stable');
      expect((retry as CommandOk<int>).data, 2);
      expect(writes, 1);
      expect(backend.requests.length, 2);
    },
  );

  test('Cloud chưa có RPC vẫn đọc bảng thật có RLS, không lấy mock', () async {
    final (backend, rpc) = await _world();
    backend.allowedTables.add('notifications');
    backend.onRpc = (request) => request.url.path.contains('/rpc/')
        ? workflowResponse({
            'code': 'PGRST202',
            'message': 'not deployed',
          }, status: 404)
        : workflowResponse([_notice()]);
    expect(
      (await SupabaseNotificationQueryRepository(
        rpc,
      ).getMyNotifications()).single.id,
      _id,
    );
    expect(backend.requests.map((r) => r.method), ['POST', 'GET']);
  });

  test('FORBIDDEN, lỗi không biết và mất ACK không chạy lệnh legacy', () async {
    for (final code in ['FORBIDDEN', 'UNKNOWN_INTERNAL']) {
      final (backend, rpc) = await _world();
      backend.onRpc = (_) => workflowResponse({'ok': false, 'code': code});
      expect(
        await SupabaseNotificationRepository(rpc)
            .markAllRead(idempotencyKey: 'k'),
        isA<CommandError<int>>(),
      );
      expect(backend.requests.length, 1);
    }
  });

  test(
    'RPC thiếu receipt hoặc DTO hỏng phải báo lỗi, không thành công giả',
    () async {
      final (backend, rpc) = await _world();
      backend.onRpc = (_) => workflowResponse({
        'ok': true,
        'data': {'count': 0},
      });
      final result = await SupabaseNotificationRepository(rpc)
          .markAllRead(idempotencyKey: 'k');
      expect(
        (result as CommandError<int>).code,
        DomainErrorCode.timeoutUnknown,
      );
      backend.onRpc = (_) =>
          workflowResponse({'items': [], 'unreadCount': -1, 'hasMore': false});
      await expectLater(
        SupabaseNotificationQueryRepository(rpc).getMyNotifications(),
        throwsA(isA<AppError>()),
      );
      expect(backend.requests.length, 2);
    },
  );

  test('Đầu vào sai bị chặn trước HTTP', () async {
    final (backend, rpc) = await _world();
    final repo = SupabaseNotificationRepository(rpc);
    for (final key in ['', ' padded', 'bad\nkey', 'k' * 129]) {
      expect(
        (await repo.markAllRead(idempotencyKey: key) as CommandError<int>).code,
        DomainErrorCode.invalidInput,
      );
    }
    expect(
      await repo.markRead('wrong-id', idempotencyKey: 'k'),
      isA<CommandError<AppNotification>>(),
    );
    await expectLater(
      SupabaseNotificationQueryRepository(rpc).getMyNotifications(limit: 101),
      throwsA(isA<AppError>()),
    );
    expect(backend.requests, isEmpty);
  });
}
