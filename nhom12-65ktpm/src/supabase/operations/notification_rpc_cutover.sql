-- CHỈ chạy sau khi client ưu tiên RPC đã phát hành và được Sơn nghiệm thu.
-- Đây là operation thủ công, không nằm trong migration tự động: client cũ
-- vẫn cần PATCH ở giai đoạn chuyển tiếp. Không thay đổi SELECT/RLS hiện có.
begin;
do $$begin
  if to_regprocedure('public.mark_notification_read(text,text)') is null
    or to_regprocedure('public.mark_all_notifications_read(text)') is null then
    raise exception 'Notification RPC chưa triển khai';
  end if;
end$$;
revoke update(read_at) on public.notifications from authenticated;
commit;
