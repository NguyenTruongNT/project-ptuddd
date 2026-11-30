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
  String? _error, _pendingKey;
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
      setState(() => _error = 'Chưa tải được giao dịch. Hãy tải lại.');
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
      setState(() => _error = 'Điểm hẹn không hợp lệ.');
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
            _error = safeMessage;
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
            _error = safeMessage;
            code = errorCode;
        }
      }
    } catch (_) {
      code = DomainErrorCode.timeoutUnknown;
      _error = 'Chưa rõ kết quả. Bấm thử lại với cùng điểm hẹn.';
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
      title: 'Chọn cách giao và điểm hẹn',
      fallbackLocation: AppRoutes.transactionDetails(widget.transactionId),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Nhập điểm hẹn đã thống nhất với bên nhận. Địa chỉ chỉ được chia sẻ cho các bên có quyền.',
              ),
              const SizedBox(height: 16),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: false,
                    label: Text('Giao hộ'),
                    icon: Icon(Icons.delivery_dining),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text('Giao trực tiếp'),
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
                          ? 'Điểm gặp chung *'
                          : 'Điểm lấy tài liệu *',
                      onChanged: (point) => _pickupPoint = point,
                    ),
                    if (!_direct) ...[
                      const SizedBox(height: 12),
                      MeetingPointInput(
                        controller: _dropoff,
                        initialPoint: _dropoffPoint,
                        label: 'Điểm giao tài liệu *',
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
                          ? 'Tối đa 500 ký tự.'
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Ghi chú / thời gian đã hẹn (tùy chọn)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              if (transaction.isLoading)
                const Text('Đang tải thông tin giao dịch…'),
              if (!transaction.isLoading &&
                  !transaction.hasError &&
                  transaction.asData?.value == null)
                const Text(
                  'Giao dịch không tồn tại hoặc bạn không có quyền xem.',
                ),
              if (transaction.hasError)
                TextButton(
                  onPressed: () => ref.invalidate(
                    transactionDetailsProvider(widget.transactionId),
                  ),
                  child: const Text('Tải lại giao dịch'),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              if (_pendingKey != null && !_busy)
                const Text(
                  'Khi chưa rõ kết quả, thử lại sẽ giữ nguyên điểm hẹn và mã lệnh.',
                ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _busy || transaction.asData?.value == null
                    ? null
                    : _submit,
                icon: Icon(_direct ? Icons.handshake_outlined : Icons.add_task),
                label: Text(
                  _busy
                      ? 'Đang lưu…'
                      : _direct
                      ? 'Bắt đầu chuẩn bị bàn giao trực tiếp'
                      : 'Tạo nhiệm vụ giao hộ',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
