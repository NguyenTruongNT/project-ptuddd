-- Receipt ngoài đã khóa actor/key và lưu cùng transaction. Key nội bộ phải
-- ngẫu nhiên để client cũ không thể tạo trước receipt rồi dùng RPC mới gắn
-- điểm hẹn vào lượt lịch sử. Retry chỉ tra receipt ngoài, không cần đoán key trong.
create or replace function public.create_handover_with_meeting(p_transaction_id text,p_receiver_id text,p_meeting jsonb,p_idempotency_key text)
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
  v_inner_key := gen_random_uuid()::text;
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
create or replace function public.create_delivery_task_with_meeting(p_transaction_id text,p_receiver_id text,p_meeting jsonb,p_idempotency_key text)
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
  v_inner_key := gen_random_uuid()::text;
  v_result := public.create_delivery_task(p_transaction_id,p_receiver_id,v_details->'pickup'->>'description',v_details->'dropoff'->>'description',v_inner_key);
  if not coalesce((v_result->>'ok')::boolean,false) then return v_result; end if;
  v_entity := (v_result->'data'->>'id')::uuid;
  v_event := (v_result->>'event_id')::uuid;
  insert into private.ss_meeting_plans(task_id,details) values(v_entity,v_details);
  perform private.ss_save_receipt(auth.uid(),'create_delivery_task_with_meeting',p_idempotency_key,v_hash,v_event,v_entity);
  return private.ss_ok(private.ss_delivery_task_json(v_entity,auth.uid()),v_event::text);
exception when sqlstate '22023' then return private.ss_err('INVALID_INPUT','Điểm hẹn hoặc tọa độ không hợp lệ.');
end $$;

notify pgrst,'reload schema';
