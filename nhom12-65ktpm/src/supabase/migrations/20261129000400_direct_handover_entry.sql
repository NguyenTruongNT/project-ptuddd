-- Nối SCR-14 -> SCR-18/20 bằng ID thật; chỉ bổ sung dữ liệu đọc, không đổi
-- trạng thái/holder hoặc quyền xác nhận. Giữ allowedActions để client cũ đọc được.
create function private.ss_direct_handover_context(p_transaction_id uuid,p_viewer uuid)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare t public.transactions; h public.handovers;
  v_context jsonb := jsonb_build_object('directHandover',null,
    'canPrepareDirectHandover',false,'canReviewDirectHandover',false);
begin
  select * into t from public.transactions where id=p_transaction_id;
  if not found or p_viewer is null or p_viewer not in (t.owner_at_acceptance,t.receiver_id) then
    return null; -- Courier/người ngoài không được đọc Transaction qua đường vào này.
  end if;
  if t.status not in ('AWAITING_HANDOVER','HANDOVER_IN_PROGRESS','RETURN_PENDING','RETURN_IN_PROGRESS') then
    return v_context;
  end if;
  -- Chỉ lấy lượt trực tiếp đúng chiều hiện tại, không nhầm H1/H2, chặng hoàn
  -- của courier hoặc lượt đã xác nhận/từ chối trong lịch sử.
  select * into h from public.handovers x
  where x.transaction_id=t.id and x.delivery_task_id is null
    and x.status in ('PENDING','AWAITING_RECEIVER_CONFIRMATION')
    and x.from_user_id=case when t.status in ('RETURN_PENDING','RETURN_IN_PROGRESS')
      then t.receiver_id else t.owner_at_acceptance end
    and x.to_user_id=case when t.status in ('RETURN_PENDING','RETURN_IN_PROGRESS')
      then t.owner_at_acceptance else t.receiver_id end
  order by x.created_at desc,x.id desc limit 1;
  if not found then return v_context; end if;
  return jsonb_build_object('directHandover',private.ss_handover_json(h.id),
    'canPrepareDirectHandover',p_viewer=h.from_user_id and h.status='PENDING',
    'canReviewDirectHandover',p_viewer=h.to_user_id and h.status='AWAITING_RECEIVER_CONFIRMATION');
end $$;

-- Tái sử dụng read model của Sơn; các command/receipt, chữ ký RPC và toàn bộ
-- allowedActions giữ nguyên. Không đưa QR, private_path hoặc Signed URL vào DTO.
create or replace function public.get_transaction_details(p_transaction_id text)
returns jsonb language sql stable security definer set search_path = '' as $$
  select private.ss_transaction_json(private.ss_try_uuid(p_transaction_id),auth.uid())
    || private.ss_direct_handover_context(private.ss_try_uuid(p_transaction_id),auth.uid());
$$;

create or replace function public.get_my_transactions()
returns jsonb language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_agg(
    private.ss_transaction_json(t.id,auth.uid()) || private.ss_direct_handover_context(t.id,auth.uid())
    order by t.created_at desc),'[]'::jsonb)
  from public.transactions t where auth.uid() is not null
    and auth.uid() in (t.owner_at_acceptance,t.receiver_id);
$$;
revoke all on function private.ss_direct_handover_context(uuid,uuid) from public,anon,authenticated;
revoke all on function public.get_transaction_details(text),public.get_my_transactions() from public,anon;
grant execute on function public.get_transaction_details(text),public.get_my_transactions() to authenticated;
notify pgrst,'reload schema';
