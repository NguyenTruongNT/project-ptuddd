-- Thông báo là dữ liệu dẫn xuất: ghi cùng transaction với nghiệp vụ, không
-- đổi holder/owner/status và không phát lại lịch sử khi triển khai migration.
alter table public.notifications
  add column source_kind text,
  add column source_event_type text,
  add column source_id uuid;

-- Dữ liệu demo cũ được giữ nguyên. Chỉ các dòng do backend mới sinh phải có
-- đủ nguồn và loại đích hợp lệ; đọc thông báo legacy không bị CHECK chặn.
alter table public.notifications add constraint notification_source_complete check (
  (source_kind is null and source_event_type is null and source_id is null)
  or (source_kind is not null and source_event_type is not null and source_id is not null
      and entity_type in ('TRANSACTION','ISSUE','REQUEST','DELIVERY_TASK','HANDOVER'))
);
create unique index notification_source_recipient_idx
  on public.notifications(source_kind, source_event_type, source_id, recipient_id);
create index notification_inbox_page_idx
  on public.notifications(recipient_id, created_at desc, id desc);
create index notification_inbox_unread_idx
  on public.notifications(recipient_id) where read_at is null;
create sequence private.notification_receipt_revision;

-- Không ghép payload_safe/safe_description: chúng có thể chứa lý do do người
-- dùng nhập. Mã sự kiện chưa hỗ trợ không tự sinh thông báo có nội dung thô.
create function private.ss_notification_preview(p_type text)
returns text language sql immutable set search_path = '' as $$
  select case p_type
    when 'REQUEST_CREATED' then 'Có yêu cầu mới cho tài liệu của bạn.'
    when 'REQUEST_ACCEPTED' then 'Yêu cầu của bạn đã được duyệt.'
    when 'REQUEST_REJECTED' then 'Yêu cầu của bạn không được duyệt.'
    when 'REQUEST_CANCELLED' then 'Người gửi đã rút yêu cầu.'
    when 'PAYMENT_REPORTED' then 'Người mua báo đã chuyển khoản. Người bán cần kiểm tra ngoài ứng dụng.'
    when 'SELLER_PAYMENT_CONFIRMED' then 'Người bán xác nhận đã nhận tiền.'
    when 'REFUND_REPORTED' then 'Người bán báo đã hoàn tiền. Người mua cần kiểm tra ngoài ứng dụng.'
    when 'REFUND_CONFIRMED' then 'Người mua xác nhận đã nhận tiền hoàn.'
    when 'CANCELLATION_PROPOSED' then 'Có đề nghị hủy giao dịch cần phản hồi.'
    when 'CANCELLATION_WITHDRAWN' then 'Đề nghị hủy giao dịch đã được rút lại.'
    when 'CANCELLATION_DECLINED' then 'Đề nghị hủy giao dịch không được chấp nhận.'
    when 'TRANSACTION_CANCELLED' then 'Giao dịch đã hủy.'
    when 'TRANSACTION_COMPLETED' then 'Giao dịch đã hoàn tất.'
    when 'RETURN_REQUESTED' then 'Người mượn đã gửi yêu cầu trả tài liệu.'
    when 'DELIVERY_APPLICATION_CREATED' then 'Có người ứng tuyển giao hộ.'
    when 'DELIVERY_APPLICATION_REJECTED' then 'Đơn ứng tuyển giao hộ của bạn không được chọn.'
    when 'DELIVERY_APPLICATION_WITHDRAWN' then 'Một người ứng tuyển đã rút đơn giao hộ.'
    when 'DELIVERY_ASSIGNED' then 'Nhiệm vụ đã được phân công cho người giao hộ.'
    when 'DELIVERY_FAILED' then 'Nhiệm vụ giao hộ được báo thất bại. Cần kiểm tra bước xử lý tiếp theo.'
    when 'DELIVERY_TASK_CANCELLED' then 'Nhiệm vụ giao hộ đã hủy.'
    when 'DELIVERY_COMPLETED' then 'Nhiệm vụ giao hộ đã hoàn tất.'
    when 'HANDOVER_EVIDENCE_SUBMITTED' then 'Người giao đã nộp ảnh. Bạn cần kiểm tra và xác nhận nhận tài liệu.'
    when 'HANDOVER_CONFIRMED' then 'Người nhận đã xác nhận bàn giao tài liệu.'
    when 'ISSUE_OPENED' then 'Có sự cố mới cần kiểm tra.'
    when 'RESOLUTION_PROPOSED' then 'Có phương án giải quyết sự cố cần xem xét.'
    when 'RESOLUTION_CONFIRMED' then 'Một bên đã xác nhận phương án giải quyết sự cố.'
    when 'ISSUE_RESOLVED' then 'Sự cố đã được giải quyết theo xác nhận của các bên.'
    else null
  end;
$$;

create function private.ss_emit_notification(
  p_kind text, p_source uuid, p_type text, p_actor uuid,
  p_recipients uuid[], p_entity_type text, p_entity_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare v_preview text := private.ss_notification_preview(p_type);
begin
  if v_preview is null then return; end if;
  insert into public.notifications(
    recipient_id,type,entity_type,entity_id,preview_safe,source_kind,source_event_type,source_id)
  select distinct r,p_type,p_entity_type,p_entity_id,v_preview,p_kind,p_type,p_source
  from unnest(p_recipients) r
  where r is not null and r is distinct from p_actor
  on conflict (source_kind,source_event_type,source_id,recipient_id) do nothing;
end $$;

create function private.ss_request_notification()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_owner uuid; v_type text;
begin
  if tg_op = 'UPDATE' and new.status is not distinct from old.status then return new; end if;
  v_type := case new.status when 'PENDING' then 'REQUEST_CREATED'
    when 'ACCEPTED' then 'REQUEST_ACCEPTED' when 'REJECTED' then 'REQUEST_REJECTED'
    when 'CANCELLED' then 'REQUEST_CANCELLED' end;
  select l.created_by into v_owner from public.listings l where l.id = new.listing_id;
  -- Request chưa có Transaction vẫn có nguồn ổn định (ID + loại chuyển trạng
  -- thái). Duyệt một Request cũng thông báo riêng từng người bị từ chối cạnh tranh.
  perform private.ss_emit_notification('REQUEST',new.id,v_type,auth.uid(),
    case when new.status in ('PENDING','CANCELLED') then array[v_owner]
         else array[new.requester_id] end,'REQUEST',new.id);
  return new;
end $$;
create trigger request_notification after insert or update of status on public.exchange_requests
  for each row execute function private.ss_request_notification();

create function private.ss_transaction_notification()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_t public.transactions%rowtype;
begin
  -- Request/Issue/Delivery/Handover có nguồn riêng, tránh gửi lặp cùng sự việc.
  if new.event_type not in ('PAYMENT_REPORTED','SELLER_PAYMENT_CONFIRMED',
    'REFUND_REPORTED','REFUND_CONFIRMED','CANCELLATION_PROPOSED',
    'CANCELLATION_WITHDRAWN','CANCELLATION_DECLINED','TRANSACTION_CANCELLED',
    'TRANSACTION_COMPLETED','RETURN_REQUESTED') then return new; end if;
  select * into v_t from public.transactions where id = new.transaction_id;
  perform private.ss_emit_notification('TRANSACTION_EVENT',new.id,new.event_type,new.actor_id,
    array[v_t.owner_at_acceptance,v_t.receiver_id],'TRANSACTION',v_t.id);
  return new;
end $$;
create trigger transaction_notification after insert on public.transaction_events
  for each row execute function private.ss_transaction_notification();

create function private.ss_issue_notification()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_i public.issues%rowtype; v_t public.transactions%rowtype; v_readers uuid[];
begin
  select * into v_i from public.issues where id = new.issue_id;
  select * into v_t from public.transactions where id = v_i.transaction_id;
  -- C chỉ thuộc Issue khi là bên của đúng chặng. Không gửi cho mọi courier
  -- từng tham gia Transaction hoặc cho các ứng viên chưa được chọn.
  v_readers := array[v_t.owner_at_acceptance,v_t.receiver_id] || private.ss_issue_parties(v_i.id);
  perform private.ss_emit_notification('ISSUE_EVENT',new.id,new.event_type,new.actor_id,
    v_readers,'ISSUE',v_i.id);
  return new;
end $$;
create trigger issue_notification after insert on public.issue_events
  for each row execute function private.ss_issue_notification();

create function private.ss_delivery_notification()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_type text;
begin
  if new.status is not distinct from old.status then return new; end if;
  v_type := case new.status when 'ASSIGNED' then 'DELIVERY_ASSIGNED'
    when 'FAILED' then 'DELIVERY_FAILED' when 'CANCELLED' then 'DELIVERY_TASK_CANCELLED'
    when 'COMPLETED' then 'DELIVERY_COMPLETED' end;
  perform private.ss_emit_notification('DELIVERY_TASK',new.id,v_type,auth.uid(),
    array[new.sender_id,new.final_receiver_id,new.assigned_courier_id],'DELIVERY_TASK',new.id);
  return new;
end $$;
create trigger delivery_notification after update of status on public.delivery_tasks
  for each row execute function private.ss_delivery_notification();

create function private.ss_application_notification()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_sender uuid; v_type text;
begin
  if tg_op = 'UPDATE' and new.status is not distinct from old.status then return new; end if;
  v_type := case new.status when 'PENDING' then 'DELIVERY_APPLICATION_CREATED'
    when 'REJECTED' then 'DELIVERY_APPLICATION_REJECTED'
    when 'WITHDRAWN' then 'DELIVERY_APPLICATION_WITHDRAWN' end;
  select sender_id into v_sender from public.delivery_tasks where id = new.task_id;
  perform private.ss_emit_notification('DELIVERY_APPLICATION',new.id,v_type,auth.uid(),
    case when new.status = 'REJECTED' then array[new.applicant_id] else array[v_sender] end,
    'DELIVERY_TASK',new.task_id);
  return new;
end $$;
create trigger application_notification after insert or update of status on public.delivery_applications
  for each row execute function private.ss_application_notification();

create function private.ss_handover_notification()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_t public.transactions%rowtype; v_type text; v_readers uuid[];
begin
  if new.status is not distinct from old.status then return new; end if;
  v_type := case new.status when 'AWAITING_RECEIVER_CONFIRMATION' then 'HANDOVER_EVIDENCE_SUBMITTED'
    when 'CONFIRMED' then 'HANDOVER_CONFIRMED' end;
  select * into v_t from public.transactions where id = new.transaction_id;
  v_readers := case when new.status = 'AWAITING_RECEIVER_CONFIRMATION' then array[new.to_user_id]
    else array[v_t.owner_at_acceptance,v_t.receiver_id,new.from_user_id,new.to_user_id] end;
  -- Courier không có quyền mở SCR-14. Đích DeliveryTask đã có route và kiểm
  -- tra quyền; bàn giao trực tiếp A/B mới trỏ đến Transaction.
  perform private.ss_emit_notification('HANDOVER',new.id,v_type,auth.uid(),v_readers,
    case when new.delivery_task_id is null then 'TRANSACTION' else 'DELIVERY_TASK' end,
    coalesce(new.delivery_task_id,new.transaction_id));
  return new;
end $$;
create trigger handover_notification after update of status on public.handovers
  for each row execute function private.ss_handover_notification();

-- Giai đoạn chuyển tiếp vẫn giữ PATCH legacy, nhưng client không thể đặt giờ
-- tương lai, đánh dấu chưa đọc lại, hay sửa mốc đọc đã có. Thu hồi quyền UPDATE
-- bằng operation riêng sau khi bản client RPC được triển khai/nghiệm thu.
create function private.ss_notification_read_stamp()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if old.read_at is not null then new.read_at := old.read_at;
  elsif new.read_at is not null then new.read_at := clock_timestamp(); end if;
  return new;
end $$;
create trigger notification_read_stamp before update of read_at on public.notifications
  for each row execute function private.ss_notification_read_stamp();

create function private.ss_notification_json(p_id uuid)
returns jsonb language sql stable security definer set search_path = '' as $$
  select jsonb_build_object('id',id,'recipient_id',recipient_id,'type',type,
    'entity_type',entity_type,'entity_id',entity_id,'preview_safe',preview_safe,
    'created_at',created_at,'read_at',read_at)
  from public.notifications where id = p_id;
$$;

create function public.get_my_notifications(p_limit integer default 100,p_offset integer default 0)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v_actor uuid := auth.uid(); v_items jsonb; v_total bigint; v_unread bigint;
begin
  if v_actor is null then raise exception 'AUTH_REQUIRED'; end if;
  if p_limit is null or p_limit not between 1 and 100 or p_offset is null or p_offset < 0 then
    raise exception 'INVALID_INPUT';
  end if;
  select count(*),count(*) filter(where read_at is null) into v_total,v_unread
  from public.notifications where recipient_id = v_actor;
  select coalesce(jsonb_agg(private.ss_notification_json(n.id) order by n.created_at desc,n.id desc),'[]')
  into v_items from (select id,created_at from public.notifications where recipient_id = v_actor
    order by created_at desc,id desc limit p_limit offset p_offset) n;
  return jsonb_build_object('items',v_items,'unreadCount',v_unread,
    'hasMore',v_total > p_offset::bigint + p_limit);
end $$;

-- Hai lệnh đọc dùng receipt, không bịa TransactionEvent để làm ACK. Khóa theo
-- actor tuần tự hóa markRead/markAll; fanout không lấy khóa này nên không tạo
-- chu trình khóa ngược vào workflow Transaction/Material của các thành viên.
create function private.ss_notification_mark(p_id text,p_key text,p_all boolean)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_actor uuid := auth.uid(); v_id uuid := private.ss_try_uuid(p_id);
  v_command text := case when p_all then 'mark_all_notifications_read' else 'mark_notification_read' end;
  v_hash text; v_receipt public.command_receipts%rowtype; v_ids uuid[];
  v_result jsonb; v_data jsonb;
begin
  if v_actor is null then return private.ss_err('AUTH_REQUIRED','Vui lòng đăng nhập.'); end if;
  if p_key is null or length(p_key) not between 1 and 128 or p_key <> btrim(p_key)
     or p_key ~ '[[:cntrl:]]' or (not p_all and v_id is null) then
    return private.ss_err('INVALID_INPUT','Đầu vào không hợp lệ.');
  end if;
  v_hash := private.ss_payload_hash(v_command,coalesce(v_id::text,''),'');
  perform pg_advisory_xact_lock(hashtextextended('notification|' || v_actor::text,0));
  select * into v_receipt from public.command_receipts
  where actor_id = v_actor and command_name = v_command and idempotency_key = p_key;
  if found then
    if v_receipt.payload_hash <> v_hash then return private.ss_err('CONFLICT','Mã thao tác đã dùng cho nội dung khác.'); end if;
    return v_receipt.result_json;
  end if;

  if p_all then
    -- Chốt tập ID ở lần xử lý đầu. Retry trả receipt kể cả sau app restart,
    -- không đụng thông báo mới sinh sau lần đầu hoặc dựa vào trang 100 dòng.
    select coalesce(array_agg(id),'{}'::uuid[]) into v_ids from public.notifications
    where recipient_id = v_actor and read_at is null;
    update public.notifications set read_at = clock_timestamp()
    where id = any(v_ids) and recipient_id = v_actor and read_at is null;
    v_data := jsonb_build_object('count',cardinality(v_ids));
  else
    perform 1 from public.notifications where id = v_id and recipient_id = v_actor for update;
    if not found then return private.ss_err('FORBIDDEN','Không thể truy cập thông báo này.'); end if;
    update public.notifications set read_at = clock_timestamp()
    where id = v_id and read_at is null;
    v_data := private.ss_notification_json(v_id);
  end if;
  v_result := jsonb_build_object('ok',true,'command_id',gen_random_uuid(),
    'server_revision',nextval('private.notification_receipt_revision'),'data',v_data);
  insert into public.command_receipts(actor_id,command_name,idempotency_key,payload_hash,result_json)
  values(v_actor,v_command,p_key,v_hash,v_result);
  return v_result;
end $$;

create function public.mark_notification_read(p_notification_id text,p_idempotency_key text)
returns jsonb language sql security definer set search_path = '' as $$
  select private.ss_notification_mark(p_notification_id,p_idempotency_key,false);
$$;
create function public.mark_all_notifications_read(p_idempotency_key text)
returns jsonb language sql security definer set search_path = '' as $$
  select private.ss_notification_mark(null,p_idempotency_key,true);
$$;

revoke all on function public.get_my_notifications(integer,integer),
  public.mark_notification_read(text,text),public.mark_all_notifications_read(text) from public,anon;
grant execute on function public.get_my_notifications(integer,integer),
  public.mark_notification_read(text,text),public.mark_all_notifications_read(text) to authenticated;
-- Schema private vốn không có USAGE cho app; thu hồi EXECUTE tường minh để
-- helper/fanout không trở thành API nếu cấu hình schema thay đổi sau này.
revoke all on function private.ss_notification_preview(text),
  private.ss_emit_notification(text,uuid,text,uuid,uuid[],text,uuid),
  private.ss_request_notification(),private.ss_transaction_notification(),
  private.ss_issue_notification(),private.ss_delivery_notification(),
  private.ss_application_notification(),private.ss_handover_notification(),
  private.ss_notification_read_stamp(),private.ss_notification_json(uuid),
  private.ss_notification_mark(text,text,boolean) from public,anon,authenticated;
notify pgrst,'reload schema';
