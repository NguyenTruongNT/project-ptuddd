-- Khóa giao điểm Storage/Handover: một chuỗi đường dẫn không phải ACK upload.
-- Giữ nguyên chữ ký RPC của Đăng, không sửa migration đã chia sẻ trước đó.
create function private.ss_handover_object_valid(p_handover uuid,p_giver uuid,p_path text)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists(select 1 from storage.objects o
    where o.bucket_id='studyshare-handover-evidence' and o.name=p_path
      and p_path like p_giver::text || '/' || p_handover::text || '/%'
      and (o.owner=p_giver or o.owner_id=p_giver::text)
      and o.metadata->>'mimetype' in ('image/jpeg','image/png','image/webp')
      and case when o.metadata->>'size' ~ '^[0-9]{1,10}$'
        then (o.metadata->>'size')::bigint between 1 and 5242880 else false end);
$$;

create function private.ss_guard_uploaded_evidence()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_giver uuid;
begin
  select from_user_id into v_giver from public.handovers where id=new.handover_id;
  if new.uploaded_by is distinct from v_giver
     or not private.ss_handover_object_valid(new.handover_id,v_giver,new.private_path) then
    raise exception 'EVIDENCE_UPLOAD_FAILED';
  end if;
  return new;
end $$;
create trigger handover_evidence_uploaded_guard before insert or update on public.handover_evidence
  for each row execute function private.ss_guard_uploaded_evidence();

-- Kiểm tra lại lúc chờ nhận/xác nhận: dữ liệu legacy hoặc object đã mất không
-- được dùng làm chứng cứ hợp lệ. QR mismatch guard hiện có vẫn chạy trước.
create function private.ss_guard_handover_images()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if new.status is distinct from old.status and new.status in ('AWAITING_RECEIVER_CONFIRMATION','CONFIRMED')
     and not exists(select 1 from public.handover_evidence e
       where e.handover_id=new.id and e.uploaded_by=new.from_user_id
         and private.ss_handover_object_valid(new.id,new.from_user_id,e.private_path)) then
    raise exception 'EVIDENCE_REQUIRED';
  end if;
  return new;
end $$;
create trigger handover_uploaded_images_guard before update of status on public.handovers
  for each row execute function private.ss_guard_handover_images();
revoke all on function private.ss_handover_object_valid(uuid,uuid,text),
  private.ss_guard_uploaded_evidence(),private.ss_guard_handover_images() from public,anon,authenticated;
