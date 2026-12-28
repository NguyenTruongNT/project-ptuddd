import '../../../l10n/app_localizations_vi.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/contracts/domain_enums.dart';
import '../../../core/errors/app_error.dart';

String requestStatusLabel(
  ExchangeRequestStatus status, {
  AppLocalizations? l10n,
}) => switch (status) {
  ExchangeRequestStatus.pending =>
    (l10n ?? AppLocalizationsVi()).requestStatusPending,
  ExchangeRequestStatus.accepted =>
    (l10n ?? AppLocalizationsVi()).requestStatusAccepted,
  ExchangeRequestStatus.rejected =>
    (l10n ?? AppLocalizationsVi()).requestStatusRejected,
  ExchangeRequestStatus.cancelled =>
    (l10n ?? AppLocalizationsVi()).requestStatusCancelled,
};

String requestOfferLabel(OfferType type, {AppLocalizations? l10n}) =>
    switch (type) {
      OfferType.borrow => (l10n ?? AppLocalizationsVi()).offerBorrow,
      OfferType.sell => (l10n ?? AppLocalizationsVi()).offerBuy,
      OfferType.donate => (l10n ?? AppLocalizationsVi()).requestOfferDonation,
    };

/// Thông báo theo mã lỗi đã chốt của module Request.
/// Không hiển thị message SQL/backend thô; mã khác dùng thông báo chung đã an toàn.
String requestErrorMessage(
  DomainErrorCode code,
  String fallback, {
  AppLocalizations? l10n,
}) => switch (code) {
  DomainErrorCode.duplicateRequest =>
    (l10n ?? AppLocalizationsVi()).requestAlreadyPending,
  DomainErrorCode.materialUnavailable =>
    (l10n ?? AppLocalizationsVi()).requestMaterialReservedOrClosed,
  DomainErrorCode.requestNotPending =>
    (l10n ?? AppLocalizationsVi()).requestNoLongerPending,
  DomainErrorCode.duplicateActiveTransaction =>
    (l10n ?? AppLocalizationsVi()).requestActiveTransactionExists,
  _ => domainErrorMessage(code, fallback, l10n ?? AppLocalizationsVi()),
};

/// Ngày giờ theo giờ Việt Nam (UTC+7), không phụ thuộc múi giờ máy.
String formatVnDateTime(DateTime utc) {
  final vn = utc.toUtc().add(const Duration(hours: 7));
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(vn.hour)}:${two(vn.minute)} ${two(vn.day)}/${two(vn.month)}/${vn.year}';
}
