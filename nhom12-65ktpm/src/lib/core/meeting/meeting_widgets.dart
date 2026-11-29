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
          title: const Text('Dùng vị trí này làm điểm hẹn?'),
          content: Text(
            'Tọa độ ${coords.$1.toStringAsFixed(6)}, ${coords.$2.toStringAsFixed(6)}.\nHãy nhập thêm địa chỉ hoặc mốc dễ tìm.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Bỏ qua'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Dùng vị trí này'),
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
                  ? e.message
                  : 'Không lấy được vị trí. Bạn vẫn có thể nhập địa chỉ.',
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
          hintText: 'Địa chỉ và mốc dễ nhận biết',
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
            ? 'Vui lòng nhập điểm hẹn.'
            : value.trim().runes.length > 500
            ? 'Tối đa 500 ký tự.'
            : null,
      ),
      Wrap(
        spacing: 8,
        children: [
          TextButton.icon(
            onPressed: _busy ? null : _locate,
            icon: const Icon(Icons.my_location),
            label: Text(_busy ? 'Đang lấy vị trí…' : 'Dùng vị trí của tôi'),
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
              child: const Text('Bỏ tọa độ'),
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
    this.title = 'Điểm hẹn bàn giao',
    this.emptyMessage = 'Chưa thiết lập điểm hẹn',
  });
  final String title;
  final String emptyMessage;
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
        const SnackBar(
          content: Text('Không mở được bản đồ. Bạn có thể sao chép địa chỉ.'),
        ),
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
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          if (meeting == null) Text(emptyMessage),
          if (meeting != null) ...[
            for (final entry in [
              (
                meeting!.dropoff == null ? 'Điểm gặp' : 'Điểm lấy',
                meeting!.pickup,
              ),
              if (meeting!.dropoff != null) ('Điểm giao', meeting!.dropoff!),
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
                    label: const Text('Sao chép địa chỉ'),
                  ),
                  TextButton.icon(
                    onPressed: () => _directions(context, ref, entry.$2),
                    icon: const Icon(Icons.directions),
                    label: const Text('Mở chỉ đường'),
                  ),
                ],
              ),
            ],
            if (meeting!.note?.isNotEmpty ?? false)
              Text('Ghi chú: ${meeting!.note}'),
          ],
          if (onEdit != null)
            TextButton(
              onPressed: onEdit,
              child: Text(
                meeting == null ? 'Thiết lập điểm hẹn' : 'Sửa điểm hẹn',
              ),
            ),
        ],
      ),
    ),
  );
}
