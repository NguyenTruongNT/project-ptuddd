# Bàn giao kỹ thuật và nghiệm thu ngày 5

Ngày đối chiếu: 29/11/2026. Đây là trạng thái triển khai/kiểm thử, không phải nguồn
quy tắc nghiệp vụ mới. Quy tắc nằm trong `QUY_TAC_NGHIEP_VU.md`, API tại `CONTRACTS.md` §17.

## 1. Phạm vi và môi trường

- Dùng lại `feature/nhom12/truong-qr-home`, đồng bộ fast-forward từ integration `3e5ef25`.
- Bổ sung nguồn thông báo, RPC, receipt, adapter tương thích client cũ, xác thực
  object ảnh bàn giao và bộ kiểm thử phối hợp. Không lập trình camera scanner thay Đăng.
- Sau khi Trường xác nhận triển khai, Cloud đã áp đủ năm migration còn thiếu và
  kiểm thử JWT/Storage/RPC thật ngày 29/11/2026. Code bàn giao theo năm commit
  trên nhánh hiện có, cần thành viên khác review trước khi merge vào integration.
- Cloud có đủ 20 migration, gồm `20261128000100` của #33, hai migration Request
  của #32 và ba migration `20261129000100`–`20261129000300` của đợt này.
- Không chạy operation thu hồi UPDATE(read_at) trong bước chuẩn bị hoặc migration tự động.

## 2. Đầu ra cho từng thành viên

| Thành viên | Có thể dùng trên local và Cloud development | Còn phối hợp khi phát hành |
|---|---|---|
| Khanh | RPC Request/mượn trả đã áp Cloud; ListingDetails/BorrowPolicy giữ nguyên; test duyệt đồng thời, snapshot và notification Request | Kiểm thử UI với dữ liệu thật và review contract |
| Đăng | QR verifier/Storage và ID chặng thật; upload JPEG đúng MIME; lỗi camera không tạo ảnh mô phỏng ở phiên thật; server chặn path chưa upload | Camera QR Android, chụp thực tế, khôi phục nháp/offline; không coi HTTP test nhập payload là camera scan |
| Sơn | Adapter ưu tiên RPC giữ interface; fanout đúng Request/A/B/C/Issue, receipt bền vững; badge toàn hộp thư; route Task cho courier | Review adapter/ma trận sự kiện, nghiệm thu client đã phát hành rồi cùng Trường cutover quyền PATCH |
| Trường | Auth/Material/Listing/QR/Home, backend và bộ test dùng chung; năm migration đã áp Cloud và QA đã dọn | Tập hợp bằng chứng Android, phối hợp xử lý Handover legacy, review các module rồi mở PR trên nhánh hiện có |

## 3. Chạy kiểm thử local

Tại `nhom12-65ktpm/src`, mở Docker Desktop:

```powershell
npx.cmd supabase@3.3.0 start
npx.cmd supabase@3.3.0 migration up --local --include-all
npx.cmd supabase@3.3.0 functions serve
```

Giữ terminal Edge Function đang chạy để kiểm tra bytes ảnh Material; terminal khác:

```powershell
flutter pub get
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
npx.cmd supabase@3.3.0 test db
npx.cmd supabase@3.3.0 db lint --local
./tool/test_handoff_local.ps1
./tool/test_qr_home_local.ps1
./tool/test_listing_local.ps1 -IncludeSharedContracts
./tool/test_listing_android.ps1 -Device emulator-5554
```

Chế độ local chỉ cho URL localhost. Chế độ Cloud cần cờ `RUN_HANDOFF_CLOUD` riêng,
không được bật đồng thời hai môi trường và chỉ nhận đúng URL project của nhóm.
Admin key giữ ở môi trường host, tạo bốn account QA dùng một lần và dọn đúng UUID.
Manifest phục hồi trong `.dart_tool` chỉ lưu định danh, không lưu mật khẩu/key/JWT.
Luồng chạy dùng repository sản phẩm:
ảnh Material → Listing → Request đua duyệt → giao hộ hai chặng → trả trực tiếp;
DONATE/SELL và chuyển chủ giữ QR; ảnh thực được tải qua Storage/Signed URL HTTP;
người ngoài bị từ chối; mất ACK markAll/retry bằng repository mới và hai lệnh cùng key.
pgTAP bổ sung kiểm tra quyền, input biên, rollback, dữ liệu legacy và cutover trong
transaction rollback. Fixture metadata Storage trong pgTAP không thay cho test tải bytes thật.

## 4. Triển khai và xác minh Cloud

Đối chiếu lịch sử project `studyshare-nhom12-dev` (`dacrjfgleursgtnzeoix`) trước khi thực hiện:

```powershell
npx.cmd supabase@3.3.0 migration list --remote=dacrjfgleursgtnzeoix
npx.cmd supabase@3.3.0 db push --remote=dacrjfgleursgtnzeoix --include-all --skip-vault --dry-run
```

Trước triển khai, hai migration ngày 27/11 bị thiếu dù Cloud đã có phiên bản ngày
28/11, nên cần `--include-all`. Dry-run liệt kê đúng 00300/00400 ngày 27/11 và ba
migration ngày 29/11. Sau khi Trường xác nhận, đã chạy:

```powershell
npx.cmd supabase@3.3.0 db push --remote=dacrjfgleursgtnzeoix --include-all --skip-vault --yes
./tool/test_handoff_cloud.ps1
```

Cả năm file áp thành công; lịch sử local/Cloud khớp đủ 20 migration. Không sửa
history thay việc thực thi, đổi version file, reset database, đồng bộ seed/Vault,
thêm role hoặc nới quyền service_role để chữa lỗi. Script QA không tự deploy.

Trước triển khai đã xác minh kết nối bằng chính URL/key công khai trong asset:
Auth `/auth/v1/settings` trả HTTP 200; `get_home_overview` trả HTTP 401/42501 khi
chưa đăng nhập, đúng yêu cầu xác thực. RPC mới `get_my_notifications` trả HTTP
404/PGRST202, phù hợp với lịch sử Cloud chưa có migration notification. Truy vấn
catalog chỉ đọc cũng xác nhận chưa có RPC Request/trả sách/thông báo mới.
`db push --dry-run --include-all --skip-vault` thành công, liệt kê đúng năm file
ở trên, không có seed hoặc role cần đồng bộ và không áp thay đổi lên database.
Đây là bằng chứng preflight; kết quả nghiệm thu sau triển khai ghi ở dưới.
Log kiểm tra: `src/.dart_tool/day5-connection-cloud-*.log`.

Sau triển khai, harness Cloud chạy đạt bằng JWT A/B/C và outsider: Request đua
duyệt, read model Request, thông báo/markRead/markAll và retry mất ACK, giao hộ hai
chặng với JPEG thật, Signed URL HTTP 200, trả BORROW, DONATE/SELL và chuyển chủ giữ
QR. Có kiểm tra input trực tiếp ở server, anonymous bị chặn, người khác không đánh
dấu đọc hoặc xem ảnh/Issue; Issue phát thông báo an toàn và đóng khi đủ đồng thuận.
Chín RPC Request/trả/thông báo chỉ có quyền authenticated, không có quyền anon.
Toàn bộ QA đã dọn. Khi client RPC đã được phát hành và Sơn nghiệm thu, chạy
operation cutover riêng; đọc hộp thư và markRead/markAll phải vẫn
hoạt động, PATCH trực tiếp phải bị từ chối. Backend sẵn sàng tích hợp và hoàn tất
cutover là hai mốc riêng, không tự đại diện xác nhận của Sơn/Khanh/Đăng.

Preflight chỉ đọc `src/supabase/audits/handover_uploaded_evidence.sql` cũng phải
được xem trước khi triển khai guard ảnh. Kiểm kê Cloud ngày 29/11 ghi nhận 148
Handover: 24 awaiting, 108 confirmed, 8 disputed và 8 pending; chưa có bản nào có
object thỏa đồng thời owner Storage, MIME, size và binding mới. Điều này không
khẳng định tất cả ảnh đã mất: fixture cũ có thể có metadata/owner không đạt.
24 lượt awaiting sẽ bị chặn ACK theo validation mới; không triển khai rồi coi
chúng là đã nghiệm thu hoặc tự gán owner Storage để qua kiểm tra.
Giữ nguyên lịch sử confirmed. Với lượt chưa nhận có ảnh không hợp lệ, các bên
dùng luồng từ chối/báo Issue, thống nhất giải quyết và tạo Handover mới với ảnh
thực theo SS-BR; không reset DB, xác nhận thay người nhận hoặc xóa lịch sử.
Các luồng demo nghiệm thu mới dùng dữ liệu tạo qua Auth/Storage/RPC sản phẩm.

## 5. Bằng chứng và giới hạn

Kết quả đã thực thi ngày 29/11/2026 trên bản code workspace:

| Kiểm tra | Kết quả |
|---|---|
| Flutter analyze | Không có issue |
| Flutter unit/widget | 434 đạt; 8 integration opt-in bỏ qua trong lệnh chung |
| pgTAP | 281/281, 10 file, rollback fixture |
| DB lint | Không có lỗi hoặc warning sau sửa volatility Request receipt |
| Auth local + password policy | Hai script chạy riêng đạt; gồm PKCE recovery và server chặn mật khẩu yếu |
| QR/Home local | Đồng thời, retry, đổi chủ, hard block và tổng Home đạt |
| Listing + shared contracts local | JWT, snapshot, rollback, Request/hide và archive đạt; harness dọn sạch |
| Handoff local | Request đua duyệt, ACK thông báo, giao hộ hai chặng, trả, DONATE/SELL, Storage/Signed URL và QR đổi chủ đạt |
| Handoff Cloud | JWT thật qua repository sản phẩm, Auth/Storage/Edge/RPC, phân quyền, input server, retry và fanout Issue đạt; chạy lại bản harness mở rộng trên local cũng đạt |
| Cloud sau triển khai | 20/20 migration khớp; 9 RPC Request/trả/thông báo có quyền authenticated và không có quyền anon |
| Bảo toàn dữ liệu Cloud | Đối chiếu count/hash 26 bảng trước triển khai và sau dọn QA khớp; chỉ bỏ các cột mặc định mới thêm khi chuẩn hóa hash |
| Android emulator API 37 | SQLite nháp, SELL công bố có ảnh, ẩn/hiện và logout đạt |
| APK debug thường | Build thành công; `build/app/outputs/flutter-apk/app-debug.apk` |
| Dọn fixture | 0 account `handoff-*` trên local/Cloud; 0 RPC `_test_listing_review_*`; local và Cloud có đủ 20 migration |

Log chi tiết ở `src/.dart_tool/day5-*.log`, được Git bỏ qua; baseline/final Cloud ở
`day5-cloud-before.json` và `day5-cloud-after-qa.json`. Chưa chạy operation cutover.
Không đánh dấu camera
QR/chụp thực tế/offline trên điện thoại hoặc Cloud đạt chỉ vì test widget/HTTP/APK đạt.
Realtime, FCM, theo dõi GPS liên tục và thanh toán tự động không thuộc nghiệm thu MVP.

## 6. Phân chia 5 commit bàn giao

Trường đã xác nhận commit/push. Tiếp tục dùng nhánh `feature/nhom12/truong-qr-home`
và mở PR mới vào `integration/nhom12-65ktpm`; không mở lại PR #31 đã đóng,
không force-push hoặc tự merge trước khi thành viên khác review.

| Commit | Nhóm file |
|---|---|
| `feat(nhom12-65ktpm): notification - them fanout va RPC idempotent` | Migration notification + sửa volatility Request receipt; operation cutover |
| `feat(nhom12-65ktpm): notification - noi adapter RPC va tuong thich Cloud` | Gateway callback PGRST202; interface comment, adapter RPC/legacy, provider/nhãn và test repository |
| `fix(nhom12-65ktpm): handover - xac thuc anh upload va MIME JPEG` | Migration guard ảnh, audit, Storage client/Prepare/provider, test lỗi camera và fixture pgTAP Handover |
| `feat(nhom12-65ktpm): handoff - kiem thu luong lien thong Cloud va Android` | pgTAP phối hợp, HTTP harness/script local/Cloud, helper cleanup Cloud theo UUID và cleanup integration hiện có; Android sử dụng script đã có |
| `docs(nhom12-65ktpm): handoff - chot nghiep vu va ban giao ngay 5` | SS-BR, contracts, đề xuất Notification, shared handoff, README và tài liệu này |

## 7. Bổ sung điểm vào nhận bàn giao trực tiếp

Sau mốc bàn giao trên, SCR-14 đã nối lượt trực tiếp thật sang SCR-18/20:
người giao tiếp tục chuẩn bị khi PENDING; người nhận mở **Xem minh chứng và xác
nhận nhận** khi đã nộp ảnh. Áp dụng cả giao A → B và trả B → A. Mở từ thông báo
hoặc quay lại màn cha đều tải lại snapshot; có nút Tải lại cho thiết bị khác.
Không cần sao chép Handover ID vào URL. Contract bổ sung tại [§18](CONTRACTS.md#18-điểm-vào-bàn-giao-trực-tiếp-từ-transaction).

Kiểm tra bản bổ sung ngày 29/11/2026: analyze không có issue, 447 unit/widget đạt
(8 integration opt-in bỏ qua trong lệnh chung), pgTAP 299/299 trên 11 file,
DB lint không có lỗi/warning, build web debug thành công. Chín test mới kiểm tra
DTO cũ/sai, vai trò giao/nhận, cache thông báo, mobile 360px và điều hướng qua
màn SCR-18/20 thật. Harness HTTP local và Cloud đều đạt cả BORROW trực tiếp hai
chiều, DONATE/SELL, giao hộ, ảnh/Signed URL và QR với JWT thật.

Cloud đã áp migration `20261129000400`, tổng 21 phiên bản. Sau dọn QA, count/hash
25 bảng public/Storage khớp trước chạy; Auth vẫn 8 tài khoản, 0 tài khoản
`handoff-*`, 0 manifest còn lại. Hash `auth.users` thay đổi trong khoảng kiểm tra,
nên không kết luận dữ liệu Auth khớp từng cột chỉ từ số lượng tài khoản.
Log/baseline: `src/.dart_tool/direct-handover-*`, không đưa vào Git.
Không chạy lại nghiệm thu camera/thiết bị Android cho bản này; guard ảnh legacy
và operation cutover giữ trạng thái đã nêu ở trên. Bản sửa được gom một commit
`fix(nhom12-65ktpm): handover - noi luong xac nhan ban giao truc tiep`
trên nhánh `feature/nhom12/truong-qr-home`.

## 8. Hoàn thiện điểm hẹn giao trực tiếp, giao hộ và trả sách

Trường hỗ trợ hoàn thiện phần phối hợp theo yêu cầu nhóm trưởng: SCR-16 nhập một
điểm gặp chung khi trực tiếp hoặc hai điểm khi giao hộ, lưu cả ghi chú/thời gian
đã hẹn. SCR-14/18/20 và SCR-17 hiển thị dữ liệu từ cùng RPC; chiều trả có thông
tin riêng. Người giao sửa điểm trực tiếp khi PENDING, sau nộp ảnh thì khóa. Lượt
legacy thiếu địa điểm ghi rõ chưa thiết lập. GPS chỉ lấy khi bấm và xác nhận;
nhập tay vẫn hoạt động khi từ chối quyền/tắt định vị. Sao chép địa chỉ và mở
chỉ đường đã nối Clipboard/URL launcher thật, không còn tọa độ hoặc Snackbar giả.

Contract và quyền xem tại [CONTRACTS §19](CONTRACTS.md#19-điểm-hẹn-giaonhận-và-chỉ-đường).
Ba migration bổ sung `20261129000500`–`20261129000700` đã áp dụng lên local và
Cloud development, tổng 24 phiên bản. Giữ API cũ cho tương thích; form mới gọi
RPC điểm hẹn có validation, receipt nguyên tử và key nội bộ ngẫu nhiên. Đăng
review giao nhận/GPS; Sơn review chi tiết giao dịch; Khanh review chiều trả.

Kết quả: 456 unit/widget đạt, 8 integration opt-in bỏ qua trong lệnh chung;
330 pgTAP trên 12 file đạt; analyze và DB lint không có issue. Harness HTTP local
và Cloud kiểm tra lưu/đọc điểm/ghi chú, quyền, retry và khóa sau nộp ảnh; Cloud
chạy lại sau các migration cuối, gồm whitespace Unicode gọi thẳng RPC. Count/hash
26 bảng khớp baseline sau dọn; 0 account `handoff-*`, 0 plan QA còn lại.

Build web debug và APK debug đạt. `integration_test/meeting_android_test.dart`
chạy đạt qua plugin native trên emulator Pixel 5/API 37: GPS nhận tọa độ mô phỏng
và URL chỉ đường mở thành công. Chạy lại bằng `tool/test_meeting_android.ps1`
khi emulator đã mở; harness chỉ cấp foreground permission và phát GPS cho
emulator, không dùng vị trí điện thoại hay ghi dữ liệu Supabase. Chưa đại diện
cho nghiệm thu GNSS/cấp quyền trên điện thoại vật lý. Log nằm tại
`src/.dart_tool/meeting-*`, được Git bỏ qua. Phần bổ sung được gom trong commit
`feat(nhom12-65ktpm): handover - hoan thien diem hen va chi duong`
trên nhánh `feature/nhom12/truong-qr-home` để review cùng commit ở mục 7.
APK thường đã cài và mở thành công trên điện thoại USB Android 15; chưa nghiệm
thu GPS/camera thực tế trên điện thoại này.

## 9. Tinh chỉnh giao diện và đổi mật khẩu tài khoản

Các màn tin đăng/giao nhận dùng nền trơn, nhóm nội dung và thao tác rõ ràng;
UUID nằm trong mục hỗ trợ, tên người tham gia lấy từ read model được cấp quyền.
Tin bị khóa hiển thị nội dung đọc và lý do từ server. Đổi mật khẩu mở từ Cá nhân,
kiểm tra mật khẩu hiện tại qua Auth, phân biệt ACK update/lỗi logout/mất ACK;
recovery và các định danh nghiệp vụ được giữ nguyên. Contracts tại §20–21.

Kiểm tra local: 474 Flutter unit/widget đạt (8 integration opt-in bỏ qua trong
lệnh chung), 335 pgTAP đạt; hai harness Auth/recovery và password policy chạy
riêng qua Supabase local thật đều đạt; analyze và DB lint không có lỗi.
Build web debug và APK ARM64 debug đều đạt.
Migration `20261129000800` và `auth.email.require_current_password=true` đã áp
local khi bàn giao PR #38; hai commit UI/Auth đã được review và merge vào
integration. Cloud được đồng bộ trong đợt bên dưới; giữ nguyên các bản ghi demo/lịch sử cũ.

## 10. Đồng bộ Cloud và chuẩn bị nghiệm thu trước phát hành — 30/11/2026

Cloud development đã đủ **25/25 migration**, gồm nhãn tên người tham gia tại
`20261129000800`. Cấu hình Auth đã bật `require_current_password`; config diff
không còn thay đổi thuộc tính được quản lý, 17 thuộc tính ngoài phạm vi giữ
nguyên (SMTP, redirect, MFA và các thiết lập khác).

Harness `tool/test_password_cloud.ps1` đạt với SDK và AuthSessionService thật:
thiếu/sai mật khẩu hiện tại bị chặn; mật khẩu mới đăng nhập được, mật khẩu cũ và
refresh token cũ bị từ chối; recovery được Auth xác minh vẫn đặt mật khẩu mà
không cần mật khẩu cũ. Link recovery QA được tạo/xác minh bằng API, không gửi
email; kết quả này không thay cho nghiệm thu mở email/deep link trên điện thoại.
Harness `tool/test_handoff_cloud.ps1` chạy đạt luồng Request, giao hộ, trả,
SELL/DONATE, QR, ảnh và thông báo; bổ sung xác nhận nhãn tên từ RPC, C chưa được
chọn không đọc tên các bên hoặc điểm hẹn riêng. Tài khoản/fixture QA được dọn
đúng UUID sau mỗi lần chạy. Sau dọn QA, count/hash của 27 bảng public/private/
Storage khớp baseline, Auth vẫn 8 tài khoản, không còn tài khoản hay manifest QA.
DB lint Cloud không có lỗi. Log tại `src/.dart_tool/backend-sync-*`, bị Git bỏ qua.
Analyze không có issue; 475 test Flutter đạt, 9 test tích hợp opt-in bỏ qua trong
lệnh chung. Hai harness Cloud ở trên đã chạy riêng và đạt, không suy từ test mock.

README ứng dụng được cập nhật theo backend hiện tại; tỷ lệ 100% trong danh sách
nhóm là mức hoàn thành phần việc được giao theo xác nhận của nhóm trưởng.
Đồng bộ commit `faa1d56` từ `upstream/main` bằng Git merge, giữ nguyên hai file
báo cáo thống kê do thầy thêm và lịch sử tác giả. Không chỉnh README/.gitignore
gốc. Chưa mở PR `integration/nhom12-65ktpm` → `nhom12-65ktpm` hoặc PR nộp thầy.
