import 'handover_meeting_panel.dart';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/app_routes.dart';
import '../../../core/auth/auth_session_providers.dart';
import '../../../core/contracts/command_inputs.dart';
import '../../../core/contracts/command_result.dart';
import '../../../core/contracts/domain_enums.dart';
import '../../../core/contracts/models/handover.dart';
import '../../../core/providers/mock_query_providers.dart';
import '../../../design_system/widgets/feature_scaffold.dart';
import '../../../design_system/widgets/study_empty.dart';
import '../../../design_system/widgets/study_error.dart';
import '../../../design_system/widgets/study_loading.dart';
import '../data/handover_draft_store.dart';
import '../data/handover_evidence_storage.dart';
import '../domain/handover_labels.dart';
import '../providers/handover_providers.dart';

/// SCR-18 – Chuẩn bị Handover (UI-13). Phụ trách: Vũ Hải Đăng.
/// Hỗ trợ chụp ảnh bằng ImagePicker, lưu nháp cục bộ (sqflite) khi offline,
/// upload lên bucket private `studyshare-handover-evidence` và đối chiếu QR.
class PrepareHandoverPage extends ConsumerStatefulWidget {
  const PrepareHandoverPage({
    super.key,
    required this.handoverId,
  });

  final String handoverId;

  @override
  ConsumerState<PrepareHandoverPage> createState() => _PrepareHandoverPageState();
}

class _PickedEvidencePhoto {
  const _PickedEvidencePhoto({
    required this.path,
    this.bytes,
    this.extension = 'jpg',
  });

  final String path;
  final Uint8List? bytes;
  final String extension;
}

class _PrepareHandoverPageState extends ConsumerState<PrepareHandoverPage> {
  final List<_PickedEvidencePhoto> _localEvidencePhotos = [];
  bool _isQrVerified = false;
  bool _isSubmitting = false;
  HandoverDraftUploadState _draftState = HandoverDraftUploadState.draftLocal;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSavedDraft();
  }

  Future<void> _loadSavedDraft() async {
    if (kIsWeb) return;
    try {
      final ownerId = ref.read(demoViewerIdProvider);
      final draft = await HandoverDraftStore.instance.loadDraft(
        ownerUserId: ownerId,
        handoverId: widget.handoverId,
      );
      if (draft != null && mounted && _localEvidencePhotos.isEmpty) {
        setState(() {
          for (final p in draft.localPhotoPaths) {
            _localEvidencePhotos.add(
              _PickedEvidencePhoto(
                path: p,
                extension: _extensionFromName(p),
              ),
            );
          }
          _draftState = draft.uploadState;
        });
      }
    } catch (_) {
      // Bỏ qua lỗi SQLite trong môi trường widget test không có native plugin.
    }
  }

  Future<void> _persistDraft(HandoverDraftUploadState state) async {
    if (kIsWeb) return;
    try {
      final ownerId = ref.read(demoViewerIdProvider);
      await HandoverDraftStore.instance.saveDraft(
        ownerUserId: ownerId,
        handoverId: widget.handoverId,
        localPhotoPaths: _localEvidencePhotos.map((e) => e.path).toList(),
        uploadState: state,
      );
    } catch (_) {
      // Môi trường test không có sqflite native.
    }
  }

  String _extensionFromName(String name) {
    final dot = name.lastIndexOf('.');
    if (dot == -1 || dot == name.length - 1) return 'jpg';
    final ext = name.substring(dot + 1).toLowerCase();
    if (ext == 'png' || ext == 'webp' || ext == 'jpg' || ext == 'jpeg') {
      return ext == 'jpeg' ? 'jpg' : ext;
    }
    return 'jpg';
  }

  Future<void> _handlePickPhoto(ImageSource source) async {
    final boundary = ref.read(sessionBoundaryProvider);
    final picker = ref.read(handoverImagePickerProvider);
    _PickedEvidencePhoto? picked;
    try {
      var file = await picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (file == null && source == ImageSource.camera && kIsWeb) {
        file = await picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 1600,
          imageQuality: 85,
        );
      }
      if (file == null) return;
      final bytes = await file.readAsBytes();
      picked = _PickedEvidencePhoto(
        path: file.path,
        bytes: bytes,
        extension: _extensionFromName(file.name.isNotEmpty ? file.name : file.path),
      );
    } catch (_) {
      // Chỉ demo được tạo đường dẫn mô phỏng. Phiên thật cần báo lỗi camera,
      // không biến ảnh chưa chụp thành bản nháp có minh chứng.
      if (!mounted) return;
      if (boundary != 'demo') {
        if (source == ImageSource.camera && kIsWeb) {
          try {
            final fallbackFile = await picker.pickImage(
              source: ImageSource.gallery,
              maxWidth: 1600,
              imageQuality: 85,
            );
            if (fallbackFile == null) return;
            final bytes = await fallbackFile.readAsBytes();
            picked = _PickedEvidencePhoto(
              path: fallbackFile.path,
              bytes: bytes,
              extension: _extensionFromName(
                fallbackFile.name.isNotEmpty ? fallbackFile.name : fallbackFile.path,
              ),
            );
          } catch (_) {
            if (!mounted) return;
            setState(() => _errorMessage =
                'Không thể mở camera hoặc ảnh. Kiểm tra quyền truy cập và thử lại.');
            return;
          }
        } else {
          setState(() => _errorMessage =
              'Không thể mở camera hoặc ảnh. Kiểm tra quyền truy cập và thử lại.');
          return;
        }
      } else {
        picked = _PickedEvidencePhoto(
          path: 'evidence-photo-${_localEvidencePhotos.length + 1}.jpg',
        );
      }
    }

    if (!mounted || ref.read(sessionBoundaryProvider) != boundary) return;
    setState(() {
      _localEvidencePhotos.add(picked!);
      _draftState = HandoverDraftUploadState.draftLocal;
      _errorMessage = null;
    });
    await _persistDraft(HandoverDraftUploadState.draftLocal);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã lưu ảnh minh chứng ${_localEvidencePhotos.length} vào bản nháp!'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _handleRemovePhoto(int index) async {
    setState(() {
      _localEvidencePhotos.removeAt(index);
    });
    await _persistDraft(_draftState);
  }

  Future<void> _handleOpenQrScanner() async {
    final result = await context.push<bool>(AppRoutes.scanQr(widget.handoverId));
    if (result == true && mounted) {
      setState(() {
        _isQrVerified = true;
      });
    }
  }

  Future<void> _handleSubmitEvidence(Handover handover) async {
    if (_localEvidencePhotos.isEmpty) {
      setState(() {
        _errorMessage =
            'Bất biến INV-04: Bắt buộc phải chụp ít nhất 1 ảnh minh chứng trước khi giao sách.';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _draftState = HandoverDraftUploadState.queuedUpload;
      _errorMessage = null;
    });
    await _persistDraft(HandoverDraftUploadState.queuedUpload);

    final storage = ref.read(handoverEvidenceStorageProvider);
    final uploadedPaths = <String>[];

    try {
      for (final photo in _localEvidencePhotos) {
        if (ref.read(sessionBoundaryProvider) == 'demo') {
          uploadedPaths.add(photo.path);
        } else {
          if (!storage.isCloudEnabled) {
            throw StateError('Ảnh nháp không còn hoặc phiên đăng nhập đã thay đổi.');
          }
          Uint8List? bytes = photo.bytes;
          if (bytes == null) {
            if (!kIsWeb && !await File(photo.path).exists()) {
              throw StateError('Ảnh nháp không còn hoặc phiên đăng nhập đã thay đổi.');
            }
            bytes = await XFile(photo.path).readAsBytes();
          }
          final remotePath = await storage.uploadEvidenceBytes(
            handoverId: widget.handoverId,
            bytes: bytes,
            extension: photo.extension,
          );
          uploadedPaths.add(remotePath);
        }
      }
    } catch (e) {
      if (!mounted) return;
      await _persistDraft(HandoverDraftUploadState.failedUpload);
      setState(() {
        _isSubmitting = false;
        _draftState = HandoverDraftUploadState.failedUpload;
        _errorMessage =
            'Không tải được ảnh. Giữ bản nháp để thử lại hoặc chụp lại ảnh bị mất.';
      });
      return;
    }

    final repo = ref.read(handoverRepositoryProvider);
    final idempotencyKey =
        'evidence-${widget.handoverId}-${DateTime.now().millisecondsSinceEpoch}';

    final result = await repo.submitEvidence(
      SubmitHandoverEvidenceInput(
        handoverId: widget.handoverId,
        uploadedEvidenceIds: uploadedPaths,
      ),
      idempotencyKey: idempotencyKey,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    switch (result) {
      case CommandOk():
        try {
          await HandoverDraftStore.instance.deleteDraft(
            ownerUserId: ref.read(demoViewerIdProvider),
            handoverId: widget.handoverId,
          );
        } catch (_) {}
        if (!mounted) return;
        refreshHandover(ref, widget.handoverId);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã nộp minh chứng bàn giao thành công! Chờ người nhận xác nhận.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
        context.pop();
      case CommandError(:final safeMessage):
        await _persistDraft(HandoverDraftUploadState.failedUpload);
        setState(() {
          _draftState = HandoverDraftUploadState.failedUpload;
          _errorMessage = safeMessage;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final handoverAsync = ref.watch(handoverDetailsProvider(widget.handoverId));

    return FeatureScaffold(
      title: 'Chuẩn bị bàn giao',
      fallbackLocation: AppRoutes.deliveries,
      body: handoverAsync.when(
        loading: () => const StudyLoading(),
        error: (err, stack) => StudyError(
          onRetry: () => ref.invalidate(handoverDetailsProvider(widget.handoverId)),
        ),
        data: (handover) {
          if (handover == null) {
            return const StudyEmpty(message: 'Không tìm thấy lượt bàn giao này.');
          }

          final statusColor = handoverStatusColor(handover.status);
          final statusLabel = handoverStatusLabelVi(handover.status);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HandoverMeetingPanel(handover: handover),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                                'Lượt bàn giao: ${handover.id}',
                                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: statusColor),
                              ),
                              child: Text(
                                statusLabel,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: statusColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        _buildInfoRow('Người giao:', handover.fromUserId),
                        const SizedBox(height: 8),
                        _buildInfoRow('Người nhận:', handover.toUserId),
                        const SizedBox(height: 8),
                        _buildInfoRow('Giao dịch liên kết:', handover.transactionId),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                if (handover.qrMismatchBlocked) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade300),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.block, color: Colors.red),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Mã QR từng bị quét sai (QR_MISMATCH). Vui lòng mở màn Quét mã để đối chiếu lại đúng mã QR trước khi nộp minh chứng.',
                            style: TextStyle(color: Colors.red, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ] else if (handover.status == HandoverStatus.awaitingReceiverConfirmation) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.shade300),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.hourglass_top, color: Colors.green),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Lượt bàn giao này đã nộp minh chứng và đang chờ người nhận xác nhận.',
                            style: TextStyle(color: Colors.green, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                if (_errorMessage != null) ...[
                  Container(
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
                          child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                                '1. Ảnh minh chứng bàn giao *',
                                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ),
                            Text(
                              '${_localEvidencePhotos.length} ảnh (Tối thiểu 1)',
                              style: TextStyle(
                                color: _localEvidencePhotos.isEmpty ? Colors.red : Colors.green,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Trạng thái bản nháp: ${_draftState.wire}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        const SizedBox(height: 12),

                        if (_localEvidencePhotos.isNotEmpty) ...[
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (var i = 0; i < _localEvidencePhotos.length; i++)
                                Stack(
                                  children: [
                                    Container(
                                      width: 90,
                                      height: 90,
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade200,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: Colors.grey.shade400),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: _localEvidencePhotos[i].bytes != null
                                          ? Image.memory(
                                              _localEvidencePhotos[i].bytes!,
                                              fit: BoxFit.cover,
                                            )
                                          : (!kIsWeb &&
                                                  File(_localEvidencePhotos[i].path).existsSync())
                                              ? Image.file(
                                                  File(_localEvidencePhotos[i].path),
                                                  fit: BoxFit.cover,
                                                )
                                              : Column(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    const Icon(Icons.image, size: 36, color: Colors.grey),
                                                    Text('Ảnh ${i + 1}', style: const TextStyle(fontSize: 11)),
                                                  ],
                                                ),
                                    ),
                                    Positioned(
                                      top: 2,
                                      right: 2,
                                      child: GestureDetector(
                                        onTap: () => _handleRemovePhoto(i),
                                        child: Container(
                                          decoration: const BoxDecoration(
                                            color: Colors.red,
                                            shape: BoxShape.circle,
                                          ),
                                          padding: const EdgeInsets.all(2),
                                          child: const Icon(Icons.close, size: 14, color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _handlePickPhoto(ImageSource.camera),
                                icon: const Icon(Icons.camera_alt),
                                label: const Text('Chụp thêm ảnh minh chứng'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.outlined(
                              tooltip: 'Chọn từ thư viện',
                              onPressed: () => _handlePickPhoto(ImageSource.gallery),
                              icon: const Icon(Icons.photo_library_outlined),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '2. Đối chiếu mã QR tài liệu',
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Quét mã QR dán trên bản sách vật lý để đối chiếu chính xác tài liệu.',
                          style: TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                        const SizedBox(height: 12),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor:
                                _isQrVerified ? Colors.green.shade100 : Colors.blue.shade100,
                            child: Icon(
                              _isQrVerified ? Icons.check_circle : Icons.qr_code_scanner,
                              color: _isQrVerified ? Colors.green : Colors.blue,
                            ),
                          ),
                          title: Text(
                            _isQrVerified
                                ? 'Đã đối chiếu mã QR thành công'
                                : 'Chưa đối chiếu mã QR',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _isQrVerified ? Colors.green : Colors.black87,
                            ),
                          ),
                          subtitle: Text(
                            _isQrVerified
                                ? 'Mã khớp với giao dịch.'
                                : 'Bấm để mở máy ảnh quét QR.',
                          ),
                          trailing: FilledButton.tonal(
                            onPressed: _handleOpenQrScanner,
                            child: Text(_isQrVerified ? 'Quét lại' : 'Quét mã'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                FilledButton.icon(
                  onPressed: _isSubmitting ? null : () => _handleSubmitEvidence(handover),
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.cloud_upload),
                  label: Text(
                    _isSubmitting ? 'Đang tải lên...' : 'Nộp minh chứng & Chờ xác nhận',
                  ),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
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
          child: Text(label, style: const TextStyle(color: Colors.grey)),
        ),
        Expanded(
          child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}
