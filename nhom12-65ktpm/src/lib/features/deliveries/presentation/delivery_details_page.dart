import '../../../l10n/app_localizations.dart';
import '../../../design_system/widgets/detail_section.dart';
import '../../../core/contracts/models/meeting.dart';
import '../../../core/meeting/meeting_widgets.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../core/contracts/command_result.dart';
import '../../../core/contracts/domain_enums.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/providers/mock_query_providers.dart';
import '../../../design_system/widgets/feature_scaffold.dart';
import '../../../design_system/widgets/study_empty.dart';
import '../../../design_system/widgets/study_error.dart';
import '../../../design_system/widgets/study_loading.dart';
import '../../handovers/providers/handover_providers.dart';
import '../domain/delivery_labels.dart';
import '../providers/delivery_providers.dart';

/// SCR-17 – Chi tiết nhiệm vụ giao hộ (UI-12). Phụ trách: Vũ Hải Đăng.
/// Hỗ trợ: duyệt 1 C nguyên tử, C ứng tuyển, rút đơn (MVP-D04),
/// báo giao thất bại tạo chặng hoàn trả (INV-08), chỉ đường và đánh giá 1-5 sao.
class DeliveryDetailsPage extends ConsumerStatefulWidget {
  const DeliveryDetailsPage({super.key, required this.taskId});

  final String taskId;

  @override
  ConsumerState<DeliveryDetailsPage> createState() =>
      _DeliveryDetailsPageState();
}

class _DeliveryDetailsPageState extends ConsumerState<DeliveryDetailsPage> {
  bool _isActionInProgress = false;
  int _selectedStars = 5;
  bool _hasRated = false;

  Future<void> _handleApply() async {
    setState(() => _isActionInProgress = true);
    final repo = ref.read(deliveryRepositoryProvider);
    final idempotencyKey =
        'apply-${widget.taskId}-${DateTime.now().millisecondsSinceEpoch}';

    final result = await repo.applyForTask(
      widget.taskId,
      idempotencyKey: idempotencyKey,
    );
    if (!mounted) return;
    setState(() => _isActionInProgress = false);

    switch (result) {
      case CommandOk():
        refreshDeliveries(ref, taskId: widget.taskId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.deliveryApplicationSent,
            ),
            backgroundColor: Colors.green,
          ),
        );
      case CommandError(:final code, :final safeMessage):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              domainErrorMessage(
                code,
                safeMessage,
                AppLocalizations.of(context)!,
              ),
            ),
            backgroundColor: Colors.red,
          ),
        );
    }
  }

  Future<void> _handleWithdraw() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(ctx)!.deliveryWithdrawTitle),
        content: Text(AppLocalizations.of(ctx)!.deliveryWithdrawHint),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppLocalizations.of(ctx)!.commonCloseAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppLocalizations.of(ctx)!.deliveryConfirmWithdraw),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _isActionInProgress = true);
    final repo = ref.read(deliveryRepositoryProvider);
    final result = await repo.withdrawApplication(
      widget.taskId,
      idempotencyKey:
          'withdraw-${widget.taskId}-${DateTime.now().millisecondsSinceEpoch}',
    );
    if (!mounted) return;
    setState(() => _isActionInProgress = false);

    switch (result) {
      case CommandOk():
        refreshDeliveries(ref, taskId: widget.taskId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.deliveryApplicationWithdrawn,
            ),
            backgroundColor: Colors.orange,
          ),
        );
      case CommandError(:final code, :final safeMessage):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              domainErrorMessage(
                code,
                safeMessage,
                AppLocalizations.of(context)!,
              ),
            ),
            backgroundColor: Colors.red,
          ),
        );
    }
  }

  Future<void> _handleFailDelivery() async {
    final reasonController = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(ctx)!.deliveryReportFailure),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(ctx)!.deliveryFailureHint,
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(ctx)!.deliveryFailureReason,
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppLocalizations.of(ctx)!.commonCloseAction),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              if (reasonController.text.trim().isEmpty) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppLocalizations.of(ctx)!.deliveryFailureReasonRequired,
                    ),
                  ),
                );
                return;
              }
              Navigator.pop(ctx, true);
            },
            child: Text(AppLocalizations.of(ctx)!.deliveryConfirmFailure),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _isActionInProgress = true);
    final repo = ref.read(deliveryRepositoryProvider);
    final result = await repo.failTask(
      widget.taskId,
      reasonController.text.trim(),
      idempotencyKey:
          'fail-${widget.taskId}-${DateTime.now().millisecondsSinceEpoch}',
    );
    if (!mounted) return;
    setState(() => _isActionInProgress = false);

    switch (result) {
      case CommandOk():
        refreshDeliveries(ref, taskId: widget.taskId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.deliveryFailureRecorded,
            ),
            backgroundColor: Colors.red,
          ),
        );
      case CommandError(:final code, :final safeMessage):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              domainErrorMessage(
                code,
                safeMessage,
                AppLocalizations.of(context)!,
              ),
            ),
            backgroundColor: Colors.red,
          ),
        );
    }
  }

  Future<void> _handleSelectCourier(String applicationId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(ctx)!.deliverySelectCourierTitle),
        content: Text(AppLocalizations.of(ctx)!.deliverySelectCourierHint),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppLocalizations.of(ctx)!.commonCancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppLocalizations.of(ctx)!.commonAgreeAction),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _isActionInProgress = true);
    final repo = ref.read(deliveryRepositoryProvider);
    final result = await repo.selectCourier(
      widget.taskId,
      applicationId,
      idempotencyKey: 'select-courier-${widget.taskId}-$applicationId',
    );
    if (!mounted) return;
    setState(() => _isActionInProgress = false);

    switch (result) {
      case CommandOk():
        refreshDeliveries(ref, taskId: widget.taskId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.deliveryCourierSelected,
            ),
            backgroundColor: Colors.green,
          ),
        );
      case CommandError(:final code, :final safeMessage):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              domainErrorMessage(
                code,
                safeMessage,
                AppLocalizations.of(context)!,
              ),
            ),
            backgroundColor: Colors.red,
          ),
        );
    }
  }

  Future<void> _openHandoverPrepare(String handoverId) async {
    await context.push(AppRoutes.prepareHandover(handoverId));
    if (mounted) {
      refreshDeliveries(ref, taskId: widget.taskId);
    }
  }

  Future<void> _openHandoverReceive(String handoverId) async {
    await context.push(AppRoutes.receiverAck(handoverId));
    if (mounted) {
      refreshDeliveries(ref, taskId: widget.taskId);
    }
  }

  Future<void> _handleStartHandoverLeg({
    required String transactionId,
    required String toUserId,
    String? existingHandoverId,
  }) async {
    if (existingHandoverId != null && existingHandoverId.isNotEmpty) {
      await _openHandoverPrepare(existingHandoverId);
      return;
    }

    setState(() => _isActionInProgress = true);
    final handoverRepo = ref.read(handoverRepositoryProvider);
    final result = await handoverRepo.createHandover(
      transactionId: transactionId,
      toUserId: toUserId,
      deliveryTaskId: widget.taskId,
      idempotencyKey:
          'leg-${widget.taskId}-$toUserId-${DateTime.now().millisecondsSinceEpoch}',
    );
    if (!mounted) return;
    setState(() => _isActionInProgress = false);

    switch (result) {
      case CommandOk(:final data):
        await _openHandoverPrepare(data.id);
      case CommandError(:final safeMessage, :final code):
        if (code == DomainErrorCode.conflict) {
          refreshDeliveries(ref, taskId: widget.taskId);
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              domainErrorMessage(
                code,
                safeMessage,
                AppLocalizations.of(context)!,
              ),
            ),
            backgroundColor: Colors.red,
          ),
        );
    }
  }

  Future<void> _handleRateCourier() async {
    setState(() => _isActionInProgress = true);
    final repo = ref.read(deliveryRepositoryProvider);
    final result = await repo.rateCourier(widget.taskId, _selectedStars);
    if (!mounted) return;
    setState(() => _isActionInProgress = false);

    switch (result) {
      case CommandOk():
        setState(() => _hasRated = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!
                  .deliveryRatingSent((_selectedStars).toString()),
            ),
          ),
        );
      case CommandError(:final code, :final safeMessage):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              domainErrorMessage(
                code,
                safeMessage,
                AppLocalizations.of(context)!,
              ),
            ),
            backgroundColor: Colors.red,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentUserId = ref.watch(demoViewerIdProvider);
    final bundleAsync = ref.watch(deliveryTaskBundleProvider(widget.taskId));

    return FeatureScaffold(
      title: AppLocalizations.of(context)!.deliveryDetailsTitle,
      fallbackLocation: AppRoutes.deliveries,
      body: bundleAsync.when(
        loading: () => const StudyLoading(),
        error: (err, stack) => StudyError(
          onRetry: () =>
              ref.invalidate(deliveryTaskBundleProvider(widget.taskId)),
        ),
        data: (bundle) {
          if (bundle == null) {
            return StudyEmpty(
              message: AppLocalizations.of(context)!.deliveryTaskNotFound,
            );
          }

          final task = bundle.task;
          // Người gửi thấy các ứng viên; người khác chỉ thấy đơn của mình.
          final apps = bundle.applications
              .where(
                (app) =>
                    task.senderId == currentUserId ||
                    app.applicantId == currentUserId,
              )
              .toList();

          final isSender = task.senderId == currentUserId;
          final isCourier = task.assignedCourierId == currentUserId;
          final isReceiver = task.finalReceiverId == currentUserId;
          final isParticipant = isSender || isCourier || isReceiver;

          final myApp = apps
              .where((a) => a.applicantId == currentUserId)
              .firstOrNull;
          final canWithdraw =
              myApp != null &&
              ((myApp.status == DeliveryApplicationStatus.pending &&
                      task.status == DeliveryTaskStatus.open) ||
                  (myApp.status == DeliveryApplicationStatus.accepted &&
                      task.status == DeliveryTaskStatus.assigned));

          final statusColor = deliveryStatusColor(task.status);
          final statusLabel = deliveryStatusLabelVi(
            task.status,
            l10n: AppLocalizations.of(context)!,
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (task.title?.isNotEmpty ?? false) ...[
                  Text(task.title!, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 16),
                ],
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.deliveryTaskStatus,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: .1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                statusLabel,
                                style: TextStyle(
                                  color: statusColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        _buildInfoRow(
                          AppLocalizations.of(context)!.deliverySenderLabel,
                          participantLabel(
                            task.senderId,
                            task.senderName,
                            currentUserId,
                            l10n: AppLocalizations.of(context)!,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildInfoRow(
                          AppLocalizations.of(context)!.deliveryReceiverLabel,
                          participantLabel(
                            task.finalReceiverId,
                            task.receiverName,
                            currentUserId,
                            l10n: AppLocalizations.of(context)!,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildInfoRow(
                          AppLocalizations.of(context)!.deliveryCourierLabel,
                          task.assignedCourierId == null
                              ? AppLocalizations.of(context)!.deliveryUnassigned
                              : participantLabel(
                                  task.assignedCourierId!,
                                  task.courierName,
                                  currentUserId,
                                  l10n: AppLocalizations.of(context)!,
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                MeetingDetailsCard(
                  title: AppLocalizations.of(context)!.deliveryMeetingRoute,
                  emptyMessage: isParticipant
                      ? AppLocalizations.of(context)!.deliveryNoMeetingHint
                      : AppLocalizations.of(context)!.deliveryMeetingRestricted,
                  meeting:
                      bundle.meeting ??
                      (bundle.pickupDescription == null ||
                              bundle.dropoffDescription == null
                          ? null
                          : MeetingDetails(
                              pickup: MeetingPoint(
                                description: bundle.pickupDescription!,
                              ),
                              dropoff: MeetingPoint(
                                description: bundle.dropoffDescription!,
                              ),
                            )),
                ),
                const SizedBox(height: 16),

                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!
                              .deliveryHandoverProgress,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildLegTile(
                          title: AppLocalizations.of(context)!
                              .deliveryPickupTitle,
                          subtitle:
                              task.status == DeliveryTaskStatus.open ||
                                  task.status == DeliveryTaskStatus.assigned
                              ? AppLocalizations.of(context)!
                                    .deliveryWaitingPickup
                              : {
                                  DeliveryTaskStatus.pickedUp,
                                  DeliveryTaskStatus
                                      .deliveryPendingConfirmation,
                                  DeliveryTaskStatus.completed,
                                }.contains(task.status)
                              ? AppLocalizations.of(context)!
                                    .deliveryPickedUpHint
                              : AppLocalizations.of(context)!
                                    .deliveryLegStopped,
                          isDone: {
                            DeliveryTaskStatus.pickedUp,
                            DeliveryTaskStatus.deliveryPendingConfirmation,
                            DeliveryTaskStatus.completed,
                          }.contains(task.status),
                          canPrepare:
                              isSender &&
                              task.status == DeliveryTaskStatus.assigned &&
                              task.assignedCourierId != null,
                          onPrepare: () => _handleStartHandoverLeg(
                            transactionId: task.transactionId,
                            toUserId: task.assignedCourierId!,
                            existingHandoverId: bundle.leg1HandoverId,
                          ),
                          canReceive:
                              isCourier &&
                              task.status == DeliveryTaskStatus.assigned &&
                              bundle.leg1HandoverId != null,
                          onReceive: () =>
                              _openHandoverReceive(bundle.leg1HandoverId!),
                        ),
                        const Divider(),
                        _buildLegTile(
                          title: AppLocalizations.of(context)!
                              .deliveryDropoffTitle,
                          subtitle: task.status == DeliveryTaskStatus.completed
                              ? AppLocalizations.of(context)!.deliveryDelivered
                              : AppLocalizations.of(context)!
                                    .deliveryWaitingDropoff,
                          isDone: task.status == DeliveryTaskStatus.completed,
                          canPrepare:
                              isCourier &&
                              task.status == DeliveryTaskStatus.pickedUp,
                          onPrepare: () => _handleStartHandoverLeg(
                            transactionId: task.transactionId,
                            toUserId: task.finalReceiverId,
                            existingHandoverId: bundle.leg2HandoverId,
                          ),
                          canReceive:
                              isReceiver &&
                              task.status ==
                                  DeliveryTaskStatus
                                      .deliveryPendingConfirmation &&
                              bundle.leg2HandoverId != null,
                          onReceive: () =>
                              _openHandoverReceive(bundle.leg2HandoverId!),
                        ),
                        if (task.status == DeliveryTaskStatus.failed &&
                            bundle.returnHandoverId != null) ...[
                          const Divider(),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const CircleAvatar(
                              backgroundColor: Colors.red,
                              child: Icon(
                                Icons.assignment_return,
                                color: Colors.white,
                              ),
                            ),
                            title: Text(
                              AppLocalizations.of(context)!.deliveryReturnLeg,
                            ),
                            subtitle: Text(
                              AppLocalizations.of(context)!
                                  .deliveryReturnLegHint,
                            ),
                            trailing: isCourier
                                ? FilledButton(
                                    onPressed: () => _openHandoverPrepare(
                                      bundle.returnHandoverId!,
                                    ),
                                    child: Text(
                                      AppLocalizations.of(context)!
                                          .deliveryReturnBook,
                                    ),
                                  )
                                : (isSender
                                      ? FilledButton(
                                          onPressed: () => _openHandoverReceive(
                                            bundle.returnHandoverId!,
                                          ),
                                          child: Text(
                                            AppLocalizations.of(context)!
                                                .deliveryReceiveBack,
                                          ),
                                        )
                                      : null),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                if (apps.isEmpty && task.status == DeliveryTaskStatus.open)
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        AppLocalizations.of(context)!.deliveryNoApplicants,
                      ),
                    ),
                  )
                else if (apps.isNotEmpty)
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isSender
                                ? AppLocalizations.of(context)!
                                      .deliveryApplicantsCount(
                                        (apps.length).toString(),
                                      )
                                : AppLocalizations.of(context)!
                                      .deliveryYourApplication,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          for (final app in apps) ...[
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                backgroundColor:
                                    app.status ==
                                        DeliveryApplicationStatus.accepted
                                    ? Colors.green.shade100
                                    : Colors.grey.shade200,
                                child: Icon(
                                  Icons.person,
                                  color:
                                      app.status ==
                                          DeliveryApplicationStatus.accepted
                                      ? Colors.green
                                      : Colors.grey,
                                ),
                              ),
                              title: Text(
                                participantLabel(
                                  app.applicantId,
                                  app.applicantName,
                                  currentUserId,
                                  l10n: AppLocalizations.of(context)!,
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                applicationStatusLabelVi(
                                  app.status,
                                  l10n: AppLocalizations.of(context)!,
                                ),
                              ),
                            ),
                            if (isSender &&
                                task.status == DeliveryTaskStatus.open &&
                                app.status == DeliveryApplicationStatus.pending)
                              FilledButton(
                                onPressed: _isActionInProgress
                                    ? null
                                    : () => _handleSelectCourier(app.id),
                                child: Text(
                                  AppLocalizations.of(context)!
                                      .deliverySelectApplicant,
                                ),
                              ),
                            const Divider(),
                          ],
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),

                if (task.status == DeliveryTaskStatus.completed &&
                    (isSender || isReceiver)) ...[
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.deliveryRateCourier,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (_hasRated) ...[
                            Row(
                              children: [
                                Icon(Icons.check_circle, color: Colors.green),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    AppLocalizations.of(context)!
                                        .deliveryAlreadyRated,
                                  ),
                                ),
                              ],
                            ),
                          ] else ...[
                            Wrap(
                              alignment: WrapAlignment.center,
                              children: [
                                for (var i = 1; i <= 5; i++)
                                  IconButton(
                                    icon: Icon(
                                      i <= _selectedStars
                                          ? Icons.star
                                          : Icons.star_border,
                                      color: Colors.amber,
                                      size: 32,
                                    ),
                                    onPressed: () =>
                                        setState(() => _selectedStars = i),
                                  ),
                              ],
                            ),
                            Center(
                              child: FilledButton(
                                onPressed: _isActionInProgress
                                    ? null
                                    : _handleRateCourier,
                                child: Text(
                                  AppLocalizations.of(context)!
                                      .deliverySubmitRating,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                if (task.status == DeliveryTaskStatus.open &&
                    !isParticipant &&
                    myApp == null) ...[
                  FilledButton.icon(
                    onPressed: _isActionInProgress ? null : _handleApply,
                    icon: const Icon(Icons.how_to_reg),
                    label: Text(AppLocalizations.of(context)!.deliveryApply),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ],

                if (canWithdraw) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _isActionInProgress ? null : _handleWithdraw,
                    icon: const Icon(
                      Icons.cancel_outlined,
                      color: Colors.orange,
                    ),
                    label: Text(
                      AppLocalizations.of(context)!.deliveryWithdrawApplication,
                      style: TextStyle(color: Colors.orange),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: Colors.orange),
                    ),
                  ),
                ],

                if (isCourier &&
                    (task.status == DeliveryTaskStatus.pickedUp ||
                        task.status ==
                            DeliveryTaskStatus
                                .deliveryPendingConfirmation)) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _isActionInProgress ? null : _handleFailDelivery,
                    icon: const Icon(Icons.report_off, color: Colors.red),
                    label: Text(
                      AppLocalizations.of(context)!.deliveryReportFailureAction,
                      style: TextStyle(color: Colors.red),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: Colors.red),
                    ),
                  ),
                ],
                SupportReference(
                  references: {
                    'M\u00e3 giao h\u1ed9': task.id,
                    'M\u00e3 giao d\u1ecbch': task.transactionId,
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 140,
          child: Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildLegTile({
    required String title,
    required String subtitle,
    required bool isDone,
    required bool canPrepare,
    required VoidCallback onPrepare,
    required bool canReceive,
    required VoidCallback onReceive,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: isDone
                ? Colors.green.shade100
                : Colors.amber.shade100,
            child: Icon(
              isDone ? Icons.check : Icons.hourglass_top,
              color: isDone ? Colors.green : Colors.amber.shade800,
            ),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(subtitle),
        ),
        // Nút đặt dưới nội dung để tên chặng không bị ép vào cột hẹp trên mobile.
        OverflowBar(
          spacing: 8,
          overflowSpacing: 8,
          children: [
            if (canPrepare)
              OutlinedButton(
                onPressed: _isActionInProgress ? null : onPrepare,
                child: Text(AppLocalizations.of(context)!.handoverAction),
              ),
            if (canReceive)
              FilledButton(
                onPressed: _isActionInProgress ? null : onReceive,
                child: Text(
                  AppLocalizations.of(context)!.handoverReceiveAction,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
