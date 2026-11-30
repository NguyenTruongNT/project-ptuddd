// Người dùng chỉ được truy cập notification của chính mình.
import '../command_result.dart';
import '../models/notification_item.dart';

abstract interface class NotificationQueryRepository {
  // Mới nhất trước. Không có quyền/không có dữ liệu đều trả danh sách rỗng.
  Future<List<AppNotification>> getMyNotifications({
    int offset = 0,
    int limit = 100,
  });

  // Tổng số thông báo chưa đọc của chính mình, độc lập với trang đang xem.
  Future<int> getUnreadCount();
}

abstract interface class NotificationRepository {
  // Đánh dấu một thông báo đã đọc. Gọi lại khi đã đọc vẫn thành công và giữ
  // nguyên thời điểm đọc cũ (idempotent).
  Future<CommandResult<AppNotification>> markRead(
    String notificationId, {required String idempotencyKey});

  // Server chốt tập chưa đọc của chính mình ở lần xử lý đầu. Retry cùng key
  // trả lại count/receipt cũ, không đánh dấu nhầm thông báo đến sau ý định đó.
  Future<CommandResult<int>> markAllRead({required String idempotencyKey});
}
