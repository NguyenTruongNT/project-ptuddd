import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/auth/auth_session_providers.dart';
import '../../../../core/contracts/domain_enums.dart';
import '../../../../core/contracts/models/transaction.dart';
import '../../providers/transaction_providers.dart';
import '../../../handovers/presentation/handover_meeting_panel.dart';

/// Điểm vào bàn giao trực tiếp ở SCR-14. Vai trò lấy từ read model server,
/// nên chiều trả B -> A cũng đúng và không phải tự nhập ID vào thanh địa chỉ.
class DirectHandoverCard extends ConsumerWidget {
  const DirectHandoverCard({super.key, required this.details});
  final TransactionDetails details;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final handover = details.directHandover;
    if (handover == null) return const SizedBox.shrink();
    final waiting =
        handover.status == HandoverStatus.awaitingReceiverConfirmation;
    Future<void> open(String location) async {
      final actor = ref.read(sessionBoundaryProvider);
      await context.push<void>(location);
      // Trở về sau ACK/từ chối hoặc chuẩn bị phải đọc lại server. Không mang
      // kết quả của phiên cũ sang người vừa đăng nhập khi màn con đang mở.
      if (!context.mounted || actor != ref.read(sessionBoundaryProvider)) {
        return;
      }
      refreshTransaction(ref, details.id);
    }

    return Card(
      key: const Key('direct-handover-card'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Bàn giao trực tiếp',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            HandoverMeetingPanel(handover: handover),
            Text(
              waiting
                  ? (details.canReviewDirectHandover
                        ? 'Người giao đã nộp minh chứng. Hãy xem ảnh trước khi xác nhận nhận tài liệu.'
                        : 'Đang chờ người nhận xác nhận.')
                  : 'Người giao đang chuẩn bị ảnh minh chứng và đối chiếu QR.',
            ),
            if (details.canReviewDirectHandover) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('review-direct-handover'),
                onPressed: () => open(AppRoutes.receiverAck(handover.id)),
                icon: const Icon(Icons.fact_check_outlined),
                label: const Text('Xem minh chứng và xác nhận nhận'),
              ),
            ],
            if (details.canPrepareDirectHandover) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const Key('prepare-direct-handover'),
                onPressed: () => open(AppRoutes.prepareHandover(handover.id)),
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Tiếp tục chuẩn bị bàn giao'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
