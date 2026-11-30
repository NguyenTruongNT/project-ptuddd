-- Kiểm thử contract phối hợp bằng RPC sản phẩm và trigger thật, không sửa dữ
-- liệu demo: mọi fixture, receipt, Event và thông báo đều rollback cuối file.
begin;
create extension if not exists pgtap with schema extensions;
select extensions.no_plan();

insert into auth.users(id,email) select ('d5500000-0000-4000-8000-'||lpad(n::text,12,'0'))::uuid,
  'handoff-'||n||'@example.test' from generate_series(1,4) n;
insert into public.profiles(user_id,display_name)
  select id,'Nguoi QA' from auth.users where email in
    ('handoff-1@example.test','handoff-2@example.test','handoff-3@example.test','handoff-4@example.test');
insert into public.materials(id,owner_id,holder_id,title,subject,condition)
select ('e5500000-0000-4000-8000-'||lpad(n::text,12,'0'))::uuid,
 'd5500000-0000-4000-8000-000000000001','d5500000-0000-4000-8000-000000000001',
 'Sach ban giao','CNTT','Tot' from generate_series(1,3) n;
insert into public.listings(id,material_id,offer_type,status,asking_price_vnd,publication_snapshot)
select ('f5500000-0000-4000-8000-'||lpad(n::text,12,'0'))::uuid,
 ('e5500000-0000-4000-8000-'||lpad(n::text,12,'0'))::uuid,
 case n when 1 then 'BORROW' when 2 then 'SELL' else 'DONATE' end,'PUBLISHED',
 case when n=2 then 50000 else null end,
 '{"version":1,"title":"Sach ban giao","subject":"CNTT","condition":"Tot","images":[]}'::jsonb
from generate_series(1,3) n;
create temp table handoff_ctx(k text primary key,v jsonb);
grant all on handoff_ctx to authenticated;

-- Đầu vào Request, policy và retry được kiểm tra dưới JWT thật của actor.
set local role authenticated;
set local request.jwt.claim.sub='d5500000-0000-4000-8000-000000000002';
select extensions.is(public.create_exchange_request('bad',7,'invalid-id')->>'code','INVALID_INPUT','Chan Listing ID sai');
select extensions.is(public.create_exchange_request('f5500000-0000-4000-8000-000000000001',0,'days-0')->>'code','INVALID_INPUT','Chan 0 ngay');
select extensions.is(public.create_exchange_request('f5500000-0000-4000-8000-000000000001',31,'days-31')->>'code','INVALID_INPUT','Chan 31 ngay');
select extensions.is(public.create_exchange_request('f5500000-0000-4000-8000-000000000002',7,'sell-days')->>'code','INVALID_INPUT','SELL khong nhan so ngay');
insert into handoff_ctx values('r1',public.create_exchange_request('f5500000-0000-4000-8000-000000000001',7,'request-1'));
select extensions.is((select v->>'ok' from handoff_ctx where k='r1'),'true','B tao Request that');
select extensions.is(public.create_exchange_request('f5500000-0000-4000-8000-000000000001',7,'request-1'),(select v from handoff_ctx where k='r1'),'Retry tra nguyen receipt');
select extensions.is(public.create_exchange_request('f5500000-0000-4000-8000-000000000001',8,'request-1')->>'code','CONFLICT','Cung key khac payload bi chan');
select extensions.is(public.create_exchange_request('f5500000-0000-4000-8000-000000000001',7,'duplicate')->>'code','DUPLICATE_REQUEST','Chan Request PENDING trung');
set local request.jwt.claim.sub='d5500000-0000-4000-8000-000000000003';
insert into handoff_ctx values('r2',public.create_exchange_request('f5500000-0000-4000-8000-000000000001',30,'request-2'));
select extensions.is((select v->>'ok' from handoff_ctx where k='r2'),'true','Chap nhan bien 30 ngay');
set local request.jwt.claim.sub='d5500000-0000-4000-8000-000000000001';
select extensions.is(public.create_exchange_request('f5500000-0000-4000-8000-000000000003',null,'self')->>'code','FORBIDDEN','Owner khong gui cho minh');
select extensions.is((public.get_my_notifications()->>'unreadCount')::int,2,'Owner nhan 2 Request CREATED, retry khong trung');
insert into handoff_ctx values('txn',public.approve_exchange_request((select v->'data'->>'id' from handoff_ctx where k='r1'),'approve-1'));
select extensions.is((select v->>'ok' from handoff_ctx where k='txn'),'true','A duyet va tao Transaction');
select extensions.is(public.approve_exchange_request((select v->'data'->>'id' from handoff_ctx where k='r1'),'approve-1'),(select v from handoff_ctx where k='txn'),'Retry duyet khong tao them giao dich');
reset role;
select extensions.is((select count(*) from public.transactions where material_id='e5500000-0000-4000-8000-000000000001'),1::bigint,'Chi mot Transaction');
select extensions.is((select status from public.exchange_requests where id=(select (v->'data'->>'id')::uuid from handoff_ctx where k='r2')),'REJECTED','Request canh tranh bi tu choi');
select extensions.is((select count(*) from public.notifications where recipient_id='d5500000-0000-4000-8000-000000000002' and type='REQUEST_ACCEPTED'),1::bigint,'ACCEPTED khong bi gui trung tu TransactionEvent');
select extensions.is((select count(*) from public.notifications where recipient_id='d5500000-0000-4000-8000-000000000003' and type='REQUEST_REJECTED'),1::bigint,'Nguoi canh tranh nhan ket qua rieng');
select extensions.is((select owner_id=holder_id from public.materials where id='e5500000-0000-4000-8000-000000000001'),true,'Duyet chua thay holder');
select extensions.is((select terms_snapshot->'listing'->>'title' from public.transactions where material_id='e5500000-0000-4000-8000-000000000001'),'Sach ban giao','Giu namespace snapshot Listing');

-- Request thất bại/rollback không để lại thông báo rác.
savepoint request_rollback;
set local role authenticated;
set local request.jwt.claim.sub='d5500000-0000-4000-8000-000000000002';
do $$begin perform public.create_exchange_request('f5500000-0000-4000-8000-000000000003',null,'rolled-back'); end$$;
rollback to savepoint request_rollback;
select extensions.is((select count(*) from public.notifications where entity_id in (select id from public.exchange_requests where listing_id='f5500000-0000-4000-8000-000000000003')),0::bigint,'Rollback khong de lai thong bao');

-- Ma trận Handover/Issue: C chỉ của đúng chặng, đích không ép C mở SCR-14.
set local request.jwt.claim.sub='';
insert into public.delivery_tasks(id,transaction_id,sender_id,final_receiver_id,assigned_courier_id,status,pickup_description,dropoff_description)
values('c5500000-0000-4000-8000-000000000001',(select (v->'data'->'transaction'->>'id')::uuid from handoff_ctx where k='txn'),
 'd5500000-0000-4000-8000-000000000001','d5500000-0000-4000-8000-000000000002',null,'OPEN','Diem hen','Diem giao');
set local request.jwt.claim.sub='d5500000-0000-4000-8000-000000000001';
update public.delivery_tasks set assigned_courier_id='d5500000-0000-4000-8000-000000000003',status='ASSIGNED'
where id='c5500000-0000-4000-8000-000000000001';
select extensions.is((select count(*) from public.notifications where type='DELIVERY_ASSIGNED' and recipient_id='d5500000-0000-4000-8000-000000000003'),1::bigint,'C duoc chon nhan thong bao');
select extensions.is((select count(*) from public.notifications where recipient_id='d5500000-0000-4000-8000-000000000004'),0::bigint,'Nguoi ngoai khong nhan du lieu task');
insert into public.handovers(id,transaction_id,delivery_task_id,from_user_id,to_user_id,status)
values('a5500000-0000-4000-8000-000000000001',(select (v->'data'->'transaction'->>'id')::uuid from handoff_ctx where k='txn'),
 'c5500000-0000-4000-8000-000000000001','d5500000-0000-4000-8000-000000000001','d5500000-0000-4000-8000-000000000003','PENDING');
select extensions.throws_ok($$update public.handovers set status='AWAITING_RECEIVER_CONFIRMATION',verification_method='QR' where id='a5500000-0000-4000-8000-000000000001'$$,'P0001','EVIDENCE_REQUIRED','Khong cho Awaiting voi anh chua upload');
select extensions.throws_ok($$insert into public.handover_evidence(handover_id,uploaded_by,private_path) values('a5500000-0000-4000-8000-000000000001','d5500000-0000-4000-8000-000000000001','missing.jpg')$$,'P0001','EVIDENCE_UPLOAD_FAILED','Chan duong dan anh gia');
insert into storage.objects(bucket_id,name,owner,owner_id,metadata) values('studyshare-handover-evidence',
 'd5500000-0000-4000-8000-000000000001/a5500000-0000-4000-8000-000000000001/evidence.jpg',
 'd5500000-0000-4000-8000-000000000001','d5500000-0000-4000-8000-000000000001','{"mimetype":"image/jpeg","size":128}');
select extensions.throws_ok($$insert into public.handover_evidence(handover_id,uploaded_by,private_path) values('a5500000-0000-4000-8000-000000000001','d5500000-0000-4000-8000-000000000002','d5500000-0000-4000-8000-000000000001/a5500000-0000-4000-8000-000000000001/evidence.jpg')$$,'P0001','EVIDENCE_UPLOAD_FAILED','Chan anh do nguoi khac nop');
insert into public.handover_evidence(handover_id,uploaded_by,private_path)
values('a5500000-0000-4000-8000-000000000001','d5500000-0000-4000-8000-000000000001',
 'd5500000-0000-4000-8000-000000000001/a5500000-0000-4000-8000-000000000001/evidence.jpg');
update public.handovers set status='AWAITING_RECEIVER_CONFIRMATION',verification_method='QR' where id='a5500000-0000-4000-8000-000000000001';
select extensions.is((select count(*) from public.notifications where source_id='a5500000-0000-4000-8000-000000000001'),1::bigint,'Chi receiver nhan thong bao nop anh');
select extensions.is((select entity_type from public.notifications where source_id='a5500000-0000-4000-8000-000000000001'),'DELIVERY_TASK','C mo Task co quyen, khong mo Transaction');
insert into public.issues(id,transaction_id,handover_id,reporter_id,issue_type,reason)
values('b5500000-0000-4000-8000-000000000001',(select (v->'data'->'transaction'->>'id')::uuid from handoff_ctx where k='txn'),
 'a5500000-0000-4000-8000-000000000001','d5500000-0000-4000-8000-000000000001','OTHER','PRIVATE-REASON https://private.example/token=secret');
do $$begin
 perform private.ss_append_issue_event('b5500000-0000-4000-8000-000000000001','d5500000-0000-4000-8000-000000000001','ISSUE_OPENED','PRIVATE-REASON https://private.example/token=secret');
 perform private.ss_append_txn_event((select (v->'data'->'transaction'->>'id')::uuid from handoff_ctx where k='txn'),'d5500000-0000-4000-8000-000000000001','ISSUE_OPENED','PRIVATE-REASON');
end$$;
select extensions.is((select count(*) from public.notifications where type='ISSUE_OPENED' and entity_id='b5500000-0000-4000-8000-000000000001'),2::bigint,'Issue gui B/C, loai actor A va khong nhan doi tu txn event');
select extensions.is((select count(*) from public.notifications where preview_safe like '%PRIVATE-REASON%' or preview_safe like '%token=secret%'),0::bigint,'Preview khong lo ly do/URL rieng tu');

-- RPC mượn/trả không thay holder/hạn, kể cả retry, và tự sinh thông báo.
update public.transactions set status='BORROWING' where id=(select (v->'data'->'transaction'->>'id')::uuid from handoff_ctx where k='txn');
update public.materials set holder_id='d5500000-0000-4000-8000-000000000002' where id='e5500000-0000-4000-8000-000000000001';
insert into public.borrowing_records(transaction_id,started_at,due_date)
values((select (v->'data'->'transaction'->>'id')::uuid from handoff_ctx where k='txn'),now(),'2026-12-06');
set local role authenticated;
select extensions.is(public.request_borrow_return((select v->'data'->'transaction'->>'id' from handoff_ctx where k='txn'),'owner-return')->>'code','FORBIDDEN','A khong yeu cau tra thay B');
set local request.jwt.claim.sub='d5500000-0000-4000-8000-000000000002';
insert into handoff_ctx values('return',public.request_borrow_return((select v->'data'->'transaction'->>'id' from handoff_ctx where k='txn'),'return-1'));
select extensions.is((select v->>'ok' from handoff_ctx where k='return'),'true','B yeu cau tra thanh cong');
select extensions.is(public.request_borrow_return((select v->'data'->'transaction'->>'id' from handoff_ctx where k='txn'),'return-1')->>'event_id',(select v->>'event_id' from handoff_ctx where k='return'),'Retry tra cung Event');
reset role;
select extensions.is((select status from public.transactions where id=(select (v->'data'->'transaction'->>'id')::uuid from handoff_ctx where k='txn')),'RETURN_PENDING','Chi ghi y dinh tra');
select extensions.is((select holder_id::text from public.materials where id='e5500000-0000-4000-8000-000000000001'),'d5500000-0000-4000-8000-000000000002','Holder van la B');
select extensions.is((select due_date::text from public.borrowing_records where transaction_id=(select (v->'data'->'transaction'->>'id')::uuid from handoff_ctx where k='txn')),'2026-12-06','Han tra khong doi');
select extensions.is((select count(*) from public.notifications where type='RETURN_REQUESTED' and entity_id=(select (v->'data'->'transaction'->>'id')::uuid from handoff_ctx where k='txn')),1::bigint,'Return retry chi mot thong bao');

-- Hộp thư lớn + receipt bền vững, không phụ thuộc trang 100 dòng.
insert into public.notifications(recipient_id,type,entity_type,entity_id,preview_safe)
select 'd5500000-0000-4000-8000-000000000004','LEGACY','UNKNOWN',gen_random_uuid(),'Legacy'
from generate_series(1,105);
set local role authenticated;
set local request.jwt.claim.sub='d5500000-0000-4000-8000-000000000004';
select extensions.is(jsonb_array_length(public.get_my_notifications()->'items'),100,'Trang mac dinh toi da 100');
select extensions.is((public.get_my_notifications()->>'unreadCount')::int,105,'Tong chua doc khong bi cat');
select extensions.is(public.get_my_notifications()->>'hasMore','true','Co trang tiep theo');
select extensions.throws_ok($$select public.get_my_notifications(101,0)$$,'P0001','INVALID_INPUT','Chan limit qua 100');
select extensions.throws_ok($$select public.get_my_notifications(1,-1)$$,'P0001','INVALID_INPUT','Chan offset am');
insert into handoff_ctx values('read-all',public.mark_all_notifications_read('all-1'));
select extensions.is((select (v->'data'->>'count')::int from handoff_ctx where k='read-all'),105,'Mark all vuot qua trang 100');
reset role;
insert into public.notifications(id,recipient_id,type,entity_type,entity_id,preview_safe)
values('95500000-0000-4000-8000-000000000001','d5500000-0000-4000-8000-000000000004','NEW','REQUEST',gen_random_uuid(),'Moi');
set local role authenticated;
select extensions.is(public.mark_all_notifications_read('all-1'),(select v from handoff_ctx where k='read-all'),'Retry tra nguyen receipt cu');
select extensions.is((public.get_my_notifications()->>'unreadCount')::int,1,'Thong bao moi van chua doc');
select extensions.is(public.mark_all_notifications_read(' bad')->>'code','INVALID_INPUT','Key padded bi chan');
select extensions.is(public.mark_all_notifications_read(repeat('k',129))->>'code','INVALID_INPUT','Key qua dai bi chan');
select extensions.is(public.mark_notification_read('bad','read-1')->>'code','INVALID_INPUT','ID sai dinh dang bi chan');
insert into handoff_ctx values('read-one',public.mark_notification_read('95500000-0000-4000-8000-000000000001','read-1'));
select extensions.is((select v->>'ok' from handoff_ctx where k='read-one'),'true','Mark read co receipt');
select extensions.is(public.mark_notification_read('95500000-0000-4000-8000-000000000001','read-1'),(select v from handoff_ctx where k='read-one'),'Retry khong doi read_at');
select extensions.is(public.mark_notification_read('95500000-0000-4000-8000-000000000002','read-1')->>'code','CONFLICT','Key cu khac ID bi chan');
update public.notifications set read_at='2099-01-01' where id='95500000-0000-4000-8000-000000000001';
update public.notifications set read_at=null where id='95500000-0000-4000-8000-000000000001';
select extensions.is((select read_at::text from public.notifications where id='95500000-0000-4000-8000-000000000001'),(select v->'data'->>'read_at' from handoff_ctx where k='read-one')::timestamptz::text,'Legacy PATCH khong sua/xoa moc da doc');
set local request.jwt.claim.sub='d5500000-0000-4000-8000-000000000001';
select extensions.is(public.mark_notification_read('95500000-0000-4000-8000-000000000001','other')->>'code','FORBIDDEN','Nguoi khac khong danh dau doc');
select extensions.is(public.mark_notification_read('95500000-0000-4000-8000-000000000002','missing')->>'code','FORBIDDEN','ID khong ton tai tra cung loi');
select extensions.throws_ok($$select private.ss_notification_json('95500000-0000-4000-8000-000000000001')$$,'42501',null,'Client khong goi helper private');
reset role;
-- Cutover là bước riêng sau bàn giao client: RPC vẫn chạy khi khóa PATCH.
revoke update(read_at) on public.notifications from authenticated;
set local role authenticated;
set local request.jwt.claim.sub='d5500000-0000-4000-8000-000000000004';
select extensions.throws_ok($$update public.notifications set read_at=now()$$,'42501',null,'Sau cutover khong PATCH truc tiep');
select extensions.is(public.mark_all_notifications_read('after-cutover')->>'ok','true','RPC van ACK sau cutover');
reset role;
select extensions.is(has_function_privilege('anon','public.get_my_notifications(integer,integer)','EXECUTE'),false,'Anon khong EXECUTE read RPC');
set local role authenticated;
set local request.jwt.claim.sub='';
select extensions.is(public.mark_all_notifications_read('no-session')->>'code','AUTH_REQUIRED','Thieu JWT bi chan');
reset role;
select * from extensions.finish();
rollback;
