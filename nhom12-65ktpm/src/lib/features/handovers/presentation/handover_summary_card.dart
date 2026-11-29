import 'package:flutter/material.dart';

import '../../../core/contracts/models/handover.dart';
import '../../../design_system/widgets/detail_section.dart';

class HandoverSummaryCard extends StatelessWidget {
  const HandoverSummaryCard({
    super.key,
    required this.handover,
    required this.viewer,
    required this.statusLabel,
    required this.statusColor,
  });
  final Handover handover;
  final String viewer, statusLabel;
  final Color statusColor;
  @override
  Widget build(BuildContext context) => DetailSection(
    title: handover.materialTitle ?? 'Thông tin bàn giao',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Chip(
            label: Text(statusLabel),
            backgroundColor: statusColor.withValues(alpha: .1),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Người giao: ${participantLabel(handover.fromUserId, handover.fromName, viewer)}',
        ),
        const SizedBox(height: 8),
        Text(
          'Người nhận: ${participantLabel(handover.toUserId, handover.toName, viewer)}',
        ),
        SupportReference(
          references: {
            'Mã bàn giao': handover.id,
            'Mã giao dịch': handover.transactionId,
          },
        ),
      ],
    ),
  );
}
