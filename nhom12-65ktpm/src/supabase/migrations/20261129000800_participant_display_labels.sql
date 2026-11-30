-- Chỉ bổ sung dữ liệu đọc; giữ nguyên guard, điểm hẹn và receipt đã triển khai.
alter function private.ss_delivery_task_json(uuid,uuid)
  rename to ss_delivery_task_json_before_labels;
alter function private.ss_handover_json(uuid)
  rename to ss_handover_json_before_labels;

create function private.ss_delivery_task_json(p_task_id uuid,p_actor uuid)
returns jsonb language sql stable security definer set search_path='' as $$
  select private.ss_delivery_task_json_before_labels(t.id,p_actor) ||
    case when p_actor in (t.sender_id,t.final_receiver_id,t.assigned_courier_id)
      then jsonb_build_object(
        'material_title',m.title,
        'sender_display',private.ss_display_name(t.sender_id),
        'receiver_display',private.ss_display_name(t.final_receiver_id),
        'courier_display',case when t.assigned_courier_id is not null
          then private.ss_display_name(t.assigned_courier_id) end)
      else '{}'::jsonb end
  from public.delivery_tasks t
  join public.transactions x on x.id=t.transaction_id
  join public.materials m on m.id=x.material_id
  where t.id=p_task_id;
$$;

-- Hàm này chỉ được gọi sau guard get_handover_details/command hiện có.
-- Không mở thêm quyền SELECT profile hay Auth cho client.
create function private.ss_handover_json(p_handover_id uuid)
returns jsonb language sql stable security definer set search_path='' as $$
  select private.ss_handover_json_before_labels(h.id) || jsonb_build_object(
    'from_display',private.ss_display_name(h.from_user_id),
    'to_display',private.ss_display_name(h.to_user_id),
    'material_title',m.title)
  from public.handovers h
  join public.transactions x on x.id=h.transaction_id
  join public.materials m on m.id=x.material_id
  where h.id=p_handover_id;
$$;

revoke all on function private.ss_delivery_task_json(uuid,uuid),
  private.ss_delivery_task_json_before_labels(uuid,uuid),
  private.ss_handover_json(uuid),private.ss_handover_json_before_labels(uuid)
  from public,anon,authenticated;
notify pgrst,'reload schema';
