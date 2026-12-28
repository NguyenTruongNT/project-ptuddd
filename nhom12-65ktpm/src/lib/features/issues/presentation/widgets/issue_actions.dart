import '../../../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/contracts/command_result.dart';
import '../../../../core/contracts/models/issue.dart';
import '../../../../core/errors/app_error.dart';
import '../../../transactions/domain/idempotency_key.dart';
import '../../providers/issue_providers.dart';

typedef _Command = Future<CommandResult<IssueDetails>> Function(String key);

// Khu vực thao tác của SCR-23. Nút chỉ hiện theo allowedActions (gợi ý server);
// kết quả chỉ được hiển thị sau ACK, rồi tải lại snapshot từ server.
// Không có nút "đóng sự cố": chỉ khi các bên cùng xác nhận server mới RESOLVED.
class IssueActionsCard extends ConsumerStatefulWidget {
  const IssueActionsCard({super.key, required this.details});
  final IssueDetails details;

  @override
  ConsumerState<IssueActionsCard> createState() => _IssueActionsCardState();
}

class _IssueActionsCardState extends ConsumerState<IssueActionsCard> {
  // Key của từng thao tác đang chờ; giữ lại khi timeout/mất mạng để retry an toàn.
  // Khóa gồm cả nội dung để đổi nội dung thì dùng key mới.
  final Map<String, String> _pendingKeys = {};
  bool _busy = false;

  IssueDetails get _details => widget.details;

  Future<void> _execute(
    String operation,
    _Command call, {
    required String Function() successMessage,
  }) async {
    if (_busy) return;
    final key = _pendingKeys.putIfAbsent(operation, newIdempotencyKey);
    setState(() => _busy = true);
    CommandResult<IssueDetails> result;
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
        _pendingKeys.remove(operation);
        message = successMessage();
      case CommandError(:final code, :final safeMessage):
        final retryable =
            code == DomainErrorCode.timeoutUnknown ||
            code == DomainErrorCode.networkUnavailable;
        if (!retryable) _pendingKeys.remove(operation);
        message = domainErrorMessage(
          code,
          safeMessage,
          AppLocalizations.of(context)!,
        );
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    refreshIssue(
      ref,
      issueId: _details.id,
      transactionId: _details.issue.transactionId,
    );
  }

  Future<void> _propose() async {
    final summary = await showDialog<String>(
      context: context,
      builder: (context) => const _ProposalDialog(),
    );
    if (summary == null) return;
    final repo = ref.read(issueRepositoryProvider);
    await _execute(
      'propose|$summary',
      (key) =>
          repo.proposeResolution(_details.id, summary, idempotencyKey: key),
      successMessage: () => AppLocalizations.of(context)!.issueProposalSent,
    );
  }

  Future<void> _confirm(IssueResolutionProposal proposal) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true, // Phương án có thể dài; tránh tràn trên màn nhỏ.
        title: Text(AppLocalizations.of(context)!.issueConfirmResolutionTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!
                  .issueResolutionVersion((proposal.revision).toString()),
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 4),
            Text(proposal.summary),
            const SizedBox(height: 12),
            Text(AppLocalizations.of(context)!.issueConfirmationDisclaimer),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppLocalizations.of(context)!.commonLater),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(AppLocalizations.of(context)!.commonIAgree),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final repo = ref.read(issueRepositoryProvider);
    // Gắn đúng revision đang hiển thị; phương án đổi giữa chừng sẽ bị server từ chối.
    await _execute(
      'confirm|${proposal.revision}',
      (key) => repo.confirmResolution(
        _details.id,
        proposal.revision,
        idempotencyKey: key,
      ),
      successMessage: () => AppLocalizations.of(context)!.issueConsentRecorded,
    );
  }

  @override
  Widget build(BuildContext context) {
    final details = _details;
    final proposal = details.proposal;
    final canPropose = details.can(IssueAction.proposeResolution);
    final canConfirm =
        proposal != null && details.can(IssueAction.confirmResolution);
    if (!canPropose && !canConfirm) return const SizedBox.shrink();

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
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (canConfirm)
                  FilledButton.icon(
                    onPressed: _busy ? null : () => _confirm(proposal),
                    icon: const Icon(Icons.check),
                    label: Text(
                      AppLocalizations.of(context)!.issueConfirmResolution,
                    ),
                  ),
                if (canPropose)
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _propose,
                    icon: const Icon(Icons.edit_note),
                    label: Text(
                      proposal == null
                          ? AppLocalizations.of(context)!.issueProposeResolution
                          : AppLocalizations.of(context)!
                                .issueProposeAlternative,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProposalDialog extends StatefulWidget {
  const _ProposalDialog();

  @override
  State<_ProposalDialog> createState() => _ProposalDialogState();
}

class _ProposalDialogState extends State<_ProposalDialog> {
  static const _maxLength = 1000;
  final _controller = TextEditingController();
  String Function(AppLocalizations)? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final summary = _controller.text.trim();
    if (summary.isEmpty) {
      setState(() => _error = (t) => t.issueResolutionRequired);
      return;
    }
    Navigator.of(context).pop(summary);
  }

  @override
  Widget build(BuildContext context) {
    // scrollable: nội dung cuộn được và co theo bàn phím (viewInsets) để không
    // tràn trên màn nhỏ như 360×640 khi bàn phím mở.
    return AlertDialog(
      scrollable: true,
      title: Text(AppLocalizations.of(context)!.issueProposeResolutionTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context)!.issueReplaceResolutionHint),
          const SizedBox(height: 12),
          TextField(
            key: const Key('resolution-summary'),
            controller: _controller,
            maxLength: _maxLength,
            maxLines: 4,
            autofocus: true,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.issueResolutionField,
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
          child: Text(AppLocalizations.of(context)!.issueSendProposal),
        ),
      ],
    );
  }
}
