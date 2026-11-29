# StudyShare — hướng dẫn chạy và kiểm thử

Mã nguồn Flutter Android của Nhóm 12 – 65KTPM. Tổng quan và phân công tại
[README nhóm](../README.md), [danh sách nhóm](../danhsachnhom.md).
Các lệnh dưới chạy trong `nhom12-65ktpm/src/`, trừ khi ghi rõ vị trí khác.

## 1. Chuẩn bị và chạy Cloud development

Cài Git, Flutter SDK/Dart đáp ứng `pubspec.yaml`, Android SDK và Android Studio
hoặc VS Code. Mở emulator hoặc kết nối Android qua USB debugging, chấp nhận
quyền kết nối trên điện thoại. Cần Internet và tài khoản thử nghiệm riêng.

```powershell
flutter doctor
flutter pub get
flutter devices
flutter run -d emulator-5554
```

Thay `emulator-5554` bằng ID từ `flutter devices`. Chạy trên Chrome:

```powershell
flutter run -d chrome
```

Ứng dụng mặc định đọc `assets/config/supabase.public.json` trong Git để kết nối
Supabase Cloud development. Không cần tạo file trong `.dart_tool/`; `flutter clean`
không xóa cấu hình công khai này. Không thêm `SUPABASE_ENABLED=false` khi kiểm tra
backend thật. Thiếu/sai cấu hình hiển thị lỗi, không tự chuyển sang mock.

Auth/Profile, Material/Listing, Request/mượn trả, Transaction/Payment/Issue,
Delivery/Handover, QR/Home và Notification đã có adapter backend thật.
Mốc 30/11/2026: Cloud đã đủ 25/25 migration và bật
`auth.email.require_current_password=true`. Kết quả và giới hạn theo
[báo cáo tổng kết](../docs/BAO_CAO_TONG_KET_DE_TAI.docx).

## 2. Đăng nhập và kiểm tra luồng cơ bản

1. Đăng ký → xác minh email nếu Auth yêu cầu → đăng nhập.
2. Cá nhân → sửa tên; Cài đặt → đổi theme/ngôn ngữ. Tùy chọn tự lưu, khởi động lại
   kiểm tra giữ đúng lựa chọn; logout không để lại dữ liệu riêng của tài khoản cũ.
3. Đăng tin → Đăng tin mới → chọn/thêm tài liệu, ảnh → lưu nháp hoặc công bố
   BORROW/DONATE/SELL. SELL phải có giá nguyên VND hợp lệ, công bố cần 1–5 ảnh hợp lệ.
4. Tài khoản B mở Khám phá → chi tiết tin → gửi yêu cầu. BORROW chọn 1–30 ngày;
   A vào Trung tâm yêu cầu để duyệt. Duyệt một người khóa yêu cầu cạnh tranh.
5. Mở Giao dịch → chi tiết. SELL cần A xác nhận đã nhận tiền ngoài ứng dụng
   trước bàn giao. Thiết lập điểm hẹn; chọn trực tiếp hoặc đăng nhiệm vụ giao hộ.
6. Mỗi chặng: người giao đối chiếu mã → upload ảnh → nộp minh chứng;
   đúng người nhận mở lượt chờ nhận từ chi tiết giao dịch/nhiệm vụ hoặc thông báo
   → xem ảnh → xác nhận đã nhận hoặc từ chối/báo sự cố.
7. BORROW: B yêu cầu trả → bàn giao chiều trả → A xác nhận nhận lại mới hoàn tất.
   DONATE/SELL chuyển chủ khi đủ điều kiện server; lịch sử giữ nguyên.

Quy trình đầy đủ và nhánh lỗi theo [SS-WF](../docs/QUY_TRINH_HOAT_DONG.md),
quy tắc theo [SS-BR](../docs/QUY_TAC_NGHIEP_VU.md).

## 3. Auth, recovery và đổi mật khẩu

Đăng ký/đặt mật khẩu mới yêu cầu tối thiểu 8 ký tự, có chữ hoa A–Z, chữ thường
a–z, số và ký tự đặc biệt; xác nhận phải khớp. Đăng nhập để Auth kiểm tra tài
khoản cũ, không áp policy tạo mới để chặn đăng nhập. `AUTH_MIN_PASSWORD_LENGTH`
mặc định 8, không cho hạ dưới 8; nếu đổi server policy cần đồng bộ client.

Cá nhân → Đổi mật khẩu: nhập mật khẩu hiện tại, mật khẩu mới khác mật khẩu cũ
và xác nhận. Auth kiểm tra lại mật khẩu hiện tại. Sau thành công đăng nhập lại
bằng mật khẩu mới; refresh token phiên cũ bị thu hồi. Mất ACK cần xác minh kết
quả, không báo đổi thành công chỉ từ trạng thái client.
Tài khoản chỉ OAuth quản lý mật khẩu tại nhà cung cấp theo contract.

Quên mật khẩu từ Login gửi recovery; chỉ phiên recovery được xác minh mới có
quyền đặt mật khẩu. Mở route reset trực tiếp không cấp quyền.
Android callback: `studyshare://auth/callback`; web có redirect riêng theo môi
trường. Khi cấu hình project khác phải thiết lập allowlist/SMTP tương ứng;
không đồng bộ đè SMTP, redirect hoặc OAuth secrets bằng cấu hình local.
Nút Google/GitHub trong UI không là bằng chứng provider đã được bật/nghiệm thu.

## 4. Chế độ demo

```powershell
flutter run -d chrome --dart-define=SUPABASE_ENABLED=false
```

Chọn **Xem bản demo** ở Login. Dữ liệu được ghi rõ là mô phỏng, không tạo phiên
Supabase giả và không chứng minh giao nhận ngoài đời. Không đưa tài khoản,
ngân hàng hoặc chứng cứ thật vào fixture.

## 5. Supabase local

Cần Docker Desktop đang chạy và Node.js/npm. Dùng CLI cùng phiên bản với script
nhóm, hiện gọi `supabase@3.3.0`. Các lệnh sau chỉ tác động backend local:

```powershell
npx.cmd supabase@3.3.0 start
npx.cmd supabase@3.3.0 migration up --local --include-all
npx.cmd supabase@3.3.0 test db
npx.cmd supabase@3.3.0 db lint --local
```

Lấy cấu hình local vào biến terminal, không in toàn bộ đối tượng có khóa quản trị:

```powershell
$studyShareLocal = (npx.cmd supabase@3.3.0 status -o json 2>$null | Out-String) | ConvertFrom-Json
flutter run -d chrome --dart-define=SUPABASE_URL=http://127.0.0.1:54321 "--dart-define=SUPABASE_PUBLISHABLE_KEY=$($studyShareLocal.PUBLISHABLE_KEY)"
```

Android Emulator thay URL bằng `http://10.0.2.2:54321`. Điện thoại USB có thể dùng
`adb -s <device-id> reverse tcp:54321 tcp:54321`, rồi URL `http://127.0.0.1:54321`;
nếu dùng LAN phải có địa chỉ/firewall phù hợp. `10.0.2.2` không áp dụng cho điện
thoại thật. Luôn truyền đủ cặp URL và publishable key; không lấy service_role
đưa vào app. Dừng/chạy lại Flutter khi thay dart defines.

Email local ở `http://127.0.0.1:54324`. Link email chứa localhost mở trên emulator
cần `adb reverse` cổng 54321 như trên. Nếu đổi cấu hình Auth local, stop/start
stack để nạp lại; không cần reset database. `db reset` xóa dữ liệu local,
chỉ dùng khi chủ động khởi tạo lại môi trường thử nghiệm.

## 6. Cấu hình project riêng và migration

Ghi đè bằng `--dart-define` hoặc `--dart-define-from-file=.env.supabase.json`
(file cá nhân bị Git bỏ qua), chứa đủ URL/key của cùng project.
File `assets/config/supabase.public.json` chỉ giữ URL và publishable key;
không có service_role, secret, mật khẩu DB/SMTP/OAuth hoặc token đăng nhập.

Schema vật lý/RLS/RPC ở [supabase/migrations](supabase/migrations/), hàm kiểm tra
ảnh ở [supabase/functions](supabase/functions/). Không sửa migration đã chạy
để thay đổi lịch sử. Triển khai Cloud là thao tác riêng sau review/local test;
chạy Flutter không tự deploy migration hoặc đồng bộ cấu hình Auth.
Giữ nguyên dữ liệu demo/lịch sử; bản ghi cũ thiếu ảnh cần giải quyết theo nghiệp
vụ, không mở quyền hoặc bỏ guard để xác nhận được.

## 7. Kiểm thử và build

```powershell
flutter analyze
flutter test
flutter build web
flutter build apk --debug
```

APK: `build/app/outputs/flutter-apk/app-debug.apk`. Kiểm tra tổng hợp:

```powershell
./tool/check_shared.ps1
./tool/check_shared.ps1 -Database -AndroidBuild
```

Tùy chọn Database cần local stack; script không tự deploy Cloud hoặc push Git.
Các bài opt-in bỏ qua trong lệnh `flutter test` phải chạy riêng, không tính là
đạt chỉ vì suite chung xanh.

| Phạm vi | Harness chạy riêng trong `tool/` |
|---|---|
| Auth/recovery, policy mật khẩu local | `test_auth_local.ps1`, `test_password_policy_local.ps1` |
| Material/ảnh | `test_material_local.ps1`, `test_material_cloud.ps1` |
| Listing, race/contract dùng chung | `test_listing_local.ps1 -IncludeSharedContracts`, `test_listing_cloud.ps1` |
| Giá SELL trên JavaScript | `check_listing_web_price.ps1` |
| QR/Home | `test_qr_home_local.ps1`, `test_qr_home_cloud.ps1` |
| Luồng giao nhận, quyền, ảnh, thông báo | `test_handoff_local.ps1`, `test_handoff_cloud.ps1` |
| Đổi mật khẩu/recovery Cloud | `test_password_cloud.ps1` |
| Android Listing/điểm hẹn | `test_listing_android.ps1`, `test_meeting_android.ps1` |

Harness Cloud chỉ dành cho đợt nghiệm thu được giao, đúng project development
đã link và CLI quản trị đã đăng nhập; script tạo/dọn fixture QA riêng theo UUID.
Quyền quản trị chỉ ở tiến trình test; thao tác sản phẩm dùng JWT người dùng thật.
Không tự chạy harness Cloud như một phần unit test. Harness Listing local cần
serve `verify-material-image` theo cấu hình script; không tắt kiểm tra ảnh.
Kết quả theo từng mốc và các giới hạn được ghi trong báo cáo tổng kết.

## 8. Giới hạn nghiệm thu và xử lý lỗi môi trường

- SCR-19 có preview camera mô phỏng và nhập payload gọi server thật; **chưa tích
  hợp quét/giải mã QR từ camera**. Ảnh bằng chứng dùng image_picker thật.
- Chrome lấy vị trí khi browser cho phép và có secure context; độ chính xác tùy
  máy/dịch vụ vị trí, không bảo đảm như GPS điện thoại. Luôn có nhập tay.
- GPS/chỉ đường đã kiểm tra native trên emulator; camera QR, GPS thiết bị thật
  và mở email recovery/deep link trên điện thoại cần nghiệm thu riêng.
- Thông báo đang ưu tiên RPC, còn adapter bảng RLS chuyển tiếp; chưa thực hiện
  cutover đóng PATCH legacy. Thanh toán/hoàn tiền ngoài ứng dụng, không có gateway.
- Không có thiết bị: mở emulator/USB debugging rồi lấy lại ID. Lỗi Kotlin cache:
  dừng Gradle, `flutter clean`, `flutter pub get`, build lại; không nâng package
  hàng loạt trong đợt sửa tài liệu.
- Thiếu file cấu hình cá nhân trong `.dart_tool`: bỏ tham số file đó để dùng cấu
  hình public đi kèm, hoặc tạo override ở vị trí không bị clean xóa.

Nguồn kiến trúc: [TECHNICAL_FOUNDATION](../docs/TECHNICAL_FOUNDATION.md);
API: [CONTRACTS](../docs/CONTRACTS.md); cộng tác: [Git nhóm](../docs/QUY_TRINH_GIT_NHOM.md).
