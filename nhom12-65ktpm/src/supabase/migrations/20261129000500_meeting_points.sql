-- Điểm hẹn là dữ liệu riêng tư, không đặt lên Listing hoặc bảng Task OPEN.
-- RPC mới bọc command cũ trong cùng transaction; giữ guard tiền/holder/QR/ảnh.
create table private.ss_meeting_plans (
  id uuid primary key default gen_random_uuid(),
  handover_id uuid unique references public.handovers(id) on delete cascade,
  task_id uuid unique references public.delivery_tasks(id) on delete cascade,
  details jsonb not null,
  check ((handover_id is null) <> (task_id is null))
);
alter table private.ss_meeting_plans enable row level security;
revoke all on private.ss_meeting_plans from public,anon,authenticated;

-- Cùng giới hạn với Flutter: địa điểm 1..500 ký tự, ghi chú tối đa 500;
-- tọa độ phải là cặp số hợp lệ, không nhận NaN/chuỗi hoặc khóa tự thêm.
create function private.ss_normalize_meeting(p_details jsonb,p_courier boolean)
returns jsonb language plpgsql stable set search_path='' as $$
declare v_point jsonb; v_key text; v_result jsonb := '{}'::jsonb; v_note text;
begin
  if p_details is null or jsonb_typeof(p_details) <> 'object'
    or exists(select 1 from jsonb_object_keys(p_details) k where k not in ('pickup','dropoff','note'))
    or not (p_details ? 'pickup') or (p_courier <> (p_details ? 'dropoff')) then
    raise exception using errcode='22023',message='INVALID_INPUT';
  end if;
  foreach v_key in array case when p_courier then array['pickup','dropoff'] else array['pickup'] end loop
    v_point := p_details->v_key;
    if jsonb_typeof(v_point) <> 'object'
      or jsonb_typeof(v_point->'description') is distinct from 'string'
      or char_length(btrim(v_point->>'description')) not between 1 and 500
      or exists(select 1 from jsonb_object_keys(v_point) k where k not in ('description','latitude','longitude'))
      or (v_point ? 'latitude') <> (v_point ? 'longitude') then
      raise exception using errcode='22023',message='INVALID_INPUT';
    end if;
    if v_point ? 'latitude' then
      if jsonb_typeof(v_point->'latitude') is distinct from 'number'
        or jsonb_typeof(v_point->'longitude') is distinct from 'number' then
        raise exception using errcode='22023',message='INVALID_INPUT';
      end if;
      if (v_point->>'latitude')::numeric not between -90 and 90
        or (v_point->>'longitude')::numeric not between -180 and 180 then
        raise exception using errcode='22023',message='INVALID_INPUT';
      end if;
    end if;
    v_result := v_result || jsonb_build_object(v_key,
      v_point || jsonb_build_object('description',btrim(v_point->>'description')));
  end loop;
  if p_details ? 'note' then
    if jsonb_typeof(p_details->'note') is distinct from 'string' or char_length(btrim(p_details->>'note'))>500 then
      raise exception using errcode='22023',message='INVALID_INPUT';
    end if;
    v_note := nullif(btrim(p_details->>'note'),'');
    if v_note is not null then v_result := v_result || jsonb_build_object('note',v_note); end if;
  end if;
  return v_result;
end $$;

create or replace function private.ss_delivery_task_json(p_task_id uuid,p_actor uuid)
returns jsonb language sql stable security definer set search_path='' as $$
  select jsonb_build_object('id',t.id,'transaction_id',t.transaction_id,
    'sender_id',t.sender_id,'final_receiver_id',t.final_receiver_id,
    'assigned_courier_id',t.assigned_courier_id,'status',t.status,
    'pickup_description',case when p_actor in (t.sender_id,t.final_receiver_id,t.assigned_courier_id) then t.pickup_description end,
    'dropoff_description',case when p_actor in (t.sender_id,t.final_receiver_id,t.assigned_courier_id) then t.dropoff_description end,
    'meeting',case when p_actor in (t.sender_id,t.final_receiver_id,t.assigned_courier_id) then m.details end,
    'return_handover_id',t.return_handover_id,'created_at',t.created_at)
  from public.delivery_tasks t left join private.ss_meeting_plans m on m.task_id=t.id where t.id=p_task_id;
$$;

create or replace function private.ss_handover_json(p_handover_id uuid)
returns jsonb language sql stable security definer set search_path='' as $$
  select jsonb_build_object('id',h.id,'transaction_id',h.transaction_id,
    'delivery_task_id',h.delivery_task_id,'from_user_id',h.from_user_id,'to_user_id',h.to_user_id,
    'status',h.status,'verification_method',h.verification_method,
    'qr_mismatch_blocked',h.qr_mismatch_at is not null,
    'evidence_photo_count',(select count(*) from public.handover_evidence e where e.handover_id=h.id),
    'meeting',case when h.delivery_task_id is null then own_plan.details
      when task_plan.details is not null then jsonb_build_object(
        'pickup',task_plan.details->case when h.from_user_id=t.sender_id or h.to_user_id=t.sender_id
          then 'pickup' else 'dropoff' end) ||
          case when task_plan.details ? 'note' then jsonb_build_object('note',task_plan.details->'note') else '{}'::jsonb end
      -- Dữ liệu giao hộ cũ vẫn đọc được mô tả, không bịa tọa độ/điểm hẹn.
      when t.id is not null and char_length(btrim(case when h.from_user_id=t.sender_id or h.to_user_id=t.sender_id
        then t.pickup_description else t.dropoff_description end)) between 1 and 500
      then jsonb_build_object('pickup',jsonb_build_object('description',
        case when h.from_user_id=t.sender_id or h.to_user_id=t.sender_id then t.pickup_description else t.dropoff_description end))
      end,
    'created_at',h.created_at,'confirmed_at',h.confirmed_at)
  from public.handovers h
  left join public.delivery_tasks t on t.id=h.delivery_task_id
  left join private.ss_meeting_plans own_plan on own_plan.handover_id=h.id
  left join private.ss_meeting_plans task_plan on task_plan.task_id=t.id
  where h.id=p_handover_id;
$$;

-- Khóa theo actor/key trước đọc receipt: retry đồng thời không tạo hai lượt.
create function public.create_handover_with_meeting(p_transaction_id text,p_receiver_id text,p_meeting jsonb,p_idempotency_key text)
returns jsonb language plpgsql security definer set search_path='' as $$
declare v_details jsonb; v_hash text; v_receipt public.command_receipts;
  v_result jsonb; v_entity uuid; v_event uuid; v_inner_key text;
begin
  if auth.uid() is null then return private.ss_err('AUTH_REQUIRED','Vui lòng đăng nhập.'); end if;
  if char_length(btrim(coalesce(p_idempotency_key,''))) not between 1 and 200
    or private.ss_try_uuid(p_transaction_id) is null or private.ss_try_uuid(p_receiver_id) is null then
    return private.ss_err('INVALID_INPUT','Thông tin giao dịch không hợp lệ.');
  end if;
  v_details := private.ss_normalize_meeting(p_meeting,false);
  v_hash := private.ss_payload_hash('create_handover_with_meeting',p_transaction_id,p_receiver_id||'|'||v_details::text);
  perform pg_advisory_xact_lock(hashtextextended('create_handover_with_meeting'||auth.uid()::text||p_idempotency_key,0));
  select * into v_receipt from public.command_receipts where actor_id=auth.uid()
    and command_name='create_handover_with_meeting' and idempotency_key=p_idempotency_key;
  if found then
    if v_receipt.payload_hash<>v_hash then return private.ss_err('CONFLICT','Retry phải giữ nguyên điểm hẹn ban đầu.'); end if;
    v_entity := (v_receipt.result_json->>'entity_id')::uuid;
    return private.ss_ok(private.ss_handover_json(v_entity),v_receipt.result_json->>'event_id');
  end if;
  v_inner_key := 'create_handover_with_meeting:'||md5(p_idempotency_key);
  v_result := public.create_handover(p_transaction_id,p_receiver_id,null,v_inner_key);
  if not coalesce((v_result->>'ok')::boolean,false) then return v_result; end if;
  v_entity := (v_result->'data'->>'id')::uuid;
  v_event := (v_result->>'event_id')::uuid;
  insert into private.ss_meeting_plans(handover_id,details) values(v_entity,v_details);
  perform private.ss_save_receipt(auth.uid(),'create_handover_with_meeting',p_idempotency_key,v_hash,v_event,v_entity);
  return private.ss_ok(private.ss_handover_json(v_entity),v_event::text);
exception when sqlstate '22023' then return private.ss_err('INVALID_INPUT','Điểm hẹn hoặc tọa độ không hợp lệ.');
end $$;

-- Khóa theo actor/key trước đọc receipt: retry đồng thời không tạo hai lượt.
create function public.create_delivery_task_with_meeting(p_transaction_id text,p_receiver_id text,p_meeting jsonb,p_idempotency_key text)
returns jsonb language plpgsql security definer set search_path='' as $$
declare v_details jsonb; v_hash text; v_receipt public.command_receipts;
  v_result jsonb; v_entity uuid; v_event uuid; v_inner_key text;
begin
  if auth.uid() is null then return private.ss_err('AUTH_REQUIRED','Vui lòng đăng nhập.'); end if;
  if char_length(btrim(coalesce(p_idempotency_key,''))) not between 1 and 200
    or private.ss_try_uuid(p_transaction_id) is null or private.ss_try_uuid(p_receiver_id) is null then
    return private.ss_err('INVALID_INPUT','Thông tin giao dịch không hợp lệ.');
  end if;
  v_details := private.ss_normalize_meeting(p_meeting,true);
  v_hash := private.ss_payload_hash('create_delivery_task_with_meeting',p_transaction_id,p_receiver_id||'|'||v_details::text);
  perform pg_advisory_xact_lock(hashtextextended('create_delivery_task_with_meeting'||auth.uid()::text||p_idempotency_key,0));
  select * into v_receipt from public.command_receipts where actor_id=auth.uid()
    and command_name='create_delivery_task_with_meeting' and idempotency_key=p_idempotency_key;
  if found then
    if v_receipt.payload_hash<>v_hash then return private.ss_err('CONFLICT','Retry phải giữ nguyên điểm hẹn ban đầu.'); end if;
    v_entity := (v_receipt.result_json->>'entity_id')::uuid;
    return private.ss_ok(private.ss_delivery_task_json(v_entity,auth.uid()),v_receipt.result_json->>'event_id');
  end if;
  v_inner_key := 'create_delivery_task_with_meeting:'||md5(p_idempotency_key);
  v_result := public.create_delivery_task(p_transaction_id,p_receiver_id,v_details->'pickup'->>'description',v_details->'dropoff'->>'description',v_inner_key);
  if not coalesce((v_result->>'ok')::boolean,false) then return v_result; end if;
  v_entity := (v_result->'data'->>'id')::uuid;
  v_event := (v_result->>'event_id')::uuid;
  insert into private.ss_meeting_plans(task_id,details) values(v_entity,v_details);
  perform private.ss_save_receipt(auth.uid(),'create_delivery_task_with_meeting',p_idempotency_key,v_hash,v_event,v_entity);
  return private.ss_ok(private.ss_delivery_task_json(v_entity,auth.uid()),v_event::text);
exception when sqlstate '22023' then return private.ss_err('INVALID_INPUT','Điểm hẹn hoặc tọa độ không hợp lệ.');
end $$;

-- Chỉ người giao được sửa điểm hẹn trực tiếp khi PENDING; nhận ảnh rồi thì khóa.
-- Không sửa chặng courier hoặc địa điểm lịch sử. Lượt legacy null được bổ sung tại đây.
create function public.set_handover_meeting(p_handover_id text,p_meeting jsonb,p_idempotency_key text)
returns jsonb language plpgsql security definer set search_path='' as $$
declare v_details jsonb; v_h public.handovers; v_t public.transactions; v_hash text;
  v_receipt public.command_receipts; v_event uuid;
begin
  if auth.uid() is null then return private.ss_err('AUTH_REQUIRED','Vui lòng đăng nhập.'); end if;
  if private.ss_try_uuid(p_handover_id) is null or char_length(btrim(coalesce(p_idempotency_key,''))) not between 1 and 200 then
    return private.ss_err('INVALID_INPUT','Thông tin không hợp lệ.');
  end if;
  v_details := private.ss_normalize_meeting(p_meeting,false);
  v_hash := private.ss_payload_hash('set_handover_meeting',p_handover_id,v_details::text);
  perform pg_advisory_xact_lock(hashtextextended('set_handover_meeting'||auth.uid()::text||p_idempotency_key,0));
  select * into v_receipt from public.command_receipts where actor_id=auth.uid()
    and command_name='set_handover_meeting' and idempotency_key=p_idempotency_key;
  if found then
    if v_receipt.payload_hash<>v_hash then return private.ss_err('CONFLICT','Retry khác điểm hẹn ban đầu.'); end if;
    return private.ss_ok(private.ss_handover_json((v_receipt.result_json->>'entity_id')::uuid),v_receipt.result_json->>'event_id');
  end if;
  -- Cùng thứ tự khóa với command Handover: khóa lượt trước, rồi đọc Transaction.
  select * into v_h from public.handovers where id=private.ss_try_uuid(p_handover_id) for update;
  if not found or v_h.from_user_id<>auth.uid() then return private.ss_err('FORBIDDEN','Chỉ người giao được sửa điểm hẹn.'); end if;
  select * into v_t from public.transactions where id=v_h.transaction_id;
  if v_h.delivery_task_id is not null or v_h.status<>'PENDING' or v_t.status not in
    ('AWAITING_HANDOVER','HANDOVER_IN_PROGRESS','RETURN_PENDING','RETURN_IN_PROGRESS') then
    return private.ss_err('INVALID_TRANSACTION_TRANSITION','Điểm hẹn đã được khóa.');
  end if;
  insert into private.ss_meeting_plans(handover_id,details) values(v_h.id,v_details)
    on conflict(handover_id) do update set details=excluded.details;
  -- Timeline/thông báo chỉ ghi mô tả an toàn, không phát địa chỉ chi tiết.
  v_event := private.ss_append_txn_event(v_h.transaction_id,auth.uid(),'HANDOVER_MEETING_UPDATED','Đã cập nhật điểm hẹn bàn giao.');
  perform private.ss_save_receipt(auth.uid(),'set_handover_meeting',p_idempotency_key,v_hash,v_event,v_h.id);
  return private.ss_ok(private.ss_handover_json(v_h.id),v_event::text);
exception when sqlstate '22023' then return private.ss_err('INVALID_INPUT','Điểm hẹn hoặc tọa độ không hợp lệ.');
end $$;
revoke all on function private.ss_normalize_meeting(jsonb,boolean) from public,anon,authenticated;
revoke all on function public.create_handover_with_meeting(text,text,jsonb,text),
 public.create_delivery_task_with_meeting(text,text,jsonb,text),public.set_handover_meeting(text,jsonb,text) from public,anon;
grant execute on function public.create_handover_with_meeting(text,text,jsonb,text),
 public.create_delivery_task_with_meeting(text,text,jsonb,text),public.set_handover_meeting(text,jsonb,text) to authenticated;
notify pgrst,'reload schema';
