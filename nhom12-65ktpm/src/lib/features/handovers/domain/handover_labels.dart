import '../../../l10n/app_localizations_vi.dart';
import '../../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';

import '../../../core/contracts/domain_enums.dart';

/// Chuyển đổi mã trạng thái bàn giao sang nhãn tiếng Việt.
String handoverStatusLabelVi(HandoverStatus status, {AppLocalizations? l10n}) {
  switch (status) {
    case HandoverStatus.pending:
      return (l10n ?? AppLocalizationsVi()).handoverStatusPending;
    case HandoverStatus.awaitingReceiverConfirmation:
      return (l10n ?? AppLocalizationsVi()).handoverStatusAwaitingReceipt;
    case HandoverStatus.confirmed:
      return (l10n ?? AppLocalizationsVi()).handoverStatusConfirmed;
    case HandoverStatus.disputed:
      return (l10n ?? AppLocalizationsVi()).handoverStatusDisputed;
  }
}

/// Màu sắc nhận diện trạng thái bàn giao.
Color handoverStatusColor(HandoverStatus status) {
  switch (status) {
    case HandoverStatus.pending:
      return const Color(0xFFD97706); // Warning amber
    case HandoverStatus.awaitingReceiverConfirmation:
      return const Color(0xFF2563EB); // Primary/info blue
    case HandoverStatus.confirmed:
      return const Color(0xFF16A34A); // Success green
    case HandoverStatus.disputed:
      return const Color(0xFFDC2626); // Error red
  }
}
