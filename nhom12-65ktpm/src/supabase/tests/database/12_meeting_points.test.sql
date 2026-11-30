-- Fixture quản trị chỉ để kiểm tra read model ở từng trạng thái. Luồng ghi,
-- ảnh/QR/ACK thật được chạy riêng qua harness HTTP. Toàn bộ fixture rollback.
begin;
select extensions.no_plan();
insert into auth.users(id,email) values
 ('d6600000-0000-4000-8000-000000000001','direct-a@example.test'),
 ('d6600000-0000-4000-8000-000000000002','direct-b@example.test'),
 ('d6600000-0000-4000-8000-000000000003','direct-c@example.test');
insert into public.profiles(user_id,display_name) select id,'QA direct '||right(id::text,1) from auth.users
 where id in ('d6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000002','d6600000-0000-4000-8000-000000000003');
insert into public.materials(id,owner_id,holder_id,title,subject,condition) values
 ('e6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000001','Direct QA','CNTT','Tot');
insert into public.listings(id,material_id,created_by,offer_type,status) values
 ('f6600000-0000-4000-8000-000000000001','e6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000001','BORROW','PUBLISHED');
insert into public.exchange_requests(id,listing_id,requester_id,requested_borrow_days,status) values
 ('a6600000-0000-4000-8000-000000000001','f6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000002',7,'ACCEPTED');
insert into public.transactions(id,listing_id,request_id,material_id,type,owner_at_acceptance,receiver_id,status,agreed_borrow_days) values
 ('b6600000-0000-4000-8000-000000000001','f6600000-0000-4000-8000-000000000001','a6600000-0000-4000-8000-000000000001','e6600000-0000-4000-8000-000000000001','BORROW','d6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000002','AWAITING_HANDOVER',7);

create temporary table meeting_result(kind text primary key,reply jsonb);
grant all on meeting_result to authenticated;
set local role authenticated;
set local request.jwt.claim.sub='d6600000-0000-4000-8000-000000000001';
-- Đầu vào sai không tạo domain/receipt. Kiểm tra server độc lập validator UI.
select extensions.is(public.create_handover_with_meeting(
 'b6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000002',
 v,'bad-input')->>'code','INVALID_INPUT','Chan point/note/coordinate sai: '||v::text)
from (values ('{}'::jsonb),('[]'::jsonb),
 ('{"pickup":{"description":"   "}}'::jsonb),
 (jsonb_build_object('pickup',jsonb_build_object('description',chr(9)||chr(10)))),
 (jsonb_build_object('pickup',jsonb_build_object('description',chr(160)))),
 (jsonb_build_object('pickup',jsonb_build_object('description',chr(65279)))),
 ('{"pickup":{"description":"Gate","latitude":91,"longitude":105}}'::jsonb),
 ('{"pickup":{"description":"Gate","latitude":21}}'::jsonb),
 ('{"pickup":{"description":"Gate","latitude":"21","longitude":105}}'::jsonb),
 ('{"pickup":{"description":"Gate"},"owner_id":"fake"}'::jsonb),
 ('{"pickup":{"description":"Gate"},"dropoff":{"description":"Other"}}'::jsonb),
 (jsonb_build_object('pickup',jsonb_build_object('description',repeat('x',501)))),
 (jsonb_build_object('pickup',jsonb_build_object('description','Gate'),'note',repeat('x',501)))
 ) bad(v);
insert into meeting_result values('direct',public.create_handover_with_meeting(
 'b6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000002',
 '{"pickup":{"description":" Gate ","latitude":21,"longitude":105},"note":" 17h "}','direct-point'));
select extensions.is((select reply->>'ok' from meeting_result where kind='direct'),'true','Tao va luu diem hen nguyen tu');
select extensions.is(public.get_transaction_details('b6600000-0000-4000-8000-000000000001')->'directHandover'->'meeting'->'pickup'->>'description','Gate','SCR14 doc diem da trim');
select extensions.is(public.create_handover_with_meeting(
 'b6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000002',
 '{"pickup":{"description":"Gate","latitude":21,"longitude":105},"note":"17h"}','direct-point')->'data'->>'id',
 (select reply->'data'->>'id' from meeting_result where kind='direct'),'Retry cung ID');
select extensions.is(public.create_handover_with_meeting(
 'b6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000002',
 '{"pickup":{"description":"Changed"}}','direct-point')->>'code','CONFLICT','Cung key khac diem bi chan');
select extensions.throws_ok('select * from private.ss_meeting_plans','42501',null,'Khong doc truc tiep bang private');

set local request.jwt.claim.sub='d6600000-0000-4000-8000-000000000002';
select extensions.is(public.get_handover_details((select reply->'data'->>'id' from meeting_result where kind='direct'))->'meeting'->>'note','17h','B xem ghi chu rieng');
select extensions.is(public.get_handover_details((select reply->'data'->>'id' from meeting_result where kind='direct'))->>'from_display','QA direct 1','Handover supplies sender name');
select extensions.is(public.get_handover_details((select reply->'data'->>'id' from meeting_result where kind='direct'))->>'to_display','QA direct 2','Handover supplies receiver name');
select extensions.is(public.set_handover_meeting((select reply->'data'->>'id' from meeting_result where kind='direct'),
 '{"pickup":{"description":"Bad edit"}}','edit-b')->>'code','FORBIDDEN','B khong sua diem cua A');
set local request.jwt.claim.sub='d6600000-0000-4000-8000-000000000003';
select extensions.is(public.get_handover_details((select reply->'data'->>'id' from meeting_result where kind='direct')),null::jsonb,'Nguoi ngoai khong xem diem truc tiep');
set local request.jwt.claim.sub='d6600000-0000-4000-8000-000000000001';
select extensions.is(public.set_handover_meeting((select reply->'data'->>'id' from meeting_result where kind='direct'),
 '{"pickup":{"description":"Library"}}','edit-a')->'data'->'meeting'->'pickup'->>'description','Library','Nguoi giao sua khi PENDING');

reset role;
-- Giả lập awaiting để kiểm tra khóa sửa; luồng ảnh/QR/ACK thật ở HTTP harness.
set local request.jwt.claim.sub='';
insert into storage.objects(bucket_id,name,owner,owner_id,metadata)
 select 'studyshare-handover-evidence','d6600000-0000-4000-8000-000000000001/'||(reply->'data'->>'id')||'/meeting.jpg',
 'd6600000-0000-4000-8000-000000000001'::uuid,'d6600000-0000-4000-8000-000000000001',
 '{"mimetype":"image/jpeg","size":128}'::jsonb from meeting_result where kind='direct';
insert into public.handover_evidence(handover_id,uploaded_by,private_path)
 select (reply->'data'->>'id')::uuid,'d6600000-0000-4000-8000-000000000001'::uuid,
 'd6600000-0000-4000-8000-000000000001/'||(reply->'data'->>'id')||'/meeting.jpg'
 from meeting_result where kind='direct';
update public.handovers set status='AWAITING_RECEIVER_CONFIRMATION'
 where id=(select (reply->'data'->>'id')::uuid from meeting_result where kind='direct');
set local role authenticated;
set local request.jwt.claim.sub='d6600000-0000-4000-8000-000000000001';
select extensions.is(public.set_handover_meeting((select reply->'data'->>'id' from meeting_result where kind='direct'),
 '{"pickup":{"description":"Changed after submit"}}','edit-locked')->>'code','INVALID_TRANSACTION_TRANSITION','Da nop anh thi khoa diem hen');
insert into meeting_result values('task',public.create_delivery_task_with_meeting(
 'b6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000002',
 '{"pickup":{"description":"Gate","latitude":21,"longitude":105},"dropoff":{"description":"Library"},"note":"Private 18h"}','task-point'));
select extensions.is((select reply->>'ok' from meeting_result where kind='task'),'true','Tao Task kem hai diem va note');
set local request.jwt.claim.sub='d6600000-0000-4000-8000-000000000003';
select extensions.is(public.get_delivery_task_details((select reply->'data'->>'id' from meeting_result where kind='task'))->'task'->'meeting','null'::jsonb,'C chua duoc chon khong xem JSON dia chi');
select extensions.is(public.get_delivery_task_details((select reply->'data'->>'id' from meeting_result where kind='task'))->'task'->>'sender_display',null::text,'Unselected applicant cannot read participant names');
reset role;
update public.delivery_tasks set assigned_courier_id='d6600000-0000-4000-8000-000000000003',status='ASSIGNED'
 where id=(select (reply->'data'->>'id')::uuid from meeting_result where kind='task');
set local role authenticated;
set local request.jwt.claim.sub='d6600000-0000-4000-8000-000000000003';
select extensions.is(public.get_delivery_task_details((select reply->'data'->>'id' from meeting_result where kind='task'))->'task'->'meeting'->>'note','Private 18h','C da chon duoc xem ghi chu');
select extensions.is(public.get_delivery_task_details((select reply->'data'->>'id' from meeting_result where kind='task'))->'task'->>'sender_display','QA direct 1','Selected courier sees sender display');
select extensions.is(public.get_delivery_task_details((select reply->'data'->>'id' from meeting_result where kind='task'))->'task'->>'courier_display','QA direct 3','Selected courier sees own display');
reset role;
select extensions.is(has_function_privilege('anon','public.create_handover_with_meeting(text,text,jsonb,text)','EXECUTE'),false,'Anon khong goi RPC');
select extensions.is((select count(*)::int from private.ss_meeting_plans where
 handover_id in (select id from public.handovers where transaction_id='b6600000-0000-4000-8000-000000000001')
 or task_id in (select id from public.delivery_tasks where transaction_id='b6600000-0000-4000-8000-000000000001')),2,'Chi hai plan, retry khong nhan ban');

-- Client không được dùng receipt legacy có key tự đoán để gắn địa chỉ vào lịch sử.
set local request.jwt.claim.sub='';
update public.handovers set status='DISPUTED' where transaction_id='b6600000-0000-4000-8000-000000000001';
update public.delivery_tasks set status='CANCELLED' where transaction_id='b6600000-0000-4000-8000-000000000001';
update public.transactions set status='AWAITING_HANDOVER' where id='b6600000-0000-4000-8000-000000000001';
set local role authenticated;
set local request.jwt.claim.sub='d6600000-0000-4000-8000-000000000001';
insert into meeting_result values('preseed',public.create_handover(
 'b6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000002',null,
 'create_handover_with_meeting:'||md5('reserved-key')));
reset role;
set local request.jwt.claim.sub='';
update public.handovers set status='DISPUTED' where id=(select (reply->'data'->>'id')::uuid from meeting_result where kind='preseed');
set local role authenticated;
set local request.jwt.claim.sub='d6600000-0000-4000-8000-000000000001';
insert into meeting_result values('safe',public.create_handover_with_meeting(
 'b6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000002',
 '{"pickup":{"description":"Safe new point"}}','reserved-key'));
select extensions.is((select reply->>'ok' from meeting_result where kind='safe'),'true','RPC moi tao luot moi');
select extensions.isnt((select reply->'data'->>'id' from meeting_result where kind='safe'),
 (select reply->'data'->>'id' from meeting_result where kind='preseed'),'Khong dung receipt legacy do client tao truoc');
select extensions.is(public.get_handover_details((select reply->'data'->>'id' from meeting_result where kind='preseed'))->'meeting',
 'null'::jsonb,'Khong ghi diem hen vao luot lich su');
reset role;
select * from extensions.finish();
rollback;
