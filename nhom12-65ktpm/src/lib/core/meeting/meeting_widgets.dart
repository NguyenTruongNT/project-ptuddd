import '../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../contracts/models/meeting.dart';
import 'meeting_services.dart';

/// Một field dùng chung cho điểm gặp trực tiếp và hai điểm giao hộ.
class MeetingPointInput extends ConsumerStatefulWidget {
  const MeetingPointInput({
    super.key,
    required this.controller,
    required this.label,
    required this.onChanged,
    this.initialPoint,
  });
  final TextEditingController controller;
  final String label;
  final MeetingPoint? initialPoint;
  final ValueChanged<MeetingPoint> onChanged;
  @override
  ConsumerState<MeetingPointInput> createState() => _MeetingPointInputState();
}

class _MeetingPointInputState extends ConsumerState<MeetingPointInput> {
  double? _lat, _lng;
  bool _busy = false;
  @override
  void initState() {
    super.initState();
    _lat = widget.initialPoint?.latitude;
    _lng = widget.initialPoint?.longitude;
  }

  void _changed() => widget.onChanged(
    MeetingPoint(
      description: widget.controller.text,
      latitude: _lat,
      longitude: _lng,
    ),
  );
  Future<void> _locate() async {
    setState(() => _busy = true);
    try {
      final coords = await ref.read(meetingLocationProvider)();
      if (!mounted) return;
      // Xác nhận điểm hiện tại trước khi đính kèm, không âm thầm lấy làm nơi hẹn.
      final accepted = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(AppLocalizations.of(ctx)!.meetingUseLocationTitle),
          content: Text(
            AppLocalizations.of(ctx)!.meetingCoordinatesHint(
              (coords.$1.toStringAsFixed(6)).toString(),
              (coords.$2.toStringAsFixed(6)).toString(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(AppLocalizations.of(ctx)!.meetingSkip),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(AppLocalizations.of(ctx)!.meetingUseLocation),
            ),
          ],
        ),
      );
      if (!mounted || accepted != true) return;
      setState(() {
        _lat = coords.$1;
        _lng = coords.$2;
      });
      _changed();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e is MeetingLocationException
                  ? e.code == 'disabled'
                        ? AppLocalizations.of(context)!.meetingLocationDisabled
                        : AppLocalizations.of(context)!.meetingLocationDenied
                  : AppLocalizations.of(context)!.meetingLocationError,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TextFormField(
        controller: widget.controller,
        maxLength: 500,
        maxLines: 2,
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: AppLocalizations.of(context)!.meetingAddressHint,
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) {
          // Sửa địa chỉ làm mất tọa độ cũ để tránh chỉ đường tới nơi khác.
          setState(() {
            _lat = null;
            _lng = null;
          });
          _changed();
        },
        validator: (value) => value == null || value.trim().isEmpty
            ? AppLocalizations.of(context)!.meetingPointRequired
            : value.trim().runes.length > 500
            ? AppLocalizations.of(context)!.meetingMaxLength
            : null,
      ),
      Wrap(
        spacing: 8,
        children: [
          TextButton.icon(
            onPressed: _busy ? null : _locate,
            icon: const Icon(Icons.my_location),
            label: Text(
              _busy
                  ? AppLocalizations.of(context)!.meetingLocating
                  : AppLocalizations.of(context)!.meetingUseMyLocation,
            ),
          ),
          if (_lat != null)
            TextButton(
              onPressed: () {
                setState(() {
                  _lat = null;
                  _lng = null;
                });
                _changed();
              },
              child: Text(
                AppLocalizations.of(context)!.meetingRemoveCoordinates,
              ),
            ),
        ],
      ),
      if (_lat != null)
        Text('GPS: ${_lat!.toStringAsFixed(6)}, ${_lng!.toStringAsFixed(6)}'),
    ],
  );
}

class MeetingDetailsCard extends ConsumerWidget {
  const MeetingDetailsCard({
    super.key,
    required this.meeting,
    this.onEdit,
    this.title,
    this.emptyMessage,
  });
  final String? title;
  final String? emptyMessage;
  final MeetingDetails? meeting;
  final VoidCallback? onEdit;
  Future<void> _directions(
    BuildContext context,
    WidgetRef ref,
    MeetingPoint point,
  ) async {
    try {
      if (await ref.read(meetingDirectionsProvider)(
        meetingDirectionsUri(point),
      )) {
        return;
      }
    } catch (_) {
      /* Hiện địa chỉ để sao chép bên dưới. */
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.meetingMapError)),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title ?? AppLocalizations.of(context)!.meetingHandoverTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (meeting == null)
            Text(emptyMessage ?? AppLocalizations.of(context)!.meetingNotSet),
          if (meeting != null) ...[
            for (final entry in [
              (
                meeting!.dropoff == null
                    ? AppLocalizations.of(context)!.meetingSharedLabel
                    : AppLocalizations.of(context)!.meetingPickupLabel,
                meeting!.pickup,
              ),
              if (meeting!.dropoff != null)
                (
                  AppLocalizations.of(context)!.meetingDropoffLabel,
                  meeting!.dropoff!,
                ),
            ]) ...[
              const SizedBox(height: 8),
              Text('${entry.$1}: ${entry.$2.description}'),
              if (entry.$2.latitude != null)
                Text(
                  'GPS: ${entry.$2.latitude!.toStringAsFixed(6)}, ${entry.$2.longitude!.toStringAsFixed(6)}',
                ),
              Wrap(
                spacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: () => Clipboard.setData(
                      ClipboardData(text: entry.$2.description),
                    ),
                    icon: const Icon(Icons.copy),
                    label: Text(
                      AppLocalizations.of(context)!.meetingCopyAddress,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _directions(context, ref, entry.$2),
                    icon: const Icon(Icons.directions),
                    label: Text(
                      AppLocalizations.of(context)!.meetingDirections,
                    ),
                  ),
                ],
              ),
            ],
            if (meeting!.note?.isNotEmpty ?? false)
              Text(
                AppLocalizations.of(context)!
                    .meetingNoteValue((meeting!.note).toString()),
              ),
          ],
          if (onEdit != null)
            TextButton(
              onPressed: onEdit,
              child: Text(
                meeting == null
                    ? AppLocalizations.of(context)!.meetingSetup
                    : AppLocalizations.of(context)!.meetingEdit,
              ),
            ),
        ],
      ),
    ),
  );
}
