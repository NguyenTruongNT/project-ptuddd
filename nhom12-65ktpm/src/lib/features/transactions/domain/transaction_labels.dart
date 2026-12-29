import '../../../l10n/app_localizations_vi.dart';
import '../../../l10n/app_localizations.dart';
// Nhãn DẪN XUẤT cho phân hệ Transaction (SS-BR v2.0 §5, §11, MVP-D01).
// Chỉ phục vụ hiển thị: không đổi Transaction.status, không thay kiểm tra server.
import '../../../core/contracts/domain_enums.dart';
import '../../../core/contracts/models/transaction.dart';
import '../../notifications/domain/notification_labels.dart'
    show notificationEventBody;

/// Localizes system event summaries without rewriting stored history or user data.
String workflowEventDescription(
  String type,
  String description,
  AppLocalizations t,
) {
  if (t.localeName == 'vi' && description.isNotEmpty) return description;
  return notificationEventBody(type, t) ??
      switch (type) {
        'TRANSACTION_CREATED' => t.workflowTransactionCreated,
        'HANDOVER_CREATED' => t.workflowHandoverCreated,
        'HANDOVER_VERIFIED' || 'QR_VERIFIED' => t.workflowQrVerified,
        'HANDOVER_MEETING_UPDATED' => t.meetingAgreedTitle,
        'DELIVERY_TASK_CREATED' => t.workflowDeliveryCreated,
        'DELIVERY_APPLIED' => t.notificationDeliveryApplicationCreatedBody,
        'DELIVERY_PICKED_UP' => t.workflowDeliveryPickup,
        _ => t.workflowEventRecorded,
      };
}

// Việt Nam dùng UTC+7 cố định, không có giờ mùa hè.
const _vnOffset = Duration(hours: 7);

/// Ngày lịch Việt Nam (00:00, dạng UTC để so sánh) của một thời điểm server.
DateTime vnCalendarDate(DateTime instant) {
  final vn = instant.toUtc().add(_vnOffset);
  return DateTime.utc(vn.year, vn.month, vn.day);
}

/// Chuyển `yyyy-MM-dd` do server trả về thành ngày để so sánh.
DateTime? parseVnDate(String? raw) {
  if (raw == null) return null;
  final parts = raw.split('-');
  if (parts.length != 3) return null;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) return null;
  return DateTime.utc(year, month, day);
}

String _two(int value) => value.toString().padLeft(2, '0');

/// `2026-11-28` -> `28/11/2026`.
String formatVnDate(String? raw) {
  final date = parseVnDate(raw);
  if (date == null) return '—';
  return '${_two(date.day)}/${_two(date.month)}/${date.year}';
}

/// Thời điểm server hiển thị theo giờ Việt Nam: `16:00 21/11/2026`.
String formatServerTimeVn(DateTime instant) {
  final vn = instant.toUtc().add(_vnOffset);
  return '${_two(vn.hour)}:${_two(vn.minute)} '
      '${_two(vn.day)}/${_two(vn.month)}/${vn.year}';
}

/// `90000` -> `90.000 đ`.
String formatVnd(int amount, {AppLocalizations? l10n}) {
  final digits = amount.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return l10n?.localeName == 'en'
      ? l10n!.commonVndAmount(buffer.toString())
      : '$buffer đ';
}

String offerTypeLabelVi(OfferType type, {AppLocalizations? l10n}) =>
    switch (type) {
      OfferType.borrow => (l10n ?? AppLocalizationsVi()).offerBorrow,
      OfferType.sell => (l10n ?? AppLocalizationsVi()).offerSell,
      OfferType.donate => (l10n ?? AppLocalizationsVi()).offerDonate,
    };

String statusLabelVi(TransactionStatus status, {AppLocalizations? l10n}) =>
    switch (status) {
      TransactionStatus.awaitingPayment =>
        (l10n ?? AppLocalizationsVi()).transactionStatusAwaitingPayment,
      TransactionStatus.awaitingHandover =>
        (l10n ?? AppLocalizationsVi()).transactionStatusAwaitingHandover,
      TransactionStatus.handoverInProgress =>
        (l10n ?? AppLocalizationsVi()).transactionStatusHandover,
      TransactionStatus.borrowing =>
        (l10n ?? AppLocalizationsVi()).transactionStatusBorrowing,
      TransactionStatus.returnPending =>
        (l10n ?? AppLocalizationsVi()).transactionStatusReturnPending,
      TransactionStatus.returnInProgress =>
        (l10n ?? AppLocalizationsVi()).transactionStatusReturning,
      TransactionStatus.completed =>
        (l10n ?? AppLocalizationsVi()).transactionStatusCompleted,
      TransactionStatus.cancelled =>
        (l10n ?? AppLocalizationsVi()).transactionStatusCancelled,
    };

const _borrowActiveStatuses = {
  TransactionStatus.borrowing,
  TransactionStatus.returnPending,
  TransactionStatus.returnInProgress,
};

/// OVERDUE là nhãn suy ra (BR-21): quá hạn từ ngày lịch VN kế tiếp sau due_date.
/// Nếu B đã giao cho C chiều trả vào/trước hạn thì không tính trễ gốc (AC-11).
bool isOverdue(TransactionDetails details, DateTime nowUtc) {
  final txn = details.transaction;
  if (txn.type != OfferType.borrow) return false;
  if (!_borrowActiveStatuses.contains(txn.status)) return false;
  final due = parseVnDate(details.borrowing?.dueDateVn);
  if (due == null) return false;
  final handedToCourier = details.borrowing?.returnToCourierAt;
  if (handedToCourier != null &&
      !vnCalendarDate(handedToCourier).isAfter(due)) {
    return false;
  }
  return vnCalendarDate(nowUtc).isAfter(due);
}

/// Quá hạn tái bàn giao 3 ngày sau C→B (REHANDOVER_OVERDUE, dẫn xuất).
bool isReHandoverOverdue(TransactionDetails details, DateTime nowUtc) {
  if (details.transaction.status.isTerminal) return false;
  final due = parseVnDate(details.borrowing?.reHandoverDueDateVn);
  if (due == null) return false;
  return vnCalendarDate(nowUtc).isAfter(due);
}

/// NEEDS_RESOLUTION là nhãn suy ra từ Issue OPEN (MVP-D01).
bool needsResolution(TransactionDetails details) => details.openIssueCount > 0;

bool hasPendingCancellation(TransactionDetails details) =>
    details.cancellationProposal != null;

/// Trạng thái đề nghị hủy theo góc nhìn người xem; rỗng khi không có đề nghị.
String cancellationStatusVi(
  TransactionDetails details, {
  AppLocalizations? l10n,
}) {
  final proposal = details.cancellationProposal;
  if (proposal == null) return '';
  return proposal.proposedBy == details.viewerRole
      ? (l10n ?? AppLocalizationsVi()).transactionCancellationSentStatus
      : (l10n ?? AppLocalizationsVi()).transactionCancellationReceivedStatus;
}

/// Tiến độ hoàn tiền khi hủy SELL đã được người bán xác nhận nhận tiền.
/// null khi không phát sinh nghĩa vụ hoàn tiền.
String? refundStatusVi(TransactionDetails details, {AppLocalizations? l10n}) {
  final payment = details.payment;
  if (details.transaction.type != OfferType.sell ||
      payment == null ||
      !payment.isSellerConfirmed) {
    return null;
  }
  if (payment.buyerRefundConfirmedAt != null) {
    return (l10n ?? AppLocalizationsVi()).transactionRefundConfirmedStatus;
  }
  if (payment.refundReportedAt != null) {
    return (l10n ?? AppLocalizationsVi()).transactionRefundReportedStatus;
  }
  return (l10n ?? AppLocalizationsVi()).transactionRefundRequiredStatus;
}

/// Câu "đang chờ ai làm gì" theo vai trò người xem.
/// Không bao giờ nói "thanh toán thành công" khi chỉ có B báo chuyển khoản.
String waitingOnVi(TransactionDetails details, {AppLocalizations? l10n}) {
  final txn = details.transaction;
  final isOwner = details.viewerRole == TransactionViewerRole.owner;
  final due = formatVnDate(details.borrowing?.dueDateVn);

  switch (txn.status) {
    case TransactionStatus.awaitingPayment:
      final reported = details.payment?.buyerReportedAt != null;
      if (isOwner) {
        return reported
            ? (l10n ?? AppLocalizationsVi()).transactionWaitingSellerVerify
            : (l10n ?? AppLocalizationsVi()).transactionWaitingBuyerTransfer;
      }
      return reported
          ? (l10n ?? AppLocalizationsVi()).transactionWaitingSellerConfirmation
          : (l10n ?? AppLocalizationsVi()).transactionTransferInstruction;
    case TransactionStatus.awaitingHandover:
      return isOwner
          ? (l10n ?? AppLocalizationsVi()).transactionOwnerStartHandover
          : (l10n ?? AppLocalizationsVi()).transactionWaitingOwnerHandover;
    case TransactionStatus.handoverInProgress:
      return (l10n ?? AppLocalizationsVi()).transactionWaitingHandoverLegs;
    case TransactionStatus.borrowing:
      return isOwner
          ? (l10n ?? AppLocalizationsVi()).transactionOwnerBorrowingHint(
              (due).toString(),
            )
          : (l10n ?? AppLocalizationsVi()).transactionReceiverBorrowingHint(
              (due).toString(),
            );
    case TransactionStatus.returnPending:
      return isOwner
          ? (l10n ?? AppLocalizationsVi()).transactionOwnerReturnPendingHint
          : (l10n ?? AppLocalizationsVi()).transactionReceiverReturnPendingHint;
    case TransactionStatus.returnInProgress:
      return isOwner
          ? (l10n ?? AppLocalizationsVi()).transactionOwnerReturningHint
          : (l10n ?? AppLocalizationsVi()).transactionReceiverReturningHint;
    case TransactionStatus.completed:
      return (l10n ?? AppLocalizationsVi()).transactionCompletedHint;
    case TransactionStatus.cancelled:
      return (l10n ?? AppLocalizationsVi()).transactionCancelledHint;
  }
}

/// Ba tab của SCR-13. Tab "Có sự cố" là bộ lọc, có thể trùng với tab khác.
enum TransactionTab { active, completed, withIssue }

String transactionTabLabelVi(TransactionTab tab, {AppLocalizations? l10n}) =>
    switch (tab) {
      TransactionTab.active =>
        (l10n ?? AppLocalizationsVi()).transactionTabActive,
      TransactionTab.completed =>
        (l10n ?? AppLocalizationsVi()).transactionTabCompleted,
      TransactionTab.withIssue =>
        (l10n ?? AppLocalizationsVi()).transactionHasIssue,
    };

bool belongsToTab(TransactionDetails details, TransactionTab tab) =>
    switch (tab) {
      TransactionTab.active => !details.transaction.status.isTerminal,
      TransactionTab.completed => details.transaction.status.isTerminal,
      TransactionTab.withIssue => needsResolution(details),
    };
