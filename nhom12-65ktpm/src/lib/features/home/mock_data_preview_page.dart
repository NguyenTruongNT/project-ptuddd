import '../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_routes.dart';
import '../../core/providers/mock_query_providers.dart';
import '../transactions/domain/transaction_labels.dart';
import '../../design_system/widgets/study_async_view.dart';

// Trang dành riêng cho người phát triển: xem repository mock đọc dữ liệu.
// Không có hành động duyệt yêu cầu, giao sách hay cập nhật trạng thái.
class MockDataPreviewPage extends ConsumerWidget {
  const MockDataPreviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listings = ref.watch(publishedListingsProvider);
    final materials = ref.watch(myMaterialsPreviewProvider);
    final transactions = ref.watch(myTransactionsPreviewProvider);

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.demoData)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(AppLocalizations.of(context)!.demoDataDisclaimer),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.demoPublicListings,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          StudyAsyncView(
            value: listings,
            isEmpty: (items) => items.isEmpty,
            onRetry: () => ref.invalidate(publishedListingsProvider),
            builder: (items) => Column(
              children: [
                for (final item in items)
                  ListTile(
                    title: Text(item.title),
                    subtitle: Text(
                      item.isReserved
                          ? AppLocalizations.of(context)!.demoReserved
                          : AppLocalizations.of(context)!.demoViewDetails,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        context.push(AppRoutes.listingDetails(item.listingId)),
                  ),
              ],
            ),
          ),
          const Divider(height: 32),
          Text(
            AppLocalizations.of(context)!.demoAccountMaterials,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          StudyAsyncView(
            value: materials,
            isEmpty: (items) => items.isEmpty,
            onRetry: () => ref.invalidate(myMaterialsPreviewProvider),
            builder: (items) => Column(
              children: [
                for (final item in items)
                  ListTile(
                    title: Text(item.title),
                    subtitle: Text(item.subject),
                  ),
              ],
            ),
          ),
          const Divider(height: 32),
          Text(
            AppLocalizations.of(context)!.demoAccountTransactions,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          StudyAsyncView(
            value: transactions,
            isEmpty: (items) => items.isEmpty,
            onRetry: () => ref.invalidate(myTransactionsPreviewProvider),
            builder: (items) => Column(
              children: [
                for (final item in items)
                  ListTile(
                    title: Text(
                      AppLocalizations.of(context)!
                          .demoTransaction((item.id).toString()),
                    ),
                    subtitle: Text(
                      AppLocalizations.of(context)!.commonStatusValue(
                        statusLabelVi(
                          item.transaction.status,
                          l10n: AppLocalizations.of(context)!,
                        ),
                      ),
                    ),
                    onTap: () =>
                        context.push(AppRoutes.transactionDetails(item.id)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
