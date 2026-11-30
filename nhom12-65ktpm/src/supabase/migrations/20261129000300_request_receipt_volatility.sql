-- Helper tạo command_id bằng gen_random_uuid(), nên phải là VOLATILE.
-- Chỉnh tiến bằng migration mới, giữ nguyên SQL Request đã được Khanh bàn giao.
-- Không đổi chữ ký, DTO, quyền hoặc nội dung receipt đã lưu.
alter function private.ss_request_receipt(uuid) volatile;
