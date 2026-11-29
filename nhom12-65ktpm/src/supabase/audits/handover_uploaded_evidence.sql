-- Kiểm kê chỉ đọc trước triển khai guard. Không cần các helper/migration mới,
-- không xuất path, preview hoặc nội dung ảnh. Không sửa dữ liệu demo để test đạt.
with evidence as (
  select e.handover_id,h.status,
    exists(select 1 from storage.objects o where o.bucket_id='studyshare-handover-evidence'
      and o.name=e.private_path and e.uploaded_by=h.from_user_id
      and (o.owner=h.from_user_id or o.owner_id=h.from_user_id::text)
      and o.metadata->>'mimetype' in ('image/jpeg','image/png','image/webp')
      and case when o.metadata->>'size' ~ '^[0-9]{1,10}$'
        then (o.metadata->>'size')::bigint between 1 and 5242880 else false end) as object_valid,
    e.private_path like h.from_user_id::text||'/'||h.id::text||'/%' as bound_to_handover
  from public.handover_evidence e join public.handovers h on h.id=e.handover_id
)
select h.status,count(*) as handovers,
  count(*) filter(where exists(select 1 from evidence e where e.handover_id=h.id and e.object_valid)) as with_uploaded_object,
  count(*) filter(where exists(select 1 from evidence e where e.handover_id=h.id and e.object_valid and e.bound_to_handover)) as with_bound_object,
  count(*) filter(where not exists(select 1 from evidence e where e.handover_id=h.id and e.object_valid and e.bound_to_handover)) as needs_review
from public.handovers h group by h.status order by h.status;
