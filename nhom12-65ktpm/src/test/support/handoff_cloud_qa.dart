import 'dart:convert';
import 'dart:io';

/// Công cụ QA ở host; không thuộc ứng dụng hoặc cung cấp endpoint test trên Cloud.
/// Workflow Cloud không cho service_role sửa bảng trực tiếp qua Data API, nên
/// cleanup dùng kết nối CLI quản trị và chỉ nhận UUID của lần chạy hiện tại.
class HandoffCloudQa {
  HandoffCloudQa(this.suffix) {
    uuid(suffix);
  }

  final String suffix;

  String uuid(String value) {
    if (!RegExp(r'^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$')
        .hasMatch(value)) {
      throw const FormatException('QA chỉ nhận UUID do test tạo.');
    }
    return "'$value'::uuid";
  }

  Future<void> cleanup(List<String> users, List<String> materials) async {
    if (users.isEmpty) return;
    if (users.length > 4 || users.toSet().length != users.length) {
      throw const FormatException('Sai phạm vi account QA.');
    }
    final actors = 'array[${users.map(uuid).join(',')}]::uuid[]';
    final books = 'array[${materials.map(uuid).join(',')}]::uuid[]';
    final file = File('.dart_tool/handoff-$suffix-cleanup.sql');
    await file.writeAsString('''
do \$\$
declare actors uuid[] := $actors; books uuid[] := $books;
  txns uuid[]; v_listing_ids uuid[]; tasks uuid[]; v_issue_ids uuid[];
begin
  if (select count(*) from auth.users where id=any(actors)) <> cardinality(actors)
    or exists(select 1 from auth.users where id=any(actors)
      and email not in ('handoff-0-$suffix@example.test','handoff-1-$suffix@example.test',
        'handoff-2-$suffix@example.test','handoff-3-$suffix@example.test')) then
    raise exception 'QA account scope mismatch'; end if;
  if exists(select 1 from public.materials where id=any(books)
      and (not(owner_id=any(actors)) or not(holder_id=any(actors))))
    or exists(select 1 from public.transactions where material_id=any(books)
      and (not(owner_at_acceptance=any(actors)) or not(receiver_id=any(actors))))
    or exists(select 1 from public.listings where material_id=any(books)
      and not(created_by=any(actors))) then
    raise exception 'QA domain scope mismatch'; end if;
  select coalesce(array_agg(id),'{}'::uuid[]) into txns
    from public.transactions where material_id=any(books);
  select coalesce(array_agg(id),'{}'::uuid[]) into v_listing_ids
    from public.listings where material_id=any(books);
  select coalesce(array_agg(id),'{}'::uuid[]) into tasks
    from public.delivery_tasks where transaction_id=any(txns);
  select coalesce(array_agg(id),'{}'::uuid[]) into v_issue_ids
    from public.issues where transaction_id=any(txns);
  delete from public.issue_consents where issue_id=any(v_issue_ids);
  delete from public.issue_events where issue_id=any(v_issue_ids);
  delete from public.issues where id=any(v_issue_ids);
  delete from public.handover_evidence where handover_id in
    (select id from public.handovers where transaction_id=any(txns));
  update public.delivery_tasks set return_handover_id=null where id=any(tasks);
  delete from public.handovers where transaction_id=any(txns);
  delete from public.delivery_applications where task_id=any(tasks);
  delete from public.courier_ratings where task_id=any(tasks);
  delete from public.delivery_tasks where id=any(tasks);
  delete from public.borrowing_records where transaction_id=any(txns);
  delete from public.payment_confirmations where transaction_id=any(txns);
  delete from public.transaction_cancellations where transaction_id=any(txns);
  delete from public.transaction_events where transaction_id=any(txns);
  delete from public.transactions where id=any(txns);
  delete from public.exchange_requests where listing_id=any(v_listing_ids);
  delete from public.listing_snapshot_images where listing_id=any(v_listing_ids);
  delete from public.listings where id=any(v_listing_ids);
  delete from public.material_qr_credentials where material_id=any(books);
  delete from public.material_images where material_id=any(books);
  delete from public.material_image_uploads where actor_id=any(actors);
  delete from public.materials where id=any(books);
  delete from public.notifications where recipient_id=any(actors);
  delete from public.command_receipts where actor_id=any(actors);
end \$\$;
select true as cleaned;
''');
    final result = await Process.run('npx.cmd', [
      'supabase@3.3.0',
      'db',
      'query',
      '--remote=dacrjfgleursgtnzeoix',
      '--yes',
      '--file',
      file.path,
      '--output-format',
      'json',
    ]);
    if (result.exitCode != 0) {
      // File phục hồi chỉ chứa UUID; không ghi password, JWT hoặc key quản trị.
      await File('${file.path}.log')
          .writeAsString('${result.stdout}\n${result.stderr}');
      throw StateError('Cleanup Cloud chưa đạt; xem ${file.path}.log');
    }
    final decoded = jsonDecode(result.stdout as String) as Map<String, dynamic>;
    if ((decoded['rows'] as List).single['cleaned'] != true) {
      throw StateError('Cleanup Cloud chưa có ACK.');
    }
  }
}
