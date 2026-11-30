# 📚 StudyShare – Chia sẻ tài liệu học tập và xác thực giao nhận

> **Học phần:** Phát triển ứng dụng di động (PTUDDD)\
> **Lớp học phần:** 65KTPM\
> **Nhóm thực hiện:** Nhóm 12\
> **Giảng viên hướng dẫn:** TS. Đỗ Oanh Cường\
> **Nền tảng chính:** Android – Flutter/Dart\
> **Nhánh nộp bài:** `nhom12-65ktpm`\
> **Mã nguồn:** [`src/`](src/) · **Tài liệu:** [`docs/`](docs/)

## 📖 1. Giới thiệu đề tài

**StudyShare** hỗ trợ sinh viên cho mượn, tặng hoặc bán lại tài liệu học tập.
Ứng dụng quản lý từ lúc đăng tài liệu, gửi và duyệt yêu cầu đến bàn giao, xác
nhận nhận, theo dõi mượn/trả và xử lý sự cố.

Mỗi bản tài liệu vật lý có định danh riêng. Chủ sở hữu và người đang giữ tài
liệu được quản lý riêng; ảnh minh chứng, đối chiếu QR và xác nhận của người nhận
giúp ghi nhận quá trình giao nhận. Sinh viên có thể gặp trực tiếp hoặc nhờ một
thành viên khác giao hộ.

```mermaid
flowchart TD
    A["Đăng nhập, tạo tài liệu và đăng tin"] --> B["Gửi yêu cầu mượn / tặng / mua"]
    B --> C["Chủ tài liệu duyệt yêu cầu"]
    C --> D["Thống nhất điểm hẹn, chọn giao trực tiếp hoặc giao hộ"]
    D --> E["Đối chiếu QR, nộp ảnh và xác nhận nhận"]
    E --> F["Hoàn tất tặng/bán hoặc theo dõi mượn"]
    F -->|Mượn| G["Yêu cầu trả, bàn giao và xác nhận trả"]
```

Với hình thức **bán**, người bán xác nhận đã nhận tiền trước khi bàn giao.
Thanh toán/chuyển khoản thực hiện ngoài ứng dụng; StudyShare ghi nhận xác nhận
của các bên. Với hình thức **mượn**, giao dịch kết thúc sau khi chủ tài liệu xác
nhận nhận lại tài liệu.

## 🚀 2. Các phân hệ chức năng chính

| Phân hệ | Chức năng đã xây dựng |
| --- | --- |
| **Tài khoản và hồ sơ** | Splash, đăng ký/đăng nhập, xác minh email, quên/reset mật khẩu, đổi mật khẩu khi đăng nhập, sửa tên hiển thị, khôi phục phiên và đăng xuất. |
| **Tài liệu và đăng tin** | Tạo/sửa tài liệu, tải ảnh, lưu nháp, công bố/ẩn tin cho mượn, tặng hoặc bán; kiểm tra giá, ảnh, quyền sở hữu và tin trùng. |
| **Khám phá và yêu cầu** | Tìm kiếm, lọc, xem chi tiết tin; gửi, duyệt, từ chối và rút yêu cầu; áp dụng thời hạn mượn và chặn yêu cầu cạnh tranh. |
| **Giao dịch và mượn/trả** | Theo dõi trạng thái, hạn mượn, yêu cầu trả; xác nhận tiền/hoàn tiền, hủy giao dịch theo đồng thuận và xem lịch sử. |
| **Giao trực tiếp và giao hộ** | Thiết lập điểm hẹn/ghi chú, đăng nhiệm vụ giao hộ, ứng tuyển và chọn người giao; theo dõi từng chặng bàn giao. |
| **QR và minh chứng** | Phát hành/hiển thị QR riêng cho tài liệu, đối chiếu mã qua server, chụp/chọn và upload ảnh minh chứng, xác nhận nhận hoặc báo sự cố. |
| **Sự cố và thông báo** | Tạo sự cố gắn với giao dịch/bàn giao, đề xuất/xác nhận cách giải quyết; thông báo trong ứng dụng và đánh dấu đã đọc. |
| **Home và cài đặt** | Tổng quan và lối tắt, 5 tab chức năng, giao diện sáng/tối, Việt/Anh, tùy chọn nền và lưu thiết lập trên thiết bị. |

Điểm hẹn hỗ trợ nhập tay, lấy vị trí khi người dùng chủ động cho phép và mở chỉ
đường. Bản nháp được lưu cục bộ; các xác nhận nghiệp vụ chỉ thành công khi có
phản hồi từ server.

## 👥 3. Thành viên, phân công và mức hoàn thành

| Thành viên | Mã sinh viên | Vai trò | Nhiệm vụ chính | Hoàn thành phần việc |
| --- | --- | --- | --- | --- |
| **Nguyễn Văn Trường** | 2351170625 | Nhóm trưởng | Shared Foundation, models/repository interfaces, Auth/Profile, Material/Listing, QR/Home, Supabase và phối hợp tích hợp; quản trị Git, review và chuẩn hóa UI. | **100%** |
| **Vũ Tuấn Khanh** | 2251172386 | Thành viên | Khám phá, tìm kiếm/lọc và chi tiết Listing; gửi/duyệt yêu cầu mượn, tặng, mua; thời hạn mượn và yêu cầu trả. | **100%** |
| **Vũ Hải Đăng** | 2351170580 | Thành viên | Delivery/Handover, ứng tuyển/chọn người giao hộ; đối chiếu QR, ảnh minh chứng, xác nhận giao nhận và lưu nháp ảnh chờ gửi. | **100%** |
| **Lý Đình Sơn** | 2351170615 | Thành viên | Transaction, thanh toán SELL ngoài ứng dụng, xác nhận hoàn tiền, hủy theo đồng thuận, timeline, Issue và Notification. | **100%** |




## 🛠️ 4. Công nghệ sử dụng

| Thành phần | Công nghệ trong mã nguồn |
| --- | --- |
| Ứng dụng và giao diện | Flutter/Dart, Material 3; tổ chức theo feature, repository interfaces và adapter |
| Trạng thái và điều hướng | Riverpod, go_router |
| Backend | Supabase Auth, PostgreSQL, RPC và Row Level Security |
| Ảnh | Supabase Storage private, Signed URL, image_picker |
| Dữ liệu cục bộ | SQLite/sqflite cho nháp tài liệu và bàn giao; shared_preferences cho tùy chọn và nháp Listing |
| QR và vị trí | qr_flutter, geolocator, url_launcher |
| Kiểm thử | flutter_test, integration_test, pgTAP và harness HTTP/SDK local/Cloud |

## 📂 5. Cấu trúc thư mục

```text
nhom12-65ktpm/
├── README.md             # Tổng quan đề tài, phân công và phạm vi nghiệm thu
├── danhsachnhom.md        # Thành viên, nhiệm vụ, mức hoàn thành và cách chạy
├── docs/                 # 8 tài liệu nguồn chung và báo cáo tổng kết DOCX
└── src/
    ├── android/          # Cấu hình ứng dụng Android
    ├── assets/           # Logo, font và cấu hình kết nối công khai
    ├── lib/
    │   ├── app/          # Khởi tạo, router và shell
    │   ├── core/         # Auth, contracts, gateway và tiện ích dùng chung
    │   ├── design_system/
    │   └── features/     # Các phân hệ nghiệp vụ
    ├── supabase/         # Migration, cấu hình local và kiểm thử database
    ├── test/             # Unit/widget và kiểm thử tích hợp opt-in
    ├── integration_test/ # Kiểm thử thiết bị
    └── tool/             # Script kiểm tra local/Cloud/Android
```

## ▶️ 6. Cài đặt và chạy

Cài Flutter/Dart, Android SDK và mở emulator hoặc kết nối điện thoại USB. Từ
gốc repository:

```powershell
cd nhom12-65ktpm/src
flutter pub get
flutter devices
flutter run -d <device-id>
```

Thay `<device-id>` bằng mã thiết bị từ `flutter devices`. Ứng dụng mặc định dùng
Supabase Cloud development đã cấu hình công khai trong repository. Người kiểm
thử dùng tài khoản riêng; cấu hình công khai không cấp quyền quản trị backend.

Hướng dẫn chạy Chrome, demo, backend local và kiểm thử:
[`src/README.md`](src/README.md).

## ✅ 7. Backend và kiểm thử hiện tại

- Cloud development đã đồng bộ **25/25 migration**, bật kiểm tra mật khẩu hiện tại khi đổi mật khẩu.
- **475 test Flutter đạt**; 9 test tích hợp opt-in được bỏ qua trong lệnh chạy chung. Analyze và DB lint Cloud không có lỗi.
- Hai harness Cloud chạy riêng đã đạt: Auth/đổi mật khẩu/recovery và Request → giao nhận → trả, SELL/DONATE, QR, ảnh, thông báo, quyền xem tên và điểm hẹn.
- Sau dọn QA, count/hash 27 bảng được kiểm tra khớp baseline; tài khoản/fixture QA đã được dọn. Build web và APK debug đã được kiểm tra ở các đợt bàn giao trước.

**Phạm vi cần nghiệm thu thêm:** SCR-19 hiện có khung camera mô phỏng và nhập mã
để đối chiếu backend; camera quét QR thực tế còn cần tích hợp. GPS/chỉ đường đã
kiểm thử native trên emulator; nghiệm thu GPS, camera và mở email recovery/deep
link trên điện thoại được theo dõi riêng. Các lượt bàn giao legacy thiếu ảnh
hợp lệ vẫn bị chặn xác nhận theo quy tắc backend.



## 📑 8. Tài liệu và quy trình nộp bài

- [Đề cương StudyShare](docs/De_cuong_StudyShare_Nhom12_65KTPM.docx).
- [Quy tắc nghiệp vụ](docs/QUY_TAC_NGHIEP_VU.md) và [quy trình hoạt động](docs/QUY_TRINH_HOAT_DONG.md).
- [Thiết kế UI/UX](docs/StudyShare_UIUX_MVP_va_HuongDan_TrienKhai.md) và [contracts](docs/CONTRACTS.md).
- [Nền tảng kỹ thuật](docs/TECHNICAL_FOUNDATION.md), [state machines](docs/STATE_MACHINES.md) và [quy trình Git nhóm](docs/QUY_TRINH_GIT_NHOM.md).
- [Báo cáo tổng kết đề tài](docs/BAO_CAO_TONG_KET_DE_TAI.docx); hướng dẫn môi trường tại [README ứng dụng](src/README.md).

Nhóm kiểm thử trên `integration/nhom12-65ktpm`, sau đó chuyển bản được nghiệm thu
sang `nhom12-65ktpm` bằng PR nội bộ. PR nộp thầy lấy từ
`NguyenTruongNT:nhom12-65ktpm` vào `oanhcuongdo/project-ptuddd:main`, theo tiêu đề
**`[Nộp bài] nhom12-65ktpm - StudyShare`**.
