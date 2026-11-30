-- Fixture quản trị chỉ để kiểm tra read model ở từng trạng thái. Luồng ghi,
-- ảnh/QR/ACK thật được chạy riêng qua harness HTTP. Toàn bộ fixture rollback.
begin;
select extensions.no_plan();
insert into auth.users(id,email) values
 ('d6600000-0000-4000-8000-000000000001','direct-a@example.test'),
 ('d6600000-0000-4000-8000-000000000002','direct-b@example.test'),
 ('d6600000-0000-4000-8000-000000000003','direct-c@example.test');
insert into public.profiles(user_id,display_name) select id,'QA direct' from auth.users
 where id in ('d6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000002','d6600000-0000-4000-8000-000000000003');
insert into public.materials(id,owner_id,holder_id,title,subject,condition) values
 ('e6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000001','Direct QA','CNTT','Tot');
insert into public.listings(id,material_id,created_by,offer_type,status) values
 ('f6600000-0000-4000-8000-000000000001','e6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000001','BORROW','PUBLISHED');
insert into public.exchange_requests(id,listing_id,requester_id,requested_borrow_days,status) values
 ('a6600000-0000-4000-8000-000000000001','f6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000002',7,'ACCEPTED');
insert into public.transactions(id,listing_id,request_id,material_id,type,owner_at_acceptance,receiver_id,status,agreed_borrow_days) values
 ('b6600000-0000-4000-8000-000000000001','f6600000-0000-4000-8000-000000000001','a6600000-0000-4000-8000-000000000001','e6600000-0000-4000-8000-000000000001','BORROW','d6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000002','HANDOVER_IN_PROGRESS',7);
insert into public.handovers(id,transaction_id,from_user_id,to_user_id,status,created_at) values
 ('a6600000-0000-4000-8000-000000000011','b6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000002','AWAITING_RECEIVER_CONFIRMATION',now()-interval '1 hour');
insert into public.delivery_tasks(id,transaction_id,sender_id,final_receiver_id,assigned_courier_id,status,pickup_description,dropoff_description) values
 ('c6600000-0000-4000-8000-000000000001','b6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000002','d6600000-0000-4000-8000-000000000003','ASSIGNED','Cong truong','Thu vien');
insert into public.handovers(id,transaction_id,from_user_id,to_user_id,delivery_task_id,status) values
 ('a6600000-0000-4000-8000-000000000012','b6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000003','c6600000-0000-4000-8000-000000000001','PENDING');

set local role authenticated;
set local request.jwt.claim.sub='d6600000-0000-4000-8000-000000000001';
select extensions.is(public.get_transaction_details('b6600000-0000-4000-8000-000000000001')->'directHandover'->>'id','a6600000-0000-4000-8000-000000000011','Chi lay ID truc tiep, khong nham chặng courier moi hon');
select extensions.is(public.get_transaction_details('b6600000-0000-4000-8000-000000000001')->>'canReviewDirectHandover','false','A khong nhan thay B');
select extensions.is(public.get_transaction_details('b6600000-0000-4000-8000-000000000001')->>'canPrepareDirectHandover','false','Da nop khong cho chuan bi lai');
select extensions.is(public.get_transaction_details('invalid'),null::jsonb,'ID sai khong lo du lieu');
select extensions.is((public.get_my_transactions()->0)->'directHandover'->>'id','a6600000-0000-4000-8000-000000000011','List va detail cung context');
set local request.jwt.claim.sub='d6600000-0000-4000-8000-000000000002';
select extensions.is(public.get_transaction_details('b6600000-0000-4000-8000-000000000001')->>'canReviewDirectHandover','true','B duoc mo SCR-20');
select extensions.is((public.get_transaction_details('b6600000-0000-4000-8000-000000000001')->'directHandover') ? 'private_path',false,'Khong dua private path vao Transaction');
select extensions.is((public.get_transaction_details('b6600000-0000-4000-8000-000000000001')->'directHandover') ? 'payload',false,'Khong dua QR vao Transaction');
set local request.jwt.claim.sub='d6600000-0000-4000-8000-000000000003';
select extensions.is(public.get_transaction_details('b6600000-0000-4000-8000-000000000001'),null::jsonb,'Courier khong xem Transaction');
select extensions.is(public.get_my_transactions(),'[]'::jsonb,'Courier khong thay ID qua danh sach');
reset role;
select extensions.is(has_function_privilege('authenticated','private.ss_direct_handover_context(uuid,uuid)','EXECUTE'),false,'Khong goi helper de gia viewer');
select extensions.is(has_function_privilege('anon','public.get_transaction_details(text)','EXECUTE'),false,'Anon khong goi API');

-- Chiều trả có thể còn lượt giao cũ trong lịch sử; server chọn B -> A.
update public.transactions set status='RETURN_PENDING' where id='b6600000-0000-4000-8000-000000000001';
insert into public.handovers(id,transaction_id,from_user_id,to_user_id,status,created_at) values
 ('a6600000-0000-4000-8000-000000000021','b6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000002','d6600000-0000-4000-8000-000000000001','PENDING',now());
set local role authenticated;
set local request.jwt.claim.sub='d6600000-0000-4000-8000-000000000002';
select extensions.is(public.get_transaction_details('b6600000-0000-4000-8000-000000000001')->>'canPrepareDirectHandover','true','B tiep tuc chuan bi chieu tra');
set local request.jwt.claim.sub='d6600000-0000-4000-8000-000000000001';
select extensions.is(public.get_transaction_details('b6600000-0000-4000-8000-000000000001')->>'canReviewDirectHandover','false','A chua nhan khi B dang chuan bi');
reset role;
insert into public.handovers(id,transaction_id,from_user_id,to_user_id,status,created_at) values
 ('a6600000-0000-4000-8000-000000000022','b6600000-0000-4000-8000-000000000001','d6600000-0000-4000-8000-000000000002','d6600000-0000-4000-8000-000000000001','AWAITING_RECEIVER_CONFIRMATION',now()+interval '1 second');
set local role authenticated;
set local request.jwt.claim.sub='d6600000-0000-4000-8000-000000000001';
select extensions.is(public.get_transaction_details('b6600000-0000-4000-8000-000000000001')->'directHandover'->>'id','a6600000-0000-4000-8000-000000000022','Lay luot tra moi nhat, khong lay luot giao cu');
select extensions.is(public.get_transaction_details('b6600000-0000-4000-8000-000000000001')->>'canReviewDirectHandover','true','A nhan tra, khong hardcode B');
reset role;
update public.transactions set status='COMPLETED' where id='b6600000-0000-4000-8000-000000000001';
set local role authenticated;
set local request.jwt.claim.sub='d6600000-0000-4000-8000-000000000001';
select extensions.is(public.get_transaction_details('b6600000-0000-4000-8000-000000000001')->'directHandover','null'::jsonb,'Giao dich ket thuc khong hien luot cu');
select extensions.is(public.get_transaction_details('b6600000-0000-4000-8000-000000000001')->>'canReviewDirectHandover','false','Khong nhan lap sau ket thuc');
reset role;
select * from extensions.finish();
rollback;
