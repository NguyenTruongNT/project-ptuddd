import '../../../l10n/app_localizations_vi.dart';
import '../../../l10n/app_localizations.dart';
// Nhãn hiển thị cho phân hệ Issue (SS-BR v2.0 §9).
// Chỉ phục vụ hiển thị: không đổi Issue.status, không thay kiểm tra server.
import '../../../core/contracts/domain_enums.dart';
import '../../../core/contracts/models/issue.dart';

String issueTypeLabelVi(IssueType type, {AppLocalizations? l10n}) =>
    switch (type) {
      IssueType.wrongMaterial =>
        (l10n ?? AppLocalizationsVi()).issueTypeWrongMaterial,
      IssueType.wrongCondition =>
        (l10n ?? AppLocalizationsVi()).issueTypeWrongCondition,
      IssueType.notReceived =>
        (l10n ?? AppLocalizationsVi()).issueTypeNotReceived,
      IssueType.deliveryFailed =>
        (l10n ?? AppLocalizationsVi()).deliveryStatusFailed,
      IssueType.uncooperative =>
        (l10n ?? AppLocalizationsVi()).issueTypeUncooperative,
      IssueType.other => (l10n ?? AppLocalizationsVi()).issueTypeOther,
    };

String issueStatusLabelVi(IssueStatus status, {AppLocalizations? l10n}) =>
    switch (status) {
      IssueStatus.open => (l10n ?? AppLocalizationsVi()).issueStatusOpen,
      IssueStatus.resolved =>
        (l10n ?? AppLocalizationsVi()).issueStatusResolved,
    };

// Phương án đang chờ chính người xem xác nhận -> dấu "Cần phản hồi" ở SCR-21.
// Chỉ là gợi ý từ allowedActions; server vẫn kiểm tra lại khi gọi lệnh.
bool needsMyResponse(IssueDetails details) =>
    details.issue.isOpen && details.can(IssueAction.confirmResolution);

String issueRelationLabelVi(IssueDetails details, {AppLocalizations? l10n}) =>
    details.relation == IssueRelation.reporter
    ? (l10n ?? AppLocalizationsVi()).issueYouReported
    : (l10n ?? AppLocalizationsVi()).issueReportedBy(
        (details.reporterDisplayName).toString(),
      );

// Câu giải thích trạng thái xử lý cho người xem.
String issueProgressVi(IssueDetails details, {AppLocalizations? l10n}) {
  if (!details.issue.isOpen) {
    return (l10n ?? AppLocalizationsVi()).issueProgressResolved;
  }
  final proposal = details.proposal;
  if (proposal == null) {
    return (l10n ?? AppLocalizationsVi()).issueProgressNoProposal;
  }
  if (needsMyResponse(details)) {
    return (l10n ?? AppLocalizationsVi()).issueProgressNeedsResponse;
  }
  return (l10n ?? AppLocalizationsVi()).issueProgressConsents(
    (proposal.approvedCount).toString(),
    (proposal.consents.length).toString(),
  );
}

// Tab của SCR-21.
enum IssueTab { open, resolved }

String issueTabLabelVi(IssueTab tab, {AppLocalizations? l10n}) => switch (tab) {
  IssueTab.open => (l10n ?? AppLocalizationsVi()).issueStatusOpen,
  IssueTab.resolved => (l10n ?? AppLocalizationsVi()).issueStatusResolved,
};

bool belongsToIssueTab(IssueDetails details, IssueTab tab) => switch (tab) {
  IssueTab.open => details.issue.isOpen,
  IssueTab.resolved => !details.issue.isOpen,
};
