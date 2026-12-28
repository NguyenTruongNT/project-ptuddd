import '../../../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';

import '../../../../core/contracts/models/delivery.dart';
import '../../domain/delivery_labels.dart';

/// Thẻ hiển thị tóm tắt nhiệm vụ giao hộ trong danh sách SCR-15
class DeliveryTaskCard extends StatelessWidget {
  const DeliveryTaskCard({super.key, required this.task, required this.onTap});

  final DeliveryTask task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = deliveryStatusColor(task.status);
    final statusLabel = deliveryStatusLabelVi(
      task.status,
      l10n: AppLocalizations.of(context)!,
    );

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.title ??
                    AppLocalizations.of(context)!.deliveryMaterialTask,
                style: theme.textTheme.titleMedium,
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
                child: Text(statusLabel, style: TextStyle(color: statusColor)),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.swap_horiz, size: 18, color: Colors.grey),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.deliveryTrackPickupDropoff,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.person_pin_circle_outlined,
                    size: 18,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      task.assignedCourierId == null
                          ? AppLocalizations.of(context)!.deliveryNoCourier
                          : AppLocalizations.of(context)!.deliveryCourierValue(
                              (task.courierName ??
                                      AppLocalizations.of(context)!
                                          .deliveryAssignedFallback)
                                  .toString(),
                            ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  AppLocalizations.of(context)!.deliveryViewDetails,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
