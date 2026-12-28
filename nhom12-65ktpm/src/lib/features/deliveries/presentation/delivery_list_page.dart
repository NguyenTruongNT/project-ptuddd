import '../../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../core/contracts/domain_enums.dart';
import '../../../core/contracts/models/delivery.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/providers/mock_query_providers.dart';
import '../../../design_system/widgets/study_empty.dart';
import '../../../design_system/widgets/study_error.dart';
import '../../../design_system/widgets/study_loading.dart';
import '../domain/delivery_labels.dart';
import '../providers/delivery_providers.dart';
import 'widgets/delivery_task_card.dart';

/// SCR-15 – Danh sách giao hộ (UI-11). Phụ trách: Vũ Hải Đăng.
/// Gồm 4 tab phân loại: Có thể nhận (OPEN), Đã ứng tuyển, Đang giao, Lịch sử.
class DeliveryListPage extends ConsumerWidget {
  const DeliveryListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currentUserId = ref.watch(demoViewerIdProvider);
    final myTasksAsync = ref.watch(myDeliveryTasksProvider);
    final availableTasksAsync = ref.watch(availableDeliveryTasksProvider);

    final router = GoRouter.of(context);
    void handleBack() {
      if (router.canPop()) {
        router.pop();
      } else {
        router.go(AppRoutes.profile);
      }
    }

    return PopScope(
      canPop: router.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) handleBack();
      },
      child: DefaultTabController(
        length: DeliveryTab.values.length,
        child: Scaffold(
          appBar: AppBar(
            leading: BackButton(onPressed: handleBack),
            title: Text(AppLocalizations.of(context)!.deliveryTasksTitle),
            actions: [
              IconButton(
                tooltip: AppLocalizations.of(context)!.commonRefresh,
                icon: const Icon(Icons.refresh),
                onPressed: () => refreshDeliveries(ref),
              ),
            ],
            bottom: TabBar(
              isScrollable: true,
              tabs: [
                for (final tab in DeliveryTab.values)
                  Tab(
                    text: deliveryTabLabelVi(
                      tab,
                      l10n: AppLocalizations.of(context)!,
                    ),
                  ),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              // Tab 1: Có thể nhận (Nhiệm vụ OPEN đang tìm Courier)
              availableTasksAsync.when(
                loading: () => const StudyLoading(),
                error: (err, stack) => StudyError(
                  message: err is AppError
                      ? domainErrorMessage(
                          err.code,
                          err.safeMessage,
                          AppLocalizations.of(context)!,
                        )
                      : AppLocalizations.of(context)!.commonLoadFailed,
                  onRetry: () => ref.invalidate(availableDeliveryTasksProvider),
                ),
                data: (availableList) {
                  if (availableList.isEmpty) {
                    return StudyEmpty(
                      message: AppLocalizations.of(context)!
                          .deliveryEmptyAvailable,
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: availableList.length,
                    itemBuilder: (context, index) {
                      final summary = availableList[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: theme.colorScheme.primary
                                .withValues(alpha: 0.1),
                            child: Icon(
                              Icons.local_shipping,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          title: Text(
                            // Public summaries deliberately contain a generic task title.
                            AppLocalizations.of(context)!.deliveryMaterialTask,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            AppLocalizations.of(context)!
                                .deliveryLookingForCourier,
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push(
                            AppRoutes.deliveryDetails(summary.id),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),

              // Tab 2: Đã ứng tuyển
              myTasksAsync.when(
                loading: () => const StudyLoading(),
                error: (err, stack) => StudyError(
                  message: err is AppError
                      ? domainErrorMessage(
                          err.code,
                          err.safeMessage,
                          AppLocalizations.of(context)!,
                        )
                      : AppLocalizations.of(context)!.commonLoadFailed,
                  onRetry: () => ref.invalidate(myDeliveryTasksProvider),
                ),
                data: (allTasks) {
                  final appliedTasks = allTasks
                      .where(
                        (t) =>
                            t.status == DeliveryTaskStatus.open &&
                            t.senderId != currentUserId &&
                            t.finalReceiverId != currentUserId,
                      )
                      .toList();
                  if (appliedTasks.isEmpty) {
                    return StudyEmpty(
                      message: AppLocalizations.of(context)!
                          .deliveryEmptyApplications,
                    );
                  }
                  return _buildTaskList(appliedTasks, context);
                },
              ),

              // Tab 3: Đang giao (Assigned / PickedUp / DeliveryPendingConfirmation)
              myTasksAsync.when(
                loading: () => const StudyLoading(),
                error: (err, stack) => StudyError(
                  message: err is AppError
                      ? domainErrorMessage(
                          err.code,
                          err.safeMessage,
                          AppLocalizations.of(context)!,
                        )
                      : AppLocalizations.of(context)!.commonLoadFailed,
                  onRetry: () => ref.invalidate(myDeliveryTasksProvider),
                ),
                data: (allTasks) {
                  final activeTasks = allTasks
                      .where(
                        (t) =>
                            t.status == DeliveryTaskStatus.assigned ||
                            t.status == DeliveryTaskStatus.pickedUp ||
                            t.status ==
                                DeliveryTaskStatus.deliveryPendingConfirmation,
                      )
                      .toList();
                  if (activeTasks.isEmpty) {
                    return StudyEmpty(
                      message: AppLocalizations.of(context)!
                          .deliveryEmptyActive,
                    );
                  }
                  return _buildTaskList(activeTasks, context);
                },
              ),

              // Tab 4: Lịch sử (Completed / Failed / Cancelled)
              myTasksAsync.when(
                loading: () => const StudyLoading(),
                error: (err, stack) => StudyError(
                  message: err is AppError
                      ? domainErrorMessage(
                          err.code,
                          err.safeMessage,
                          AppLocalizations.of(context)!,
                        )
                      : AppLocalizations.of(context)!.commonLoadFailed,
                  onRetry: () => ref.invalidate(myDeliveryTasksProvider),
                ),
                data: (allTasks) {
                  final historyTasks = allTasks
                      .where(
                        (t) =>
                            t.status == DeliveryTaskStatus.completed ||
                            t.status == DeliveryTaskStatus.failed ||
                            t.status == DeliveryTaskStatus.cancelled,
                      )
                      .toList();
                  if (historyTasks.isEmpty) {
                    return StudyEmpty(
                      message: AppLocalizations.of(context)!
                          .deliveryEmptyHistory,
                    );
                  }
                  return _buildTaskList(historyTasks, context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskList(List<DeliveryTask> tasks, BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return DeliveryTaskCard(
          task: task,
          onTap: () => context.push(AppRoutes.deliveryDetails(task.id)),
        );
      },
    );
  }
}
