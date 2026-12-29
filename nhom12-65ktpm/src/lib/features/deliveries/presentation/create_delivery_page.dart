import '../../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../core/auth/auth_session_providers.dart';
import '../../../core/contracts/command_result.dart';
import '../../../core/contracts/models/meeting.dart';
import '../../../core/contracts/models/transaction.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/meeting/meeting_widgets.dart';
import '../../../design_system/widgets/feature_scaffold.dart';
import '../../handovers/providers/handover_providers.dart';
import '../../transactions/domain/idempotency_key.dart';
import '../../transactions/providers/transaction_providers.dart';
import '../providers/delivery_providers.dart';

/// SCR-16: giao trực tiếp/giao hộ và điểm hẹn, dùng cả chiều đi lẫn chiều trả.
class CreateDeliveryPage extends ConsumerStatefulWidget {
  const CreateDeliveryPage({super.key, required this.transactionId});
  final String transactionId;
  @override
  ConsumerState<CreateDeliveryPage> createState() => _CreateDeliveryPageState();
}

class _CreateDeliveryPageState extends ConsumerState<CreateDeliveryPage> {
  final _formKey = GlobalKey<FormState>();
  final _pickup = TextEditingController(),
      _dropoff = TextEditingController(),
      _note = TextEditingController();
  MeetingPoint? _pickupPoint, _dropoffPoint;
  bool _direct = false, _busy = false;
  String? _pendingKey;
  String Function(AppLocalizations)? _error;
  MeetingDetails? _pendingMeeting;
  @override
  void dispose() {
    _pickup.dispose();
    _dropoff.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    final details = ref
        .read(transactionDetailsProvider(widget.transactionId))
        .asData
        ?.value;
    if (details == null) {
      setState(() => _error = (t) => t.deliveryTransactionLoadError);
      return;
    }
    final receiver = details.viewerRole == TransactionViewerRole.owner
        ? details.transaction.receiverId
        : details.transaction.ownerAtAcceptance;
    // Giữ cả payload và key sau mất ACK; không tạo ý định mới khi chưa rõ kết quả.
    final meeting =
        _pendingMeeting ??
        MeetingDetails(
          pickup: _pickupPoint ?? MeetingPoint(description: _pickup.text),
          dropoff: _direct
              ? null
              : (_dropoffPoint ?? MeetingPoint(description: _dropoff.text)),
          note: _note.text,
        );
    if (!meeting.isValid) {
      setState(() => _error = (t) => t.meetingInvalid);
      return;
    }
    _pendingKey ??= newIdempotencyKey();
    _pendingMeeting = meeting;
    final actor = ref.read(sessionBoundaryProvider);
    setState(() {
      _busy = true;
      _error = null;
    });
    String? entity;
    DomainErrorCode? code;
    try {
      if (_direct) {
        final result = await ref
            .read(handoverRepositoryProvider)
            .createHandover(
              transactionId: widget.transactionId,
              toUserId: receiver,
              meeting: meeting,
              idempotencyKey: _pendingKey!,
            );
        switch (result) {
          case CommandOk(:final data):
            entity = data.id;
          case CommandError(:final safeMessage, code: final errorCode):
            _error = (t) => domainErrorMessage(errorCode, safeMessage, t);
            code = errorCode;
        }
      } else {
        final result = await ref
            .read(deliveryRepositoryProvider)
            .createTaskWithDescriptions(
              transactionId: widget.transactionId,
              finalReceiverId: receiver,
              pickupDescription: meeting.pickup.description,
              dropoffDescription: meeting.dropoff!.description,
              meeting: meeting,
              idempotencyKey: _pendingKey!,
            );
        switch (result) {
          case CommandOk(:final data):
            entity = data.id;
          case CommandError(:final safeMessage, code: final errorCode):
            _error = (t) => domainErrorMessage(errorCode, safeMessage, t);
            code = errorCode;
        }
      }
    } catch (_) {
      code = DomainErrorCode.timeoutUnknown;
      _error = (t) => t.deliveryUnknownRetry;
    }
    if (!mounted || actor != ref.read(sessionBoundaryProvider)) return;
    setState(() => _busy = false);
    if (entity == null) {
      if (code != DomainErrorCode.timeoutUnknown &&
          code != DomainErrorCode.networkUnavailable) {
        setState(() {
          _pendingKey = null;
          _pendingMeeting = null;
        });
      }
      return;
    }
    refreshTransaction(ref, widget.transactionId);
    if (_direct) {
      // Thay màn chọn bằng màn chuẩn bị để Back về đúng chi tiết giao dịch.
      context.pushReplacement(AppRoutes.prepareHandover(entity));
    } else {
      refreshDeliveries(ref, taskId: entity);
      context.pushReplacement(AppRoutes.deliveryDetails(entity));
    }
    if (mounted) {
      _pendingKey = null;
      _pendingMeeting = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final transaction = ref.watch(
      transactionDetailsProvider(widget.transactionId),
    );
    return FeatureScaffold(
      title: AppLocalizations.of(context)!.deliveryChooseMethod,
      fallbackLocation: AppRoutes.transactionDetails(widget.transactionId),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(AppLocalizations.of(context)!.deliveryMeetingPrivacyHint),
              const SizedBox(height: 16),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(
                      AppLocalizations.of(context)!.deliveryCourierMethod,
                    ),
                    icon: Icon(Icons.delivery_dining),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text(
                      AppLocalizations.of(context)!.deliveryDirectMethod,
                    ),
                    icon: Icon(Icons.people_outline),
                  ),
                ],
                selected: {_direct},
                onSelectionChanged: _busy || _pendingKey != null
                    ? null
                    : (values) => setState(() {
                        _direct = values.first;
                        _error = null;
                      }),
              ),
              const SizedBox(height: 16),
              AbsorbPointer(
                absorbing: _busy || _pendingKey != null,
                child: Column(
                  children: [
                    MeetingPointInput(
                      controller: _pickup,
                      initialPoint: _pickupPoint,
                      label: _direct
                          ? AppLocalizations.of(context)!.meetingSharedPoint
                          : AppLocalizations.of(context)!.meetingPickupField,
                      onChanged: (point) => _pickupPoint = point,
                    ),
                    if (!_direct) ...[
                      const SizedBox(height: 12),
                      MeetingPointInput(
                        controller: _dropoff,
                        initialPoint: _dropoffPoint,
                        label: AppLocalizations.of(context)!
                            .meetingDropoffField,
                        onChanged: (point) => _dropoffPoint = point,
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _note,
                      maxLength: 500,
                      maxLines: 3,
                      validator: (value) =>
                          (value?.trim().runes.length ?? 0) > 500
                          ? AppLocalizations.of(context)!.meetingMaxLength
                          : null,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)!
                            .meetingNoteField,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              if (transaction.isLoading)
                Text(AppLocalizations.of(context)!.deliveryTransactionLoading),
              if (!transaction.isLoading &&
                  !transaction.hasError &&
                  transaction.asData?.value == null)
                Text(AppLocalizations.of(context)!.deliveryTransactionNoAccess),
              if (transaction.hasError)
                TextButton(
                  onPressed: () => ref.invalidate(
                    transactionDetailsProvider(widget.transactionId),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.deliveryRefreshTransaction,
                  ),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    _error!(AppLocalizations.of(context)!),
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              if (_pendingKey != null && !_busy)
                Text(AppLocalizations.of(context)!.deliveryRetryPreservesInput),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _busy || transaction.asData?.value == null
                    ? null
                    : _submit,
                icon: Icon(_direct ? Icons.handshake_outlined : Icons.add_task),
                label: Text(
                  _busy
                      ? AppLocalizations.of(context)!.meetingSaving
                      : _direct
                      ? AppLocalizations.of(context)!.deliveryStartDirect
                      : AppLocalizations.of(context)!.deliveryCreateTask,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
