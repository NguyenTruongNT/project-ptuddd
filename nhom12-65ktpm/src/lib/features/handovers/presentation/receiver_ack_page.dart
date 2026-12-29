import '../../../core/errors/app_error.dart';
import '../../../l10n/app_localizations.dart';
import 'handover_summary_card.dart';
import 'handover_meeting_panel.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../core/contracts/command_inputs.dart';
import '../../../core/contracts/command_result.dart';
import '../../../core/contracts/domain_enums.dart';
import '../../../core/contracts/models/handover.dart';
import '../../../core/providers/mock_query_providers.dart';
import '../../../design_system/widgets/feature_scaffold.dart';
import '../../../design_system/widgets/study_empty.dart';
import '../../../design_system/widgets/study_error.dart';
import '../../../design_system/widgets/study_loading.dart';
import '../domain/handover_labels.dart';
import '../providers/handover_providers.dart';

/// SCR-20 – Xác nhận nhận tài liệu (UI-14). Phụ trách: Vũ Hải Đăng.
/// Người nhận (Receiver) kiểm tra ảnh minh chứng của người giao,
/// bấm "Xác nhận đã nhận" hoặc "Từ chối / Báo sự cố".
class ReceiverAckPage extends ConsumerStatefulWidget {
  const ReceiverAckPage({super.key, required this.handoverId});

  final String handoverId;

  @override
  ConsumerState<ReceiverAckPage> createState() => _ReceiverAckPageState();
}

class _ReceiverAckPageState extends ConsumerState<ReceiverAckPage>
    with WidgetsBindingObserver {
  bool _isActionInProgress = false;
  String Function(AppLocalizations)? _errorMessage;
  DateTime? _scheduledRefreshForExpiry;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    final current = ref
        .read(handoverEvidenceSignedUrlsProvider(widget.handoverId))
        .asData
        ?.value;
    final now = ref.read(evidenceClockProvider)();
    if (current != null && !current.isDemoMode && current.isExpiredAt(now)) {
      _refreshSignedUrls();
    }
  }

  void _refreshSignedUrls() {
    _scheduledRefreshForExpiry = null;
    ref.invalidate(handoverEvidenceSignedUrlsProvider(widget.handoverId));
  }

  Widget _buildEvidenceErrorBox(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: _refreshSignedUrls,
            icon: const Icon(Icons.refresh, size: 18),
            label: Text(AppLocalizations.of(context)!.commonRetryAction),
          ),
        ],
      ),
    );
  }

  Future<void> _handleConfirmReceipt(Handover handover) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(ctx)!.handoverConfirmReceiptTitle),
        content: Text(AppLocalizations.of(ctx)!.handoverConfirmReceiptHint),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppLocalizations.of(ctx)!.commonCancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppLocalizations.of(ctx)!.handoverConfirmReceived),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isActionInProgress = true;
      _errorMessage = null;
    });

    final repo = ref.read(handoverRepositoryProvider);
    final idempotencyKey =
        'confirm-receipt-${widget.handoverId}-${DateTime.now().millisecondsSinceEpoch}';

    final result = await repo.confirmReceipt(
      widget.handoverId,
      idempotencyKey: idempotencyKey,
    );

    if (!mounted) return;
    setState(() => _isActionInProgress = false);

    switch (result) {
      case CommandOk():
        refreshHandover(ref, widget.handoverId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.handoverReceiptConfirmed,
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
        context.pop();
      case CommandError(:final code, :final safeMessage):
        setState(() {
          _errorMessage = (t) => domainErrorMessage(code, safeMessage, t);
        });
    }
  }

  Future<void> _handleRefuseReceipt(Handover handover) async {
    final reasonController = TextEditingController();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(ctx)!.handoverRejectTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(ctx)!.handoverRejectHint,
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(ctx)!.handoverRejectReason,
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppLocalizations.of(ctx)!.commonCancelAction),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              if (reasonController.text.trim().isEmpty) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppLocalizations.of(ctx)!.handoverRejectReasonRequired,
                    ),
                  ),
                );
                return;
              }
              Navigator.pop(ctx, true);
            },
            child: Text(AppLocalizations.of(ctx)!.handoverConfirmRejection),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isActionInProgress = true;
      _errorMessage = null;
    });

    final repo = ref.read(handoverRepositoryProvider);
    final idempotencyKey =
        'refuse-${widget.handoverId}-${DateTime.now().millisecondsSinceEpoch}';

    final result = await repo.refuseReceipt(
      RefuseHandoverInput(
        handoverId: widget.handoverId,
        reason: reasonController.text.trim(),
      ),
      idempotencyKey: idempotencyKey,
    );

    if (!mounted) return;
    setState(() => _isActionInProgress = false);

    switch (result) {
      case CommandOk():
        refreshHandover(ref, widget.handoverId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.handoverRejectedMessage,
            ),
            backgroundColor: Colors.orange.shade800,
            duration: const Duration(seconds: 3),
          ),
        );
        context.pushReplacement(AppRoutes.issues);
      case CommandError(:final code, :final safeMessage):
        setState(() {
          _errorMessage = (t) => domainErrorMessage(code, safeMessage, t);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentUserId = ref.watch(demoViewerIdProvider);
    final handoverAsync = ref.watch(handoverDetailsProvider(widget.handoverId));
    final signedUrlsAsync = ref.watch(
      handoverEvidenceSignedUrlsProvider(widget.handoverId),
    );
    final currentEvidence = signedUrlsAsync.asData?.value;
    final now = ref.watch(evidenceClockProvider)();
    if (currentEvidence != null &&
        !currentEvidence.isDemoMode &&
        currentEvidence.isExpiredAt(now) &&
        !signedUrlsAsync.isLoading &&
        _scheduledRefreshForExpiry != currentEvidence.expiresAt) {
      _scheduledRefreshForExpiry = currentEvidence.expiresAt;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _refreshSignedUrls();
      });
    }

    return FeatureScaffold(
      title: AppLocalizations.of(context)!.handoverConfirmReceiptTitle,
      fallbackLocation: AppRoutes.deliveries,
      body: handoverAsync.when(
        loading: () => const StudyLoading(),
        error: (err, stack) => StudyError(
          onRetry: () =>
              ref.invalidate(handoverDetailsProvider(widget.handoverId)),
        ),
        data: (handover) {
          if (handover == null) {
            return StudyEmpty(
              message: AppLocalizations.of(context)!.handoverNotFound,
            );
          }

          final isReceiver = handover.toUserId == currentUserId;
          final statusColor = handoverStatusColor(handover.status);
          final statusLabel = handoverStatusLabelVi(
            handover.status,
            l10n: AppLocalizations.of(context)!,
          );

          final hasEvidence = handover.evidencePhotoCount > 0;
          final canConfirm =
              handover.status == HandoverStatus.awaitingReceiverConfirmation;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HandoverMeetingPanel(handover: handover),
                // Thẻ thông tin chặng
                HandoverSummaryCard(
                  handover: handover,
                  viewer: currentUserId,
                  statusLabel: statusLabel,
                  statusColor: statusColor,
                ),
                const SizedBox(height: 16),

                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Text(
                      _errorMessage!(AppLocalizations.of(context)!),
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Ảnh minh chứng người giao đã nộp
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                AppLocalizations.of(context)!
                                    .handoverSenderEvidence,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Text(
                              hasEvidence
                                  ? AppLocalizations.of(
                                      context,
                                    )!.handoverEvidencePhotoCount(
                                      (handover.evidencePhotoCount).toString(),
                                    )
                                  : AppLocalizations.of(context)!
                                        .handoverNoPhotos,
                              style: TextStyle(
                                color: hasEvidence ? Colors.green : Colors.red,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (hasEvidence) ...[
                          signedUrlsAsync.when(
                            loading: () => const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Center(child: CircularProgressIndicator()),
                            ),
                            error: (_, _) => _buildEvidenceErrorBox(
                              AppLocalizations.of(context)!
                                  .handoverEvidenceStorageError,
                            ),
                            data: (evidence) {
                              if (evidence.isDemoMode) {
                                return Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (
                                      var i = 1;
                                      i <= handover.evidencePhotoCount;
                                      i++
                                    )
                                      Container(
                                        width: 90,
                                        height: 90,
                                        decoration: BoxDecoration(
                                          color: Colors.green.shade50,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: Colors.green.shade300,
                                          ),
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const Icon(
                                              Icons.verified,
                                              color: Colors.green,
                                              size: 32,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              AppLocalizations.of(context)!
                                                  .handoverEvidenceIndex(
                                                    (i).toString(),
                                                  ),
                                              style: const TextStyle(
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                );
                              }
                              if (evidence.urls.isEmpty) {
                                return _buildEvidenceErrorBox(
                                  AppLocalizations.of(context)!
                                      .handoverEvidenceLinkError,
                                );
                              }
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      for (final url in evidence.urls)
                                        GestureDetector(
                                          onTap: () => showDialog(
                                            context: context,
                                            builder: (ctx) => Dialog(
                                              child: InteractiveViewer(
                                                child: Image.network(
                                                  url,
                                                  fit: BoxFit.contain,
                                                  errorBuilder: (_, _, _) => Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          24,
                                                        ),
                                                    child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        const Icon(
                                                          Icons
                                                              .broken_image_outlined,
                                                          color: Colors.red,
                                                          size: 40,
                                                        ),
                                                        const SizedBox(
                                                          height: 8,
                                                        ),
                                                        Text(
                                                          AppLocalizations.of(
                                                            context,
                                                          )!.handoverEvidenceExpired,
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                        const SizedBox(
                                                          height: 12,
                                                        ),
                                                        TextButton.icon(
                                                          onPressed: () {
                                                            Navigator.pop(ctx);
                                                            _refreshSignedUrls();
                                                          },
                                                          icon: const Icon(
                                                            Icons.refresh,
                                                          ),
                                                          label: Text(
                                                            AppLocalizations.of(
                                                              context,
                                                            )!.commonRetryAction,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          child: Container(
                                            width: 96,
                                            height: 96,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: Colors.green.shade300,
                                              ),
                                            ),
                                            clipBehavior: Clip.antiAlias,
                                            child: Image.network(
                                              url,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) => InkWell(
                                                onTap: _refreshSignedUrls,
                                                child: Container(
                                                  color: Colors.red.shade50,
                                                  padding: const EdgeInsets.all(
                                                    6,
                                                  ),
                                                  child: Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Icon(
                                                        Icons
                                                            .broken_image_outlined,
                                                        color: Colors.red,
                                                        size: 24,
                                                      ),
                                                      SizedBox(height: 4),
                                                      Text(
                                                        AppLocalizations.of(
                                                          context,
                                                        )!.commonRetryAction,
                                                        style: TextStyle(
                                                          color: Colors.red,
                                                          fontSize: 11,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (evidence.hasPartialFailure) ...[
                                    const SizedBox(height: 10),
                                    _buildEvidenceErrorBox(
                                      AppLocalizations.of(context)!
                                          .handoverEvidenceFailedCount(
                                            (evidence.failedCount).toString(),
                                          ),
                                    ),
                                  ],
                                ],
                              );
                            },
                          ),
                        ] else ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.warning_amber, color: Colors.amber),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    AppLocalizations.of(context)!
                                        .handoverNoEvidenceWarning,
                                    style: TextStyle(fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Các nút hành động cho bên nhận
                if (isReceiver &&
                    handover.status != HandoverStatus.confirmed) ...[
                  // Nút 1: Xác nhận đã nhận
                  FilledButton.icon(
                    onPressed: (_isActionInProgress || !canConfirm)
                        ? null
                        : () => _handleConfirmReceipt(handover),
                    icon: _isActionInProgress
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(
                      AppLocalizations.of(context)!
                          .handoverConfirmMaterialReceived,
                    ),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: const Color(0xFF16A34A),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Nút 2: Từ chối / Báo sự cố
                  OutlinedButton.icon(
                    onPressed: _isActionInProgress
                        ? null
                        : () => _handleRefuseReceipt(handover),
                    icon: const Icon(
                      Icons.report_problem_outlined,
                      color: Colors.red,
                    ),
                    label: Text(
                      AppLocalizations.of(context)!.handoverRejectAction,
                      style: TextStyle(color: Colors.red),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ] else if (handover.status == HandoverStatus.confirmed) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.shade300),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle, color: Colors.green),
                        SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            AppLocalizations.of(context)!.handoverCompletedHint,
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
