import '../../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/contracts/command_result.dart';
import '../../../app/app_routes.dart';
import '../../../core/auth/auth_session_providers.dart';
import '../../../core/errors/app_error.dart';
import '../../transactions/domain/idempotency_key.dart';
import '../providers/handover_providers.dart';

/// SCR-19 – Quét QR (UI-13). Phụ trách: Vũ Hải Đăng.
/// Đối chiếu QR của bản sách vật lý, không nhận ID lượt bàn giao thay token.
/// BẤT BIẾN INV-05: QR sai mã là HARD BLOCK, cấm vượt qua thủ công!
class QrScannerPage extends ConsumerStatefulWidget {
  const QrScannerPage({super.key, required this.handoverId});

  final String handoverId;

  @override
  ConsumerState<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends ConsumerState<QrScannerPage> {
  final _manualCodeController = TextEditingController();
  final _fallbackReasonController = TextEditingController();

  bool _isFlashOn = false;
  bool _isVerifying = false;
  String Function(AppLocalizations)? _verificationSuccessMessage;
  String Function(AppLocalizations)? _mismatchErrorMessage;
  bool _showFallbackForm = false;
  bool _hasMismatch = false;
  String? _lastCode, _verificationKey, _lastReason, _fallbackKey;

  @override
  void dispose() {
    _manualCodeController.dispose();
    _fallbackReasonController.dispose();
    super.dispose();
  }

  Future<void> _handleVerifyCode(String code) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty) return;

    setState(() {
      _isVerifying = true;
      _verificationSuccessMessage = null;
      _mismatchErrorMessage = null;
    });

    final repo = ref.read(handoverRepositoryProvider);
    // Key không được chứa payload QR; retry cùng chuỗi giữ nguyên key để
    // server không ghi trùng Event sau mất ACK.
    if (_lastCode != trimmed) {
      _lastCode = trimmed;
      _verificationKey = newIdempotencyKey();
    }
    final idempotencyKey = _verificationKey!;

    final result = await repo.verifyMaterialCode(
      widget.handoverId,
      trimmed,
      idempotencyKey: idempotencyKey,
    );

    if (!mounted) return;
    setState(() => _isVerifying = false);

    switch (result) {
      case CommandOk():
        setState(() {
          _verificationSuccessMessage = (t) => t.handoverQrVerifiedMessage;
          _mismatchErrorMessage = null;
          _hasMismatch = false;
        });
      case CommandError(:final safeMessage, :final code):
        // BẤT BIẾN: QR Mismatch là hard block
        setState(() {
          _mismatchErrorMessage = (t) =>
              domainErrorMessage(code, safeMessage, t);
          _verificationSuccessMessage = null;
          _hasMismatch = _hasMismatch || code == DomainErrorCode.qrMismatch;
        });
    }
    ref.invalidate(handoverDetailsProvider(widget.handoverId));
  }

  void _handleConfirmSuccess() {
    context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final demo = ref.watch(sessionBoundaryProvider) == 'demo';
    final serverBlocked =
        ref
            .watch(handoverDetailsProvider(widget.handoverId))
            .asData
            ?.value
            ?.qrMismatchBlocked ??
        false;
    final blocked = _hasMismatch || serverBlocked;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        leading: BackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.prepareHandover(widget.handoverId));
            }
          },
        ),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(AppLocalizations.of(context)!.handoverScanTitle),
        actions: [
          IconButton(
            icon: Icon(_isFlashOn ? Icons.flash_on : Icons.flash_off),
            onPressed: !demo
                ? null
                : () {
                    setState(() => _isFlashOn = !_isFlashOn);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          _isFlashOn
                              ? AppLocalizations.of(context)!.handoverFlashOn
                              : AppLocalizations.of(context)!.handoverFlashOff,
                        ),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
          ),
        ],
      ),
      body: Column(
        children: [
          // Khung ngắm Camera Scanner Viewfinder
          Expanded(
            flex: 3,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Nền camera mô phỏng
                Container(
                  color: Colors.black87,
                  width: double.infinity,
                  height: double.infinity,
                  child: Center(
                    child: Icon(
                      Icons.camera_alt_outlined,
                      size: 80,
                      color: Colors.white.withValues(alpha: 0.15),
                    ),
                  ),
                ),

                // Khung ngắm quét mã QR với 4 góc viền
                Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _mismatchErrorMessage != null
                          ? Colors.red
                          : (_verificationSuccessMessage != null
                                ? Colors.green
                                : Colors.white),
                      width: 2.5,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      _isVerifying
                          ? AppLocalizations.of(context)!.handoverQrChecking
                          : AppLocalizations.of(context)!
                                .handoverQrPositionHint,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Vùng điều khiển & thông báo kết quả
          Expanded(
            flex: 4,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Thông báo thành công
                    if (_verificationSuccessMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.green.shade300),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle, color: Colors.green),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _verificationSuccessMessage!(
                                  AppLocalizations.of(context)!,
                                ),
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _handleConfirmSuccess,
                        child: Text(
                          AppLocalizations.of(context)!
                              .handoverConfirmQrContinue,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Thông báo QR_MISMATCH (Hard block)
                    if (_mismatchErrorMessage != null || blocked) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.red.shade400,
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.dangerous, color: Colors.red),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    blocked
                                        ? AppLocalizations.of(context)!
                                              .handoverQrMismatchWarning
                                        : AppLocalizations.of(context)!
                                              .handoverQrNotVerified,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _mismatchErrorMessage?.call(
                                    AppLocalizations.of(context)!,
                                  ) ??
                                  AppLocalizations.of(context)!
                                      .handoverQrWrongMaterial,
                              style: const TextStyle(color: Colors.red),
                            ),
                            const SizedBox(height: 6),
                            if (blocked)
                              Text(
                                AppLocalizations.of(context)!
                                    .handoverQrCannotSkip,
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Chip fixture chỉ hiện trong demo; không đưa ID mẫu vào
                    // giao diện đang dùng JWT thật rồi giả làm mã vật lý.
                    if (demo) ...[
                      Text(
                        AppLocalizations.of(context)!.handoverQrSimulation,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          ActionChip(
                            avatar: const Icon(
                              Icons.check,
                              size: 16,
                              color: Colors.green,
                            ),
                            label: Text(
                              AppLocalizations.of(context)!
                                  .handoverQrCorrectDemo,
                            ),
                            onPressed: () => _handleVerifyCode('mat-borrow-01'),
                          ),
                          ActionChip(
                            avatar: const Icon(
                              Icons.close,
                              size: 16,
                              color: Colors.red,
                            ),
                            label: Text(
                              AppLocalizations.of(context)!.handoverQrWrongDemo,
                            ),
                            onPressed: () =>
                                _handleVerifyCode('mat-wrong-isbn'),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _manualCodeController,
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(context)!
                                  .handoverQrManualField,
                              hintText: 'studyshare:material:1:…',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: _isVerifying
                              ? null
                              : () => _handleVerifyCode(
                                  _manualCodeController.text,
                                ),
                          child: Text(
                            AppLocalizations.of(context)!.commonCheckAction,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 32),

                    // Fallback chỉ khi QR mờ / không đọc được
                    TextButton.icon(
                      onPressed: blocked
                          ? null
                          : () {
                              setState(
                                () => _showFallbackForm = !_showFallbackForm,
                              );
                            },
                      icon: Icon(
                        _showFallbackForm
                            ? Icons.expand_less
                            : Icons.help_outline,
                      ),
                      label: Text(
                        AppLocalizations.of(context)!.handoverQrDamagedAction,
                      ),
                    ),

                    if (_showFallbackForm && !blocked) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.amber.shade300),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context)!
                                  .handoverQrManualReasonLabel,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _fallbackReasonController,
                              maxLines: 2,
                              decoration: InputDecoration(
                                hintText: AppLocalizations.of(context)!
                                    .handoverQrManualReasonHint,
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                            const SizedBox(height: 8),
                            FilledButton.tonal(
                              onPressed: _isVerifying
                                  ? null
                                  : () async {
                                      final reason = _fallbackReasonController
                                          .text
                                          .trim();
                                      if (_lastReason != reason) {
                                        _lastReason = reason;
                                        _fallbackKey = newIdempotencyKey();
                                      }
                                      if (reason.isEmpty) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              AppLocalizations.of(
                                                context,
                                              )!.handoverQrManualReasonRequired,
                                            ),
                                          ),
                                        );
                                        return;
                                      }
                                      setState(() => _isVerifying = true);
                                      final repo = ref.read(
                                        handoverRepositoryProvider,
                                      );
                                      final res = await repo.verifyWithFallback(
                                        widget.handoverId,
                                        reason,
                                        idempotencyKey: _fallbackKey!,
                                      );
                                      if (!context.mounted) return;
                                      setState(() => _isVerifying = false);
                                      switch (res) {
                                        case CommandOk():
                                          context.pop(true);
                                        case CommandError(
                                          :final safeMessage,
                                          :final code,
                                        ):
                                          if (code ==
                                              DomainErrorCode.qrMismatch) {
                                            setState(() => _hasMismatch = true);
                                          }
                                          ref.invalidate(
                                            handoverDetailsProvider(
                                              widget.handoverId,
                                            ),
                                          );
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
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
                                    },
                              child: Text(
                                AppLocalizations.of(context)!
                                    .handoverQrConfirmManual,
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
          ),
        ],
      ),
    );
  }
}
