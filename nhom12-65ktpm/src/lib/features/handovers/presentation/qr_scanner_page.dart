import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../l10n/app_localizations.dart';
import '../../../app/app_routes.dart';
import '../../../core/auth/auth_session_providers.dart';
import '../../../core/contracts/command_result.dart';
import '../../../core/errors/app_error.dart';
import '../../transactions/domain/idempotency_key.dart';
import '../providers/handover_providers.dart';

/// SCR-19 – Quét QR (UI-13). Phụ trách: Vũ Hải Đăng.
/// Tích hợp camera quét QR thật (`mobile_scanner`), đồng thời giữ ô nhập tay
/// và fallback có lý do khi mã in bị mờ/rách.
/// BẤT BIẾN INV-05: QR sai mã là HARD BLOCK, cấm vượt qua thủ công!
class QrScannerPage extends ConsumerStatefulWidget {
  const QrScannerPage({super.key, required this.handoverId});

  final String handoverId;

  @override
  ConsumerState<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends ConsumerState<QrScannerPage>
    with WidgetsBindingObserver {
  final _manualCodeController = TextEditingController();
  final _fallbackReasonController = TextEditingController();

  MobileScannerController? _cameraController;
  bool _isFlashOn = false;
  bool _isVerifying = false;
  bool _isForeground = true;
  String Function(AppLocalizations)? _verificationSuccessMessage;
  String Function(AppLocalizations)? _mismatchErrorMessage;
  bool _showFallbackForm = false;
  bool _hasMismatch = false;
  String? _lastCode, _verificationKey, _lastReason, _fallbackKey;
  String? _lastCameraCode;
  DateTime? _lastCameraAt;

  bool get _isWidgetTest => WidgetsBinding.instance.runtimeType
      .toString()
      .contains('TestWidgetsFlutterBinding');

  bool get _isScanningActive =>
      _isForeground && !_isVerifying && _verificationSuccessMessage == null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final customBuilder = ref.read(qrCameraScannerBuilderProvider);
    if (customBuilder == null && !_isWidgetTest) {
      _cameraController = MobileScannerController(
        detectionSpeed: DetectionSpeed.normal,
        detectionTimeoutMs: 1200,
        facing: CameraFacing.back,
        formats: const [BarcodeFormat.qrCode],
        autoStart: true,
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    _manualCodeController.dispose();
    _fallbackReasonController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() => _isForeground = state == AppLifecycleState.resumed);
    unawaited(_updateCameraRunning());
  }

  Future<void> _updateCameraRunning() async {
    final controller = _cameraController;
    // A permission dialog may change lifecycle state before camera setup ends.
    if (controller == null || !controller.value.hasCameraPermission) return;
    try {
      if (_isForeground && _verificationSuccessMessage == null) {
        await controller.start();
      } else {
        await controller.stop();
      }
    } catch (_) {
      // MobileScanner renders controller errors and provides the retry action.
    }
  }

  void _handleBarcodeCapture(BarcodeCapture capture) {
    if (!_isScanningActive) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue?.trim();
      if (raw != null && raw.isNotEmpty) {
        _handleCameraCode(raw);
        return;
      }
    }
  }

  void _handleCameraCode(String rawCode) {
    final trimmed = rawCode.trim();
    if (trimmed.isEmpty || !_isScanningActive) return;
    final now = DateTime.now();
    // Tránh spam RPC liên tiếp khi camera giữ nguyên trước cùng một mã QR.
    if (_lastCameraCode == trimmed &&
        _lastCameraAt != null &&
        now.difference(_lastCameraAt!) < const Duration(seconds: 3)) {
      return;
    }
    _lastCameraCode = trimmed;
    _lastCameraAt = now;
    HapticFeedback.mediumImpact();
    unawaited(_handleVerifyCode(trimmed));
  }

  Future<void> _handleVerifyCode(String code) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty || _isVerifying) return;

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
        // BẤT BIẾN: QR Mismatch là hard block; dùng đúng câu cảnh báo chuẩn
        // theo tài liệu (Hình 3.14) kể cả khi chạy trên Supabase thật.
        setState(() {
          _mismatchErrorMessage = (t) => code == DomainErrorCode.qrMismatch
              ? t.handoverQrMismatchDetail
              : domainErrorMessage(code, safeMessage, t);
          _verificationSuccessMessage = null;
          _hasMismatch = _hasMismatch || code == DomainErrorCode.qrMismatch;
        });
    }
    unawaited(_updateCameraRunning());
    ref.invalidate(handoverDetailsProvider(widget.handoverId));
  }

  void _handleConfirmSuccess() {
    context.pop(true);
  }

  Future<void> _handleToggleTorch() async {
    final controller = _cameraController;
    if (controller == null) return;
    try {
      await controller.toggleTorch();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.handoverCameraFlashUnavailable,
          ),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _handleSwitchCamera() async {
    final controller = _cameraController;
    if (controller == null) return;
    try {
      await controller.switchCamera();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.handoverCameraSwitchFailed,
          ),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _handleRetryCamera() async {
    final controller = _cameraController;
    if (controller == null) return;
    try {
      await controller.start();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.handoverCameraOpenFailed),
        ),
      );
    }
  }

  Widget _buildCameraError(MobileScannerException error) {
    final String message = switch (error.errorCode) {
      MobileScannerErrorCode.permissionDenied => AppLocalizations.of(
        context,
      )!.handoverCameraPermissionDenied,
      MobileScannerErrorCode.unsupported => AppLocalizations.of(
        context,
      )!.handoverCameraUnsupported,
      _ => AppLocalizations.of(context)!.handoverCameraStartFailed,
    };

    return Container(
      color: Colors.black87,
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      alignment: Alignment.center,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.videocam_off_outlined,
              size: 44,
              color: Colors.white70,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
            if (error.errorCode != MobileScannerErrorCode.unsupported) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white54),
                ),
                onPressed: _handleRetryCamera,
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(AppLocalizations.of(context)!.handoverCameraRetry),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _buildAppBarActions(bool demo) {
    final controller = _cameraController;
    if (controller == null) {
      return [
        IconButton(
          tooltip: AppLocalizations.of(context)!.handoverCameraFlash,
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
      ];
    }

    return [
      ValueListenableBuilder<MobileScannerState>(
        valueListenable: controller,
        builder: (_, state, _) {
          final torchAvailable =
              state.isInitialized &&
              state.isRunning &&
              state.torchState != TorchState.unavailable;
          final torchOn = state.torchState == TorchState.on;
          final canSwitch =
              state.isInitialized &&
              state.isRunning &&
              (state.availableCameras == null || state.availableCameras! > 1);
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: torchOn
                    ? AppLocalizations.of(context)!.handoverCameraFlashOff
                    : AppLocalizations.of(context)!.handoverCameraFlashOn,
                icon: Icon(
                  torchOn ? Icons.flash_on : Icons.flash_off,
                  color: torchOn ? Colors.amber : Colors.white,
                ),
                onPressed: torchAvailable ? _handleToggleTorch : null,
              ),
              IconButton(
                tooltip: AppLocalizations.of(context)!.handoverCameraSwitch,
                icon: const Icon(Icons.cameraswitch_outlined),
                onPressed: canSwitch ? _handleSwitchCamera : null,
              ),
            ],
          );
        },
      ),
    ];
  }

  Widget _buildCameraSection(QrCameraScannerBuilder? customBuilder) {
    final controller = _cameraController;
    return LayoutBuilder(
      builder: (context, constraints) {
        final minDim = math.min(constraints.maxWidth, constraints.maxHeight);
        final frameSize = (minDim - 32).clamp(64.0, 210.0);
        final showFrameHint = frameSize >= 120;

        Widget cameraLayer;
        if (customBuilder != null) {
          cameraLayer = customBuilder(
            context,
            onCodeDetected: _handleCameraCode,
            isScanningActive: _isScanningActive,
          );
        } else if (controller != null) {
          cameraLayer = MobileScanner(
            controller: controller,
            fit: BoxFit.cover,
            tapToFocus: true,
            onDetect: _handleBarcodeCapture,
            placeholderBuilder: (_) => Container(
              color: Colors.black87,
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.camera_alt_outlined,
                    size: 48,
                    color: Colors.white38,
                  ),
                  SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context)!.handoverCameraStarting,
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            errorBuilder: (_, error) => _buildCameraError(error),
          );
        } else {
          cameraLayer = Container(
            color: Colors.black87,
            width: double.infinity,
            height: double.infinity,
            child: Center(
              child: Icon(
                Icons.camera_alt_outlined,
                size: 64,
                color: Colors.white.withValues(alpha: 0.15),
              ),
            ),
          );
        }

        final borderColor = _mismatchErrorMessage != null
            ? Colors.red
            : (_verificationSuccessMessage != null
                  ? Colors.green
                  : Colors.white);

        return Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(child: cameraLayer),
            IgnorePointer(
              child: Container(
                width: frameSize,
                height: frameSize,
                decoration: BoxDecoration(
                  border: Border.all(color: borderColor, width: 2.5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: showFrameHint
                    ? Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black45,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _isVerifying
                                ? AppLocalizations.of(context)!
                                      .handoverQrChecking
                                : (_verificationSuccessMessage != null
                                      ? AppLocalizations.of(context)!
                                            .handoverCameraMatched
                                      : AppLocalizations.of(context)!
                                            .handoverQrPositionHint),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      )
                    : null,
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final demo = ref.watch(sessionBoundaryProvider) == 'demo';
    final customBuilder = ref.watch(qrCameraScannerBuilderProvider);
    final serverBlocked =
        ref
            .watch(handoverDetailsProvider(widget.handoverId))
            .asData
            ?.value
            ?.qrMismatchBlocked ??
        false;
    final blocked = _hasMismatch || serverBlocked;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 100;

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
        actions: _buildAppBarActions(demo),
      ),
      body: Column(
        children: [
          // Khung ngắm Camera Scanner Viewfinder (thu gọn mượt khi mở bàn phím)
          Expanded(
            flex: keyboardOpen ? 1 : 3,
            child: _buildCameraSection(customBuilder),
          ),

          // Vùng điều khiển & thông báo kết quả
          Expanded(
            flex: 4,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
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
                              const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                              ),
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
                                  const Icon(
                                    Icons.dangerous,
                                    color: Colors.red,
                                  ),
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
                              onPressed: () =>
                                  _handleVerifyCode('mat-borrow-01'),
                            ),
                            ActionChip(
                              avatar: const Icon(
                                Icons.close,
                                size: 16,
                                color: Colors.red,
                              ),
                              label: Text(
                                AppLocalizations.of(context)!
                                    .handoverQrWrongDemo,
                              ),
                              onPressed: () =>
                                  _handleVerifyCode('mat-wrong-isbn'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],

                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _manualCodeController,
                              textInputAction: TextInputAction.done,
                              onSubmitted: _isVerifying
                                  ? null
                                  : _handleVerifyCode,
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
                                        final res = await repo
                                            .verifyWithFallback(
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
                                              setState(
                                                () => _hasMismatch = true,
                                              );
                                            }
                                            ref.invalidate(
                                              handoverDetailsProvider(
                                                widget.handoverId,
                                              ),
                                            );
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      domainErrorMessage(
                                                        code,
                                                        safeMessage,
                                                        AppLocalizations.of(
                                                          context,
                                                        )!,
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
          ),
        ],
      ),
    );
  }
}
