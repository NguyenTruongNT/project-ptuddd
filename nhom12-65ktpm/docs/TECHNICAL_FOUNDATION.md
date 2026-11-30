# STUDYSHARE — NỀN TẢNG KỸ THUẬT

> **Mã:** SS-TECH-01 · **Cập nhật:** 30/11/2026\
> **Phạm vi:** kiến trúc và quy ước kỹ thuật dùng chung của Nhóm 12 – 65KTPM.

## 1. Nguồn tài liệu và phạm vi

[Quy tắc nghiệp vụ](QUY_TAC_NGHIEP_VU.md) là nguồn nghiệp vụ chính thức duy nhất.
[Quy trình](QUY_TRINH_HOAT_DONG.md) mô tả hành trình người dùng;
[contracts](CONTRACTS.md) mô tả dữ liệu, API và quyền;
[state machines](STATE_MACHINES.md) mô tả chuyển trạng thái.
Kết quả, bằng chứng kiểm thử và giới hạn được tổng hợp trong
[báo cáo đề tài](BAO_CAO_TONG_KET_DE_TAI.docx), không dùng tài liệu kế hoạch cá nhân làm chuẩn nhóm.

Android là nền tảng nghiệm thu chính. Chrome dùng để phát triển/kiểm tra giao
diện và backend; không thay cho nghiệm thu camera, GPS và deep link trên Android.
Không thuộc MVP: cổng thanh toán tự động, ví, chat, GPS liên tục hoặc quản trị
tranh chấp có quyền ép sửa lịch sử.

## 2. Công nghệ đang sử dụng

| Thành phần | Triển khai | Trách nhiệm |
|---|---|---|
| Giao diện | Flutter/Dart, Material 3, Inter | Màn hình nghiệp vụ, theme, phản hồi và accessibility |
| Trạng thái / route | Riverpod / go_router | Provider theo phiên, auth guard, shell 5 tab, màn con có Back |
| Xác thực | Supabase Auth | Email/password, phiên, recovery và đổi mật khẩu |
| Nguồn dữ liệu | Supabase PostgreSQL | Owner/holder, trạng thái, snapshots và lịch sử |
| Ghi nghiệp vụ | RPC PostgreSQL | Kiểm tra actor, transaction, lock, idempotency và Event |
| Bảo mật / ảnh | RLS, private Storage, Signed URL | Quyền theo A/B/C và từng chặng; ảnh có thời hạn truy cập |
| Cục bộ | sqflite / shared_preferences | Nháp Material/bàn giao; tùy chọn và nháp Listing |
| Thiết bị | image_picker, qr_flutter, geolocator, url_launcher | Ảnh, hiển thị QR, lấy vị trí chủ động, mở chỉ đường |
| Ngôn ngữ | gen-l10n / ARB | Việt/Anh; không dịch nội dung do người dùng nhập |
| Kiểm thử | flutter_test, integration_test, pgTAP, harness HTTP/SDK | UI, repository, RLS, atomicity và luồng thật |

Phiên bản thư viện lấy từ [pubspec.yaml](../src/pubspec.yaml) và
[pubspec.lock](../src/pubspec.lock). Dự án hiện dùng sqflite; không yêu cầu cài
Drift hoặc tạo một dự án Flutter mới để chạy mã nguồn.

## 3. Cấu trúc mã nguồn hiện tại

```text
nhom12-65ktpm/
├── README.md
├── danhsachnhom.md
├── docs/                     # 8 nguồn chung và 1 báo cáo tổng kết DOCX
└── src/                      # Gốc dự án Flutter
    ├── lib/
    │   ├── app/              # Bootstrap, router, routes và shell
    │   ├── core/             # Auth, contracts, backend, config, meeting, providers
    │   ├── design_system/    # Theme và widget dùng chung
    │   ├── features/         # auth, home, materials, listings, explore, requests,
    │   │                     # borrow, transactions, deliveries, handovers,
    │   │                     # issues, notifications, profile_settings
    │   └── l10n/
    ├── assets/               # Logo/font/cấu hình công khai dùng khi chạy app
    ├── supabase/             # Migrations, local config, pgTAP, audits, functions
    ├── test/
    ├── integration_test/
    ├── tool/                 # Script kiểm tra local/Cloud/Android
    ├── android/
    └── web/                  # Bản kiểm tra trên Chrome
```

Tổ chức theo feature; dùng `data/`, `domain/`, `presentation/` khi cần.
Chữ ký dùng chung nằm trong `core/contracts`, không sao chép model vào từng UI.
`src/lib/app/` là thư mục Dart nội bộ, không phải dự án `nhom12-65ktpm/app/`.

## 4. Luồng phụ thuộc và xử lý dữ liệu

1. Widget đọc provider/controller, gọi repository interface; adapter thực hiện
   Auth/RPC/Storage. Không gọi MockFixtures trực tiếp để dựng dữ liệu công khai.
2. `core/contracts` không phụ thuộc UI của feature; design system không truy vấn
   database. Màn hình liên kết qua route và contract.
3. Server lấy actor từ JWT, kiểm tra quyền/trạng thái dưới lock rồi ghi thay đổi
   liên quan, snapshot, Event và receipt trong cùng database transaction.
4. UI chỉ báo thành công sau ACK. Timeout chưa rõ kết quả phải giữ key/payload,
   tra receipt hoặc tải lại; không phát sinh command mới để thử đoán kết quả.
5. Offline chỉ lưu nháp/ảnh chờ gửi và đọc cache hợp lệ; không xác nhận nhận,
   chuyển holder/owner hoặc hoàn tất giao dịch trên máy.

## 5. Bootstrap, phiên và điều hướng

Khởi động đọc preferences → khởi tạo cấu hình Supabase → khôi phục Auth session
→ auth guard → Home hoặc Login. Không xin GPS/camera ở Splash.
Thiếu/sai cấu hình backend hiển thị lỗi; không tự chuyển sang mock.

Shell có 5 tab: Trang chủ, Khám phá, Đăng tin, Giao dịch, Cá nhân. Màn chức năng
con có header/Back, giữ trạng thái màn nguồn; đường dẫn chuẩn tại
[app_routes.dart](../src/lib/app/app_routes.dart).
Thông báo/deep link phải kiểm tra lại phiên và quyền trước khi mở nội dung.
Logout/đổi tài khoản vô hiệu cache/provider riêng tư; nháp và tác vụ bất đồng bộ
phải gắn đúng user, không trả dữ liệu của phiên cũ cho phiên mới.

## 6. Backend, quyền và bí mật

Các migration tại [supabase/migrations](../src/supabase/migrations/) là nguồn
schema vật lý và chữ ký RPC. Bảng tại CONTRACTS §2 là mô hình logic, không phải
SQL để chạy lại trên Cloud. Cloud development đã đồng bộ 25 migration tại mốc
30/11/2026; đây là mốc kiểm tra, không phải cam kết cho mọi bản triển khai sau.

- RLS và RPC kiểm tra actor, owner/holder, đối tác và chặng. Không lấy quyền từ
  `user_metadata`, nút UI hoặc global role tự khai báo.
- Ảnh nằm trong bucket private; quyền ảnh Listing, snapshot giao dịch và minh
  chứng được kiểm tra riêng. Signed URL hết hạn phải xin lại theo quyền hiện tại.
- Không đưa QR token vào route/log, hoặc email, ngân hàng, điểm hẹn chi tiết vào
  projection công khai. Ứng viên C chưa được chọn không đọc điểm hẹn riêng/tên các bên.
- App chỉ nhận URL và publishable key. Secret/service_role, database password,
  SMTP và OAuth Client Secret chỉ nằm trong môi trường quản trị tin cậy.
- Không sửa migration đã triển khai để đổi lịch sử; bổ sung migration có review.

## 7. Giao diện và tích hợp thiết bị

UI theo [đặc tả chung](StudyShare_UIUX_MVP_va_HuongDan_TrienKhai.md): tên người
tham gia thay UUID; mã kỹ thuật chỉ trong mục hỗ trợ. Detail/form dùng nền trơn,
nhóm thông tin và CTA rõ; lỗi nghiệp vụ có hướng xử lý bằng tiếng Việt.
Theme/locale/preferences lưu cục bộ, không tham gia state machine giao dịch.

Ảnh bằng chứng dùng camera/gallery thật. GPS chỉ lấy khi người dùng chủ động
cho phép, có nhập tay thay thế; chỉ đường mở ứng dụng bản đồ ngoài.
QR Material được server phát hành/đối chiếu và app hiển thị bằng qr_flutter.
**SCR-19 hiện còn preview camera mô phỏng và nhập payload để kiểm tra server;
chưa có bộ giải mã QR từ camera thực tế.** Không dùng kết quả test RPC để khẳng
định chức năng quét camera đã hoàn thành.

## 8. Phối hợp và kiểm chứng

Phân công hiện hành tại [danh sách nhóm](../danhsachnhom.md). Thay đổi gateway,
DTO, RPC, trigger hoặc RLS dùng chung phải được thành viên tiêu thụ contract
review; không tự tạo model trùng hoặc bỏ guard để demo.
Các điểm giao chính: ListingDetails → Khám phá/Request; Request duyệt →
Transaction; Handover ACK → holder/Transaction; Event → timeline/Notification.

Lệnh chạy, cấu hình local/Cloud, script kiểm thử và callback Auth được tập trung
tại [README ứng dụng](../src/README.md). Kết quả kiểm thử có mốc thời gian trong
báo cáo tổng kết; chỉnh tài liệu không có nghĩa đã chạy lại toàn bộ suite.
Quy trình nhánh, review và nộp bài theo [Git nhóm](QUY_TRINH_GIT_NHOM.md).
