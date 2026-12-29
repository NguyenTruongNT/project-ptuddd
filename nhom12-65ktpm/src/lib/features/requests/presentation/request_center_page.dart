import '../../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../core/contracts/command_result.dart';
import '../../../core/contracts/domain_enums.dart';
import '../../../core/contracts/models/exchange_request.dart';
import '../../../core/contracts/models/transaction.dart';
import '../../../core/errors/app_error.dart';
import '../../../design_system/widgets/feature_scaffold.dart';
import '../../listings/providers/listing_providers.dart';
import '../../transactions/domain/idempotency_key.dart';
import '../domain/request_labels.dart';
import '../domain/request_view.dart';
import '../providers/request_providers.dart';

/// SCR-12: Trung tâm yêu cầu — yêu cầu nhận được (chủ tài liệu) và đã gửi.
///
/// Nút thao tác chỉ hiện theo `allowedActions` do server trả về.
/// Kết quả chỉ báo thành công sau ACK; sau mỗi lệnh luôn tải lại từ server.
class RequestCenterPage extends ConsumerStatefulWidget {
  const RequestCenterPage({super.key});

  @override
  ConsumerState<RequestCenterPage> createState() => _RequestCenterPageState();
}

class _RequestCenterPageState extends ConsumerState<RequestCenterPage> {
  // Key theo từng ý định (lệnh + request + nội dung); giữ khi timeout để retry an toàn.
  final Map<String, String> _pendingKeys = {};
  final Set<String> _busyIds = {};

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<CommandResult<T>?> _run<T>({
    required String requestId,
    required String intent,
    required Future<CommandResult<T>> Function(
      RequestCenterRepository repository,
      String key,
    )
    call,
  }) async {
    if (_busyIds.contains(requestId)) return null;
    final repository = _readRepository();
    if (repository == null) return null;
    final key = _pendingKeys.putIfAbsent(intent, newIdempotencyKey);
    setState(() => _busyIds.add(requestId));
    CommandResult<T> result;
    try {
      result = await call(repository, key);
    } catch (_) {
      result = CommandError(DomainErrorCode.timeoutUnknown, '');
    }
    if (!mounted) return null;
    setState(() => _busyIds.remove(requestId));

    if (result case CommandError(:final code, :final safeMessage)) {
      final retryable =
          code == DomainErrorCode.timeoutUnknown ||
          code == DomainErrorCode.networkUnavailable;
      if (!retryable) _pendingKeys.remove(intent);
      _showMessage(
        requestErrorMessage(
          code,
          safeMessage,
          l10n: AppLocalizations.of(context)!,
        ),
      );
    } else {
      _pendingKeys.remove(intent);
    }
    refreshRequests(ref);
    return result;
  }

  RequestCenterRepository? _readRepository() {
    try {
      return ref.read(requestRepositoryProvider);
    } catch (error) {
      // Riverpod có thể bọc lỗi provider; luôn hiển thị thông báo an toàn.
      _showMessage(
        error is AppError
            ? domainErrorMessage(
                error.code,
                error.safeMessage,
                AppLocalizations.of(context)!,
              )
            : AppLocalizations.of(context)!.requestBackendRequired,
      );
      return null;
    }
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

  Future<void> _approve(RequestView view) async {
    final days = view.requestedBorrowDays;
    final ok = await _confirm(
      title: AppLocalizations.of(context)!.requestAcceptTitle,
      message: AppLocalizations.of(context)!.requestAcceptHint(
        (requestOfferLabel(
          view.offerType,
          l10n: AppLocalizations.of(context)!,
        ).toLowerCase()).toString(),
        (view.requesterDisplayName).toString(),
        (days == null
                ? ''
                : AppLocalizations.of(context)!
                      .requestForDays((days).toString()))
            .toString(),
      ),
      confirmLabel: AppLocalizations.of(context)!.requestApprove,
    );
    if (!ok || !mounted) return;
    final result = await _run<StudyTransaction>(
      requestId: view.id,
      intent: 'approve:${view.id}',
      call: (repo, key) => repo.approveRequest(view.id, idempotencyKey: key),
    );
    if (!mounted || result is! CommandOk<StudyTransaction>) return;
    ref.invalidate(listingDetailsProvider(view.listingId));
    _showMessage(AppLocalizations.of(context)!.requestAcceptedMessage);
    context.push(AppRoutes.transactionDetails(result.data.id));
  }

  Future<void> _reject(RequestView view) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _RejectReasonDialog(),
    );
    if (reason == null || !mounted) return;
    final result = await _run<ExchangeRequest>(
      requestId: view.id,
      intent: 'reject:${view.id}:$reason',
      call: (repo, key) =>
          repo.rejectRequest(view.id, reason, idempotencyKey: key),
    );
    if (!mounted || result is! CommandOk) return;
    ref.invalidate(listingDetailsProvider(view.listingId));
    _showMessage(AppLocalizations.of(context)!.requestRejectedMessage);
  }

  Future<void> _cancel(RequestView view) async {
    final ok = await _confirm(
      title: AppLocalizations.of(context)!.requestWithdrawTitle,
      message: AppLocalizations.of(context)!.requestWithdrawHint,
      confirmLabel: AppLocalizations.of(context)!.requestWithdraw,
    );
    if (!ok || !mounted) return;
    final result = await _run<ExchangeRequest>(
      requestId: view.id,
      intent: 'cancel:${view.id}',
      call: (repo, key) =>
          repo.cancelPendingRequest(view.id, idempotencyKey: key),
    );
    if (!mounted || result is! CommandOk) return;
    ref.invalidate(listingDetailsProvider(view.listingId));
    _showMessage(AppLocalizations.of(context)!.requestWithdrawnMessage);
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(myRequestViewsProvider);
    return FeatureScaffold(
      title: AppLocalizations.of(context)!.requestCenterTitle,
      fallbackLocation: AppRoutes.explore,
      actions: [
        IconButton(
          tooltip: AppLocalizations.of(context)!.commonRefresh,
          onPressed: () => refreshRequests(ref),
          icon: const Icon(Icons.refresh),
        ),
      ],
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorView(
          message: error is AppError
              ? domainErrorMessage(
                  error.code,
                  error.safeMessage,
                  AppLocalizations.of(context)!,
                )
              : AppLocalizations.of(context)!.requestListLoadError,
          onRetry: () => refreshRequests(ref),
        ),
        data: (views) {
          final incoming = views.where((v) => v.isIncoming).toList();
          final sent = views.where((v) => !v.isIncoming).toList();
          final pendingIncoming = incoming
              .where((v) => v.status == ExchangeRequestStatus.pending)
              .length;
          return DefaultTabController(
            length: 2,
            child: Column(
              children: [
                TabBar(
                  tabs: [
                    Tab(
                      key: const ValueKey('request-tab-incoming'),
                      text: pendingIncoming == 0
                          ? AppLocalizations.of(context)!.requestIncoming
                          : AppLocalizations.of(context)!.requestIncomingCount(
                              (pendingIncoming).toString(),
                            ),
                    ),
                    Tab(
                      key: ValueKey('request-tab-sent'),
                      text: AppLocalizations.of(context)!.requestOutgoing,
                    ),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildList(
                        incoming,
                        emptyMessage: AppLocalizations.of(context)!
                            .requestEmptyIncoming,
                      ),
                      _buildList(
                        sent,
                        emptyMessage: AppLocalizations.of(context)!
                            .requestEmptyOutgoing,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildList(List<RequestView> views, {required String emptyMessage}) {
    return RefreshIndicator(
      onRefresh: () async {
        refreshRequests(ref);
        await ref.read(myRequestViewsProvider.future);
      },
      child: views.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(32),
              children: [Text(emptyMessage, textAlign: TextAlign.center)],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: views.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final view = views[index];
                return _RequestCard(
                  view: view,
                  busy: _busyIds.contains(view.id),
                  onApprove: () => _approve(view),
                  onReject: () => _reject(view),
                  onCancel: () => _cancel(view),
                );
              },
            ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.view,
    required this.busy,
    required this.onApprove,
    required this.onReject,
    required this.onCancel,
  });

  final RequestView view;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final (Color chipBg, Color chipFg) = switch (view.status) {
      ExchangeRequestStatus.pending => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      ExchangeRequestStatus.accepted => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      ExchangeRequestStatus.rejected => (
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
      ExchangeRequestStatus.cancelled => (
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
    };
    final days = view.requestedBorrowDays;

    return Card(
      key: ValueKey('request-card-${view.id}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    view.materialTitle,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: chipBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    requestStatusLabel(
                      view.status,
                      l10n: AppLocalizations.of(context)!,
                    ),
                    style: textTheme.labelMedium?.copyWith(color: chipFg),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${requestOfferLabel(view.offerType, l10n: AppLocalizations.of(context)!)}'
              '${days == null ? '' : AppLocalizations.of(context)!.requestDaysSuffix((days).toString())}'
              ' · ${view.materialSubject}',
            ),
            const SizedBox(height: 4),
            Text(
              view.isIncoming
                  ? AppLocalizations.of(context)!.requestSenderValue(
                      (view.requesterDisplayName).toString(),
                    )
                  : AppLocalizations.of(context)!
                        .requestOwnerValue((view.ownerDisplayName).toString()),
            ),
            Text(
              AppLocalizations.of(context)!
                  .requestSentAt((formatVnDateTime(view.createdAt)).toString()),
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (view.status == ExchangeRequestStatus.rejected &&
                view.rejectReason != null) ...[
              const SizedBox(height: 6),
              Text(
                AppLocalizations.of(context)!
                    .commonReasonValue((view.rejectReason).toString()),
                style: TextStyle(color: scheme.error),
              ),
            ],
            if (view.status == ExchangeRequestStatus.accepted) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => context.go(AppRoutes.transactions),
                icon: const Icon(Icons.receipt_long_outlined),
                label: Text(
                  AppLocalizations.of(context)!.requestViewTransaction,
                ),
              ),
            ],
            if (view.allowedActions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (view.can(RequestAction.approve))
                    FilledButton(
                      key: ValueKey('request-approve-${view.id}'),
                      onPressed: busy ? null : onApprove,
                      child: Text(AppLocalizations.of(context)!.requestApprove),
                    ),
                  if (view.can(RequestAction.reject))
                    OutlinedButton(
                      key: ValueKey('request-reject-${view.id}'),
                      onPressed: busy ? null : onReject,
                      child: Text(
                        AppLocalizations.of(context)!.commonRejectAction,
                      ),
                    ),
                  if (view.can(RequestAction.cancel))
                    OutlinedButton(
                      key: ValueKey('request-cancel-${view.id}'),
                      onPressed: busy ? null : onCancel,
                      child: Text(
                        AppLocalizations.of(context)!.requestWithdraw,
                      ),
                    ),
                  if (busy)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RejectReasonDialog extends StatefulWidget {
  const _RejectReasonDialog();

  @override
  State<_RejectReasonDialog> createState() => _RejectReasonDialogState();
}

class _RejectReasonDialogState extends State<_RejectReasonDialog> {
  final _controller = TextEditingController();
  String Function(AppLocalizations)? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final reason = _controller.text.trim();
    if (reason.isEmpty) {
      setState(() => _error = (t) => t.requestRejectionReasonRequired);
      return;
    }
    Navigator.of(context).pop(reason);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppLocalizations.of(context)!.requestRejectTitle),
      content: TextField(
        key: const ValueKey('request-reject-reason'),
        controller: _controller,
        maxLength: 500,
        maxLines: 3,
        autofocus: true,
        decoration: InputDecoration(
          labelText: AppLocalizations.of(context)!.requestRejectionReasonLabel,
          errorText: _error?.call(AppLocalizations.of(context)!),
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppLocalizations.of(context)!.commonLater),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(AppLocalizations.of(context)!.commonRejectAction),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context)!.commonRetryAction),
            ),
          ],
        ),
      ),
    );
  }
}
