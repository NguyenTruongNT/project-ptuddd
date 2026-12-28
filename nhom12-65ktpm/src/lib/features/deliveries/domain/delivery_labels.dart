import '../../../l10n/app_localizations_vi.dart';
import '../../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';

import '../../../core/contracts/domain_enums.dart';

/// Chuyển đổi mã trạng thái giao hộ sang nhãn tiếng Việt thân thiện.
String deliveryStatusLabelVi(
  DeliveryTaskStatus status, {
  AppLocalizations? l10n,
}) {
  switch (status) {
    case DeliveryTaskStatus.open:
      return (l10n ?? AppLocalizationsVi()).deliveryStatusOpen;
    case DeliveryTaskStatus.assigned:
      return (l10n ?? AppLocalizationsVi()).deliveryStatusAssigned;
    case DeliveryTaskStatus.pickedUp:
      return (l10n ?? AppLocalizationsVi()).deliveryStatusPickedUp;
    case DeliveryTaskStatus.deliveryPendingConfirmation:
      return (l10n ?? AppLocalizationsVi()).deliveryStatusWaitingConfirmation;
    case DeliveryTaskStatus.completed:
      return (l10n ?? AppLocalizationsVi()).deliveryStatusCompleted;
    case DeliveryTaskStatus.failed:
      return (l10n ?? AppLocalizationsVi()).deliveryStatusFailed;
    case DeliveryTaskStatus.cancelled:
      return (l10n ?? AppLocalizationsVi()).deliveryStatusCancelled;
  }
}

/// Màu sắc nhận diện trạng thái giao hộ theo Semantic Token.
Color deliveryStatusColor(DeliveryTaskStatus status) {
  switch (status) {
    case DeliveryTaskStatus.open:
      return const Color(0xFF2563EB); // Info blue
    case DeliveryTaskStatus.assigned:
      return const Color(0xFFD97706); // Amber
    case DeliveryTaskStatus.pickedUp:
      return const Color(0xFF7C3AED); // Purple
    case DeliveryTaskStatus.deliveryPendingConfirmation:
      return const Color(0xFF0284C7); // Sky
    case DeliveryTaskStatus.completed:
      return const Color(0xFF16A34A); // Success green
    case DeliveryTaskStatus.failed:
    case DeliveryTaskStatus.cancelled:
      return const Color(0xFFDC2626); // Error red
  }
}

/// Các tab phân loại nhiệm vụ giao hộ tại màn hình SCR-15.
enum DeliveryTab {
  available, // Có thể nhận (OPEN)
  applied, // Tôi đã ứng tuyển
  active, // Đang thực hiện
  history, // Lịch sử kết thúc
}

String applicationStatusLabelVi(
  DeliveryApplicationStatus status, {
  AppLocalizations? l10n,
}) => switch (status) {
  DeliveryApplicationStatus.pending =>
    (l10n ?? AppLocalizationsVi()).deliveryApplicationPending,
  DeliveryApplicationStatus.accepted =>
    (l10n ?? AppLocalizationsVi()).deliveryApplicationAccepted,
  DeliveryApplicationStatus.rejected =>
    (l10n ?? AppLocalizationsVi()).deliveryApplicationRejected,
  DeliveryApplicationStatus.withdrawn =>
    (l10n ?? AppLocalizationsVi()).deliveryApplicationWithdrawnStatus,
};

String deliveryTabLabelVi(DeliveryTab tab, {AppLocalizations? l10n}) {
  switch (tab) {
    case DeliveryTab.available:
      return (l10n ?? AppLocalizationsVi()).deliveryTabAvailable;
    case DeliveryTab.applied:
      return (l10n ?? AppLocalizationsVi()).deliveryTabApplied;
    case DeliveryTab.active:
      return (l10n ?? AppLocalizationsVi()).deliveryTabActive;
    case DeliveryTab.history:
      return (l10n ?? AppLocalizationsVi()).deliveryTabHistory;
  }
}
