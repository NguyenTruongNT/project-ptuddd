import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../design_system/widgets/feature_scaffold.dart';
import '../providers/listing_providers.dart';
import 'listing_widgets.dart';
import 'listing_details_content.dart';

// Bề mặt đọc tối thiểu của contract ngày 3; Khanh tiếp tục module SCR-06/Request.
class ListingDetailsPage extends ConsumerWidget {
  const ListingDetailsPage({super.key, required this.listingId});
  final String listingId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final data = ref.watch(listingDetailsProvider(listingId));
    return FeatureScaffold(
      title: t.listingDetailsTitle,
      fallbackLocation: AppRoutes.publishTab,
      actions: [
        IconButton(
          onPressed: () => ref.invalidate(listingDetailsProvider(listingId)),
          icon: const Icon(Icons.refresh),
          tooltip: t.listingRetry,
        ),
      ],
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ListingErrorView(
          message: listingError(e, t),
          onRetry: () => ref.invalidate(listingDetailsProvider(listingId)),
        ),
        data: (d) {
          if (d == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(t.listingNotFound),
              ),
            );
          }
          return ListingDetailsContent(details: d);
        },
      ),
    );
  }
}
