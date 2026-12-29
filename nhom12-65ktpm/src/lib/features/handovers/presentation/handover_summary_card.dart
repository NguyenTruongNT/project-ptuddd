import '../../../l10n/app_localizations.dart';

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
    title:
        handover.materialTitle ??
        AppLocalizations.of(context)!.handoverInformation,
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
          AppLocalizations.of(context)!.handoverSenderValue(
            (participantLabel(
              handover.fromUserId,
              handover.fromName,
              viewer,
              l10n: AppLocalizations.of(context)!,
            )).toString(),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AppLocalizations.of(context)!.handoverReceiverValue(
            (participantLabel(
              handover.toUserId,
              handover.toName,
              viewer,
              l10n: AppLocalizations.of(context)!,
            )).toString(),
          ),
        ),
        SupportReference(
          references: {
            AppLocalizations.of(context)!.handoverReference: handover.id,
            AppLocalizations.of(context)!.transactionReference:
                handover.transactionId,
          },
        ),
      ],
    ),
  );
}
