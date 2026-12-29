// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get authChangePasswordTitle => 'Đổi mật khẩu';

  @override
  String get authCurrentPassword => 'Mật khẩu hiện tại';

  @override
  String get authNewPassword => 'Mật khẩu mới';

  @override
  String get authRepeatNewPassword => 'Nhập lại mật khẩu mới';

  @override
  String get authChangePasswordHint =>
      'Sau khi đổi mật khẩu, bạn cần đăng nhập lại. Các phiên trên thiết bị khác cũng được yêu cầu đăng nhập lại khi hết hiệu lực.';

  @override
  String get authCurrentPasswordWrong =>
      'Mật khẩu hiện tại chưa đúng. Vui lòng nhập lại.';

  @override
  String get authPasswordDifferent =>
      'Hãy chọn mật khẩu khác mật khẩu hiện tại.';

  @override
  String get authPasswordChangeUnknown =>
      'Chưa xác định mật khẩu đã đổi hay chưa. Hãy kết thúc phiên rồi đăng nhập lại; dùng Quên mật khẩu nếu cần.';

  @override
  String get authPasswordChangeSignOutPending =>
      'Mật khẩu đã đổi. Chưa xác nhận kết thúc tất cả phiên đăng nhập; hãy thử kết thúc phiên lại.';

  @override
  String get authFinishSignOut => 'Kết thúc phiên và đăng nhập lại';

  @override
  String get authPasswordProviderOnly =>
      'Tài khoản này sử dụng nhà cung cấp đăng nhập. Hãy quản lý mật khẩu tại nhà cung cấp; thiết lập mật khẩu StudyShare lần đầu cần một luồng xác minh riêng.';

  @override
  String get authPasswordRecoveryLink => 'Quên mật khẩu hiện tại?';

  @override
  String get authPasswordChangeSessionExpired =>
      'Phiên tài khoản đã thay đổi hoặc hết hạn. Vui lòng đăng nhập lại.';

  @override
  String get authReauthenticationRequired =>
      'Phiên cần xác minh bổ sung. Hãy đăng xuất và đăng nhập lại trước khi đổi mật khẩu.';

  @override
  String get listingTitle => 'Đăng tin';

  @override
  String get listingCreate => 'Đăng tin mới';

  @override
  String get listingCreateFormTitle => 'Tạo tin đăng';

  @override
  String get listingEditDraftTitle => 'Chỉnh sửa bản nháp';

  @override
  String get listingDetailsTitle => 'Chi tiết tin đăng';

  @override
  String get listingPickerTitle => 'Chọn tài liệu';

  @override
  String get listingPickerHint =>
      'Chọn tài liệu để tạo hoặc tiếp tục tin đăng.';

  @override
  String get listingMaterialSearch => 'Tìm tài liệu';

  @override
  String get listingFilterTitle => 'Lọc theo trạng thái';

  @override
  String listingFilterLabel(String status) {
    return 'Trạng thái: $status ▾';
  }

  @override
  String get listingLocalSection => 'Nháp trên thiết bị';

  @override
  String get listingNoResults => 'Không có kết quả phù hợp.';

  @override
  String get listingNoMaterials =>
      'Bạn chưa có tài liệu. Thêm tài liệu để bắt đầu đăng tin.';

  @override
  String get listingClearFilters => 'Xóa bộ lọc và từ khóa';

  @override
  String get listingClearSearch => 'Xóa từ khóa';

  @override
  String get listingContinueDraft => 'Tiếp tục bản nháp';

  @override
  String get listingManagePublished => 'Quản lý tin đang công bố';

  @override
  String get listingManageHidden => 'Quản lý tin đã ẩn';

  @override
  String get listingMaterialUnavailable =>
      'Tài liệu đang được giữ hoặc có giao dịch; xem thông tin để biết chi tiết.';

  @override
  String get listingBackendUnavailable =>
      'Chức năng đăng tin tạm thời chưa sẵn sàng. Vui lòng thử lại sau.';

  @override
  String get listingUnexpectedError =>
      'Không thể tải hoặc lưu tin đăng. Vui lòng thử lại sau.';

  @override
  String get listingSaveBeforeShow =>
      'Lưu các thay đổi lên máy chủ trước khi hiện lại tin.';

  @override
  String get listingFormTitle => 'Quản lý tin đăng';

  @override
  String get listingChoose => 'Chọn tài liệu để đăng';

  @override
  String get listingMine => 'Tin của tôi';

  @override
  String get listingEmpty => 'Chưa có tin đăng trong mục này.';

  @override
  String get listingAddMaterial => 'Thêm tài liệu';

  @override
  String get listingOffer => 'Hình thức';

  @override
  String get listingBorrow => 'Cho mượn';

  @override
  String get listingDonate => 'Tặng';

  @override
  String get listingSell => 'Bán';

  @override
  String get listingPrice => 'Giá bán (VND)';

  @override
  String get listingDescription => 'Mô tả tin';

  @override
  String get listingArea => 'Khu vực gặp dự kiến (không bắt buộc)';

  @override
  String get listingSave => 'Lưu nháp';

  @override
  String get listingLocal => 'Lưu nháp trên thiết bị';

  @override
  String get listingPublish => 'Đăng tin';

  @override
  String get listingHide => 'Ẩn tin';

  @override
  String get listingShow => 'Hiện lại tin';

  @override
  String get listingDraft => 'Bản nháp';

  @override
  String get listingPublished => 'Đang công bố';

  @override
  String get listingHidden => 'Đã ẩn';

  @override
  String get listingArchived => 'Đã kết thúc';

  @override
  String get listingAll => 'Tất cả';

  @override
  String get listingNoImages =>
      'Cần ít nhất một ảnh đã lưu vào tài liệu để công bố.';

  @override
  String get listingLocked =>
      'Không thể sửa: tin đang công bố, còn yêu cầu chờ hoặc tài liệu không khả dụng.';

  @override
  String get listingUnknown =>
      'Chưa rõ máy chủ đã ghi nhận. Kiểm tra kết quả trước khi tạo thao tác mới.';

  @override
  String get listingCheck => 'Kiểm tra kết quả / gửi lại';

  @override
  String get listingSaved => 'Đã lưu trên máy chủ.';

  @override
  String get listingLocalSaved => 'Đã lưu nháp trên thiết bị, chưa công bố.';

  @override
  String get listingLeave => 'Giữ nháp trên máy trước khi rời?';

  @override
  String get listingDiscard => 'Bỏ thay đổi';

  @override
  String get listingStay => 'Tiếp tục sửa';

  @override
  String get listingNotFound =>
      'Tin không còn công khai hoặc bạn không có quyền.';

  @override
  String get listingHideConfirm =>
      'Tin ngừng xuất hiện trong Khám phá. Yêu cầu và giao dịch đang có vẫn được giữ.';

  @override
  String get listingReserved => 'Đã được đặt';

  @override
  String get listingManage => 'Quản lý tin';

  @override
  String get listingRequest => 'Gửi yêu cầu';

  @override
  String get listingOwnRequest => 'Xem yêu cầu';

  @override
  String listingBorrowPolicy(int minDays, int maxDays) {
    return 'Mượn từ $minDays–$maxDays ngày, người mượn đề xuất và chủ sách chấp thuận đúng số ngày hoặc từ chối.';
  }

  @override
  String get listingRestore =>
      'Khôi phục nháp trên thiết bị? Quyền và phiên bản dữ liệu vẫn cần kiểm tra lại.';

  @override
  String get listingMaterialChanged =>
      'Dữ liệu đã thay đổi. Hãy tải lại và kiểm tra trước khi gửi.';

  @override
  String get listingDemo =>
      'Chế độ mô phỏng chỉ đọc; kết nối Supabase để đăng tin.';

  @override
  String get listingInvalid =>
      'Kiểm tra hình thức, giá, độ dài mô tả và ảnh đã lưu.';

  @override
  String get listingOfferRequired => 'Chọn một hình thức đăng tin.';

  @override
  String get listingInvalidPrice =>
      'Giá bán phải là số nguyên VND lớn hơn 0 và trong giới hạn cho phép.';

  @override
  String get listingUnexpectedPrice => 'Tin cho mượn/tặng không có giá bán.';

  @override
  String get listingInvalidDescription =>
      'Mô tả tối đa 2.000 ký tự, không có ký tự điều khiển.';

  @override
  String get listingInvalidMeetingArea =>
      'Khu vực hẹn tối đa 200 ký tự, không có ký tự điều khiển.';

  @override
  String get listingLockedByTransaction =>
      'Tin đang có giao dịch. Bạn có thể tiếp tục theo dõi trong mục Giao dịch.';

  @override
  String get listingLockedByRequests =>
      'Tin đang có yêu cầu chờ xử lý. Hãy xử lý yêu cầu trước khi sửa nội dung.';

  @override
  String get listingLockedByPublication =>
      'Tin đang công bố. Hãy ẩn tin trước khi chỉnh sửa.';

  @override
  String get listingEditingUnavailable =>
      'Hiện chưa thể chỉnh sửa tin. Hãy tải lại để kiểm tra trạng thái tài liệu.';

  @override
  String get listingDraftOptions => 'Tùy chọn bản nháp';

  @override
  String get listingMaterialSection => 'Tài liệu đăng tin';

  @override
  String get listingUnsavedChanges => 'Có thay đổi chưa lưu';

  @override
  String get listingDeviceOnly => 'Đã lưu trên thiết bị · Chưa đồng bộ';

  @override
  String get listingContentSynced => 'Nội dung đã lưu trên máy chủ';

  @override
  String get listingNotPublishedYet => 'Tin mới · Chưa công bố';

  @override
  String get listingPriceHint => 'Nhập số tiền nguyên, ví dụ: 50000';

  @override
  String get listingDescriptionHint =>
      'Thông tin dành cho người muốn mượn, mua hoặc nhận tài liệu.';

  @override
  String get listingAreaHint =>
      'Chỉ nhập khu vực chung. Điểm hẹn cụ thể sẽ thống nhất khi bàn giao.';

  @override
  String get listingInformationSection => 'Thông tin tin đăng';

  @override
  String get listingOfferNotSelected => 'Chưa chọn hình thức';

  @override
  String listingAreaPreview(String area) {
    return 'Khu vực gặp dự kiến: $area';
  }

  @override
  String get listingEditMaterial => 'Sửa thông tin tài liệu';

  @override
  String get listingMore => 'Tải thêm';

  @override
  String get listingSearch => 'Tìm tin theo tên tài liệu';

  @override
  String get listingRetry => 'Tải lại';

  @override
  String get listingOwner => 'Người đăng';

  @override
  String get navHome => 'Trang chủ';

  @override
  String get navExplore => 'Khám phá';

  @override
  String get navPublish => 'Đăng tin';

  @override
  String get navTransactions => 'Giao dịch';

  @override
  String get navProfile => 'Cá nhân';

  @override
  String get welcomeMessage =>
      'Chào mừng đến StudyShare. Các chức năng nghiệp vụ sẽ được triển khai ở các PR tiếp theo.';

  @override
  String get placeholderMessage =>
      'Màn hình nền tảng tạm thời; chưa kết nối Supabase hoặc thực hiện giao dịch.';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get themeLabel => 'Chế độ hiển thị';

  @override
  String get themeSystem => 'Theo hệ thống';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String get paletteLabel => 'Bảng màu giao diện';

  @override
  String get languageLabel => 'Ngôn ngữ';

  @override
  String get gridLabel => 'Nền lưới ô vuông';

  @override
  String get leavesLabel => 'Hiệu ứng lá rơi';

  @override
  String get leavesHint =>
      'Chỉ dùng trên Trang chủ và tự ẩn nếu giảm chuyển động.';

  @override
  String get sessionOnlyNotice =>
      'Bản thử nghiệm: lựa chọn hiện chỉ lưu trong phiên ứng dụng. Lưu cục bộ sẽ được bổ sung ở nhiệm vụ tiếp theo.';

  @override
  String get authWelcome => 'Chào mừng trở lại';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Mật khẩu';

  @override
  String get authDisplayName => 'Tên hiển thị';

  @override
  String get authConfirmPassword => 'Xác nhận mật khẩu';

  @override
  String get authSignIn => 'Đăng nhập';

  @override
  String get authSignUp => 'Tạo tài khoản';

  @override
  String get authForgot => 'Quên mật khẩu?';

  @override
  String get authResetTitle => 'Khôi phục mật khẩu';

  @override
  String get authSendReset => 'Gửi email khôi phục';

  @override
  String get authUpdateTitle => 'Đặt mật khẩu mới';

  @override
  String get authUpdatePassword => 'Lưu mật khẩu mới';

  @override
  String get authBackToLogin => 'Về đăng nhập';

  @override
  String get authCheckEmail => 'Kiểm tra email';

  @override
  String get authCheckEmailHint =>
      'Mở liên kết xác minh trong email để hoàn tất đăng ký, sau đó đăng nhập.';

  @override
  String get authResend => 'Gửi lại email xác minh';

  @override
  String get authCooldown => 'Vui lòng chờ một phút trước khi gửi lại.';

  @override
  String get authResetSent =>
      'Nếu email đủ điều kiện, hướng dẫn khôi phục đã được gửi. Vui lòng kiểm tra hộp thư.';

  @override
  String get authConfirmationSent =>
      'Nếu tài khoản cần xác minh, email xác minh đã được gửi.';

  @override
  String get authPasswordUpdated => 'Đã đổi mật khẩu. Vui lòng đăng nhập lại.';

  @override
  String get authInvalidEmail => 'Nhập địa chỉ email hợp lệ.';

  @override
  String get authRequiredPassword => 'Nhập mật khẩu.';

  @override
  String get authWeakPassword =>
      'Mật khẩu chưa đáp ứng chính sách bảo mật của hệ thống.';

  @override
  String get authPasswordMismatch => 'Mật khẩu xác nhận chưa khớp.';

  @override
  String get authInvalidName => 'Tên hiển thị phải có từ 1 đến 100 ký tự.';

  @override
  String get authInvalidCredentials => 'Email hoặc mật khẩu không hợp lệ.';

  @override
  String get authEmailUnconfirmed =>
      'Vui lòng xác minh email trước khi đăng nhập.';

  @override
  String get authRateLimit => 'Bạn thao tác quá nhanh. Vui lòng thử lại sau.';

  @override
  String get authNetworkError => 'Không thể kết nối. Kiểm tra mạng và thử lại.';

  @override
  String get authGenericError =>
      'Không thể hoàn tất thao tác. Vui lòng thử lại.';

  @override
  String get authRecoveryExpired =>
      'Liên kết khôi phục không còn hợp lệ. Hãy yêu cầu email mới.';

  @override
  String get authNotConfigured =>
      'Đăng nhập hiện chưa khả dụng. Bạn có thể xem bản demo.';

  @override
  String get authInitializationError =>
      'Không thể khởi tạo phiên đăng nhập. Vui lòng mở lại ứng dụng.';

  @override
  String get authDemo => 'Xem bản demo';

  @override
  String get authDemoNotice =>
      'Bản demo: dữ liệu mô phỏng, chưa đăng nhập Supabase.';

  @override
  String get authExitDemo => 'Thoát demo';

  @override
  String get authShowPassword => 'Hiện mật khẩu';

  @override
  String get authHidePassword => 'Ẩn mật khẩu';

  @override
  String get authSplash => 'Đang khởi động StudyShare…';

  @override
  String get authRetry => 'Thử lại';

  @override
  String get profileTitle => 'Hồ sơ của tôi';

  @override
  String get profileEdit => 'Sửa tên hiển thị';

  @override
  String get profileSave => 'Lưu thay đổi';

  @override
  String get profileSaved => 'Đã lưu hồ sơ.';

  @override
  String get profileLoadError => 'Không thể tải hồ sơ. Vui lòng thử lại.';

  @override
  String get profileMyMaterials => 'Tài liệu của tôi';

  @override
  String get profileMyTransactions => 'Giao dịch của tôi';

  @override
  String get profileMyDeliveries => 'Giao hộ';

  @override
  String get profileMyIssues => 'Sự cố';

  @override
  String get profileLogout => 'Đăng xuất';

  @override
  String get profileLogoutConfirm => 'Đăng xuất khỏi thiết bị này?';

  @override
  String get commonCancel => 'Hủy';

  @override
  String get preferencesSavedNotice =>
      'Lựa chọn giao diện được lưu trên thiết bị.';

  @override
  String get preferencesSaveError =>
      'Không lưu được lựa chọn. Vui lòng thử lại.';

  @override
  String get authLoginNeeded => 'Đăng nhập để xem hồ sơ của bạn.';

  @override
  String get brandTagline => 'Cộng đồng chia sẻ tài liệu học tập';

  @override
  String get brandHeading => 'Trao tài liệu.\nNhận tri thức.';

  @override
  String get brandDescription =>
      'Kết nối với sinh viên, chia sẻ những cuốn sách và tiếp nối hành trình học tập.';

  @override
  String get brandBooks => 'Tìm tài liệu bạn cần';

  @override
  String get brandExchange => 'Mua, tặng và mượn sách';

  @override
  String get brandCommunity => 'Kết nối cộng đồng sinh viên';

  @override
  String get authSignInSubtitle =>
      'Đăng nhập để tiếp tục hành trình chia sẻ của bạn.';

  @override
  String get authSignUpSubtitle =>
      'Một tài khoản, thêm nhiều cơ hội học tập cùng nhau.';

  @override
  String get authResetSubtitle =>
      'Nhập email đăng ký để nhận hướng dẫn khôi phục.';

  @override
  String get authNewPasswordSubtitle =>
      'Chọn mật khẩu mới để bảo vệ tài khoản của bạn.';

  @override
  String get authCreateConfirm => 'Xác nhận tạo tài khoản';

  @override
  String authCreateConfirmBody(String name, String email) {
    return 'Tạo tài khoản với tên “$name” và email $email?';
  }

  @override
  String get authPasswordConfirm => 'Xác nhận đổi mật khẩu';

  @override
  String get authPasswordConfirmBody =>
      'Bạn sẽ cần đăng nhập lại bằng mật khẩu mới sau khi lưu.';

  @override
  String get authCreated => 'Đã tạo tài khoản thành công.';

  @override
  String get authSignedIn => 'Đăng nhập thành công.';

  @override
  String authPasswordHint(int count) {
    return 'Tối thiểu $count ký tự';
  }

  @override
  String get authPasswordUppercase => 'Chữ hoa (A–Z)';

  @override
  String get authPasswordLowercase => 'Chữ thường (a–z)';

  @override
  String get authPasswordDigit => 'Chữ số (0–9)';

  @override
  String get authPasswordSymbol => 'Ký tự đặc biệt (ví dụ !@#)';

  @override
  String authPasswordNeeds(String requirements) {
    return 'Mật khẩu còn thiếu: $requirements.';
  }

  @override
  String get commonBack => 'Quay lại';

  @override
  String get commonConfirm => 'Xác nhận';

  @override
  String get commonDiscardTitle => 'Bỏ thay đổi chưa lưu?';

  @override
  String get commonDiscardBody => 'Những thay đổi của bạn sẽ không được lưu.';

  @override
  String get commonDiscard => 'Bỏ thay đổi';

  @override
  String get profileSubtitle =>
      'Quản lý thông tin và hoạt động chia sẻ của bạn.';

  @override
  String get profileActivity => 'Hoạt động của tôi';

  @override
  String get profileAccount => 'Tài khoản';

  @override
  String get profileEditHint =>
      'Tên này hiển thị với những người bạn giao dịch.';

  @override
  String get profileEmailHint => 'Email đăng nhập';

  @override
  String profileNameConfirm(String name) {
    return 'Đổi tên hiển thị thành “$name”?';
  }

  @override
  String get settingsSubtitle =>
      'Tùy chỉnh không gian học tập theo cách của bạn.';

  @override
  String get settingsAppearance => 'Giao diện';

  @override
  String get settingsAppearanceHint => 'Chọn chế độ hiển thị và màu yêu thích.';

  @override
  String get settingsEffects => 'Hiệu ứng';

  @override
  String get gridHint => 'Thêm đường kẻ nhẹ ở nền Trang chủ.';

  @override
  String get settingsDraftHint =>
      'Thay đổi chỉ áp dụng khi bạn chọn Lưu thay đổi.';

  @override
  String get preferencesSaved => 'Đã lưu cài đặt.';

  @override
  String get preferencesSaving => 'Đang lưu…';

  @override
  String get preferencesAutoSaveHint =>
      'Áp dụng ngay và tự lưu trên thiết bị này.';

  @override
  String get preferencesSaveRestored =>
      'Không lưu được lựa chọn. Đã khôi phục cài đặt đã lưu trước đó.';

  @override
  String get authJoinPrompt => 'Chưa có tài khoản?';

  @override
  String get authOAuthDivider => 'Hoặc tiếp tục với';

  @override
  String get authContinueGoogle => 'Google';

  @override
  String get authContinueGithub => 'GitHub';

  @override
  String get authSocialDeveloping => 'Tính năng đang phát triển.';

  @override
  String get authPasswordsMatch => 'Mật khẩu trùng khớp';

  @override
  String get authSocialUnavailable =>
      'Phương thức đăng nhập này hiện chưa khả dụng. Vui lòng thử lại sau.';

  @override
  String get authContinueSharing => 'Tiếp tục hành trình chia sẻ của bạn.';

  @override
  String get settingsConfirm => 'Áp dụng cài đặt mới?';

  @override
  String get settingsConfirmBody =>
      'Lưu giao diện, ngôn ngữ và hiệu ứng đã chọn trên thiết bị này.';

  @override
  String get paletteGreen => 'Xanh lá';

  @override
  String get paletteBlue => 'Xanh dương';

  @override
  String get palettePurple => 'Tím';

  @override
  String get paletteOrange => 'Cam';

  @override
  String get profileMaterialsHint => 'Sách và tài liệu bạn đang quản lý';

  @override
  String get profileTransactionsHint => 'Theo dõi mua, tặng và mượn';

  @override
  String get profileDeliveriesHint => 'Các lượt giao tài liệu';

  @override
  String get profileIssuesHint => 'Theo dõi vấn đề cần giải quyết';

  @override
  String get notificationsTitle => 'Thông báo';

  @override
  String get notificationsUnread => 'Chưa đọc';

  @override
  String get notificationsRead => 'Đã đọc';

  @override
  String notificationsUnreadCount(int count) {
    return 'Chưa đọc ($count)';
  }

  @override
  String notificationsUnreadTooltip(int count) {
    return 'Thông báo ($count chưa đọc)';
  }

  @override
  String get notificationsMarkAllRead => 'Đánh dấu tất cả đã đọc';

  @override
  String get notificationsLoadMore => 'Tải thêm thông báo';

  @override
  String notificationsOlderUnread(int count) {
    return 'Còn $count thông báo chưa đọc cũ hơn ngoài trang hiện tại.';
  }

  @override
  String get notificationsEmpty =>
      'Chưa có thông báo nào.\nCập nhật về giao dịch, thanh toán và sự cố sẽ hiện ở đây.';

  @override
  String get notificationsNoTarget => 'Thông báo này không có nội dung để mở.';

  @override
  String notificationsMarkedRead(int count) {
    return 'Đã đánh dấu $count thông báo là đã đọc.';
  }

  @override
  String get notificationsNothingToMark =>
      'Không có thông báo nào cần đánh dấu thêm.';

  @override
  String notificationsNewUnreadRemaining(int count) {
    return 'Vẫn còn $count thông báo chưa đọc mới đến.';
  }

  @override
  String get notificationsLoadMoreError =>
      'Không tải được thêm thông báo. Kiểm tra kết nối và thử lại.';

  @override
  String get notificationLoadError =>
      'Không tải được thông báo. Kiểm tra kết nối và thử lại.';

  @override
  String get notificationNetworkError =>
      'Không thể tải dữ liệu. Kiểm tra kết nối và thử lại.';

  @override
  String get notificationAccessError =>
      'Phiên đăng nhập đã thay đổi hoặc bạn không có quyền xem thông báo này.';

  @override
  String get notificationInvalidAction =>
      'Thao tác thông báo chưa hợp lệ. Hãy tải lại và thử lại.';

  @override
  String get notificationChangedError =>
      'Thông báo đã thay đổi. Hãy tải lại trước khi thử lại.';

  @override
  String get notificationUnknownResult =>
      'Chưa rõ máy chủ đã ghi nhận hay chưa. Hãy thử lại cùng thao tác để đối soát.';

  @override
  String get notificationBackendUnavailable =>
      'Chức năng thông báo tạm thời chưa sẵn sàng. Vui lòng thử lại sau.';

  @override
  String get notificationRequestCreatedTitle => 'Có yêu cầu mới';

  @override
  String get notificationRequestCreatedBody =>
      'Có yêu cầu mới cho tài liệu của bạn.';

  @override
  String get notificationRequestAcceptedTitle => 'Yêu cầu đã được duyệt';

  @override
  String get notificationRequestAcceptedBody =>
      'Yêu cầu của bạn đã được duyệt.';

  @override
  String get notificationRequestRejectedTitle => 'Yêu cầu không được duyệt';

  @override
  String get notificationRequestRejectedBody =>
      'Yêu cầu của bạn không được duyệt.';

  @override
  String get notificationRequestCancelledTitle => 'Yêu cầu đã được rút';

  @override
  String get notificationRequestCancelledBody => 'Người gửi đã rút yêu cầu.';

  @override
  String get notificationDeliveryApplicationCreatedTitle =>
      'Có người ứng tuyển giao hộ';

  @override
  String get notificationDeliveryApplicationCreatedBody =>
      'Có người ứng tuyển giao hộ.';

  @override
  String get notificationDeliveryApplicationRejectedTitle =>
      'Đơn giao hộ không được chọn';

  @override
  String get notificationDeliveryApplicationRejectedBody =>
      'Đơn ứng tuyển giao hộ của bạn không được chọn.';

  @override
  String get notificationDeliveryApplicationWithdrawnTitle =>
      'Đơn giao hộ đã được rút';

  @override
  String get notificationDeliveryApplicationWithdrawnBody =>
      'Một người ứng tuyển đã rút đơn giao hộ.';

  @override
  String get notificationDeliveryAssignedTitle => 'Đã có người nhận giao hộ';

  @override
  String get notificationDeliveryAssignedBody =>
      'Nhiệm vụ đã được phân công cho người giao hộ.';

  @override
  String get notificationDeliveryFailedTitle => 'Giao hộ được báo thất bại';

  @override
  String get notificationDeliveryFailedBody =>
      'Nhiệm vụ giao hộ được báo thất bại. Cần kiểm tra bước xử lý tiếp theo.';

  @override
  String get notificationDeliveryCancelledTitle => 'Nhiệm vụ giao hộ đã hủy';

  @override
  String get notificationDeliveryCancelledBody => 'Nhiệm vụ giao hộ đã hủy.';

  @override
  String get notificationDeliveryCompletedTitle =>
      'Nhiệm vụ giao hộ đã hoàn tất';

  @override
  String get notificationDeliveryCompletedBody =>
      'Nhiệm vụ giao hộ đã hoàn tất.';

  @override
  String get notificationHandoverConfirmedTitle => 'Bàn giao đã được xác nhận';

  @override
  String get notificationHandoverConfirmedBody =>
      'Người nhận đã xác nhận bàn giao tài liệu.';

  @override
  String get notificationHandoverDisputedTitle =>
      'Bàn giao bị từ chối xác nhận';

  @override
  String get notificationHandoverDisputedBody =>
      'Người nhận đã từ chối xác nhận bàn giao. Cần kiểm tra sự cố.';

  @override
  String get notificationHandoverEvidenceTitle => 'Có bằng chứng bàn giao mới';

  @override
  String get notificationHandoverEvidenceBody =>
      'Người giao đã nộp ảnh. Bạn cần kiểm tra và xác nhận nhận tài liệu.';

  @override
  String get notificationBorrowStartedTitle => 'Kỳ mượn đã bắt đầu';

  @override
  String get notificationBorrowStartedBody => 'Kỳ mượn đã bắt đầu.';

  @override
  String get notificationReturnRequestedTitle => 'Có yêu cầu trả tài liệu';

  @override
  String get notificationReturnRequestedBody =>
      'Người mượn đã gửi yêu cầu trả tài liệu.';

  @override
  String get notificationPaymentReportedTitle =>
      'Người mua báo đã chuyển khoản';

  @override
  String get notificationPaymentReportedBody =>
      'Người mua báo đã chuyển khoản. Người bán cần kiểm tra ngoài ứng dụng.';

  @override
  String get notificationPaymentConfirmedTitle =>
      'Người bán xác nhận đã nhận tiền';

  @override
  String get notificationPaymentConfirmedBody =>
      'Người bán xác nhận đã nhận tiền.';

  @override
  String get notificationRefundReportedTitle => 'Có báo đã hoàn tiền';

  @override
  String get notificationRefundReportedBody =>
      'Người bán báo đã hoàn tiền. Người mua cần kiểm tra ngoài ứng dụng.';

  @override
  String get notificationRefundConfirmedTitle => 'Hoàn tiền đã được xác nhận';

  @override
  String get notificationRefundConfirmedBody =>
      'Người mua xác nhận đã nhận tiền hoàn.';

  @override
  String get notificationCancellationProposedTitle =>
      'Có đề nghị hủy giao dịch';

  @override
  String get notificationCancellationProposedBody =>
      'Có đề nghị hủy giao dịch cần phản hồi.';

  @override
  String get notificationCancellationWithdrawnTitle =>
      'Đề nghị hủy đã được rút lại';

  @override
  String get notificationCancellationWithdrawnBody =>
      'Đề nghị hủy giao dịch đã được rút lại.';

  @override
  String get notificationCancellationDeclinedTitle => 'Đề nghị hủy bị từ chối';

  @override
  String get notificationCancellationDeclinedBody =>
      'Đề nghị hủy giao dịch không được chấp nhận.';

  @override
  String get notificationTransactionCancelledTitle => 'Giao dịch đã hủy';

  @override
  String get notificationTransactionCancelledBody => 'Giao dịch đã hủy.';

  @override
  String get notificationTransactionCompletedTitle => 'Giao dịch đã hoàn tất';

  @override
  String get notificationTransactionCompletedBody => 'Giao dịch đã hoàn tất.';

  @override
  String get notificationIssueOpenedTitle => 'Có sự cố mới';

  @override
  String get notificationIssueOpenedBody => 'Có sự cố mới cần kiểm tra.';

  @override
  String get notificationResolutionProposedTitle =>
      'Có phương án giải quyết sự cố';

  @override
  String get notificationResolutionProposedBody =>
      'Có phương án giải quyết sự cố cần xem xét.';

  @override
  String get notificationResolutionConfirmedTitle =>
      'Phương án giải quyết được xác nhận';

  @override
  String get notificationResolutionConfirmedBody =>
      'Một bên đã xác nhận phương án giải quyết sự cố.';

  @override
  String get notificationIssueResolvedTitle => 'Sự cố đã được giải quyết';

  @override
  String get notificationIssueResolvedBody =>
      'Sự cố đã được giải quyết theo xác nhận của các bên.';

  @override
  String get profileNotifications => 'Thông báo';

  @override
  String get profileNotificationsHint =>
      'Cập nhật về giao dịch, thanh toán và sự cố';

  @override
  String get matTitle => 'Tài liệu của tôi';

  @override
  String get matSubtitle => 'Mỗi cuốn sách, một hành trình tri thức.';

  @override
  String get matAdd => 'Thêm tài liệu';

  @override
  String get matEdit => 'Chỉnh sửa';

  @override
  String get matDetails => 'Chi tiết tài liệu';

  @override
  String get matSearch => 'Tìm tên tài liệu hoặc ISBN';

  @override
  String get matAll => 'Tất cả';

  @override
  String get matReady => 'Có thể đăng';

  @override
  String get matActive => 'Đang giao dịch';

  @override
  String get matEmpty => 'Bắt đầu từ một cuốn sách';

  @override
  String get matEmptyBody =>
      'Thêm tài liệu bạn sở hữu để lưu giữ và sẵn sàng chia sẻ.';

  @override
  String get matNoResults => 'Chưa tìm thấy tài liệu phù hợp.';

  @override
  String get matTryAgain => 'Thử lại';

  @override
  String get matLoadMore => 'Xem thêm';

  @override
  String get matNotFound =>
      'Tài liệu không còn tồn tại hoặc bạn không có quyền xem.';

  @override
  String get matNoImage => 'Chưa có ảnh';

  @override
  String get matNoImageHint => 'Thêm ít nhất một ảnh để có thể đăng tin.';

  @override
  String get matHeldByYou => 'Bạn đang giữ';

  @override
  String get matHeldOther => 'Người khác đang giữ';

  @override
  String get matReserved => 'Đã được đặt';

  @override
  String get matUnlisted => 'Chưa đăng tin';

  @override
  String get matPublished => 'Đang công khai';

  @override
  String get matDraftListing => 'Tin nháp';

  @override
  String get matHiddenListing => 'Đã ẩn tin';

  @override
  String get matReadyLabel => 'Sẵn sàng chia sẻ';

  @override
  String get matLockedTransaction =>
      'Tài liệu đang có giao dịch. Bạn có thể xem, nhưng chưa thể sửa thông tin và ảnh.';

  @override
  String get matLockedListing =>
      'Hãy ẩn tin đăng trước khi chỉnh sửa tài liệu.';

  @override
  String get matLockedRequest =>
      'Cần xử lý các yêu cầu đang chờ trước khi chỉnh sửa.';

  @override
  String get matLockedHolder =>
      'Chỉ chỉnh sửa khi tài liệu đã được ghi nhận về người sở hữu.';

  @override
  String get matSave => 'Lưu tài liệu';

  @override
  String get matSaveChanges => 'Lưu thay đổi';

  @override
  String get matSaved => 'Đã lưu tài liệu.';

  @override
  String get matConfirmCreate => 'Xác nhận thêm tài liệu';

  @override
  String get matConfirmEdit => 'Xác nhận thay đổi';

  @override
  String get matConfirmBody => 'Thông tin và thứ tự ảnh dưới đây sẽ được lưu:';

  @override
  String get matName => 'Tên tài liệu';

  @override
  String get matSubject => 'Môn học / loại';

  @override
  String get matCondition => 'Tình trạng';

  @override
  String get matDescription => 'Mô tả';

  @override
  String get matIsbn => 'ISBN (không bắt buộc)';

  @override
  String get matRequired200 => 'Nhập từ 1 đến 200 ký tự hợp lệ.';

  @override
  String get matRequired100 => 'Nhập từ 1 đến 100 ký tự hợp lệ.';

  @override
  String get matDescriptionLimit => 'Mô tả tối đa 2.000 ký tự hợp lệ.';

  @override
  String get matInvalidIsbn => 'ISBN phải là mã ISBN-10 hoặc ISBN-13 hợp lệ.';

  @override
  String get matImages => 'Ảnh tài liệu';

  @override
  String get matImagesHint => 'Tối đa 5 ảnh • JPEG, PNG, WebP • 5 MiB/ảnh';

  @override
  String get matAddImage => 'Thêm ảnh';

  @override
  String get matCamera => 'Chụp ảnh';

  @override
  String get matGallery => 'Chọn từ thư viện';

  @override
  String get matCover => 'Ảnh bìa';

  @override
  String get matMakeCover => 'Đặt làm ảnh bìa';

  @override
  String get matRemoveImage => 'Bỏ ảnh';

  @override
  String get matRemoveImageBody =>
      'Ảnh sẽ được gỡ khỏi tài liệu khi bạn lưu thay đổi.';

  @override
  String get matImageInvalid =>
      'Ảnh không hợp lệ. Chọn JPEG, PNG hoặc WebP không quá 5 MiB.';

  @override
  String get matImageFailed =>
      'Không thể tải ảnh. Nội dung đã được giữ lại; hãy thử lại.';

  @override
  String get matUploadProgress => 'Đang tải ảnh';

  @override
  String get matSaveProgress => 'Đang lưu tài liệu…';

  @override
  String get matConflict =>
      'Dữ liệu đã thay đổi. Tải lại bản mới trước khi lưu; nội dung bạn nhập vẫn được giữ.';

  @override
  String get matForbidden => 'Bạn không có quyền thực hiện thao tác này.';

  @override
  String get matNetwork =>
      'Chưa kết nối được. Hãy kiểm tra mạng hoặc lưu bản nháp.';

  @override
  String get matUnknown =>
      'Chưa xác định kết quả lưu. Thử lại để kiểm tra cùng thao tác, không tạo tài liệu trùng.';

  @override
  String get matRefresh => 'Tải lại dữ liệu';

  @override
  String get matLeaveTitle => 'Bạn có thay đổi chưa lưu';

  @override
  String get matLeaveBody =>
      'Bạn có thể giữ bản nháp trên thiết bị để tiếp tục sau.';

  @override
  String get matKeepEditing => 'Tiếp tục sửa';

  @override
  String get matSaveDraft => 'Lưu nháp trên máy';

  @override
  String get matDiscard => 'Bỏ thay đổi';

  @override
  String get matDraftSaved => 'Đã lưu nháp trên thiết bị.';

  @override
  String get matDraftFound => 'Có bản nháp chưa hoàn tất';

  @override
  String get matResumeDraft => 'Tiếp tục bản nháp';

  @override
  String get matNewInstead => 'Bắt đầu lại';

  @override
  String get matDraftError =>
      'Không lưu được bản nháp. Hãy giữ màn hình này và thử lại.';

  @override
  String get matCopyId => 'Sao chép mã tài liệu';

  @override
  String get matIdCopied => 'Đã sao chép mã tài liệu.';

  @override
  String get matOwner => 'Chủ sở hữu';

  @override
  String get matHolder => 'Người đang giữ';

  @override
  String get matYou => 'Bạn';

  @override
  String get matDemo => 'Dữ liệu mô phỏng • không lưu lên Supabase';

  @override
  String get matDetailsHint => 'Một bản sách riêng, được lưu cùng bạn.';

  @override
  String get matReloadUrls => 'Tải lại ảnh';

  @override
  String get matTip =>
      'Chụp rõ bìa và những trang có ghi chú để người nhận hiểu đúng tình trạng sách.';

  @override
  String get matNewTitle => 'Thêm một cuốn sách,\nmở thêm cơ hội sẻ chia.';

  @override
  String get matFormHint =>
      'Lưu thông tin bản sách bạn sở hữu. Bạn có thể đăng tin sau.';

  @override
  String get matPhotoPermission =>
      'Không mở được camera hoặc thư viện. Kiểm tra quyền truy cập và thử lại.';

  @override
  String get matSnapshotChanged =>
      'Nội dung mới nhất đã được tải. Bạn có thể tiếp tục chỉnh sửa từ bản này.';

  @override
  String get matCached =>
      'Đang xem dữ liệu lưu trên thiết bị. Kết nối mạng để tải dữ liệu mới và chỉnh sửa.';

  @override
  String homeHello(String name) {
    return 'Chào $name!';
  }

  @override
  String get homeFallbackName => 'bạn';

  @override
  String get homeIntro => 'Quản lý tài liệu và tiếp tục việc bạn đang làm.';

  @override
  String get homeAddMaterial => 'Thêm tài liệu';

  @override
  String get homeMyMaterials => 'Tài liệu của tôi';

  @override
  String get homeManageListings => 'Quản lý tin đăng';

  @override
  String get homeOverviewTitle => 'Tổng quan của bạn';

  @override
  String get homeOwnedCount => 'Tài liệu đang sở hữu';

  @override
  String get homePublishedCount => 'Tin đang công bố';

  @override
  String get homeDraftCount => 'Nháp trên máy chủ';

  @override
  String get homeActiveCount => 'Giao dịch đang diễn ra';

  @override
  String get homeContinueDraft => 'Tiếp tục nháp đăng tin';

  @override
  String get homeNoDrafts =>
      'Bạn chưa có nháp đăng tin trên máy chủ. Nháp trên thiết bị nằm trong mục Đăng tin.';

  @override
  String get homeRecentTitle => 'Tài liệu mới chia sẻ';

  @override
  String get homeNoListings =>
      'Chưa có tin công khai. Bạn có thể thêm tài liệu và tạo tin đầu tiên.';

  @override
  String get homeRetry => 'Thử lại';

  @override
  String get qrTitle => 'QR tài liệu';

  @override
  String get qrShow => 'Xem QR tài liệu';

  @override
  String get qrRetry => 'Tải lại QR';

  @override
  String get qrEnlarge => 'Mở QR lớn';

  @override
  String get qrNotice =>
      'Mã định danh bản vật lý; giữ nguyên khi đăng lại. Quét đúng mã chưa xác nhận đã giao hoặc nhận sách.';

  @override
  String get qrDemoNotice =>
      'QR mô phỏng, không dùng để xác nhận bàn giao thật.';

  @override
  String get qrOffline =>
      'Cần kết nối và kiểm tra quyền hiện tại để mở QR. Ứng dụng không lưu QR để dùng offline.';

  @override
  String get qrUnavailable =>
      'Không thể truy cập QR tài liệu này. Hãy tải lại thông tin tài liệu hoặc đăng nhập lại.';

  @override
  String get qrBackendUnavailable =>
      'QR tạm chưa sẵn sàng. Vui lòng thử lại sau.';

  @override
  String get qrUnknown =>
      'Chưa rõ máy chủ đã phát hành mã hay chưa. Thử lại sẽ kiểm tra cùng yêu cầu và giữ nguyên mã.';

  @override
  String get qrFailed => 'Không tải được QR. Vui lòng thử lại.';

  @override
  String get demoScreenCatalog => 'Danh mục 26 màn hình (demo)';

  @override
  String get demoPlaceholder =>
      'Đây là màn hình mẫu để kiểm tra điều hướng. Chức năng nghiệp vụ chưa được triển khai.';

  @override
  String demoRecordId(String value1) {
    return 'ID thử nghiệm: $value1';
  }

  @override
  String get demoData => 'Dữ liệu mô phỏng (demo)';

  @override
  String get demoDataDisclaimer =>
      'CHỈ DỮ LIỆU GIẢ: tài khoản mô phỏng A. Không phải dữ liệu Supabase; không thực hiện giao dịch thật.';

  @override
  String get demoPublicListings => 'Tin đăng công khai';

  @override
  String get demoReserved => 'Đã được đặt – không thể gửi yêu cầu';

  @override
  String get demoViewDetails => 'Có thể xem chi tiết';

  @override
  String get demoAccountMaterials => 'Tài liệu của tài khoản A (demo)';

  @override
  String get demoAccountTransactions =>
      'Giao dịch liên quan tài khoản A (demo)';

  @override
  String demoTransaction(String value1) {
    return 'Giao dịch $value1';
  }

  @override
  String commonStatusValue(String value1) {
    return 'Trạng thái: $value1';
  }

  @override
  String get demoViewData => 'Xem dữ liệu mô phỏng (demo)';

  @override
  String get transactionsEmptyActive =>
      'Chưa có giao dịch đang xử lý.\nKhi yêu cầu được duyệt, giao dịch sẽ xuất hiện ở đây.';

  @override
  String get transactionsEmptyCompleted =>
      'Chưa có giao dịch đã hoàn tất hoặc đã hủy.';

  @override
  String get transactionsEmptyIssues => 'Không có giao dịch nào đang có sự cố.';

  @override
  String get transactionNoAccess =>
      'Không tìm thấy giao dịch hoặc bạn không có quyền xem.';

  @override
  String get transactionDetailsTitle => 'Chi tiết giao dịch';

  @override
  String get commonRefresh => 'Tải lại';

  @override
  String commonCreatedAt(String value1) {
    return 'Tạo lúc $value1';
  }

  @override
  String transactionOpenIssues(String value1) {
    return 'Có $value1 sự cố đang mở';
  }

  @override
  String get transactionIssueBlockingHint =>
      'Một số thao tác có thể bị chặn cho tới khi các bên thống nhất phương án.';

  @override
  String get transactionProposeCancellation => 'Đề nghị hủy giao dịch';

  @override
  String transactionCancellationTime(String value1, String value2) {
    return '$value1 đề nghị lúc $value2';
  }

  @override
  String get commonYou => 'Bạn';

  @override
  String get commonOtherParty => 'Bên còn lại';

  @override
  String commonReasonValue(String value1) {
    return 'Lý do: $value1';
  }

  @override
  String get transactionCancellationRequirements =>
      'Chỉ hủy được khi tài liệu đã ở người đăng, không còn tiền cần hoàn và không có sự cố đang mở.';

  @override
  String get transactionLender => 'Người cho mượn';

  @override
  String get transactionSeller => 'Người bán';

  @override
  String get transactionDonor => 'Người tặng';

  @override
  String get transactionBorrower => 'Người mượn';

  @override
  String get transactionBuyer => 'Người mua';

  @override
  String get transactionReceiver => 'Người nhận';

  @override
  String get transactionParties => 'Các bên';

  @override
  String get commonYouSuffix => ' (bạn)';

  @override
  String get transactionBorrowInfo => 'Thông tin mượn';

  @override
  String get transactionBorrowDays => 'Số ngày mượn';

  @override
  String commonDaysValue(String value1) {
    return '$value1 ngày';
  }

  @override
  String get transactionBorrowStartHint =>
      'Kỳ mượn chỉ bắt đầu khi người mượn xác nhận đã nhận tài liệu.';

  @override
  String get transactionStarted => 'Bắt đầu';

  @override
  String get transactionDueDate => 'Hạn trả';

  @override
  String transactionDueEndOfDay(String value1, String value2) {
    return '$value1 (hết ngày, giờ Việt Nam)$value2';
  }

  @override
  String get transactionOverdueSuffix => ' – đã quá hạn';

  @override
  String get transactionReturnedToCourier => 'Đã giao cho người giao hộ';

  @override
  String get transactionRehandoverDue => 'Hạn tái bàn giao';

  @override
  String transactionPaymentConfirmedAt(String value1) {
    return 'Người bán đã xác nhận nhận tiền lúc $value1.';
  }

  @override
  String transactionPaymentReportedAt(String value1) {
    return 'Người mua đã báo chuyển khoản lúc $value1. Chưa có xác nhận của người bán.';
  }

  @override
  String get transactionPaymentNotReported => 'Chưa có thông báo chuyển khoản.';

  @override
  String get transactionPaymentOutsideApp => 'Thanh toán (ngoài ứng dụng)';

  @override
  String get transactionAgreedPrice => 'Giá đã chốt';

  @override
  String get transactionPaymentStatus => 'Trạng thái tiền';

  @override
  String get transactionRefund => 'Hoàn tiền';

  @override
  String get transactionPaymentLocked =>
      'Mọi bàn giao bị khóa cho tới khi người bán xác nhận đã nhận tiền.';

  @override
  String get transactionPaymentDisclaimer =>
      'StudyShare không chuyển tiền và không kiểm tra giao dịch ngân hàng.';

  @override
  String get transactionHistory => 'Lịch sử giao dịch';

  @override
  String get commonNoEvents => 'Chưa có sự kiện nào.';

  @override
  String get handoverDirect => 'Bàn giao trực tiếp';

  @override
  String get handoverReviewEvidenceHint =>
      'Người giao đã nộp minh chứng. Hãy xem ảnh trước khi xác nhận nhận tài liệu.';

  @override
  String get handoverWaitingForReceiver => 'Đang chờ người nhận xác nhận.';

  @override
  String get handoverPreparingEvidence =>
      'Người giao đang chuẩn bị ảnh minh chứng và đối chiếu QR.';

  @override
  String get handoverReviewAndConfirm => 'Xem minh chứng và xác nhận nhận';

  @override
  String get handoverContinuePreparation => 'Tiếp tục chuẩn bị bàn giao';

  @override
  String get transactionUnknownRefreshing =>
      'Chưa rõ kết quả. Đang tải lại trạng thái từ máy chủ.';

  @override
  String get commonLater => 'Để sau';

  @override
  String get transactionAgreedAmount => 'số tiền đã chốt';

  @override
  String get transactionReportTransferTitle => 'Báo đã chuyển khoản?';

  @override
  String transactionReportTransferHint(String value1) {
    return 'Thao tác này chỉ thông báo cho người bán. Giao dịch tiếp tục khi người bán tự kiểm tra tài khoản và xác nhận đã nhận $value1.';
  }

  @override
  String get transactionTransferred => 'Tôi đã chuyển';

  @override
  String get transactionTransferReported =>
      'Đã báo người bán. Chờ người bán xác nhận đã nhận tiền.';

  @override
  String get transactionConfirmPaymentTitle => 'Xác nhận đã nhận tiền?';

  @override
  String transactionConfirmPaymentHint(String value1) {
    return 'Chỉ xác nhận khi bạn đã tự kiểm tra tài khoản ngân hàng và thấy đủ $value1. StudyShare không kiểm tra giao dịch ngân hàng. Sau khi xác nhận, giao dịch chuyển sang bước bàn giao.';
  }

  @override
  String get transactionReceivedFullAmount => 'Đã nhận đủ tiền';

  @override
  String get transactionPaymentRecorded =>
      'Đã ghi nhận bạn nhận đủ tiền. Có thể bắt đầu bàn giao.';

  @override
  String get transactionReportRefundTitle => 'Báo đã hoàn tiền?';

  @override
  String transactionReportRefundHint(String value1) {
    return 'Chỉ bấm khi bạn đã chuyển trả $value1 cho người mua ngoài ứng dụng. Người mua sẽ tự kiểm tra và xác nhận.';
  }

  @override
  String get transactionRefunded => 'Tôi đã hoàn tiền';

  @override
  String get transactionRefundReported =>
      'Đã báo hoàn tiền. Chờ người mua xác nhận.';

  @override
  String get transactionConfirmRefundTitle => 'Xác nhận đã nhận lại tiền?';

  @override
  String transactionConfirmRefundHint(String value1) {
    return 'Chỉ bấm khi bạn đã kiểm tra tài khoản và nhận đủ $value1 hoàn lại.';
  }

  @override
  String get transactionRefundReceived => 'Đã nhận lại tiền';

  @override
  String get transactionRefundRecorded => 'Đã ghi nhận bạn nhận lại tiền.';

  @override
  String get transactionCancellationSent =>
      'Đã gửi đề nghị hủy. Chờ bên còn lại phản hồi.';

  @override
  String get transactionCancellationWithdrawn => 'Đã rút lại đề nghị hủy.';

  @override
  String get transactionCancellationDeclined =>
      'Bạn đã không đồng ý hủy. Giao dịch tiếp tục.';

  @override
  String get transactionAcceptCancellationTitle => 'Đồng ý hủy giao dịch?';

  @override
  String get transactionAcceptCancellationHint =>
      'Giao dịch chỉ được hủy khi tài liệu đã ở người đăng, không còn tiền cần hoàn và không có sự cố đang mở. Lịch sử giao dịch vẫn được giữ.';

  @override
  String get transactionAgreeCancellation => 'Đồng ý hủy';

  @override
  String get transactionCancelledMessage => 'Giao dịch đã được hủy.';

  @override
  String get transactionConfirmPayment => 'Xác nhận đã nhận tiền';

  @override
  String get transactionTransferredAction => 'Tôi đã chuyển khoản';

  @override
  String get transactionRefundReceivedAction => 'Tôi đã nhận lại tiền';

  @override
  String get deliveryChooseMethod => 'Chọn cách giao và điểm hẹn';

  @override
  String get transactionDeclineCancellation => 'Không đồng ý hủy';

  @override
  String get transactionWithdrawCancellation => 'Rút đề nghị hủy';

  @override
  String get issueReport => 'Báo sự cố';

  @override
  String get transactionProposeCancellationAction => 'Đề nghị hủy';

  @override
  String get commonActions => 'Thao tác';

  @override
  String get transactionRefundRequiredHint =>
      'Người bán đã nhận tiền: cần hoàn tiền ngoài ứng dụng và người mua xác nhận đã nhận lại thì mới hủy được.';

  @override
  String get transactionTransferBeforeCancelHint =>
      'Người mua đã báo chuyển khoản. Nếu tiền đã chuyển, hãy thống nhất hoàn tiền trước khi đồng ý hủy.';

  @override
  String get transactionCancellationReasonRequired =>
      'Vui lòng nhập lý do hủy.';

  @override
  String get transactionCancellationConsentHint =>
      'Bên còn lại cần đồng ý thì giao dịch mới được hủy.';

  @override
  String get commonReason => 'Lý do';

  @override
  String get transactionSendCancellation => 'Gửi đề nghị';

  @override
  String transactionCounterpart(String value1, String value2) {
    return '$value1 · Với $value2';
  }

  @override
  String get transactionYouAreOwner => 'Bạn là người đăng';

  @override
  String get transactionYouAreReceiver => 'Bạn là người nhận';

  @override
  String get transactionOverdue => 'Quá hạn';

  @override
  String get transactionRehandoverOverdue => 'Quá hạn tái bàn giao';

  @override
  String get transactionHasIssue => 'Có sự cố';

  @override
  String get transactionCancellationPending => 'Đang đề nghị hủy';

  @override
  String requestBorrowDaysRange(String value1, String value2) {
    return 'Số ngày mượn phải từ $value1 đến $value2.';
  }

  @override
  String get requestUnknownResult =>
      'Chưa rõ máy chủ đã ghi nhận hay chưa. Hãy bấm gửi lại để đối soát.';

  @override
  String get requestSentMessage => 'Đã gửi yêu cầu. Chờ chủ tài liệu duyệt.';

  @override
  String get requestBackendRequired =>
      'Chức năng yêu cầu cần đăng nhập và kết nối Supabase.';

  @override
  String get requestSend => 'Gửi yêu cầu';

  @override
  String get requestListingLoadError =>
      'Không tải được tin đăng. Vui lòng thử lại.';

  @override
  String get commonRetryAction => 'Thử lại';

  @override
  String get requestListingUnavailable =>
      'Tin đăng không còn được chia sẻ công khai.';

  @override
  String get requestOwnMaterial =>
      'Đây là tài liệu của bạn, không thể gửi yêu cầu.';

  @override
  String get requestReservedMaterial =>
      'Tài liệu đang được giữ chỗ cho một giao dịch khác.';

  @override
  String get requestAlreadyPending =>
      'Bạn đã có một yêu cầu đang chờ cho tin đăng này.';

  @override
  String get requestMaterialUnavailable =>
      'Tài liệu hiện không thể nhận yêu cầu.';

  @override
  String requestOwnerValue(String value1) {
    return 'Chủ tài liệu: $value1';
  }

  @override
  String requestMeetingAreaValue(String value1) {
    return 'Khu vực gặp: $value1';
  }

  @override
  String requestOfferValue(String value1) {
    return 'Hình thức: $value1';
  }

  @override
  String requestPriceValue(String value1) {
    return 'Giá: $value1';
  }

  @override
  String get requestViewMine => 'Xem yêu cầu của tôi';

  @override
  String get requestBorrowDaysLabel => 'Số ngày muốn mượn';

  @override
  String requestBorrowDaysHint(String value1, String value2) {
    return 'Từ $value1 đến $value2 ngày. Chủ tài liệu duyệt đúng số ngày bạn đề xuất.';
  }

  @override
  String requestSendOffer(String value1) {
    return 'Gửi yêu cầu $value1';
  }

  @override
  String get requestBorrowApprovalHint =>
      'Khi được duyệt, giao dịch mượn được tạo và hai bên hẹn bàn giao.';

  @override
  String get requestSellApprovalHint =>
      'Gửi yêu cầu chưa phải thanh toán. Chỉ chuyển khoản sau khi người bán duyệt và giao dịch hiển thị bước thanh toán.';

  @override
  String get requestDonateApprovalHint =>
      'Khi được duyệt, chủ tài liệu sẽ bàn giao miễn phí cho bạn.';

  @override
  String get workflowUnknownRetry =>
      'Chưa rõ máy chủ đã ghi nhận hay chưa. Hãy thử lại cùng thao tác.';

  @override
  String get requestAcceptTitle => 'Duyệt yêu cầu?';

  @override
  String requestAcceptHint(String value1, String value2, String value3) {
    return 'Duyệt yêu cầu $value1 của $value2$value3. Các yêu cầu khác đang chờ cho tài liệu này sẽ tự động bị từ chối.';
  }

  @override
  String requestForDays(String value1) {
    return ' trong $value1 ngày';
  }

  @override
  String get requestApprove => 'Duyệt';

  @override
  String get requestAcceptedMessage => 'Đã duyệt. Giao dịch đã được tạo.';

  @override
  String get requestRejectedMessage => 'Đã từ chối yêu cầu.';

  @override
  String get requestWithdrawTitle => 'Rút yêu cầu?';

  @override
  String get requestWithdrawHint =>
      'Chủ tài liệu sẽ không thể duyệt yêu cầu này nữa.';

  @override
  String get requestWithdraw => 'Rút yêu cầu';

  @override
  String get requestWithdrawnMessage => 'Đã rút yêu cầu.';

  @override
  String get requestCenterTitle => 'Trung tâm yêu cầu';

  @override
  String get requestListLoadError =>
      'Không tải được danh sách yêu cầu. Hãy kiểm tra đăng nhập, kết nối và thử lại.';

  @override
  String get requestIncoming => 'Nhận được';

  @override
  String requestIncomingCount(String value1) {
    return 'Nhận được ($value1)';
  }

  @override
  String get requestOutgoing => 'Đã gửi';

  @override
  String get requestEmptyIncoming =>
      'Chưa có ai gửi yêu cầu cho tài liệu của bạn.';

  @override
  String get requestEmptyOutgoing =>
      'Bạn chưa gửi yêu cầu nào. Hãy vào Khám phá để tìm tài liệu.';

  @override
  String requestDaysSuffix(String value1) {
    return ' · $value1 ngày';
  }

  @override
  String requestSenderValue(String value1) {
    return 'Người gửi: $value1';
  }

  @override
  String requestSentAt(String value1) {
    return 'Gửi lúc $value1';
  }

  @override
  String get requestViewTransaction => 'Xem trong Giao dịch';

  @override
  String get commonRejectAction => 'Từ chối';

  @override
  String get requestRejectionReasonRequired => 'Vui lòng nhập lý do từ chối.';

  @override
  String get requestRejectTitle => 'Từ chối yêu cầu';

  @override
  String get requestRejectionReasonLabel => 'Lý do (người gửi sẽ thấy)';

  @override
  String get listingPhotosSection => 'Ảnh tài liệu';

  @override
  String get listingReservedHint =>
      'Tài liệu đã được giữ chỗ. Hiện chưa thể gửi yêu cầu mới.';

  @override
  String get listingOwnerSection => 'Người đăng';

  @override
  String get commonMember => 'Thành viên StudyShare';

  @override
  String get listingMaterialIntroduction => 'Giới thiệu tài liệu';

  @override
  String get listingOwnerInformation => 'Thông tin từ người đăng';

  @override
  String get listingBorrowTerms => 'Điều kiện cho mượn';

  @override
  String listingBorrowTermsHint(String value1, String value2) {
    return 'Thời hạn mượn: $value1–$value2 ngày.\nBạn đề xuất số ngày khi gửi yêu cầu; người đăng sẽ xem xét và chấp thuận.';
  }

  @override
  String get listingMeetingAreaSection => 'Khu vực gặp dự kiến';

  @override
  String get listingMeetingPointHint =>
      'Điểm hẹn cụ thể được thống nhất riêng khi tạo lượt bàn giao.';

  @override
  String get issueReportNoAccess =>
      'Không tìm thấy giao dịch hoặc bạn không có quyền báo sự cố.';

  @override
  String get issueReportUnavailable =>
      'Giao dịch này hiện không nhận báo sự cố.';

  @override
  String get issueDescriptionRequired => 'Vui lòng mô tả sự cố.';

  @override
  String get issueUnknownRetry =>
      'Chưa rõ kết quả. Hãy bấm gửi lại để kiểm tra với máy chủ.';

  @override
  String get issueTransactionScope => 'Sự cố của giao dịch này';

  @override
  String get issueHandoverScope =>
      'Sự cố của một lượt bàn giao trong giao dịch này';

  @override
  String get issueTypeField => 'Loại sự cố';

  @override
  String get issueDescriptionField => 'Mô tả sự cố';

  @override
  String get issueReportDisclaimer =>
      'Báo sự cố không thay đổi người sở hữu, người đang giữ tài liệu, hạn trả hay thanh toán. Các bên sẽ cùng thống nhất phương án giải quyết.';

  @override
  String get issueEvidenceHint =>
      'Ảnh bằng chứng (tùy chọn) sẽ được bổ sung cùng phần bàn giao. Ảnh luôn được lưu riêng tư, chỉ các bên liên quan mới xem được.';

  @override
  String get issueSubmitReport => 'Gửi báo cáo';

  @override
  String get issueTitle => 'Sự cố';

  @override
  String get issueEmptyOpen =>
      'Không có sự cố nào đang mở.\nBạn có thể báo sự cố từ màn hình chi tiết giao dịch.';

  @override
  String get issueEmptyResolved => 'Chưa có sự cố nào được giải quyết.';

  @override
  String get issueNoAccess =>
      'Không tìm thấy sự cố hoặc bạn không có quyền xem.';

  @override
  String get issueDetailsTitle => 'Chi tiết sự cố';

  @override
  String issueOpenedAt(String value1, String value2) {
    return '$value1 · mở lúc $value2';
  }

  @override
  String issueResolvedAt(String value1) {
    return 'Giải quyết lúc $value1';
  }

  @override
  String get issueViewTransaction => 'Xem giao dịch';

  @override
  String issueResolutionRevision(String value1) {
    return 'Phương án giải quyết (bản $value1)';
  }

  @override
  String issueProposedAt(String value1, String value2) {
    return '$value1 đề xuất lúc $value2';
  }

  @override
  String issueConsentAt(String value1, String value2) {
    return '$value1 đã xác nhận lúc $value2';
  }

  @override
  String issueConsentPending(String value1) {
    return '$value1 chưa xác nhận';
  }

  @override
  String get issueHistory => 'Diễn biến';

  @override
  String get issueProposalSent =>
      'Đã gửi phương án. Các bên cần xác nhận để giải quyết sự cố.';

  @override
  String get issueConfirmResolutionTitle => 'Xác nhận phương án?';

  @override
  String issueResolutionVersion(String value1) {
    return 'Phương án (bản $value1):';
  }

  @override
  String get issueConfirmationDisclaimer =>
      'Sự cố chỉ được đóng khi tất cả các bên cùng xác nhận. Việc xác nhận không thay đổi người sở hữu, người đang giữ tài liệu, hạn trả hay thanh toán.';

  @override
  String get commonIAgree => 'Tôi đồng ý';

  @override
  String get issueConsentRecorded => 'Đã ghi nhận xác nhận của bạn.';

  @override
  String get issueConfirmResolution => 'Xác nhận phương án';

  @override
  String get issueProposeResolution => 'Đề xuất phương án';

  @override
  String get issueProposeAlternative => 'Đề xuất phương án khác';

  @override
  String get issueResolutionRequired => 'Vui lòng nhập phương án.';

  @override
  String get issueProposeResolutionTitle => 'Đề xuất phương án giải quyết';

  @override
  String get issueReplaceResolutionHint =>
      'Phương án mới sẽ thay thế phương án cũ và các xác nhận trước đó phải làm lại. Bạn cũng cần tự xác nhận sau khi đề xuất.';

  @override
  String get issueResolutionField => 'Phương án';

  @override
  String get issueSendProposal => 'Gửi đề xuất';

  @override
  String get issueNeedsResponse => 'Cần phản hồi';

  @override
  String get meetingUnknownRetry =>
      'Chưa rõ kết quả. Hãy thử lại với cùng điểm hẹn.';

  @override
  String get meetingAgreedTitle => 'Điểm hẹn đã thống nhất';

  @override
  String get meetingSharedPoint => 'Điểm gặp chung *';

  @override
  String get meetingMaxLength => 'Tối đa 500 ký tự.';

  @override
  String get meetingNoteField => 'Ghi chú / thời gian đã hẹn (tùy chọn)';

  @override
  String get commonCloseAction => 'Đóng';

  @override
  String get meetingSaving => 'Đang lưu…';

  @override
  String get meetingSave => 'Lưu điểm hẹn';

  @override
  String get handoverInformation => 'Thông tin bàn giao';

  @override
  String handoverSenderValue(String value1) {
    return 'Người giao: $value1';
  }

  @override
  String handoverReceiverValue(String value1) {
    return 'Người nhận: $value1';
  }

  @override
  String get handoverReference => 'Mã bàn giao';

  @override
  String get transactionReference => 'Mã giao dịch';

  @override
  String get handoverCameraError =>
      'Không thể mở camera hoặc ảnh. Kiểm tra quyền truy cập và thử lại.';

  @override
  String handoverPhotoDraftSaved(String value1) {
    return 'Đã lưu ảnh minh chứng $value1 vào bản nháp!';
  }

  @override
  String get handoverEvidenceRequiredHint =>
      'Bất biến INV-04: Bắt buộc phải chụp ít nhất 1 ảnh minh chứng trước khi giao sách.';

  @override
  String get handoverDraftUnavailable =>
      'Ảnh nháp không còn hoặc phiên đăng nhập đã thay đổi.';

  @override
  String get handoverUploadError =>
      'Không tải được ảnh. Giữ bản nháp để thử lại hoặc chụp lại ảnh bị mất.';

  @override
  String get handoverEvidenceSubmitted =>
      'Đã nộp minh chứng bàn giao thành công! Chờ người nhận xác nhận.';

  @override
  String get handoverPrepareTitle => 'Chuẩn bị bàn giao';

  @override
  String get handoverNotFound => 'Không tìm thấy lượt bàn giao này.';

  @override
  String get handoverQrMismatchHint =>
      'Mã QR từng bị quét sai (QR_MISMATCH). Vui lòng mở màn Quét mã để đối chiếu lại đúng mã QR trước khi nộp minh chứng.';

  @override
  String get handoverAlreadySubmitted =>
      'Lượt bàn giao này đã nộp minh chứng và đang chờ người nhận xác nhận.';

  @override
  String get handoverPhotoStep => '1. Ảnh minh chứng bàn giao *';

  @override
  String handoverPhotoMinimum(String value1) {
    return '$value1 ảnh (Tối thiểu 1)';
  }

  @override
  String handoverDraftStatus(String value1) {
    return 'Trạng thái bản nháp: $value1';
  }

  @override
  String handoverPhotoIndex(String value1) {
    return 'Ảnh $value1';
  }

  @override
  String get handoverTakeMorePhotos => 'Chụp thêm ảnh minh chứng';

  @override
  String get handoverChooseGallery => 'Chọn từ thư viện';

  @override
  String get handoverQrStep => '2. Đối chiếu mã QR tài liệu';

  @override
  String get handoverScanPhysicalHint =>
      'Quét mã QR dán trên bản sách vật lý để đối chiếu chính xác tài liệu.';

  @override
  String get handoverQrVerified => 'Đã đối chiếu mã QR thành công';

  @override
  String get handoverQrUnverified => 'Chưa đối chiếu mã QR';

  @override
  String get handoverQrMatches => 'Mã khớp với giao dịch.';

  @override
  String get handoverOpenCameraHint => 'Bấm để mở máy ảnh quét QR.';

  @override
  String get handoverScanAgain => 'Quét lại';

  @override
  String get handoverScan => 'Quét mã';

  @override
  String get handoverUploading => 'Đang tải lên...';

  @override
  String get handoverSubmitEvidence => 'Nộp minh chứng & Chờ xác nhận';

  @override
  String get handoverQrVerifiedMessage => 'Đã đối chiếu đúng QR tài liệu.';

  @override
  String get handoverScanTitle => 'Quét mã QR tài liệu';

  @override
  String get handoverFlashOn => 'Đã bật đèn Flash';

  @override
  String get handoverFlashOff => 'Đã tắt đèn Flash';

  @override
  String get handoverQrChecking => 'Đang đối chiếu mã...';

  @override
  String get handoverQrPositionHint =>
      'Đưa mã QR tài liệu\nvào giữa khung ngắm';

  @override
  String get handoverConfirmQrContinue => 'Xác nhận mã và Tiếp tục';

  @override
  String get handoverQrMismatchWarning => 'CẢNH BÁO: QR_MISMATCH';

  @override
  String get handoverQrNotVerified => 'Chưa đối chiếu được';

  @override
  String get handoverQrWrongMaterial =>
      'Mã đã đọc không khớp tài liệu. Hãy quét lại đúng mã để tiếp tục.';

  @override
  String get handoverQrCannotSkip =>
      'Quy tắc bất biến: Không cho phép bỏ qua mã sai. Vui lòng kiểm tra lại đúng cuốn sách!';

  @override
  String get handoverQrSimulation => 'Thử nghiệm quét mã (Mô phỏng camera):';

  @override
  String get handoverQrCorrectDemo => 'Mã đúng: mat-borrow-01';

  @override
  String get handoverQrWrongDemo => 'Mã sai: mat-wrong-isbn';

  @override
  String get handoverQrManualField => 'Nhập chuỗi mã QR thủ công';

  @override
  String get commonCheckAction => 'Kiểm tra';

  @override
  String get handoverQrDamagedAction => 'Mã QR bị mờ/rách không quét được?';

  @override
  String get handoverQrManualReasonLabel =>
      'Nhập lý do đối chiếu thủ công (Chỉ dùng khi mã hỏng):';

  @override
  String get handoverQrManualReasonHint =>
      'VD: Mã QR trên bìa sau bị xước mờ không thể đọc camera.';

  @override
  String get handoverQrManualReasonRequired =>
      'Vui lòng nhập lý do giải trình cụ thể.';

  @override
  String get handoverQrConfirmManual => 'Xác nhận dùng đối chiếu thủ công';

  @override
  String get handoverConfirmReceiptTitle => 'Xác nhận nhận tài liệu';

  @override
  String get handoverConfirmReceiptHint =>
      'Bạn xác nhận đã gặp người giao, nhận đúng tài liệu và kiểm tra tình trạng sách?\n\nSau khi xác nhận, quyền giữ sách (holder) sẽ chính thức được chuyển sang bạn.';

  @override
  String get commonCancelAction => 'Hủy';

  @override
  String get handoverConfirmReceived => 'Xác nhận đã nhận';

  @override
  String get handoverReceiptConfirmed => 'Xác nhận nhận tài liệu thành công!';

  @override
  String get handoverRejectTitle => 'Từ chối nhận tài liệu & Báo sự cố';

  @override
  String get handoverRejectHint =>
      'Vui lòng nhập rõ lý do từ chối (sai sách, sách hư hỏng, chưa gặp người giao...):';

  @override
  String get handoverRejectReason => 'Lý do từ chối *';

  @override
  String get handoverRejectReasonRequired =>
      'Vui lòng nhập lý do từ chối cụ thể.';

  @override
  String get handoverConfirmRejection => 'Xác nhận từ chối';

  @override
  String get handoverRejectedMessage =>
      'Đã ghi nhận từ chối nhận và tạo sự cố.';

  @override
  String get handoverSenderEvidence => 'Ảnh minh chứng người giao';

  @override
  String handoverEvidencePhotoCount(String value1) {
    return '$value1 ảnh minh chứng';
  }

  @override
  String get handoverNoPhotos => 'Chưa có ảnh';

  @override
  String get handoverEvidenceStorageError =>
      'Không tải được ảnh minh chứng từ Storage. Vui lòng thử lại.';

  @override
  String handoverEvidenceIndex(String value1) {
    return 'Minh chứng $value1';
  }

  @override
  String get handoverEvidenceLinkError =>
      'Không thể tải liên kết ảnh minh chứng. Vui lòng thử lại.';

  @override
  String get handoverEvidenceExpired =>
      'Không tải được ảnh. Liên kết có thể đã hết hạn.';

  @override
  String handoverEvidenceFailedCount(String value1) {
    return 'Không tải được $value1 ảnh minh chứng. Vui lòng thử lại.';
  }

  @override
  String get handoverNoEvidenceWarning =>
      'Người giao chưa nộp ảnh minh chứng thực tế. Bạn không nên xác nhận nhận sách trước khi có ảnh.';

  @override
  String get handoverConfirmMaterialReceived => 'Xác nhận đã nhận tài liệu';

  @override
  String get handoverRejectAction => 'Từ chối / Báo sự cố';

  @override
  String get handoverCompletedHint =>
      'Lượt bàn giao này đã hoàn tất thành công.';

  @override
  String get exploreEmpty => 'Chưa có tin đăng công khai.';

  @override
  String get exploreNoResults => 'Không tìm thấy tài liệu phù hợp.';

  @override
  String get exploreHeading => 'Khám phá tài liệu';

  @override
  String get exploreDescription =>
      'Tìm sách, giáo trình và tài liệu đang được chia sẻ.';

  @override
  String get exploreMyRequests => 'Yêu cầu của tôi';

  @override
  String get exploreSearchHint => 'Tìm theo tên hoặc môn học';

  @override
  String get exploreClearSearch => 'Xóa tìm kiếm';

  @override
  String get commonAllItems => 'Tất cả';

  @override
  String get offerBorrow => 'Mượn';

  @override
  String get offerDonate => 'Tặng';

  @override
  String get offerSell => 'Bán';

  @override
  String get exploreReserved => 'Đã giữ chỗ';

  @override
  String get exploreRequestAvailable => 'Có thể yêu cầu';

  @override
  String get exploreLending => 'Cho mượn';

  @override
  String get exploreFreeDonation => 'Tặng miễn phí';

  @override
  String get exploreResale => 'Bán lại';

  @override
  String get explorePriceMissing => 'Chưa có giá';

  @override
  String commonVndAmount(String value1) {
    return '$value1 đ';
  }

  @override
  String get deliveryTransactionLoadError =>
      'Chưa tải được giao dịch. Hãy tải lại.';

  @override
  String get meetingInvalid => 'Điểm hẹn không hợp lệ.';

  @override
  String get deliveryUnknownRetry =>
      'Chưa rõ kết quả. Bấm thử lại với cùng điểm hẹn.';

  @override
  String get deliveryMeetingPrivacyHint =>
      'Nhập điểm hẹn đã thống nhất với bên nhận. Địa chỉ chỉ được chia sẻ cho các bên có quyền.';

  @override
  String get deliveryCourierMethod => 'Giao hộ';

  @override
  String get deliveryDirectMethod => 'Giao trực tiếp';

  @override
  String get meetingPickupField => 'Điểm lấy tài liệu *';

  @override
  String get meetingDropoffField => 'Điểm giao tài liệu *';

  @override
  String get deliveryTransactionLoading => 'Đang tải thông tin giao dịch…';

  @override
  String get deliveryTransactionNoAccess =>
      'Giao dịch không tồn tại hoặc bạn không có quyền xem.';

  @override
  String get deliveryRefreshTransaction => 'Tải lại giao dịch';

  @override
  String get deliveryRetryPreservesInput =>
      'Khi chưa rõ kết quả, thử lại sẽ giữ nguyên điểm hẹn và mã lệnh.';

  @override
  String get deliveryStartDirect => 'Bắt đầu chuẩn bị bàn giao trực tiếp';

  @override
  String get deliveryCreateTask => 'Tạo nhiệm vụ giao hộ';

  @override
  String get deliveryApplicationSent =>
      'Đã gửi đơn ứng tuyển giao hộ thành công!';

  @override
  String get deliveryWithdrawTitle => 'Xác nhận rút đơn giao hộ';

  @override
  String get deliveryWithdrawHint =>
      'Nếu bạn chưa nhận sách, đơn ứng tuyển sẽ rút (hoặc nhiệm vụ bị hủy nếu đã được phân công).';

  @override
  String get deliveryConfirmWithdraw => 'Xác nhận rút';

  @override
  String get deliveryApplicationWithdrawn => 'Đã rút đơn giao hộ thành công.';

  @override
  String get deliveryReportFailure => 'Báo giao thất bại';

  @override
  String get deliveryFailureHint =>
      'Bạn đã nhận sách nhưng không thể giao được cho người nhận cuối? Hệ thống sẽ đánh dấu nhiệm vụ THẤT BẠI và mở lượt bàn giao trả lại cho người đã giao sách cho bạn.';

  @override
  String get deliveryFailureReason => 'Lý do giao thất bại *';

  @override
  String get deliveryFailureReasonRequired =>
      'Vui lòng nhập lý do giao thất bại.';

  @override
  String get deliveryConfirmFailure => 'Xác nhận thất bại';

  @override
  String get deliveryFailureRecorded =>
      'Đã ghi nhận giao thất bại. Vui lòng bàn giao trả lại sách cho người gửi.';

  @override
  String get deliverySelectCourierTitle => 'Xác nhận chọn người giao hộ';

  @override
  String get deliverySelectCourierHint =>
      'Bạn chỉ có thể chọn đúng một sinh viên giao hộ. Các đơn ứng tuyển khác sẽ bị từ chối.';

  @override
  String get commonAgreeAction => 'Đồng ý';

  @override
  String get deliveryCourierSelected => 'Đã chọn người giao hộ thành công!';

  @override
  String deliveryRatingSent(String value1) {
    return 'Đã gửi đánh giá $value1 sao cho người giao hộ!';
  }

  @override
  String get deliveryDetailsTitle => 'Chi tiết giao hộ';

  @override
  String get deliveryTaskNotFound => 'Không tìm thấy nhiệm vụ giao hộ này.';

  @override
  String get deliveryTaskStatus => 'Trạng thái nhiệm vụ';

  @override
  String get deliverySenderLabel => 'Người gửi:';

  @override
  String get deliveryReceiverLabel => 'Người nhận:';

  @override
  String get deliveryCourierLabel => 'Người giao hộ:';

  @override
  String get deliveryUnassigned => 'Chưa phân công';

  @override
  String get deliveryMeetingRoute => 'Điểm hẹn và tuyến đường';

  @override
  String get deliveryNoMeetingHint =>
      'Chưa có điểm hẹn. Hãy trao đổi với các bên trước khi bàn giao.';

  @override
  String get deliveryMeetingRestricted =>
      'Bạn sẽ thấy điểm nhận và giao sau khi được chọn.';

  @override
  String get deliveryHandoverProgress => 'Tiến trình các chặng bàn giao';

  @override
  String get deliveryPickupTitle => 'Nhận tài liệu từ người gửi';

  @override
  String get deliveryWaitingPickup => 'Chờ người giao hộ nhận tài liệu';

  @override
  String get deliveryPickedUpHint => 'Người giao hộ đã nhận tài liệu';

  @override
  String get deliveryLegStopped => 'Chặng giao đã dừng; xem lịch sử giao dịch';

  @override
  String get deliveryDropoffTitle => 'Giao tài liệu cho người nhận';

  @override
  String get deliveryDelivered => 'Đã giao thành công';

  @override
  String get deliveryWaitingDropoff => 'Chờ giao cho người nhận cuối';

  @override
  String get deliveryReturnLeg => 'Chặng hoàn trả (Giao thất bại)';

  @override
  String get deliveryReturnLegHint =>
      'Người giao hộ cần trả lại tài liệu cho người gửi';

  @override
  String get deliveryReturnBook => 'Trả sách';

  @override
  String get deliveryReceiveBack => 'Nhận lại';

  @override
  String get deliveryNoApplicants =>
      'Chưa có sinh viên nào ứng tuyển nhiệm vụ này.';

  @override
  String deliveryApplicantsCount(String value1) {
    return 'Người đăng ký giao hộ ($value1)';
  }

  @override
  String get deliveryYourApplication => 'Đăng ký giao hộ của bạn';

  @override
  String get deliverySelectApplicant => 'Chọn người này';

  @override
  String get deliveryRateCourier => 'Đánh giá người giao hộ';

  @override
  String get deliveryAlreadyRated =>
      'Bạn đã gửi đánh giá cho người giao hộ này!';

  @override
  String get deliverySubmitRating => 'Gửi đánh giá';

  @override
  String get deliveryApply => 'Ứng tuyển nhận nhiệm vụ giao hộ này';

  @override
  String get deliveryWithdrawApplication => 'Rút đơn giao hộ';

  @override
  String get deliveryReportFailureAction => 'Báo giao thất bại (Trả sách lại)';

  @override
  String get handoverAction => 'Bàn giao';

  @override
  String get handoverReceiveAction => 'Xác nhận nhận';

  @override
  String get deliveryTasksTitle => 'Nhiệm vụ giao hộ';

  @override
  String get commonLoadFailed => 'Không thể tải dữ liệu. Vui lòng thử lại.';

  @override
  String get deliveryEmptyAvailable =>
      'Hiện chưa có nhiệm vụ giao hộ nào đang mở.';

  @override
  String get deliveryLookingForCourier => 'Đang tìm người giao hộ';

  @override
  String get deliveryEmptyApplications =>
      'Bạn chưa nộp đơn ứng tuyển nhiệm vụ nào.';

  @override
  String get deliveryEmptyActive =>
      'Không có nhiệm vụ giao hộ nào đang thực hiện.';

  @override
  String get deliveryEmptyHistory => 'Chưa có lịch sử nhiệm vụ giao hộ.';

  @override
  String get deliveryMaterialTask => 'Giao hộ tài liệu';

  @override
  String get deliveryTrackPickupDropoff => 'Theo dõi nhận và giao tài liệu';

  @override
  String get deliveryNoCourier => 'Người giao hộ: Chưa có';

  @override
  String deliveryCourierValue(String value1) {
    return 'Người giao hộ: $value1';
  }

  @override
  String get deliveryAssignedFallback => 'Đã phân công';

  @override
  String get deliveryViewDetails => 'Xem chi tiết & chặng giao →';

  @override
  String get borrowBackendRequired =>
      'Chức năng mượn/trả cần đăng nhập và kết nối Supabase.';

  @override
  String get borrowReturnTitle => 'Yêu cầu trả tài liệu?';

  @override
  String get borrowReturnHint =>
      'Chủ tài liệu sẽ được thông báo. Bạn vẫn là người giữ sách cho đến khi bàn giao trả được xác nhận.';

  @override
  String get borrowRequestReturn => 'Yêu cầu trả';

  @override
  String get borrowReturnRequested =>
      'Đã gửi yêu cầu trả. Hãy hẹn bàn giao trả với chủ tài liệu.';

  @override
  String get borrowRequestReturnAction => 'Yêu cầu trả tài liệu';

  @override
  String commonParticipantYou(String value1) {
    return '$value1 (Bạn)';
  }

  @override
  String get supportInformation => 'Thông tin hỗ trợ';

  @override
  String get supportCopyReference => 'Sao chép mã tham chiếu';

  @override
  String get supportReferenceCopied => 'Đã sao chép mã tham chiếu.';

  @override
  String get commonEmptyData => 'Chưa có dữ liệu.';

  @override
  String get commonLoadError => 'Không tải được dữ liệu. Vui lòng thử lại.';

  @override
  String get commonLoadingData => 'Đang tải dữ liệu...';

  @override
  String get meetingUseLocationTitle => 'Dùng vị trí này làm điểm hẹn?';

  @override
  String meetingCoordinatesHint(String value1, String value2) {
    return 'Tọa độ $value1, $value2.\nHãy nhập thêm địa chỉ hoặc mốc dễ tìm.';
  }

  @override
  String get meetingSkip => 'Bỏ qua';

  @override
  String get meetingUseLocation => 'Dùng vị trí này';

  @override
  String get meetingLocationError =>
      'Không lấy được vị trí. Bạn vẫn có thể nhập địa chỉ.';

  @override
  String get meetingAddressHint => 'Địa chỉ và mốc dễ nhận biết';

  @override
  String get meetingPointRequired => 'Vui lòng nhập điểm hẹn.';

  @override
  String get meetingLocating => 'Đang lấy vị trí…';

  @override
  String get meetingUseMyLocation => 'Dùng vị trí của tôi';

  @override
  String get meetingRemoveCoordinates => 'Bỏ tọa độ';

  @override
  String get meetingHandoverTitle => 'Điểm hẹn bàn giao';

  @override
  String get meetingNotSet => 'Chưa thiết lập điểm hẹn';

  @override
  String get meetingMapError =>
      'Không mở được bản đồ. Bạn có thể sao chép địa chỉ.';

  @override
  String get meetingSharedLabel => 'Điểm gặp';

  @override
  String get meetingPickupLabel => 'Điểm lấy';

  @override
  String get meetingDropoffLabel => 'Điểm giao';

  @override
  String get meetingCopyAddress => 'Sao chép địa chỉ';

  @override
  String get meetingDirections => 'Mở chỉ đường';

  @override
  String meetingNoteValue(String value1) {
    return 'Ghi chú: $value1';
  }

  @override
  String get meetingSetup => 'Thiết lập điểm hẹn';

  @override
  String get meetingEdit => 'Sửa điểm hẹn';

  @override
  String get deliveryStatusOpen => 'Đang mở tìm người giao';

  @override
  String get deliveryStatusAssigned => 'Đã chọn người giao';

  @override
  String get deliveryStatusPickedUp => 'Đã lấy tài liệu';

  @override
  String get deliveryStatusWaitingConfirmation => 'Chờ người nhận xác nhận';

  @override
  String get deliveryStatusCompleted => 'Giao thành công';

  @override
  String get deliveryStatusFailed => 'Giao thất bại';

  @override
  String get deliveryStatusCancelled => 'Đã hủy nhiệm vụ';

  @override
  String get deliveryApplicationPending => 'Đang chờ người gửi duyệt';

  @override
  String get deliveryApplicationAccepted => 'Đã được chọn giao hộ';

  @override
  String get deliveryApplicationRejected => 'Chưa được chọn';

  @override
  String get deliveryApplicationWithdrawnStatus => 'Đã rút đơn';

  @override
  String get deliveryTabAvailable => 'Có thể nhận';

  @override
  String get deliveryTabApplied => 'Đã ứng tuyển';

  @override
  String get deliveryTabActive => 'Đang giao';

  @override
  String get deliveryTabHistory => 'Lịch sử';

  @override
  String get handoverStatusPending => 'Chờ nộp minh chứng';

  @override
  String get handoverStatusAwaitingReceipt => 'Chờ bên nhận xác nhận';

  @override
  String get handoverStatusConfirmed => 'Đã xác nhận nhận sách';

  @override
  String get handoverStatusDisputed => 'Đã từ chối / Khiếu nại';

  @override
  String get issueTypeWrongMaterial => 'Sai tài liệu';

  @override
  String get issueTypeWrongCondition => 'Sai tình trạng / hư hỏng';

  @override
  String get issueTypeNotReceived => 'Chưa nhận được tài liệu';

  @override
  String get issueTypeUncooperative => 'Bên còn lại không hợp tác';

  @override
  String get issueTypeOther => 'Khác';

  @override
  String get issueStatusOpen => 'Đang mở';

  @override
  String get issueStatusResolved => 'Đã giải quyết';

  @override
  String get issueYouReported => 'Bạn là người báo';

  @override
  String issueReportedBy(String value1) {
    return '$value1 báo sự cố';
  }

  @override
  String get issueProgressResolved =>
      'Các bên đã thống nhất phương án giải quyết.';

  @override
  String get issueProgressNoProposal =>
      'Chưa có phương án giải quyết. Hãy đề xuất để các bên xác nhận.';

  @override
  String get issueProgressNeedsResponse => 'Phương án đang chờ bạn xác nhận.';

  @override
  String issueProgressConsents(String value1, String value2) {
    return 'Đã xác nhận $value1/$value2 bên. Chờ bên còn lại.';
  }

  @override
  String get requestStatusPending => 'Đang chờ duyệt';

  @override
  String get requestStatusAccepted => 'Đã được duyệt';

  @override
  String get requestStatusRejected => 'Bị từ chối';

  @override
  String get requestStatusCancelled => 'Đã rút';

  @override
  String get requestOfferDonation => 'Nhận tặng';

  @override
  String get requestMaterialReservedOrClosed =>
      'Tài liệu hiện không thể nhận yêu cầu (đã được giữ chỗ hoặc ngừng chia sẻ).';

  @override
  String get requestNoLongerPending =>
      'Yêu cầu không còn ở trạng thái chờ. Danh sách đã được tải lại.';

  @override
  String get requestActiveTransactionExists =>
      'Tài liệu đã có một giao dịch đang hoạt động.';

  @override
  String get transactionStatusAwaitingPayment => 'Chờ xác nhận tiền';

  @override
  String get transactionStatusAwaitingHandover => 'Chờ bàn giao';

  @override
  String get transactionStatusHandover => 'Đang bàn giao';

  @override
  String get transactionStatusBorrowing => 'Đang mượn';

  @override
  String get transactionStatusReturnPending => 'Chờ trả';

  @override
  String get transactionStatusReturning => 'Đang trả';

  @override
  String get transactionStatusCompleted => 'Hoàn tất';

  @override
  String get transactionStatusCancelled => 'Đã hủy';

  @override
  String get transactionCancellationSentStatus =>
      'Bạn đã đề nghị hủy. Đang chờ bên còn lại phản hồi.';

  @override
  String get transactionCancellationReceivedStatus =>
      'Bên còn lại đề nghị hủy giao dịch. Bạn có thể đồng ý hoặc không đồng ý.';

  @override
  String get transactionRefundConfirmedStatus =>
      'Người mua đã xác nhận nhận lại đủ tiền.';

  @override
  String get transactionRefundReportedStatus =>
      'Người bán báo đã hoàn tiền – chờ người mua xác nhận đã nhận.';

  @override
  String get transactionRefundRequiredStatus =>
      'Người bán cần hoàn tiền ngoài ứng dụng trước khi hủy.';

  @override
  String get transactionWaitingSellerVerify =>
      'Người mua đã báo chuyển khoản. Bạn hãy tự kiểm tra tài khoản rồi xác nhận đã nhận tiền.';

  @override
  String get transactionWaitingBuyerTransfer =>
      'Đang chờ người mua chuyển khoản.';

  @override
  String get transactionWaitingSellerConfirmation =>
      'Bạn đã báo chuyển khoản. Đang chờ người bán xác nhận đã nhận tiền.';

  @override
  String get transactionTransferInstruction =>
      'Hãy chuyển khoản theo thông tin của người bán rồi báo đã chuyển.';

  @override
  String get transactionOwnerStartHandover =>
      'Bạn cần bắt đầu bàn giao tài liệu.';

  @override
  String get transactionWaitingOwnerHandover =>
      'Đang chờ người đăng bàn giao tài liệu.';

  @override
  String get transactionWaitingHandoverLegs =>
      'Đang bàn giao – chờ người nhận xác nhận từng chặng.';

  @override
  String transactionOwnerBorrowingHint(String value1) {
    return 'Người mượn đang giữ tài liệu – hạn trả $value1.';
  }

  @override
  String transactionReceiverBorrowingHint(String value1) {
    return 'Bạn đang mượn – hạn trả $value1.';
  }

  @override
  String get transactionOwnerReturnPendingHint =>
      'Người mượn đã báo trả – chờ bàn giao trả.';

  @override
  String get transactionReceiverReturnPendingHint =>
      'Bạn đã báo trả – hãy bắt đầu bàn giao trả.';

  @override
  String get transactionOwnerReturningHint =>
      'Đang trả – bạn xác nhận khi nhận lại đúng tài liệu.';

  @override
  String get transactionReceiverReturningHint =>
      'Đang trả – chờ chủ tài liệu xác nhận nhận lại.';

  @override
  String get transactionCompletedHint => 'Giao dịch đã hoàn tất.';

  @override
  String get transactionCancelledHint => 'Giao dịch đã hủy.';

  @override
  String get transactionTabActive => 'Đang xử lý';

  @override
  String get transactionTabCompleted => 'Đã kết thúc';

  @override
  String get workflowAuthRequired => 'Vui lòng đăng nhập lại để tiếp tục.';

  @override
  String get workflowForbidden => 'Bạn không có quyền thực hiện thao tác này.';

  @override
  String get workflowInvalidInput =>
      'Thông tin chưa hợp lệ. Vui lòng kiểm tra lại.';

  @override
  String get workflowConflict =>
      'Dữ liệu hoặc phương án đã thay đổi. Hãy tải lại và kiểm tra trước khi tiếp tục.';

  @override
  String get workflowInvalidHandover =>
      'Bạn không phải bên giao hoặc nhận của lượt bàn giao này.';

  @override
  String get workflowQrMismatch =>
      'Mã QR không khớp tài liệu. Hãy quét đúng mã để tiếp tục.';

  @override
  String get workflowEvidenceRequired =>
      'Cần ít nhất một ảnh minh chứng trước khi tiếp tục.';

  @override
  String get workflowEvidenceUploadFailed =>
      'Không tải được ảnh minh chứng. Hãy giữ bản nháp và thử lại.';

  @override
  String get workflowReceiverRequired =>
      'Cần người nhận xác nhận đã nhận tài liệu.';

  @override
  String get workflowPaymentRequired =>
      'Người bán chưa xác nhận đã nhận đủ tiền.';

  @override
  String get workflowIssueBlocking =>
      'Giao dịch còn sự cố đang mở. Hãy giải quyết trước khi tiếp tục.';

  @override
  String get workflowCancellationObligations =>
      'Chưa thể hủy vì còn nghĩa vụ bàn giao, trả sách hoặc hoàn tiền.';

  @override
  String get workflowNetworkError =>
      'Không thể kết nối. Kiểm tra mạng và thử lại.';

  @override
  String get workflowBackendUnavailable =>
      'Chức năng tạm thời chưa sẵn sàng. Vui lòng thử lại sau.';

  @override
  String get workflowUnexpectedError =>
      'Không thể hoàn tất thao tác. Vui lòng thử lại sau.';

  @override
  String get workflowUnknownResult =>
      'Chưa rõ máy chủ đã ghi nhận hay chưa. Hãy thử lại cùng thao tác để đối soát, không gửi yêu cầu mới.';

  @override
  String get workflowEventRecorded => 'Đã ghi nhận sự kiện giao dịch.';

  @override
  String get workflowTransactionCreated =>
      'Giao dịch được tạo sau khi yêu cầu được duyệt.';

  @override
  String get workflowHandoverCreated => 'Đã mở lượt bàn giao.';

  @override
  String get workflowDeliveryCreated => 'Đã tạo nhiệm vụ giao hộ.';

  @override
  String get workflowDeliveryPickup => 'Người giao hộ đã nhận tài liệu.';

  @override
  String get workflowQrVerified => 'Đã đối chiếu mã QR tài liệu.';

  @override
  String get handoverDraftLocal => 'Bản nháp trên thiết bị';

  @override
  String get handoverDraftQueued => 'Đang chờ tải lên';

  @override
  String get handoverDraftFailed => 'Tải lên thất bại';

  @override
  String get handoverDraftSynced => 'Đã đồng bộ minh chứng';

  @override
  String get meetingLocationDisabled =>
      'Định vị đang tắt. Bạn vẫn có thể nhập địa chỉ.';

  @override
  String get meetingLocationDenied =>
      'Chưa được cấp quyền vị trí. Hãy nhập địa chỉ thủ công.';

  @override
  String get screenMaterialQr => 'Chi tiết tài liệu và QR';

  @override
  String get screenListingEditor => 'Tạo/sửa tin đăng';

  @override
  String get screenMaterialEditor => 'Tạo/sửa tài liệu';

  @override
  String get screenReceiverAck => 'Xác nhận nhận / từ chối';

  @override
  String get offerBuy => 'Mua';

  @override
  String get handoverQrMismatchDetail =>
      'Mã QR không khớp với tài liệu hoặc chặng bàn giao này. Vui lòng kiểm tra lại tài liệu vật lý.';

  @override
  String get handoverCameraFlashUnavailable =>
      'Thiết bị không hỗ trợ bật đèn Flash lúc này.';

  @override
  String get handoverCameraSwitchFailed =>
      'Không thể chuyển đổi camera trên thiết bị này.';

  @override
  String get handoverCameraOpenFailed =>
      'Không mở được camera. Hãy kiểm tra quyền Camera trong cài đặt hoặc nhập mã thủ công.';

  @override
  String get handoverCameraPermissionDenied =>
      'Chưa được cấp quyền Camera. Hãy cấp quyền Camera trong cài đặt hoặc nhập mã thủ công bên dưới.';

  @override
  String get handoverCameraUnsupported =>
      'Thiết bị/trình duyệt không hỗ trợ quét QR bằng camera. Bạn có thể nhập mã thủ công bên dưới.';

  @override
  String get handoverCameraStartFailed =>
      'Không khởi động được camera. Vui lòng thử lại hoặc nhập mã thủ công bên dưới.';

  @override
  String get handoverCameraRetry => 'Thử mở lại camera';

  @override
  String get handoverCameraFlash => 'Đèn Flash';

  @override
  String get handoverCameraFlashOff => 'Tắt đèn Flash';

  @override
  String get handoverCameraFlashOn => 'Bật đèn Flash';

  @override
  String get handoverCameraSwitch => 'Đổi camera';

  @override
  String get handoverCameraStarting => 'Đang khởi động camera...';

  @override
  String get handoverCameraMatched => 'Đã khớp mã QR';
}
