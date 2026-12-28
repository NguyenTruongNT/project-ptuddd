import 'package:flutter/material.dart';

import '../../../app/app_routes.dart';
import '../../../core/contracts/models/notification_item.dart';
import '../../../core/errors/app_error.dart';
import '../../../l10n/app_localizations.dart';

// Nhãn theo mã sự kiện gốc và ngôn ngữ hiện tại. Mã lạ dùng nhãn chung.
// Câu chữ không được khẳng định quá Event: "B báo đã chuyển khoản" không phải
// "đã thanh toán"; tiền chỉ được tính khi người bán xác nhận (BR-29).
String notificationTitle(String type, AppLocalizations t) => switch (type) {
  'REQUEST_CREATED' => t.notificationRequestCreatedTitle,
  'REQUEST_ACCEPTED' => t.notificationRequestAcceptedTitle,
  'REQUEST_REJECTED' => t.notificationRequestRejectedTitle,
  'REQUEST_CANCELLED' => t.notificationRequestCancelledTitle,
  'DELIVERY_APPLICATION_CREATED' =>
    t.notificationDeliveryApplicationCreatedTitle,
  'DELIVERY_APPLICATION_REJECTED' =>
    t.notificationDeliveryApplicationRejectedTitle,
  'DELIVERY_APPLICATION_WITHDRAWN' =>
    t.notificationDeliveryApplicationWithdrawnTitle,
  'DELIVERY_ASSIGNED' => t.notificationDeliveryAssignedTitle,
  'DELIVERY_FAILED' => t.notificationDeliveryFailedTitle,
  'DELIVERY_TASK_CANCELLED' => t.notificationDeliveryCancelledTitle,
  'DELIVERY_COMPLETED' => t.notificationDeliveryCompletedTitle,
  'HANDOVER_CONFIRMED' => t.notificationHandoverConfirmedTitle,
  'HANDOVER_DISPUTED' => t.notificationHandoverDisputedTitle,
  'HANDOVER_EVIDENCE_SUBMITTED' => t.notificationHandoverEvidenceTitle,
  'BORROW_STARTED' => t.notificationBorrowStartedTitle,
  'RETURN_REQUESTED' => t.notificationReturnRequestedTitle,
  'PAYMENT_REPORTED' => t.notificationPaymentReportedTitle,
  'SELLER_PAYMENT_CONFIRMED' => t.notificationPaymentConfirmedTitle,
  'REFUND_REPORTED' => t.notificationRefundReportedTitle,
  'REFUND_CONFIRMED' => t.notificationRefundConfirmedTitle,
  'CANCELLATION_PROPOSED' => t.notificationCancellationProposedTitle,
  'CANCELLATION_WITHDRAWN' => t.notificationCancellationWithdrawnTitle,
  'CANCELLATION_DECLINED' => t.notificationCancellationDeclinedTitle,
  'TRANSACTION_CANCELLED' => t.notificationTransactionCancelledTitle,
  'TRANSACTION_COMPLETED' => t.notificationTransactionCompletedTitle,
  'ISSUE_OPENED' || 'ISSUE_REPORTED' => t.notificationIssueOpenedTitle,
  'RESOLUTION_PROPOSED' => t.notificationResolutionProposedTitle,
  'RESOLUTION_CONFIRMED' => t.notificationResolutionConfirmedTitle,
  'ISSUE_RESOLVED' => t.notificationIssueResolvedTitle,
  _ => t.notificationsTitle,
};

String notificationPreview(AppNotification notice, AppLocalizations t) {
  // Preview tiếng Việt cũ có thể kèm tên tài liệu. Giữ nguyên dữ liệu đó;
  // tiếng Anh dùng mẫu an toàn theo Event, không ghi đè nội dung trên server.
  if (t.localeName == 'vi' && notice.safePreview.isNotEmpty) {
    return notice.safePreview;
  }
  return notificationEventBody(notice.type, t) ?? notice.safePreview;
}

/// Reusable system event text for inbox and transaction/issue timelines.
String? notificationEventBody(String type, AppLocalizations t) =>
    switch (type) {
      'REQUEST_CREATED' => t.notificationRequestCreatedBody,
      'REQUEST_ACCEPTED' => t.notificationRequestAcceptedBody,
      'REQUEST_REJECTED' => t.notificationRequestRejectedBody,
      'REQUEST_CANCELLED' => t.notificationRequestCancelledBody,
      'DELIVERY_APPLICATION_CREATED' =>
        t.notificationDeliveryApplicationCreatedBody,
      'DELIVERY_APPLICATION_REJECTED' =>
        t.notificationDeliveryApplicationRejectedBody,
      'DELIVERY_APPLICATION_WITHDRAWN' =>
        t.notificationDeliveryApplicationWithdrawnBody,
      'DELIVERY_ASSIGNED' => t.notificationDeliveryAssignedBody,
      'DELIVERY_FAILED' => t.notificationDeliveryFailedBody,
      'DELIVERY_TASK_CANCELLED' => t.notificationDeliveryCancelledBody,
      'DELIVERY_COMPLETED' => t.notificationDeliveryCompletedBody,
      'HANDOVER_CONFIRMED' => t.notificationHandoverConfirmedBody,
      'HANDOVER_DISPUTED' => t.notificationHandoverDisputedBody,
      'HANDOVER_EVIDENCE_SUBMITTED' => t.notificationHandoverEvidenceBody,
      'BORROW_STARTED' => t.notificationBorrowStartedBody,
      'RETURN_REQUESTED' => t.notificationReturnRequestedBody,
      'PAYMENT_REPORTED' => t.notificationPaymentReportedBody,
      'SELLER_PAYMENT_CONFIRMED' => t.notificationPaymentConfirmedBody,
      'REFUND_REPORTED' => t.notificationRefundReportedBody,
      'REFUND_CONFIRMED' => t.notificationRefundConfirmedBody,
      'CANCELLATION_PROPOSED' => t.notificationCancellationProposedBody,
      'CANCELLATION_WITHDRAWN' => t.notificationCancellationWithdrawnBody,
      'CANCELLATION_DECLINED' => t.notificationCancellationDeclinedBody,
      'TRANSACTION_CANCELLED' => t.notificationTransactionCancelledBody,
      'TRANSACTION_COMPLETED' => t.notificationTransactionCompletedBody,
      'ISSUE_OPENED' || 'ISSUE_REPORTED' => t.notificationIssueOpenedBody,
      'RESOLUTION_PROPOSED' => t.notificationResolutionProposedBody,
      'RESOLUTION_CONFIRMED' => t.notificationResolutionConfirmedBody,
      'ISSUE_RESOLVED' => t.notificationIssueResolvedBody,
      // Mã mới chưa có bản dịch: vẫn giữ preview an toàn để không mất nội dung.
      _ => null,
    };

String notificationErrorMessage(DomainErrorCode code, AppLocalizations t) =>
    switch (code) {
      DomainErrorCode.authRequired ||
      DomainErrorCode.forbidden => t.notificationAccessError,
      DomainErrorCode.invalidInput => t.notificationInvalidAction,
      DomainErrorCode.conflict => t.notificationChangedError,
      DomainErrorCode.timeoutUnknown => t.notificationUnknownResult,
      DomainErrorCode.networkUnavailable => t.notificationNetworkError,
      DomainErrorCode.backendUnavailable => t.notificationBackendUnavailable,
      _ => t.notificationLoadError,
    };

IconData notificationIcon(AppNotification notice) {
  final type = notice.type;
  if (type.startsWith('PAYMENT') ||
      type.startsWith('SELLER_PAYMENT') ||
      type.startsWith('REFUND')) {
    return Icons.payments_outlined;
  }
  if (type.startsWith('CANCELLATION') || type == 'TRANSACTION_CANCELLED') {
    return Icons.cancel_outlined;
  }
  if (type.startsWith('HANDOVER') || type.startsWith('DELIVERY')) {
    return Icons.local_shipping_outlined;
  }
  return switch (notice.entityType) {
    NotificationEntityType.issue => Icons.report_outlined,
    NotificationEntityType.request => Icons.mark_email_unread_outlined,
    NotificationEntityType.transaction => Icons.swap_horiz,
    NotificationEntityType.deliveryTask ||
    NotificationEntityType.handover => Icons.local_shipping_outlined,
    NotificationEntityType.unknown => Icons.notifications_outlined,
  };
}

/// Route nội bộ mà thông báo trỏ tới; null khi không có màn phù hợp.
/// Chỉ dựng URL từ loại + ID opaque. Màn đích tự tải lại dữ liệu theo quyền
/// hiện tại và hiện "không còn khả dụng" nếu người dùng không còn truy cập.
String? notificationTargetRoute(AppNotification notice) {
  final id = notice.entityId.trim();
  if (id.isEmpty) return null;
  return switch (notice.entityType) {
    NotificationEntityType.transaction => AppRoutes.transactionDetails(id),
    NotificationEntityType.issue => AppRoutes.issueDetails(id),
    NotificationEntityType.deliveryTask => AppRoutes.deliveryDetails(id),
    NotificationEntityType.request => AppRoutes.requestCenter,
    // Màn Handover phụ thuộc vai trò (giao/nhận) nên chưa mở thẳng được.
    NotificationEntityType.handover || NotificationEntityType.unknown => null,
  };
}
