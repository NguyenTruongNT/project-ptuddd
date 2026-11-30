import '../../../core/backend/workflow_json.dart';
import '../../../core/backend/workflow_rpc.dart';
import '../../../core/contracts/command_result.dart';
import '../../../core/contracts/models/notification_item.dart';
import '../../../core/contracts/repositories/notification_repository.dart';
import '../../../core/errors/app_error.dart';
import 'legacy_notification_repository.dart';

export 'legacy_notification_repository.dart'
    show notificationFetchLimit, notificationFromRow;

// Giữ nguyên interface mà UI của Sơn dùng. RPC trả DTO an toàn, tổng chưa đọc
// trên toàn hộp thư và receipt bền vững; app không tự ghi thời điểm đọc.
class SupabaseNotificationQueryRepository
    implements NotificationQueryRepository {
  const SupabaseNotificationQueryRepository(this.rpc);
  final WorkflowRpc rpc;

  Future<T> _page<T>(
    int limit,
    int offset,
    T Function(Map<String, dynamic>) decode, {
    required Future<T> Function() legacy,
  }) => rpc.read(
    'get_my_notifications',
    {'p_limit': limit, 'p_offset': offset},
    (raw) {
      final page = WorkflowJson.object(raw);
      if (WorkflowJson.integer(page['unreadCount']) < 0) {
        throw const FormatException('Invalid unread count');
      }
      WorkflowJson.boolean(page['hasMore']);
      return decode(page);
    },
    onMissingRpc: legacy,
  );

  @override
  Future<List<AppNotification>> getMyNotifications({
    int offset = 0,
    int limit = notificationFetchLimit,
  }) async {
    if (offset < 0 || limit < 1 || limit > notificationFetchLimit) {
      throw const AppError(
        DomainErrorCode.invalidInput,
        'Phân trang không hợp lệ.',
      );
    }
    return _page(
      limit,
      offset,
      (page) => List.unmodifiable(
        WorkflowJson.list(page['items']).map(notificationFromRow),
      ),
      // Chỉ PGRST202 (chưa phát hành RPC) mới được chuyển tiếp sang bảng
      // thật có RLS. Các lỗi schema bên trong RPC không bị che bằng legacy.
      legacy: () =>
          LegacyNotificationQueryRepository(rpc)
              .getMyNotifications(offset: offset, limit: limit),
    );
  }

  @override
  Future<int> getUnreadCount() async {
    return _page(
      1,
      0,
      (page) => WorkflowJson.integer(page['unreadCount']),
      legacy: () => LegacyNotificationQueryRepository(rpc).getUnreadCount(),
    );
  }
}

class SupabaseNotificationRepository implements NotificationRepository {
  SupabaseNotificationRepository(this.rpc)
    : _legacy = LegacyNotificationRepository(rpc);
  final WorkflowRpc rpc;
  final LegacyNotificationRepository _legacy;
  static final _uuid = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );
  static final _control = RegExp(r'[\x00-\x1f\x7f]');

  bool _validKey(String key) =>
      key.isNotEmpty &&
      key.length <= 128 &&
      key.trim() == key &&
      !_control.hasMatch(key);

  @override
  Future<CommandResult<AppNotification>> markRead(
    String notificationId, {
    required String idempotencyKey,
  }) async {
    if (!_validKey(idempotencyKey) || !_uuid.hasMatch(notificationId)) {
      return const CommandError(
        DomainErrorCode.invalidInput,
        'Mã thông báo hoặc mã thao tác không hợp lệ.',
      );
    }
    return rpc.receiptCommand(
      'mark_notification_read',
      {
        'p_notification_id': notificationId,
        'p_idempotency_key': idempotencyKey,
      },
      notificationFromRow,
      onMissingRpc: () =>
          _legacy.markRead(notificationId, idempotencyKey: idempotencyKey),
    );
  }

  @override
  Future<CommandResult<int>> markAllRead({
    required String idempotencyKey,
  }) async {
    if (!_validKey(idempotencyKey)) {
      return const CommandError(
        DomainErrorCode.invalidInput,
        'Mã thao tác không hợp lệ.',
      );
    }
    return rpc.receiptCommand(
      'mark_all_notifications_read',
      {'p_idempotency_key': idempotencyKey},
      (raw) => WorkflowJson.integer(WorkflowJson.object(raw)['count']),
      onMissingRpc: () => _legacy.markAllRead(idempotencyKey: idempotencyKey),
    );
  }
}
