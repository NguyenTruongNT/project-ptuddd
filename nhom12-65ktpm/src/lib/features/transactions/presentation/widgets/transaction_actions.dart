import '../../../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/auth/auth_session_providers.dart';
import '../../../../core/contracts/command_result.dart';
import '../../../../core/contracts/domain_enums.dart';
import '../../../../core/contracts/models/transaction.dart';
import '../../../../core/errors/app_error.dart';
import '../../../borrow/presentation/request_return_button.dart';
import '../../domain/idempotency_key.dart';
import '../../domain/transaction_labels.dart';
import '../../providers/transaction_providers.dart';

typedef _Command = Future<CommandResult<TransactionDetails>> Function(
  String key,
);

// Khu vực thao tác của SCR-14. Nút chỉ hiện theo allowedActions (gợi ý server);
// kết quả chỉ được hiển thị sau ACK, rồi tải lại snapshot từ server.
class TransactionActionsCard extends ConsumerStatefulWidget {
  const TransactionActionsCard({super.key, required this.details});
  final TransactionDetails details;

  @override
  ConsumerState<TransactionActionsCard> createState() =>
      _TransactionActionsCardState();
}

class _TransactionActionsCardState
    extends ConsumerState<TransactionActionsCard> {
  // Key của từng thao tác đang chờ; giữ lại khi timeout/mất mạng để retry an toàn.
  final Map<String, String> _pendingKeys = {};
  bool _busy = false;

  TransactionDetails get _details => widget.details;

  Future<void> _execute(
    String command,
    _Command call, {
    required String Function() successMessage,
  }) async {
    if (_busy) return;
    final key = _pendingKeys.putIfAbsent(command, newIdempotencyKey);
    setState(() => _busy = true);
    CommandResult<TransactionDetails> result;
    try {
      result = await call(key);
    } catch (_) {
      // Không biết server đã ghi hay chưa: không báo thành công.
      result = CommandError(DomainErrorCode.timeoutUnknown, '');
    }
    if (!mounted) return;
    setState(() => _busy = false);

    final String message;
    switch (result) {
      case CommandOk():
        _pendingKeys.remove(command);
        message = successMessage();
      case CommandError(:final code, :final safeMessage):
        final retryable =
            code == DomainErrorCode.timeoutUnknown ||
            code == DomainErrorCode.networkUnavailable;
        if (!retryable) _pendingKeys.remove(command);
        message = domainErrorMessage(
          code,
          safeMessage,
          AppLocalizations.of(context)!,
        );
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    refreshTransaction(ref, _details.id);
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppLocalizations.of(context)!.commonLater),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  String get _price {
    final price = _details.transaction.agreedPriceVnd;
    return price == null
        ? AppLocalizations.of(context)!.transactionAgreedAmount
        : formatVnd(price, l10n: AppLocalizations.of(context)!);
  }

  Future<void> _reportTransfer() async {
    final ok = await _confirm(
      title: AppLocalizations.of(context)!.transactionReportTransferTitle,
      message: AppLocalizations.of(context)!
          .transactionReportTransferHint((_price).toString()),
      confirmLabel: AppLocalizations.of(context)!.transactionTransferred,
    );
    if (!ok || !mounted) return;
    final repo = ref.read(sellerPaymentRepositoryProvider);
    await _execute(
      'report_buyer_transfer',
      (key) => repo.reportBuyerTransfer(_details.id, idempotencyKey: key),
      successMessage: () =>
          AppLocalizations.of(context)!.transactionTransferReported,
    );
  }

  Future<void> _confirmPayment() async {
    final ok = await _confirm(
      title: AppLocalizations.of(context)!.transactionConfirmPaymentTitle,
      message: AppLocalizations.of(context)!
          .transactionConfirmPaymentHint((_price).toString()),
      confirmLabel: AppLocalizations.of(context)!.transactionReceivedFullAmount,
    );
    if (!ok || !mounted) return;
    final repo = ref.read(sellerPaymentRepositoryProvider);
    await _execute(
      'confirm_seller_payment',
      (key) => repo.confirmSellerPayment(_details.id, idempotencyKey: key),
      successMessage: () =>
          AppLocalizations.of(context)!.transactionPaymentRecorded,
    );
  }

  Future<void> _reportRefund() async {
    final ok = await _confirm(
      title: AppLocalizations.of(context)!.transactionReportRefundTitle,
      message: AppLocalizations.of(context)!
          .transactionReportRefundHint((_price).toString()),
      confirmLabel: AppLocalizations.of(context)!.transactionRefunded,
    );
    if (!ok || !mounted) return;
    final repo = ref.read(sellerPaymentRepositoryProvider);
    await _execute(
      'report_seller_refund',
      (key) => repo.reportSellerRefund(_details.id, idempotencyKey: key),
      successMessage: () =>
          AppLocalizations.of(context)!.transactionRefundReported,
    );
  }

  Future<void> _confirmRefund() async {
    final ok = await _confirm(
      title: AppLocalizations.of(context)!.transactionConfirmRefundTitle,
      message: AppLocalizations.of(context)!
          .transactionConfirmRefundHint((_price).toString()),
      confirmLabel: AppLocalizations.of(context)!.transactionRefundReceived,
    );
    if (!ok || !mounted) return;
    final repo = ref.read(sellerPaymentRepositoryProvider);
    await _execute(
      'confirm_refund_received',
      (key) => repo.confirmRefundReceived(_details.id, idempotencyKey: key),
      successMessage: () =>
          AppLocalizations.of(context)!.transactionRefundRecorded,
    );
  }

  Future<void> _proposeCancellation() async {
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => _CancellationReasonDialog(details: _details),
    );
    if (reason == null) return;
    final repo = ref.read(transactionCancellationRepositoryProvider);
    // Mỗi lần gửi lý do là một ý định mới -> key mới nếu lần trước đã xong.
    await _execute(
      'propose_transaction_cancellation',
      (key) =>
          repo.proposeCancellation(_details.id, reason, idempotencyKey: key),
      successMessage: () =>
          AppLocalizations.of(context)!.transactionCancellationSent,
    );
  }

  Future<void> _withdrawCancellation() async {
    final repo = ref.read(transactionCancellationRepositoryProvider);
    await _execute(
      'withdraw_transaction_cancellation',
      (key) => repo.withdrawCancellation(_details.id, idempotencyKey: key),
      successMessage: () =>
          AppLocalizations.of(context)!.transactionCancellationWithdrawn,
    );
  }

  Future<void> _declineCancellation() async {
    final repo = ref.read(transactionCancellationRepositoryProvider);
    await _execute(
      'decline_transaction_cancellation',
      (key) => repo.declineCancellation(_details.id, idempotencyKey: key),
      successMessage: () =>
          AppLocalizations.of(context)!.transactionCancellationDeclined,
    );
  }

  Future<void> _acceptCancellation() async {
    final ok = await _confirm(
      title: AppLocalizations.of(context)!.transactionAcceptCancellationTitle,
      message: AppLocalizations.of(context)!.transactionAcceptCancellationHint,
      confirmLabel: AppLocalizations.of(context)!.transactionAgreeCancellation,
    );
    if (!ok || !mounted) return;
    final repo = ref.read(transactionCancellationRepositoryProvider);
    await _execute(
      'accept_transaction_cancellation',
      (key) => repo.acceptCancellation(_details.id, idempotencyKey: key),
      successMessage: () =>
          AppLocalizations.of(context)!.transactionCancelledMessage,
    );
  }

  @override
  Widget build(BuildContext context) {
    final details = _details;
    final id = Uri.encodeComponent(details.id);
    VoidCallback? guard(Future<void> Function() action) =>
        _busy ? null : () => action();

    final primary = <Widget>[
      if (details.can(TransactionAction.confirmSellerPayment))
        FilledButton.icon(
          onPressed: guard(_confirmPayment),
          icon: const Icon(Icons.price_check),
          label: Text(AppLocalizations.of(context)!.transactionConfirmPayment),
        ),
      if (details.can(TransactionAction.reportBuyerTransfer))
        FilledButton.icon(
          onPressed: guard(_reportTransfer),
          icon: const Icon(Icons.send_to_mobile_outlined),
          label: Text(
            AppLocalizations.of(context)!.transactionTransferredAction,
          ),
        ),
      if (details.can(TransactionAction.reportSellerRefund))
        FilledButton.icon(
          onPressed: guard(_reportRefund),
          icon: const Icon(Icons.undo),
          label: Text(AppLocalizations.of(context)!.transactionRefunded),
        ),
      if (details.can(TransactionAction.confirmRefundReceived))
        FilledButton.icon(
          onPressed: guard(_confirmRefund),
          icon: const Icon(Icons.price_check),
          label: Text(
            AppLocalizations.of(context)!.transactionRefundReceivedAction,
          ),
        ),
      // Nghiệp vụ mượn/trả của Khanh: B đang mượn gửi ý định trả.
      if (details.can(TransactionAction.requestReturn))
        RequestReturnButton(transactionId: details.id),
      if (details.can(TransactionAction.startHandover))
        FilledButton.icon(
          onPressed: _busy
              ? null
              : () async {
                  final actor = ref.read(sessionBoundaryProvider);
                  await context.push(
                    '${AppRoutes.createDelivery}?transactionId=$id',
                  );
                  // Tải lại sau khi chọn điểm/giao nhận; không dùng snapshot của phiên cũ.
                  if (mounted && actor == ref.read(sessionBoundaryProvider)) {
                    refreshTransaction(ref, details.id);
                  }
                },
          icon: const Icon(Icons.local_shipping_outlined),
          label: Text(AppLocalizations.of(context)!.deliveryChooseMethod),
        ),
    ];
    final secondary = <Widget>[
      if (details.can(TransactionAction.respondCancellation)) ...[
        FilledButton.tonal(
          onPressed: guard(_acceptCancellation),
          child: Text(
            AppLocalizations.of(context)!.transactionAgreeCancellation,
          ),
        ),
        OutlinedButton(
          onPressed: guard(_declineCancellation),
          child: Text(
            AppLocalizations.of(context)!.transactionDeclineCancellation,
          ),
        ),
      ],
      if (details.can(TransactionAction.withdrawCancellation))
        OutlinedButton(
          onPressed: guard(_withdrawCancellation),
          child: Text(
            AppLocalizations.of(context)!.transactionWithdrawCancellation,
          ),
        ),
      if (details.can(TransactionAction.reportIssue))
        OutlinedButton.icon(
          onPressed: _busy
              ? null
              : () =>
                    context.push('${AppRoutes.createIssue}?transactionId=$id'),
          icon: const Icon(Icons.report_outlined),
          label: Text(AppLocalizations.of(context)!.issueReport),
        ),
      if (details.can(TransactionAction.proposeCancellation))
        TextButton.icon(
          onPressed: guard(_proposeCancellation),
          icon: const Icon(Icons.block),
          label: Text(
            AppLocalizations.of(context)!.transactionProposeCancellationAction,
          ),
        ),
    ];
    if (primary.isEmpty && secondary.isEmpty) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  AppLocalizations.of(context)!.commonActions,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const Spacer(),
                if (_busy)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (primary.isNotEmpty)
              Wrap(spacing: 8, runSpacing: 8, children: primary),
            if (primary.isNotEmpty && secondary.isNotEmpty)
              const SizedBox(height: 8),
            if (secondary.isNotEmpty)
              Wrap(spacing: 8, runSpacing: 8, children: secondary),
          ],
        ),
      ),
    );
  }
}

class _CancellationReasonDialog extends StatefulWidget {
  const _CancellationReasonDialog({required this.details});
  final TransactionDetails details;

  @override
  State<_CancellationReasonDialog> createState() =>
      _CancellationReasonDialogState();
}

class _CancellationReasonDialogState extends State<_CancellationReasonDialog> {
  static const _maxLength = 500;
  final _controller = TextEditingController();
  String Function(AppLocalizations)? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? get _moneyWarning {
    final details = widget.details;
    final payment = details.payment;
    if (details.transaction.type != OfferType.sell || payment == null) {
      return null;
    }
    if (payment.isSellerConfirmed) {
      return AppLocalizations.of(context)!.transactionRefundRequiredHint;
    }
    if (payment.buyerReportedAt != null) {
      return AppLocalizations.of(context)!.transactionTransferBeforeCancelHint;
    }
    return null;
  }

  void _submit() {
    final reason = _controller.text.trim();
    if (reason.isEmpty) {
      setState(() => _error = (t) => t.transactionCancellationReasonRequired);
      return;
    }
    Navigator.of(context).pop(reason);
  }

  @override
  Widget build(BuildContext context) {
    final warning = _moneyWarning;
    return AlertDialog(
      title: Text(AppLocalizations.of(context)!.transactionProposeCancellation),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.transactionCancellationConsentHint,
          ),
          if (warning != null) ...[
            const SizedBox(height: 8),
            Text(
              warning,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            key: const Key('cancellation-reason'),
            controller: _controller,
            maxLength: _maxLength,
            maxLines: 3,
            autofocus: true,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.commonReason,
              errorText: _error?.call(AppLocalizations.of(context)!),
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppLocalizations.of(context)!.commonLater),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(
            AppLocalizations.of(context)!.transactionSendCancellation,
          ),
        ),
      ],
    );
  }
}
