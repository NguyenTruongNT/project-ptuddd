# Danh Sách Thành Viên - Nhóm 12

- **Học phần:** Phát triển ứng dụng di động (PTUDDD)
- **Lớp học phần:** 65KTPM
- **Tên đề tài / Ứng dụng:** StudyShare – Ứng dụng di động hỗ trợ cho mượn, chuyển nhượng tài liệu học tập và xác thực giao nhận giữa sinh viên
- **Giảng viên hướng dẫn:** TS. Đỗ Oanh Cường

Tổng quan đề tài, các phân hệ và công nghệ: [README nhóm](README.md).

## Bảng Thông Tin Thành Viên

| STT | Họ và Tên | Mã Sinh Viên | Lớp Sinh Hoạt | Vai Trò | Nhiệm Vụ Phân Công | Đóng Góp (%) | Email |
| :-: | --------- | :----------: | :-----------: | :-----: | ------------------ | :----------: | ----- |
| 1 | Nguyễn Văn Trường | 2351170625 | 65KTPM | Nhóm trưởng | Shared Foundation, models và repository interfaces; Auth/Profile, quản lý tài liệu/ảnh, Listing, QR/Home; thiết lập Supabase, phối hợp tích hợp, chuẩn hóa UI, quản trị Git và review mã nguồn. | 100% | nguyentruong100105@gmail.com |
| 2 | Vũ Tuấn Khanh | 2251172386 | 64KTPM4 | Thành viên | Khám phá, tìm kiếm/lọc và chi tiết Listing; gửi, duyệt, từ chối và rút yêu cầu mượn, tặng, mua; quản lý thời hạn mượn và yêu cầu trả tài liệu. | 100% | Tuankhanh594@gmail.com |
| 3 | Vũ Hải Đăng | 2351170580 | 65KTPM | Thành viên | Delivery/Handover, giao trực tiếp/giao hộ, ứng tuyển và chọn người giao; luồng đối chiếu QR, chụp/chọn và upload ảnh minh chứng, xác nhận giao nhận, lưu nháp ảnh chờ gửi và phối hợp điểm hẹn/GPS. | 100% | vuhaidang3566577@gmail.com |
| 4 | Lý Đình Sơn | 2351170615 | 65KTPM | Thành viên | Transaction, vòng đời giao dịch và timeline; xác nhận thanh toán/hoàn tiền SELL ngoài ứng dụng, hủy giao dịch theo đồng thuận, xử lý Issue và Notification. | 100% | lydinhson.it@gmail.com |



---

## Hướng Dẫn Thiết Lập Môi Trường Và Chạy Ứng Dụng

### 1. Yêu cầu môi trường

- Cài Git, Flutter SDK (kèm Dart) và Android SDK; phiên bản Dart phải đáp ứng `src/pubspec.yaml`.
- Sử dụng Android Studio hoặc VS Code có hỗ trợ Flutter/Dart.
- Khởi động emulator Android hoặc kết nối điện thoại USB, bật chế độ nhà phát triển và USB debugging, chấp nhận kết nối từ máy tính.
- Có Internet để cài thư viện và sử dụng Supabase Cloud development.

Kiểm tra môi trường và hoàn tất các thiết lập Android được báo thiếu:

```bash
flutter doctor
```

### 2. Lấy mã nguồn dự án

Từ terminal tại thư mục muốn lưu repository:

```bash
git clone https://github.com/NguyenTruongNT/project-ptuddd.git
cd project-ptuddd
git fetch origin
git switch --track origin/nhom12-65ktpm
git pull --ff-only origin nhom12-65ktpm
```

Nếu đã có nhánh cục bộ, thay lệnh `git switch --track ...` bằng
`git switch nhom12-65ktpm`. Nhánh `nhom12-65ktpm` là nguồn PR nộp thầy.

**Chạy thử trước phát hành:** Khi mã nguồn ứng dụng chưa được chuyển vào nhánh
nộp, dùng nhánh tích hợp để nghiệm thu trước khi thực hiện bước 3:

```bash
git switch --track origin/integration/nhom12-65ktpm
git pull --ff-only origin integration/nhom12-65ktpm
```

Nếu nhánh tích hợp đã có ở máy, dùng `git switch integration/nhom12-65ktpm`.
Chỉ chuyển bản đã nghiệm thu sang nhánh nộp qua PR theo quy trình nhóm.

### 3. Cài thư viện và chạy Flutter Android

Từ gốc repository `project-ptuddd/`:

```bash
cd nhom12-65ktpm/src
flutter pub get
flutter devices
flutter run
```

Nếu có nhiều thiết bị, chọn thiết bị Android khi Flutter hỏi hoặc dùng
`flutter run -d <device-id>`, thay `<device-id>` bằng mã từ `flutter devices`.

Ứng dụng đọc cấu hình Supabase Cloud development có sẵn tại
`src/assets/config/supabase.public.json`. Người chạy đăng ký tài khoản riêng,
xác minh email theo yêu cầu của Auth rồi đăng nhập để sử dụng. Không cần tự
tạo file cấu hình kết nối khi dùng backend mặc định của nhóm.

### 4. Kiểm tra mã nguồn và build Android

Chạy trong `nhom12-65ktpm/src/`:

```bash
flutter analyze
flutter test
flutter build apk --debug
```

APK debug được tạo tại `src/build/app/outputs/flutter-apk/app-debug.apk`.
Các bài kiểm thử tích hợp local/Cloud cần bật riêng theo hướng dẫn trong
[README ứng dụng](src/README.md). Mật khẩu, khóa quản trị và `.env` không đưa lên GitHub.
