import '../../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_session_providers.dart';
import '../../../core/contracts/command_result.dart';
import '../../../core/contracts/domain_enums.dart';
import '../../../core/contracts/models/handover.dart';
import '../../../core/contracts/models/meeting.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/meeting/meeting_widgets.dart';
import '../../../core/providers/mock_query_providers.dart';
import '../../transactions/domain/idempotency_key.dart';
import '../../transactions/providers/transaction_providers.dart';
import '../providers/handover_providers.dart';

class HandoverMeetingPanel extends ConsumerWidget {
  const HandoverMeetingPanel({super.key, required this.handover});
  final Handover handover;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canEdit =
        handover.status == HandoverStatus.pending &&
        handover.deliveryTaskId == null &&
        handover.fromUserId == ref.watch(demoViewerIdProvider);
    return MeetingDetailsCard(
      meeting: handover.meeting,
      onEdit: canEdit
          ? () => showDialog<void>(
              context: context,
              builder: (_) => _MeetingDialog(handover: handover),
            )
          : null,
    );
  }
}

class _MeetingDialog extends ConsumerStatefulWidget {
  const _MeetingDialog({required this.handover});
  final Handover handover;
  @override
  ConsumerState<_MeetingDialog> createState() => _MeetingDialogState();
}

class _MeetingDialogState extends ConsumerState<_MeetingDialog> {
  final _form = GlobalKey<FormState>();
  late final _address = TextEditingController(
    text: widget.handover.meeting?.pickup.description,
  );
  late final _note = TextEditingController(text: widget.handover.meeting?.note);
  MeetingPoint? _point;
  String? _key;
  String Function(AppLocalizations)? _error;
  MeetingDetails? _pending;
  bool _busy = false;
  @override
  void dispose() {
    _address.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    _pending ??= MeetingDetails(
      pickup:
          _point ??
          MeetingPoint(
            description: _address.text,
            latitude: widget.handover.meeting?.pickup.latitude,
            longitude: widget.handover.meeting?.pickup.longitude,
          ),
      note: _note.text,
    );
    _key ??= newIdempotencyKey();
    final actor = ref.read(sessionBoundaryProvider);
    setState(() {
      _busy = true;
      _error = null;
    });
    CommandResult<Handover> result;
    try {
      result = await ref
          .read(handoverRepositoryProvider)
          .setMeeting(widget.handover.id, _pending!, idempotencyKey: _key!);
    } catch (_) {
      result = CommandError(DomainErrorCode.timeoutUnknown, '');
    }
    if (!mounted || actor != ref.read(sessionBoundaryProvider)) return;
    setState(() => _busy = false);
    switch (result) {
      case CommandOk():
        refreshHandover(ref, widget.handover.id);
        refreshTransaction(ref, widget.handover.transactionId);
        Navigator.pop(context);
      case CommandError(:final code, :final safeMessage):
        setState(() {
          _error = (t) => domainErrorMessage(code, safeMessage, t);
          if (code != DomainErrorCode.timeoutUnknown &&
              code != DomainErrorCode.networkUnavailable) {
            _key = null;
            _pending = null;
          }
        });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(AppLocalizations.of(context)!.meetingAgreedTitle),
    content: SizedBox(
      width: 440,
      child: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AbsorbPointer(
                absorbing: _busy || _key != null,
                child: Column(
                  children: [
                    MeetingPointInput(
                      controller: _address,
                      label: AppLocalizations.of(context)!.meetingSharedPoint,
                      initialPoint: widget.handover.meeting?.pickup,
                      onChanged: (p) => _point = p,
                    ),
                    TextFormField(
                      controller: _note,
                      maxLength: 500,
                      maxLines: 3,
                      validator: (v) => (v?.trim().runes.length ?? 0) > 500
                          ? AppLocalizations.of(context)!.meetingMaxLength
                          : null,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)!
                            .meetingNoteField,
                      ),
                    ),
                  ],
                ),
              ),
              if (_error != null) Text(_error!(AppLocalizations.of(context)!)),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: Text(AppLocalizations.of(context)!.commonCloseAction),
      ),
      FilledButton(
        onPressed: _busy ? null : _save,
        child: Text(
          _busy
              ? AppLocalizations.of(context)!.meetingSaving
              : _key == null
              ? AppLocalizations.of(context)!.meetingSave
              : AppLocalizations.of(context)!.commonRetryAction,
        ),
      ),
    ],
  );
}
