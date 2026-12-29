import '../../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../core/contracts/domain_enums.dart';
import '../../../core/contracts/models/transaction.dart';
import '../../../design_system/widgets/study_async_view.dart';
import '../../../design_system/widgets/study_empty.dart';
import '../domain/transaction_labels.dart';
import '../providers/transaction_providers.dart';
import 'widgets/transaction_actions.dart';
import 'widgets/direct_handover_card.dart';
import 'widgets/transaction_status_chip.dart';
import 'widgets/transaction_timeline.dart';

// SCR-14 – Chi tiết giao dịch (UI-09). Chủ trì: Sơn (+ Khanh phần mượn/trả).
// Dữ liệu/quyền lấy từ server; bàn giao trực tiếp dùng lại SCR-18/20 của Đăng.
class TransactionDetailsPage extends ConsumerWidget {
  const TransactionDetailsPage({super.key, required this.transactionId});

  final String transactionId;

  static const noAccessMessage =
      'Không tìm thấy giao dịch hoặc bạn không có quyền xem.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final details = ref.watch(transactionDetailsProvider(transactionId));

    Future<void> refresh() async {
      ref.invalidate(transactionTimelineProvider(transactionId));
      ref.invalidate(transactionDetailsProvider(transactionId));
      await ref.read(transactionDetailsProvider(transactionId).future);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.transactionDetailsTitle),
        actions: [
          IconButton(
            tooltip: AppLocalizations.of(context)!.commonRefresh,
            onPressed: () {
              ref.invalidate(transactionTimelineProvider(transactionId));
              ref.invalidate(transactionDetailsProvider(transactionId));
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: StudyAsyncView<TransactionDetails?>(
        value: details,
        onRetry: () =>
            ref.invalidate(transactionDetailsProvider(transactionId)),
        isEmpty: (data) => data == null,
        // Không phân biệt "không tồn tại" và "không có quyền" để tránh lộ dữ liệu.
        emptyMessage: AppLocalizations.of(context)!.transactionNoAccess,
        builder: (data) => RefreshIndicator(
          onRefresh: refresh,
          child: _DetailsBody(details: data!),
        ),
      ),
    );
  }
}

class _DetailsBody extends ConsumerWidget {
  const _DetailsBody({required this.details});
  final TransactionDetails details;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nowUtc = ref.watch(nowUtcProvider)();
    final txn = details.transaction;

    return ListView(
      padding: const EdgeInsets.all(16),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        _HeaderCard(details: details, nowUtc: nowUtc),
        DirectHandoverCard(details: details),
        if (needsResolution(details)) _IssueBanner(details: details),
        if (hasPendingCancellation(details))
          _CancellationCard(details: details),
        _PartiesCard(details: details),
        if (txn.type == OfferType.borrow)
          _BorrowCard(details: details, nowUtc: nowUtc),
        if (txn.type == OfferType.sell) _SellPaymentCard(details: details),
        TransactionActionsCard(details: details),
        _TimelineSection(transactionId: details.id),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 140, child: Text(label, style: textTheme.bodySmall)),
          Expanded(child: Text(value, style: textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.details, required this.nowUtc});
  final TransactionDetails details;
  final DateTime nowUtc;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final txn = details.transaction;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(details.materialTitle, style: textTheme.titleLarge),
            Text(details.materialSubject, style: textTheme.bodySmall),
            const SizedBox(height: 10),
            TransactionChips(
              type: txn.type,
              status: txn.status,
              overdue: isOverdue(details, nowUtc),
              reHandoverOverdue: isReHandoverOverdue(details, nowUtc),
              hasOpenIssue: needsResolution(details),
              pendingCancellation: hasPendingCancellation(details),
            ),
            const SizedBox(height: 10),
            Text(
              waitingOnVi(details, l10n: AppLocalizations.of(context)!),
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              AppLocalizations.of(context)!.commonCreatedAt(
                (formatServerTimeVn(details.createdAt)).toString(),
              ),
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _IssueBanner extends StatelessWidget {
  const _IssueBanner({required this.details});
  final TransactionDetails details;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: scheme.errorContainer,
      child: ListTile(
        leading: Icon(Icons.report_outlined, color: scheme.onErrorContainer),
        title: Text(
          AppLocalizations.of(context)!
              .transactionOpenIssues((details.openIssueCount).toString()),
          style: TextStyle(color: scheme.onErrorContainer),
        ),
        subtitle: Text(
          AppLocalizations.of(context)!.transactionIssueBlockingHint,
          style: TextStyle(color: scheme.onErrorContainer),
        ),
        trailing: Icon(Icons.chevron_right, color: scheme.onErrorContainer),
        onTap: () => context.push(AppRoutes.issues),
      ),
    );
  }
}

class _CancellationCard extends StatelessWidget {
  const _CancellationCard({required this.details});
  final TransactionDetails details;

  @override
  Widget build(BuildContext context) {
    final proposal = details.cancellationProposal!;
    final scheme = Theme.of(context).colorScheme;
    final mine = proposal.proposedBy == details.viewerRole;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: scheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: scheme.onTertiaryContainer),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.transactionProposeCancellation,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(color: scheme.onTertiaryContainer),
              ),
              const SizedBox(height: 6),
              Text(
                cancellationStatusVi(
                  details,
                  l10n: AppLocalizations.of(context)!,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                AppLocalizations.of(context)!.transactionCancellationTime(
                  (mine
                          ? AppLocalizations.of(context)!.commonYou
                          : AppLocalizations.of(context)!.commonOtherParty)
                      .toString(),
                  (formatServerTimeVn(proposal.proposedAt)).toString(),
                ),
              ),
              Text(
                AppLocalizations.of(context)!
                    .commonReasonValue((proposal.reason).toString()),
              ),
              const SizedBox(height: 6),
              Text(
                AppLocalizations.of(context)!
                    .transactionCancellationRequirements,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PartiesCard extends StatelessWidget {
  const _PartiesCard({required this.details});
  final TransactionDetails details;

  @override
  Widget build(BuildContext context) {
    final isOwner = details.viewerRole == TransactionViewerRole.owner;
    final ownerRole = switch (details.transaction.type) {
      OfferType.borrow => AppLocalizations.of(context)!.transactionLender,
      OfferType.sell => AppLocalizations.of(context)!.transactionSeller,
      OfferType.donate => AppLocalizations.of(context)!.transactionDonor,
    };
    final receiverRole = switch (details.transaction.type) {
      OfferType.borrow => AppLocalizations.of(context)!.transactionBorrower,
      OfferType.sell => AppLocalizations.of(context)!.transactionBuyer,
      OfferType.donate => AppLocalizations.of(context)!.transactionReceiver,
    };
    return _Section(
      title: AppLocalizations.of(context)!.transactionParties,
      children: [
        _InfoRow(
          ownerRole,
          '${details.ownerDisplayName}${isOwner ? AppLocalizations.of(context)!.commonYouSuffix : ''}',
        ),
        _InfoRow(
          receiverRole,
          '${details.receiverDisplayName}${isOwner ? '' : AppLocalizations.of(context)!.commonYouSuffix}',
        ),
      ],
    );
  }
}

class _BorrowCard extends StatelessWidget {
  const _BorrowCard({required this.details, required this.nowUtc});
  final TransactionDetails details;
  final DateTime nowUtc;

  @override
  Widget build(BuildContext context) {
    final record = details.borrowing;
    final days = details.transaction.agreedBorrowDays;
    return _Section(
      title: AppLocalizations.of(context)!.transactionBorrowInfo,
      children: [
        _InfoRow(
          AppLocalizations.of(context)!.transactionBorrowDays,
          days == null
              ? '—'
              : AppLocalizations.of(context)!
                    .commonDaysValue((days).toString()),
        ),
        if (record?.startedAt == null)
          Text(AppLocalizations.of(context)!.transactionBorrowStartHint)
        else ...[
          _InfoRow(
            AppLocalizations.of(context)!.transactionStarted,
            formatServerTimeVn(record!.startedAt!),
          ),
          _InfoRow(
            AppLocalizations.of(context)!.transactionDueDate,
            AppLocalizations.of(context)!.transactionDueEndOfDay(
              (formatVnDate(record.dueDateVn)).toString(),
              (isOverdue(details, nowUtc)
                      ? AppLocalizations.of(context)!.transactionOverdueSuffix
                      : '')
                  .toString(),
            ),
          ),
        ],
        if (record?.returnToCourierAt != null)
          _InfoRow(
            AppLocalizations.of(context)!.transactionReturnedToCourier,
            formatServerTimeVn(record!.returnToCourierAt!),
          ),
        if (record?.reHandoverDueDateVn != null)
          _InfoRow(
            AppLocalizations.of(context)!.transactionRehandoverDue,
            formatVnDate(record!.reHandoverDueDateVn),
          ),
      ],
    );
  }
}

class _SellPaymentCard extends StatelessWidget {
  const _SellPaymentCard({required this.details});
  final TransactionDetails details;

  @override
  Widget build(BuildContext context) {
    final price = details.transaction.agreedPriceVnd;
    final payment = details.payment;
    final String paymentState;
    if (payment?.sellerConfirmedAt != null) {
      paymentState = AppLocalizations.of(context)!
          .transactionPaymentConfirmedAt(
            (formatServerTimeVn(payment!.sellerConfirmedAt!)).toString(),
          );
    } else if (payment?.buyerReportedAt != null) {
      // B báo chuyển khoản KHÔNG tương đương A xác nhận đã nhận tiền.
      paymentState = AppLocalizations.of(context)!.transactionPaymentReportedAt(
        (formatServerTimeVn(payment!.buyerReportedAt!)).toString(),
      );
    } else {
      paymentState = AppLocalizations.of(context)!
          .transactionPaymentNotReported;
    }
    final locked = !(payment?.isSellerConfirmed ?? false);

    return _Section(
      title: AppLocalizations.of(context)!.transactionPaymentOutsideApp,
      children: [
        _InfoRow(
          AppLocalizations.of(context)!.transactionAgreedPrice,
          price == null
              ? '—'
              : formatVnd(price, l10n: AppLocalizations.of(context)!),
        ),
        _InfoRow(
          AppLocalizations.of(context)!.transactionPaymentStatus,
          paymentState,
        ),
        if (hasPendingCancellation(details) &&
            refundStatusVi(details, l10n: AppLocalizations.of(context)!) !=
                null)
          _InfoRow(
            AppLocalizations.of(context)!.transactionRefund,
            refundStatusVi(details, l10n: AppLocalizations.of(context)!)!,
          ),
        if (locked)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                const Icon(Icons.lock_outline, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.transactionPaymentLocked,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        Text(
          AppLocalizations.of(context)!.transactionPaymentDisclaimer,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _TimelineSection extends ConsumerWidget {
  const _TimelineSection({required this.transactionId});
  final String transactionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeline = ref.watch(transactionTimelineProvider(transactionId));
    return _Section(
      title: AppLocalizations.of(context)!.transactionHistory,
      children: [
        StudyAsyncView<List<TransactionEventItem>>(
          value: timeline,
          isEmpty: (events) => events.isEmpty,
          emptyMessage: AppLocalizations.of(context)!.commonNoEvents,
          onRetry: () =>
              ref.invalidate(transactionTimelineProvider(transactionId)),
          builder: (events) => events.isEmpty
              ? const StudyEmpty()
              : TransactionTimeline(events: events),
        ),
      ],
    );
  }
}
