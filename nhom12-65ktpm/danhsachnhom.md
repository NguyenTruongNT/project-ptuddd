# Danh Sách Thành Viên - Nhóm 12

- **Lớp học phần:** 65KTPM
- **Tên đề tài / Ứng dụng:** StudyShare – Ứng dụng di động hỗ trợ cho mượn, chuyển nhượng tài liệu học tập và xác thực giao nhận giữa sinh viên
- **Giảng viên hướng dẫn:** TS. Đỗ Oanh Cường
- **Nền tảng:** Android; Flutter/Dart

## Bảng Thông Tin Thành Viên

| STT | Họ và Tên | Mã Sinh Viên | Lớp Sinh Hoạt | Vai Trò | Nhiệm Vụ Phân Công | Đóng Góp (%) | Email |
| :-: | --------- | :----------: | :-----------: | :-----: | ------------------ | :----------: | ----- |
| 1 | Nguyễn Văn Trường | 2351170625 | 65KTPM | Nhóm trưởng | Xác thực, quản lý tài liệu và ảnh, sinh QR, quản lý trạng thái khả dụng; xây dựng Shared Models, Repository Interfaces, Mock Data chung; tích hợp và review mã nguồn. | 100% | nguyentruong100105@gmail.com |
| 2 | Vũ Tuấn Khanh | 2251172386 | 64KTPM4 | Thành viên | Tìm kiếm, lọc và xem chi tiết tài liệu; gửi/duyệt yêu cầu mượn, tặng, mua; quản lý hạn mượn và yêu cầu trả sách. | 100% | Tuankhanh594@gmail.com |
| 3 | Vũ Hải Đăng | 2351170580 | 65KTPM | Thành viên | Giao trực tiếp/giao hộ; quét QR/Barcode; chụp và tải ảnh minh chứng bắt buộc; xác nhận bàn giao và xử lý ảnh chờ gửi. | 100% | vuhaidang3566577@gmail.com |
| 4 | Lý Đình Sơn | 2351170615 | 65KTPM | Thành viên | Quản lý vòng đời và trạng thái giao dịch; theo dõi lịch sử; xác nhận thanh toán ngoài ứng dụng; xử lý sự cố và thông báo. | 100% | lydinhson.it@gmail.com |

**Cách hiểu tỷ lệ:** Theo xác nhận của nhóm trưởng, 100% là mức hoàn thành công
việc được giao của từng thành viên, không phải tỷ trọng chia tổng đóng góp của
cả nhóm. Kết quả nghiệm thu kỹ thuật/thiết bị được ghi riêng trong tài liệu bàn giao.

---

## Hướng Dẫn Thiết Lập Môi Trường Và Chạy Ứng Dụng

### 1. Yêu cầu môi trường
- Cài đặt Git, Flutter SDK (kèm Dart) và Android SDK.
- Sử dụng VS Code hoặc Android Studio; có máy ảo Android hoặc điện thoại Android để chạy thử.
- Kiểm tra môi trường:
  ```bash
  flutter doctor
  ```

### 2. Lấy mã nguồn dự án
```bash
git clone https://github.com/NguyenTruongNT/project-ptuddd.git
cd project-ptuddd
git fetch origin
git switch --track origin/integration/nhom12-65ktpm
```
Nếu nhánh đã có ở máy, dùng `git switch integration/nhom12-65ktpm` rồi
`git pull --ff-only`. Đây là nhánh chạy thử/nghiệm thu hiện tại. Nhánh chính thức
`nhom12-65ktpm` nhận bản phát hành qua PR sau nghiệm thu; chỉ nhánh chính thức
được dùng để mở PR nộp thầy.

### 3. Cài thư viện và chạy Flutter Android
```bash
cd nhom12-65ktpm/src
flutter pub get
flutter devices
flutter run
```

### 4. Kiểm tra mã nguồn
```bash
flutter analyze
flutter test
```
Ứng dụng đã kết nối Supabase Cloud development thật bằng cấu hình công khai
có sẵn. Hướng dẫn đầy đủ, trạng thái backend và kiểm thử tại [README ứng dụng](src/README.md).
Không đưa khóa quản trị, mật khẩu hoặc `.env` lên GitHub.
