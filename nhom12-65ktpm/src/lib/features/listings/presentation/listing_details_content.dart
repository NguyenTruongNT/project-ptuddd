import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/app_routes.dart';
import '../../../core/contracts/listing_workspace.dart';
import '../../../design_system/widgets/detail_section.dart';
import '../../../l10n/app_localizations.dart';
import '../../materials/presentation/material_widgets.dart';
import 'listing_widgets.dart';
import 'publish_page.dart';

class ListingDetailsContent extends StatefulWidget {
  const ListingDetailsContent({super.key, required this.details});
  final ListingDetails details;
  @override
  State<ListingDetailsContent> createState() => _ListingDetailsContentState();
}

class _ListingDetailsContentState extends State<ListingDetailsContent> {
  int _photo = 0;
  @override
  Widget build(BuildContext context) {
    final d = widget.details;
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final policy = d.borrowPolicy;
    final card = d.card;
    // Thanh hành động luôn nhìn thấy; quyền vẫn lấy từ read model của server.
    final action = card.isOwner
        ? FilledButton(
            onPressed: () =>
                context.push(listingFormLocation(listingId: card.listingId)),
            child: Text(t.listingManage),
          )
        : card.hasPendingRequest
        ? OutlinedButton(
            onPressed: () => context.push(AppRoutes.requestCenter),
            child: Text(t.listingOwnRequest),
          )
        : FilledButton(
            onPressed: card.isRequestable
                ? () => context.push(AppRoutes.createRequest(card.listingId))
                : null,
            child: Text(card.isReserved ? t.listingReserved : t.listingRequest),
          );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (d.images.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: ColoredBox(
                        color: theme.colorScheme.surfaceContainerLow,
                        child: AspectRatio(
                          aspectRatio: 1.5,
                          child: Stack(
                            children: [
                              PageView(
                                onPageChanged: (i) =>
                                    setState(() => _photo = i),
                                children: [
                                  for (final image in d.images)
                                    InkWell(
                                      onTap: () => showDialog<void>(
                                        context: context,
                                        builder: (c) => Dialog.fullscreen(
                                          child: Scaffold(
                                            appBar: AppBar(
                                              title: Text(
                                                AppLocalizations.of(c)!
                                                    .listingPhotosSection,
                                              ),
                                              leading: CloseButton(
                                                onPressed: () =>
                                                    Navigator.pop(c),
                                              ),
                                            ),
                                            body: Center(
                                              child: InteractiveViewer(
                                                child: MaterialPhotoView(
                                                  url: image.url,
                                                  fit: BoxFit.contain,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      child: MaterialPhotoView(
                                        url: image.url,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                ],
                              ),
                              Positioned(
                                right: 12,
                                bottom: 12,
                                child: Chip(
                                  label: Text(
                                    '${_photo + 1}/${d.images.length}',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  Text(card.title, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(card.subject, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(label: Text(offerLabel(card.offerType, t))),
                      if (card.condition.isNotEmpty)
                        Chip(label: Text(card.condition)),
                    ],
                  ),
                  if (card.askingPriceVnd != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        NumberFormat.currency(
                          locale: 'vi_VN',
                          symbol: '₫',
                          decimalDigits: 0,
                        ).format(card.askingPriceVnd),
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                  if (card.isReserved)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: MaterialNotice(
                        AppLocalizations.of(context)!.listingReservedHint,
                      ),
                    ),
                  const SizedBox(height: 20),
                  DetailSection(
                    title: AppLocalizations.of(context)!.listingOwnerSection,
                    child: Row(
                      children: [
                        const CircleAvatar(child: Icon(Icons.person_outline)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            d.ownerName.trim().isEmpty
                                ? AppLocalizations.of(context)!.commonMember
                                : d.ownerName,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (d.materialDescription?.trim().isNotEmpty ?? false) ...[
                    const SizedBox(height: 16),
                    DetailSection(
                      title: AppLocalizations.of(context)!
                          .listingMaterialIntroduction,
                      child: Text(d.materialDescription!),
                    ),
                  ],
                  if (d.description?.trim().isNotEmpty ?? false) ...[
                    const SizedBox(height: 16),
                    DetailSection(
                      title: AppLocalizations.of(context)!
                          .listingOwnerInformation,
                      child: Text(d.description!),
                    ),
                  ],
                  if (policy != null) ...[
                    const SizedBox(height: 16),
                    DetailSection(
                      title: AppLocalizations.of(context)!.listingBorrowTerms,
                      child: Text(
                        AppLocalizations.of(context)!.listingBorrowTermsHint(
                          (policy.minDays).toString(),
                          (policy.maxDays).toString(),
                        ),
                      ),
                    ),
                  ],
                  if (d.meetingArea?.trim().isNotEmpty ?? false) ...[
                    const SizedBox(height: 16),
                    DetailSection(
                      title: AppLocalizations.of(context)!
                          .listingMeetingAreaSection,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(d.meetingArea!),
                          const SizedBox(height: 8),
                          Text(
                            AppLocalizations.of(context)!
                                .listingMeetingPointHint,
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (d.isbn?.isNotEmpty ?? false)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text('ISBN: ${d.isbn}'),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(width: double.infinity, child: action),
            ),
          ],
        ),
      ),
    );
  }
}
