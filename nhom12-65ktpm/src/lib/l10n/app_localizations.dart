import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @authChangePasswordTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu'**
  String get authChangePasswordTitle;

  /// No description provided for @authCurrentPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu hiện tại'**
  String get authCurrentPassword;

  /// No description provided for @authNewPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới'**
  String get authNewPassword;

  /// No description provided for @authRepeatNewPassword.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lại mật khẩu mới'**
  String get authRepeatNewPassword;

  /// No description provided for @authChangePasswordHint.
  ///
  /// In vi, this message translates to:
  /// **'Sau khi đổi mật khẩu, bạn cần đăng nhập lại. Các phiên trên thiết bị khác cũng được yêu cầu đăng nhập lại khi hết hiệu lực.'**
  String get authChangePasswordHint;

  /// No description provided for @authCurrentPasswordWrong.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu hiện tại chưa đúng. Vui lòng nhập lại.'**
  String get authCurrentPasswordWrong;

  /// No description provided for @authPasswordDifferent.
  ///
  /// In vi, this message translates to:
  /// **'Hãy chọn mật khẩu khác mật khẩu hiện tại.'**
  String get authPasswordDifferent;

  /// No description provided for @authPasswordChangeUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác định mật khẩu đã đổi hay chưa. Hãy kết thúc phiên rồi đăng nhập lại; dùng Quên mật khẩu nếu cần.'**
  String get authPasswordChangeUnknown;

  /// No description provided for @authPasswordChangeSignOutPending.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu đã đổi. Chưa xác nhận kết thúc tất cả phiên đăng nhập; hãy thử kết thúc phiên lại.'**
  String get authPasswordChangeSignOutPending;

  /// No description provided for @authFinishSignOut.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc phiên và đăng nhập lại'**
  String get authFinishSignOut;

  /// No description provided for @authPasswordProviderOnly.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản này sử dụng nhà cung cấp đăng nhập. Hãy quản lý mật khẩu tại nhà cung cấp; thiết lập mật khẩu StudyShare lần đầu cần một luồng xác minh riêng.'**
  String get authPasswordProviderOnly;

  /// No description provided for @authPasswordRecoveryLink.
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu hiện tại?'**
  String get authPasswordRecoveryLink;

  /// No description provided for @authPasswordChangeSessionExpired.
  ///
  /// In vi, this message translates to:
  /// **'Phiên tài khoản đã thay đổi hoặc hết hạn. Vui lòng đăng nhập lại.'**
  String get authPasswordChangeSessionExpired;

  /// No description provided for @authReauthenticationRequired.
  ///
  /// In vi, this message translates to:
  /// **'Phiên cần xác minh bổ sung. Hãy đăng xuất và đăng nhập lại trước khi đổi mật khẩu.'**
  String get authReauthenticationRequired;

  /// No description provided for @listingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng tin'**
  String get listingTitle;

  /// No description provided for @listingCreate.
  ///
  /// In vi, this message translates to:
  /// **'Đăng tin mới'**
  String get listingCreate;

  /// No description provided for @listingCreateFormTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tin đăng'**
  String get listingCreateFormTitle;

  /// No description provided for @listingEditDraftTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa bản nháp'**
  String get listingEditDraftTitle;

  /// No description provided for @listingDetailsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết tin đăng'**
  String get listingDetailsTitle;

  /// No description provided for @listingPickerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn tài liệu'**
  String get listingPickerTitle;

  /// No description provided for @listingPickerHint.
  ///
  /// In vi, this message translates to:
  /// **'Chọn tài liệu để tạo hoặc tiếp tục tin đăng.'**
  String get listingPickerHint;

  /// No description provided for @listingMaterialSearch.
  ///
  /// In vi, this message translates to:
  /// **'Tìm tài liệu'**
  String get listingMaterialSearch;

  /// No description provided for @listingFilterTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lọc theo trạng thái'**
  String get listingFilterTitle;

  /// No description provided for @listingFilterLabel.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái: {status} ▾'**
  String listingFilterLabel(String status);

  /// No description provided for @listingLocalSection.
  ///
  /// In vi, this message translates to:
  /// **'Nháp trên thiết bị'**
  String get listingLocalSection;

  /// No description provided for @listingNoResults.
  ///
  /// In vi, this message translates to:
  /// **'Không có kết quả phù hợp.'**
  String get listingNoResults;

  /// No description provided for @listingNoMaterials.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có tài liệu. Thêm tài liệu để bắt đầu đăng tin.'**
  String get listingNoMaterials;

  /// No description provided for @listingClearFilters.
  ///
  /// In vi, this message translates to:
  /// **'Xóa bộ lọc và từ khóa'**
  String get listingClearFilters;

  /// No description provided for @listingClearSearch.
  ///
  /// In vi, this message translates to:
  /// **'Xóa từ khóa'**
  String get listingClearSearch;

  /// No description provided for @listingContinueDraft.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục bản nháp'**
  String get listingContinueDraft;

  /// No description provided for @listingManagePublished.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý tin đang công bố'**
  String get listingManagePublished;

  /// No description provided for @listingManageHidden.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý tin đã ẩn'**
  String get listingManageHidden;

  /// No description provided for @listingMaterialUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu đang được giữ hoặc có giao dịch; xem thông tin để biết chi tiết.'**
  String get listingMaterialUnavailable;

  /// No description provided for @listingBackendUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chức năng đăng tin tạm thời chưa sẵn sàng. Vui lòng thử lại sau.'**
  String get listingBackendUnavailable;

  /// No description provided for @listingUnexpectedError.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải hoặc lưu tin đăng. Vui lòng thử lại sau.'**
  String get listingUnexpectedError;

  /// No description provided for @listingSaveBeforeShow.
  ///
  /// In vi, this message translates to:
  /// **'Lưu các thay đổi lên máy chủ trước khi hiện lại tin.'**
  String get listingSaveBeforeShow;

  /// No description provided for @listingFormTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý tin đăng'**
  String get listingFormTitle;

  /// No description provided for @listingChoose.
  ///
  /// In vi, this message translates to:
  /// **'Chọn tài liệu để đăng'**
  String get listingChoose;

  /// No description provided for @listingMine.
  ///
  /// In vi, this message translates to:
  /// **'Tin của tôi'**
  String get listingMine;

  /// No description provided for @listingEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tin đăng trong mục này.'**
  String get listingEmpty;

  /// No description provided for @listingAddMaterial.
  ///
  /// In vi, this message translates to:
  /// **'Thêm tài liệu'**
  String get listingAddMaterial;

  /// No description provided for @listingOffer.
  ///
  /// In vi, this message translates to:
  /// **'Hình thức'**
  String get listingOffer;

  /// No description provided for @listingBorrow.
  ///
  /// In vi, this message translates to:
  /// **'Cho mượn'**
  String get listingBorrow;

  /// No description provided for @listingDonate.
  ///
  /// In vi, this message translates to:
  /// **'Tặng'**
  String get listingDonate;

  /// No description provided for @listingSell.
  ///
  /// In vi, this message translates to:
  /// **'Bán'**
  String get listingSell;

  /// No description provided for @listingPrice.
  ///
  /// In vi, this message translates to:
  /// **'Giá bán (VND)'**
  String get listingPrice;

  /// No description provided for @listingDescription.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả tin'**
  String get listingDescription;

  /// No description provided for @listingArea.
  ///
  /// In vi, this message translates to:
  /// **'Khu vực gặp dự kiến (không bắt buộc)'**
  String get listingArea;

  /// No description provided for @listingSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu nháp'**
  String get listingSave;

  /// No description provided for @listingLocal.
  ///
  /// In vi, this message translates to:
  /// **'Lưu nháp trên thiết bị'**
  String get listingLocal;

  /// No description provided for @listingPublish.
  ///
  /// In vi, this message translates to:
  /// **'Đăng tin'**
  String get listingPublish;

  /// No description provided for @listingHide.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn tin'**
  String get listingHide;

  /// No description provided for @listingShow.
  ///
  /// In vi, this message translates to:
  /// **'Hiện lại tin'**
  String get listingShow;

  /// No description provided for @listingDraft.
  ///
  /// In vi, this message translates to:
  /// **'Bản nháp'**
  String get listingDraft;

  /// No description provided for @listingPublished.
  ///
  /// In vi, this message translates to:
  /// **'Đang công bố'**
  String get listingPublished;

  /// No description provided for @listingHidden.
  ///
  /// In vi, this message translates to:
  /// **'Đã ẩn'**
  String get listingHidden;

  /// No description provided for @listingArchived.
  ///
  /// In vi, this message translates to:
  /// **'Đã kết thúc'**
  String get listingArchived;

  /// No description provided for @listingAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get listingAll;

  /// No description provided for @listingNoImages.
  ///
  /// In vi, this message translates to:
  /// **'Cần ít nhất một ảnh đã lưu vào tài liệu để công bố.'**
  String get listingNoImages;

  /// No description provided for @listingLocked.
  ///
  /// In vi, this message translates to:
  /// **'Không thể sửa: tin đang công bố, còn yêu cầu chờ hoặc tài liệu không khả dụng.'**
  String get listingLocked;

  /// No description provided for @listingUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ máy chủ đã ghi nhận. Kiểm tra kết quả trước khi tạo thao tác mới.'**
  String get listingUnknown;

  /// No description provided for @listingCheck.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra kết quả / gửi lại'**
  String get listingCheck;

  /// No description provided for @listingSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu trên máy chủ.'**
  String get listingSaved;

  /// No description provided for @listingLocalSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu nháp trên thiết bị, chưa công bố.'**
  String get listingLocalSaved;

  /// No description provided for @listingLeave.
  ///
  /// In vi, this message translates to:
  /// **'Giữ nháp trên máy trước khi rời?'**
  String get listingLeave;

  /// No description provided for @listingDiscard.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ thay đổi'**
  String get listingDiscard;

  /// No description provided for @listingStay.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục sửa'**
  String get listingStay;

  /// No description provided for @listingNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Tin không còn công khai hoặc bạn không có quyền.'**
  String get listingNotFound;

  /// No description provided for @listingHideConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Tin ngừng xuất hiện trong Khám phá. Yêu cầu và giao dịch đang có vẫn được giữ.'**
  String get listingHideConfirm;

  /// No description provided for @listingReserved.
  ///
  /// In vi, this message translates to:
  /// **'Đã được đặt'**
  String get listingReserved;

  /// No description provided for @listingManage.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý tin'**
  String get listingManage;

  /// No description provided for @listingRequest.
  ///
  /// In vi, this message translates to:
  /// **'Gửi yêu cầu'**
  String get listingRequest;

  /// No description provided for @listingOwnRequest.
  ///
  /// In vi, this message translates to:
  /// **'Xem yêu cầu'**
  String get listingOwnRequest;

  /// No description provided for @listingBorrowPolicy.
  ///
  /// In vi, this message translates to:
  /// **'Mượn từ {minDays}–{maxDays} ngày, người mượn đề xuất và chủ sách chấp thuận đúng số ngày hoặc từ chối.'**
  String listingBorrowPolicy(int minDays, int maxDays);

  /// No description provided for @listingRestore.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục nháp trên thiết bị? Quyền và phiên bản dữ liệu vẫn cần kiểm tra lại.'**
  String get listingRestore;

  /// No description provided for @listingMaterialChanged.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu đã thay đổi. Hãy tải lại và kiểm tra trước khi gửi.'**
  String get listingMaterialChanged;

  /// No description provided for @listingDemo.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ mô phỏng chỉ đọc; kết nối Supabase để đăng tin.'**
  String get listingDemo;

  /// No description provided for @listingInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra hình thức, giá, độ dài mô tả và ảnh đã lưu.'**
  String get listingInvalid;

  /// No description provided for @listingOfferRequired.
  ///
  /// In vi, this message translates to:
  /// **'Chọn một hình thức đăng tin.'**
  String get listingOfferRequired;

  /// No description provided for @listingInvalidPrice.
  ///
  /// In vi, this message translates to:
  /// **'Giá bán phải là số nguyên VND lớn hơn 0 và trong giới hạn cho phép.'**
  String get listingInvalidPrice;

  /// No description provided for @listingUnexpectedPrice.
  ///
  /// In vi, this message translates to:
  /// **'Tin cho mượn/tặng không có giá bán.'**
  String get listingUnexpectedPrice;

  /// No description provided for @listingInvalidDescription.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả tối đa 2.000 ký tự, không có ký tự điều khiển.'**
  String get listingInvalidDescription;

  /// No description provided for @listingInvalidMeetingArea.
  ///
  /// In vi, this message translates to:
  /// **'Khu vực hẹn tối đa 200 ký tự, không có ký tự điều khiển.'**
  String get listingInvalidMeetingArea;

  /// No description provided for @listingLockedByTransaction.
  ///
  /// In vi, this message translates to:
  /// **'Tin đang có giao dịch. Bạn có thể tiếp tục theo dõi trong mục Giao dịch.'**
  String get listingLockedByTransaction;

  /// No description provided for @listingLockedByRequests.
  ///
  /// In vi, this message translates to:
  /// **'Tin đang có yêu cầu chờ xử lý. Hãy xử lý yêu cầu trước khi sửa nội dung.'**
  String get listingLockedByRequests;

  /// No description provided for @listingLockedByPublication.
  ///
  /// In vi, this message translates to:
  /// **'Tin đang công bố. Hãy ẩn tin trước khi chỉnh sửa.'**
  String get listingLockedByPublication;

  /// No description provided for @listingEditingUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Hiện chưa thể chỉnh sửa tin. Hãy tải lại để kiểm tra trạng thái tài liệu.'**
  String get listingEditingUnavailable;

  /// No description provided for @listingDraftOptions.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chọn bản nháp'**
  String get listingDraftOptions;

  /// No description provided for @listingMaterialSection.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu đăng tin'**
  String get listingMaterialSection;

  /// No description provided for @listingUnsavedChanges.
  ///
  /// In vi, this message translates to:
  /// **'Có thay đổi chưa lưu'**
  String get listingUnsavedChanges;

  /// No description provided for @listingDeviceOnly.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu trên thiết bị · Chưa đồng bộ'**
  String get listingDeviceOnly;

  /// No description provided for @listingContentSynced.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung đã lưu trên máy chủ'**
  String get listingContentSynced;

  /// No description provided for @listingNotPublishedYet.
  ///
  /// In vi, this message translates to:
  /// **'Tin mới · Chưa công bố'**
  String get listingNotPublishedYet;

  /// No description provided for @listingPriceHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số tiền nguyên, ví dụ: 50000'**
  String get listingPriceHint;

  /// No description provided for @listingDescriptionHint.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin dành cho người muốn mượn, mua hoặc nhận tài liệu.'**
  String get listingDescriptionHint;

  /// No description provided for @listingAreaHint.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ nhập khu vực chung. Điểm hẹn cụ thể sẽ thống nhất khi bàn giao.'**
  String get listingAreaHint;

  /// No description provided for @listingInformationSection.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin tin đăng'**
  String get listingInformationSection;

  /// No description provided for @listingOfferNotSelected.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chọn hình thức'**
  String get listingOfferNotSelected;

  /// No description provided for @listingAreaPreview.
  ///
  /// In vi, this message translates to:
  /// **'Khu vực gặp dự kiến: {area}'**
  String listingAreaPreview(String area);

  /// No description provided for @listingEditMaterial.
  ///
  /// In vi, this message translates to:
  /// **'Sửa thông tin tài liệu'**
  String get listingEditMaterial;

  /// No description provided for @listingMore.
  ///
  /// In vi, this message translates to:
  /// **'Tải thêm'**
  String get listingMore;

  /// No description provided for @listingSearch.
  ///
  /// In vi, this message translates to:
  /// **'Tìm tin theo tên tài liệu'**
  String get listingSearch;

  /// No description provided for @listingRetry.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại'**
  String get listingRetry;

  /// No description provided for @listingOwner.
  ///
  /// In vi, this message translates to:
  /// **'Người đăng'**
  String get listingOwner;

  /// No description provided for @navHome.
  ///
  /// In vi, this message translates to:
  /// **'Trang chủ'**
  String get navHome;

  /// No description provided for @navExplore.
  ///
  /// In vi, this message translates to:
  /// **'Khám phá'**
  String get navExplore;

  /// No description provided for @navPublish.
  ///
  /// In vi, this message translates to:
  /// **'Đăng tin'**
  String get navPublish;

  /// No description provided for @navTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch'**
  String get navTransactions;

  /// No description provided for @navProfile.
  ///
  /// In vi, this message translates to:
  /// **'Cá nhân'**
  String get navProfile;

  /// No description provided for @welcomeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chào mừng đến StudyShare. Các chức năng nghiệp vụ sẽ được triển khai ở các PR tiếp theo.'**
  String get welcomeMessage;

  /// No description provided for @placeholderMessage.
  ///
  /// In vi, this message translates to:
  /// **'Màn hình nền tảng tạm thời; chưa kết nối Supabase hoặc thực hiện giao dịch.'**
  String get placeholderMessage;

  /// No description provided for @settingsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get settingsTitle;

  /// No description provided for @themeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ hiển thị'**
  String get themeLabel;

  /// No description provided for @themeSystem.
  ///
  /// In vi, this message translates to:
  /// **'Theo hệ thống'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In vi, this message translates to:
  /// **'Sáng'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In vi, this message translates to:
  /// **'Tối'**
  String get themeDark;

  /// No description provided for @paletteLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bảng màu giao diện'**
  String get paletteLabel;

  /// No description provided for @languageLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get languageLabel;

  /// No description provided for @gridLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nền lưới ô vuông'**
  String get gridLabel;

  /// No description provided for @leavesLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hiệu ứng lá rơi'**
  String get leavesLabel;

  /// No description provided for @leavesHint.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ dùng trên Trang chủ và tự ẩn nếu giảm chuyển động.'**
  String get leavesHint;

  /// No description provided for @sessionOnlyNotice.
  ///
  /// In vi, this message translates to:
  /// **'Bản thử nghiệm: lựa chọn hiện chỉ lưu trong phiên ứng dụng. Lưu cục bộ sẽ được bổ sung ở nhiệm vụ tiếp theo.'**
  String get sessionOnlyNotice;

  /// No description provided for @authWelcome.
  ///
  /// In vi, this message translates to:
  /// **'Chào mừng trở lại'**
  String get authWelcome;

  /// No description provided for @authEmail.
  ///
  /// In vi, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu'**
  String get authPassword;

  /// No description provided for @authDisplayName.
  ///
  /// In vi, this message translates to:
  /// **'Tên hiển thị'**
  String get authDisplayName;

  /// No description provided for @authConfirmPassword.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận mật khẩu'**
  String get authConfirmPassword;

  /// No description provided for @authSignIn.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get authSignIn;

  /// No description provided for @authSignUp.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản'**
  String get authSignUp;

  /// No description provided for @authForgot.
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu?'**
  String get authForgot;

  /// No description provided for @authResetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục mật khẩu'**
  String get authResetTitle;

  /// No description provided for @authSendReset.
  ///
  /// In vi, this message translates to:
  /// **'Gửi email khôi phục'**
  String get authSendReset;

  /// No description provided for @authUpdateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đặt mật khẩu mới'**
  String get authUpdateTitle;

  /// No description provided for @authUpdatePassword.
  ///
  /// In vi, this message translates to:
  /// **'Lưu mật khẩu mới'**
  String get authUpdatePassword;

  /// No description provided for @authBackToLogin.
  ///
  /// In vi, this message translates to:
  /// **'Về đăng nhập'**
  String get authBackToLogin;

  /// No description provided for @authCheckEmail.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra email'**
  String get authCheckEmail;

  /// No description provided for @authCheckEmailHint.
  ///
  /// In vi, this message translates to:
  /// **'Mở liên kết xác minh trong email để hoàn tất đăng ký, sau đó đăng nhập.'**
  String get authCheckEmailHint;

  /// No description provided for @authResend.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại email xác minh'**
  String get authResend;

  /// No description provided for @authCooldown.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chờ một phút trước khi gửi lại.'**
  String get authCooldown;

  /// No description provided for @authResetSent.
  ///
  /// In vi, this message translates to:
  /// **'Nếu email đủ điều kiện, hướng dẫn khôi phục đã được gửi. Vui lòng kiểm tra hộp thư.'**
  String get authResetSent;

  /// No description provided for @authConfirmationSent.
  ///
  /// In vi, this message translates to:
  /// **'Nếu tài khoản cần xác minh, email xác minh đã được gửi.'**
  String get authConfirmationSent;

  /// No description provided for @authPasswordUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi mật khẩu. Vui lòng đăng nhập lại.'**
  String get authPasswordUpdated;

  /// No description provided for @authInvalidEmail.
  ///
  /// In vi, this message translates to:
  /// **'Nhập địa chỉ email hợp lệ.'**
  String get authInvalidEmail;

  /// No description provided for @authRequiredPassword.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mật khẩu.'**
  String get authRequiredPassword;

  /// No description provided for @authWeakPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu chưa đáp ứng chính sách bảo mật của hệ thống.'**
  String get authWeakPassword;

  /// No description provided for @authPasswordMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu xác nhận chưa khớp.'**
  String get authPasswordMismatch;

  /// No description provided for @authInvalidName.
  ///
  /// In vi, this message translates to:
  /// **'Tên hiển thị phải có từ 1 đến 100 ký tự.'**
  String get authInvalidName;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In vi, this message translates to:
  /// **'Email hoặc mật khẩu không hợp lệ.'**
  String get authInvalidCredentials;

  /// No description provided for @authEmailUnconfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng xác minh email trước khi đăng nhập.'**
  String get authEmailUnconfirmed;

  /// No description provided for @authRateLimit.
  ///
  /// In vi, this message translates to:
  /// **'Bạn thao tác quá nhanh. Vui lòng thử lại sau.'**
  String get authRateLimit;

  /// No description provided for @authNetworkError.
  ///
  /// In vi, this message translates to:
  /// **'Không thể kết nối. Kiểm tra mạng và thử lại.'**
  String get authNetworkError;

  /// No description provided for @authGenericError.
  ///
  /// In vi, this message translates to:
  /// **'Không thể hoàn tất thao tác. Vui lòng thử lại.'**
  String get authGenericError;

  /// No description provided for @authRecoveryExpired.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết khôi phục không còn hợp lệ. Hãy yêu cầu email mới.'**
  String get authRecoveryExpired;

  /// No description provided for @authNotConfigured.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập hiện chưa khả dụng. Bạn có thể xem bản demo.'**
  String get authNotConfigured;

  /// No description provided for @authInitializationError.
  ///
  /// In vi, this message translates to:
  /// **'Không thể khởi tạo phiên đăng nhập. Vui lòng mở lại ứng dụng.'**
  String get authInitializationError;

  /// No description provided for @authDemo.
  ///
  /// In vi, this message translates to:
  /// **'Xem bản demo'**
  String get authDemo;

  /// No description provided for @authDemoNotice.
  ///
  /// In vi, this message translates to:
  /// **'Bản demo: dữ liệu mô phỏng, chưa đăng nhập Supabase.'**
  String get authDemoNotice;

  /// No description provided for @authExitDemo.
  ///
  /// In vi, this message translates to:
  /// **'Thoát demo'**
  String get authExitDemo;

  /// No description provided for @authShowPassword.
  ///
  /// In vi, this message translates to:
  /// **'Hiện mật khẩu'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn mật khẩu'**
  String get authHidePassword;

  /// No description provided for @authSplash.
  ///
  /// In vi, this message translates to:
  /// **'Đang khởi động StudyShare…'**
  String get authSplash;

  /// No description provided for @authRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get authRetry;

  /// No description provided for @profileTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ của tôi'**
  String get profileTitle;

  /// No description provided for @profileEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa tên hiển thị'**
  String get profileEdit;

  /// No description provided for @profileSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thay đổi'**
  String get profileSave;

  /// No description provided for @profileSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu hồ sơ.'**
  String get profileSaved;

  /// No description provided for @profileLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải hồ sơ. Vui lòng thử lại.'**
  String get profileLoadError;

  /// No description provided for @profileMyMaterials.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu của tôi'**
  String get profileMyMaterials;

  /// No description provided for @profileMyTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch của tôi'**
  String get profileMyTransactions;

  /// No description provided for @profileMyDeliveries.
  ///
  /// In vi, this message translates to:
  /// **'Giao hộ'**
  String get profileMyDeliveries;

  /// No description provided for @profileMyIssues.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố'**
  String get profileMyIssues;

  /// No description provided for @profileLogout.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get profileLogout;

  /// No description provided for @profileLogoutConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất khỏi thiết bị này?'**
  String get profileLogoutConfirm;

  /// No description provided for @commonCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get commonCancel;

  /// No description provided for @preferencesSavedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Lựa chọn giao diện được lưu trên thiết bị.'**
  String get preferencesSavedNotice;

  /// No description provided for @preferencesSaveError.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được lựa chọn. Vui lòng thử lại.'**
  String get preferencesSaveError;

  /// No description provided for @authLoginNeeded.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập để xem hồ sơ của bạn.'**
  String get authLoginNeeded;

  /// No description provided for @brandTagline.
  ///
  /// In vi, this message translates to:
  /// **'Cộng đồng chia sẻ tài liệu học tập'**
  String get brandTagline;

  /// No description provided for @brandHeading.
  ///
  /// In vi, this message translates to:
  /// **'Trao tài liệu.\nNhận tri thức.'**
  String get brandHeading;

  /// No description provided for @brandDescription.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối với sinh viên, chia sẻ những cuốn sách và tiếp nối hành trình học tập.'**
  String get brandDescription;

  /// No description provided for @brandBooks.
  ///
  /// In vi, this message translates to:
  /// **'Tìm tài liệu bạn cần'**
  String get brandBooks;

  /// No description provided for @brandExchange.
  ///
  /// In vi, this message translates to:
  /// **'Mua, tặng và mượn sách'**
  String get brandExchange;

  /// No description provided for @brandCommunity.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối cộng đồng sinh viên'**
  String get brandCommunity;

  /// No description provided for @authSignInSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập để tiếp tục hành trình chia sẻ của bạn.'**
  String get authSignInSubtitle;

  /// No description provided for @authSignUpSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Một tài khoản, thêm nhiều cơ hội học tập cùng nhau.'**
  String get authSignUpSubtitle;

  /// No description provided for @authResetSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập email đăng ký để nhận hướng dẫn khôi phục.'**
  String get authResetSubtitle;

  /// No description provided for @authNewPasswordSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn mật khẩu mới để bảo vệ tài khoản của bạn.'**
  String get authNewPasswordSubtitle;

  /// No description provided for @authCreateConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận tạo tài khoản'**
  String get authCreateConfirm;

  /// No description provided for @authCreateConfirmBody.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản với tên “{name}” và email {email}?'**
  String authCreateConfirmBody(String name, String email);

  /// No description provided for @authPasswordConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đổi mật khẩu'**
  String get authPasswordConfirm;

  /// No description provided for @authPasswordConfirmBody.
  ///
  /// In vi, this message translates to:
  /// **'Bạn sẽ cần đăng nhập lại bằng mật khẩu mới sau khi lưu.'**
  String get authPasswordConfirmBody;

  /// No description provided for @authCreated.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo tài khoản thành công.'**
  String get authCreated;

  /// No description provided for @authSignedIn.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập thành công.'**
  String get authSignedIn;

  /// No description provided for @authPasswordHint.
  ///
  /// In vi, this message translates to:
  /// **'Tối thiểu {count} ký tự'**
  String authPasswordHint(int count);

  /// No description provided for @authPasswordUppercase.
  ///
  /// In vi, this message translates to:
  /// **'Chữ hoa (A–Z)'**
  String get authPasswordUppercase;

  /// No description provided for @authPasswordLowercase.
  ///
  /// In vi, this message translates to:
  /// **'Chữ thường (a–z)'**
  String get authPasswordLowercase;

  /// No description provided for @authPasswordDigit.
  ///
  /// In vi, this message translates to:
  /// **'Chữ số (0–9)'**
  String get authPasswordDigit;

  /// No description provided for @authPasswordSymbol.
  ///
  /// In vi, this message translates to:
  /// **'Ký tự đặc biệt (ví dụ !@#)'**
  String get authPasswordSymbol;

  /// No description provided for @authPasswordNeeds.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu còn thiếu: {requirements}.'**
  String authPasswordNeeds(String requirements);

  /// No description provided for @commonBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get commonBack;

  /// No description provided for @commonConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận'**
  String get commonConfirm;

  /// No description provided for @commonDiscardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ thay đổi chưa lưu?'**
  String get commonDiscardTitle;

  /// No description provided for @commonDiscardBody.
  ///
  /// In vi, this message translates to:
  /// **'Những thay đổi của bạn sẽ không được lưu.'**
  String get commonDiscardBody;

  /// No description provided for @commonDiscard.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ thay đổi'**
  String get commonDiscard;

  /// No description provided for @profileSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý thông tin và hoạt động chia sẻ của bạn.'**
  String get profileSubtitle;

  /// No description provided for @profileActivity.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động của tôi'**
  String get profileActivity;

  /// No description provided for @profileAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get profileAccount;

  /// No description provided for @profileEditHint.
  ///
  /// In vi, this message translates to:
  /// **'Tên này hiển thị với những người bạn giao dịch.'**
  String get profileEditHint;

  /// No description provided for @profileEmailHint.
  ///
  /// In vi, this message translates to:
  /// **'Email đăng nhập'**
  String get profileEmailHint;

  /// No description provided for @profileNameConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Đổi tên hiển thị thành “{name}”?'**
  String profileNameConfirm(String name);

  /// No description provided for @settingsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chỉnh không gian học tập theo cách của bạn.'**
  String get settingsSubtitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In vi, this message translates to:
  /// **'Giao diện'**
  String get settingsAppearance;

  /// No description provided for @settingsAppearanceHint.
  ///
  /// In vi, this message translates to:
  /// **'Chọn chế độ hiển thị và màu yêu thích.'**
  String get settingsAppearanceHint;

  /// No description provided for @settingsEffects.
  ///
  /// In vi, this message translates to:
  /// **'Hiệu ứng'**
  String get settingsEffects;

  /// No description provided for @gridHint.
  ///
  /// In vi, this message translates to:
  /// **'Thêm đường kẻ nhẹ ở nền Trang chủ.'**
  String get gridHint;

  /// No description provided for @settingsDraftHint.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi chỉ áp dụng khi bạn chọn Lưu thay đổi.'**
  String get settingsDraftHint;

  /// No description provided for @preferencesSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu cài đặt.'**
  String get preferencesSaved;

  /// No description provided for @preferencesSaving.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu…'**
  String get preferencesSaving;

  /// No description provided for @preferencesAutoSaveHint.
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng ngay và tự lưu trên thiết bị này.'**
  String get preferencesAutoSaveHint;

  /// No description provided for @preferencesSaveRestored.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được lựa chọn. Đã khôi phục cài đặt đã lưu trước đó.'**
  String get preferencesSaveRestored;

  /// No description provided for @authJoinPrompt.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tài khoản?'**
  String get authJoinPrompt;

  /// No description provided for @authOAuthDivider.
  ///
  /// In vi, this message translates to:
  /// **'Hoặc tiếp tục với'**
  String get authOAuthDivider;

  /// No description provided for @authContinueGoogle.
  ///
  /// In vi, this message translates to:
  /// **'Google'**
  String get authContinueGoogle;

  /// No description provided for @authContinueGithub.
  ///
  /// In vi, this message translates to:
  /// **'GitHub'**
  String get authContinueGithub;

  /// No description provided for @authSocialDeveloping.
  ///
  /// In vi, this message translates to:
  /// **'Tính năng đang phát triển.'**
  String get authSocialDeveloping;

  /// No description provided for @authPasswordsMatch.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu trùng khớp'**
  String get authPasswordsMatch;

  /// No description provided for @authSocialUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Phương thức đăng nhập này hiện chưa khả dụng. Vui lòng thử lại sau.'**
  String get authSocialUnavailable;

  /// No description provided for @authContinueSharing.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục hành trình chia sẻ của bạn.'**
  String get authContinueSharing;

  /// No description provided for @settingsConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng cài đặt mới?'**
  String get settingsConfirm;

  /// No description provided for @settingsConfirmBody.
  ///
  /// In vi, this message translates to:
  /// **'Lưu giao diện, ngôn ngữ và hiệu ứng đã chọn trên thiết bị này.'**
  String get settingsConfirmBody;

  /// No description provided for @paletteGreen.
  ///
  /// In vi, this message translates to:
  /// **'Xanh lá'**
  String get paletteGreen;

  /// No description provided for @paletteBlue.
  ///
  /// In vi, this message translates to:
  /// **'Xanh dương'**
  String get paletteBlue;

  /// No description provided for @palettePurple.
  ///
  /// In vi, this message translates to:
  /// **'Tím'**
  String get palettePurple;

  /// No description provided for @paletteOrange.
  ///
  /// In vi, this message translates to:
  /// **'Cam'**
  String get paletteOrange;

  /// No description provided for @profileMaterialsHint.
  ///
  /// In vi, this message translates to:
  /// **'Sách và tài liệu bạn đang quản lý'**
  String get profileMaterialsHint;

  /// No description provided for @profileTransactionsHint.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi mua, tặng và mượn'**
  String get profileTransactionsHint;

  /// No description provided for @profileDeliveriesHint.
  ///
  /// In vi, this message translates to:
  /// **'Các lượt giao tài liệu'**
  String get profileDeliveriesHint;

  /// No description provided for @profileIssuesHint.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi vấn đề cần giải quyết'**
  String get profileIssuesHint;

  /// No description provided for @notificationsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get notificationsTitle;

  /// No description provided for @notificationsUnread.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đọc'**
  String get notificationsUnread;

  /// No description provided for @notificationsRead.
  ///
  /// In vi, this message translates to:
  /// **'Đã đọc'**
  String get notificationsRead;

  /// No description provided for @notificationsUnreadCount.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đọc ({count})'**
  String notificationsUnreadCount(int count);

  /// No description provided for @notificationsUnreadTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo ({count} chưa đọc)'**
  String notificationsUnreadTooltip(int count);

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In vi, this message translates to:
  /// **'Đánh dấu tất cả đã đọc'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsLoadMore.
  ///
  /// In vi, this message translates to:
  /// **'Tải thêm thông báo'**
  String get notificationsLoadMore;

  /// No description provided for @notificationsOlderUnread.
  ///
  /// In vi, this message translates to:
  /// **'Còn {count} thông báo chưa đọc cũ hơn ngoài trang hiện tại.'**
  String notificationsOlderUnread(int count);

  /// No description provided for @notificationsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo nào.\nCập nhật về giao dịch, thanh toán và sự cố sẽ hiện ở đây.'**
  String get notificationsEmpty;

  /// No description provided for @notificationsNoTarget.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo này không có nội dung để mở.'**
  String get notificationsNoTarget;

  /// No description provided for @notificationsMarkedRead.
  ///
  /// In vi, this message translates to:
  /// **'Đã đánh dấu {count} thông báo là đã đọc.'**
  String notificationsMarkedRead(int count);

  /// No description provided for @notificationsNothingToMark.
  ///
  /// In vi, this message translates to:
  /// **'Không có thông báo nào cần đánh dấu thêm.'**
  String get notificationsNothingToMark;

  /// No description provided for @notificationsNewUnreadRemaining.
  ///
  /// In vi, this message translates to:
  /// **'Vẫn còn {count} thông báo chưa đọc mới đến.'**
  String notificationsNewUnreadRemaining(int count);

  /// No description provided for @notificationsLoadMoreError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được thêm thông báo. Kiểm tra kết nối và thử lại.'**
  String get notificationsLoadMoreError;

  /// No description provided for @notificationLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được thông báo. Kiểm tra kết nối và thử lại.'**
  String get notificationLoadError;

  /// No description provided for @notificationNetworkError.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải dữ liệu. Kiểm tra kết nối và thử lại.'**
  String get notificationNetworkError;

  /// No description provided for @notificationAccessError.
  ///
  /// In vi, this message translates to:
  /// **'Phiên đăng nhập đã thay đổi hoặc bạn không có quyền xem thông báo này.'**
  String get notificationAccessError;

  /// No description provided for @notificationInvalidAction.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác thông báo chưa hợp lệ. Hãy tải lại và thử lại.'**
  String get notificationInvalidAction;

  /// No description provided for @notificationChangedError.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo đã thay đổi. Hãy tải lại trước khi thử lại.'**
  String get notificationChangedError;

  /// No description provided for @notificationUnknownResult.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ máy chủ đã ghi nhận hay chưa. Hãy thử lại cùng thao tác để đối soát.'**
  String get notificationUnknownResult;

  /// No description provided for @notificationBackendUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chức năng thông báo tạm thời chưa sẵn sàng. Vui lòng thử lại sau.'**
  String get notificationBackendUnavailable;

  /// No description provided for @notificationRequestCreatedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Có yêu cầu mới'**
  String get notificationRequestCreatedTitle;

  /// No description provided for @notificationRequestCreatedBody.
  ///
  /// In vi, this message translates to:
  /// **'Có yêu cầu mới cho tài liệu của bạn.'**
  String get notificationRequestCreatedBody;

  /// No description provided for @notificationRequestAcceptedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu đã được duyệt'**
  String get notificationRequestAcceptedTitle;

  /// No description provided for @notificationRequestAcceptedBody.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu của bạn đã được duyệt.'**
  String get notificationRequestAcceptedBody;

  /// No description provided for @notificationRequestRejectedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu không được duyệt'**
  String get notificationRequestRejectedTitle;

  /// No description provided for @notificationRequestRejectedBody.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu của bạn không được duyệt.'**
  String get notificationRequestRejectedBody;

  /// No description provided for @notificationRequestCancelledTitle.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu đã được rút'**
  String get notificationRequestCancelledTitle;

  /// No description provided for @notificationRequestCancelledBody.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi đã rút yêu cầu.'**
  String get notificationRequestCancelledBody;

  /// No description provided for @notificationDeliveryApplicationCreatedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Có người ứng tuyển giao hộ'**
  String get notificationDeliveryApplicationCreatedTitle;

  /// No description provided for @notificationDeliveryApplicationCreatedBody.
  ///
  /// In vi, this message translates to:
  /// **'Có người ứng tuyển giao hộ.'**
  String get notificationDeliveryApplicationCreatedBody;

  /// No description provided for @notificationDeliveryApplicationRejectedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn giao hộ không được chọn'**
  String get notificationDeliveryApplicationRejectedTitle;

  /// No description provided for @notificationDeliveryApplicationRejectedBody.
  ///
  /// In vi, this message translates to:
  /// **'Đơn ứng tuyển giao hộ của bạn không được chọn.'**
  String get notificationDeliveryApplicationRejectedBody;

  /// No description provided for @notificationDeliveryApplicationWithdrawnTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn giao hộ đã được rút'**
  String get notificationDeliveryApplicationWithdrawnTitle;

  /// No description provided for @notificationDeliveryApplicationWithdrawnBody.
  ///
  /// In vi, this message translates to:
  /// **'Một người ứng tuyển đã rút đơn giao hộ.'**
  String get notificationDeliveryApplicationWithdrawnBody;

  /// No description provided for @notificationDeliveryAssignedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã có người nhận giao hộ'**
  String get notificationDeliveryAssignedTitle;

  /// No description provided for @notificationDeliveryAssignedBody.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ đã được phân công cho người giao hộ.'**
  String get notificationDeliveryAssignedBody;

  /// No description provided for @notificationDeliveryFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giao hộ được báo thất bại'**
  String get notificationDeliveryFailedTitle;

  /// No description provided for @notificationDeliveryFailedBody.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ giao hộ được báo thất bại. Cần kiểm tra bước xử lý tiếp theo.'**
  String get notificationDeliveryFailedBody;

  /// No description provided for @notificationDeliveryCancelledTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ giao hộ đã hủy'**
  String get notificationDeliveryCancelledTitle;

  /// No description provided for @notificationDeliveryCancelledBody.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ giao hộ đã hủy.'**
  String get notificationDeliveryCancelledBody;

  /// No description provided for @notificationDeliveryCompletedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ giao hộ đã hoàn tất'**
  String get notificationDeliveryCompletedTitle;

  /// No description provided for @notificationDeliveryCompletedBody.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ giao hộ đã hoàn tất.'**
  String get notificationDeliveryCompletedBody;

  /// No description provided for @notificationHandoverConfirmedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bàn giao đã được xác nhận'**
  String get notificationHandoverConfirmedTitle;

  /// No description provided for @notificationHandoverConfirmedBody.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận đã xác nhận bàn giao tài liệu.'**
  String get notificationHandoverConfirmedBody;

  /// No description provided for @notificationHandoverDisputedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bàn giao bị từ chối xác nhận'**
  String get notificationHandoverDisputedTitle;

  /// No description provided for @notificationHandoverDisputedBody.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận đã từ chối xác nhận bàn giao. Cần kiểm tra sự cố.'**
  String get notificationHandoverDisputedBody;

  /// No description provided for @notificationHandoverEvidenceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Có bằng chứng bàn giao mới'**
  String get notificationHandoverEvidenceTitle;

  /// No description provided for @notificationHandoverEvidenceBody.
  ///
  /// In vi, this message translates to:
  /// **'Người giao đã nộp ảnh. Bạn cần kiểm tra và xác nhận nhận tài liệu.'**
  String get notificationHandoverEvidenceBody;

  /// No description provided for @notificationBorrowStartedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ mượn đã bắt đầu'**
  String get notificationBorrowStartedTitle;

  /// No description provided for @notificationBorrowStartedBody.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ mượn đã bắt đầu.'**
  String get notificationBorrowStartedBody;

  /// No description provided for @notificationReturnRequestedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Có yêu cầu trả tài liệu'**
  String get notificationReturnRequestedTitle;

  /// No description provided for @notificationReturnRequestedBody.
  ///
  /// In vi, this message translates to:
  /// **'Người mượn đã gửi yêu cầu trả tài liệu.'**
  String get notificationReturnRequestedBody;

  /// No description provided for @notificationPaymentReportedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Người mua báo đã chuyển khoản'**
  String get notificationPaymentReportedTitle;

  /// No description provided for @notificationPaymentReportedBody.
  ///
  /// In vi, this message translates to:
  /// **'Người mua báo đã chuyển khoản. Người bán cần kiểm tra ngoài ứng dụng.'**
  String get notificationPaymentReportedBody;

  /// No description provided for @notificationPaymentConfirmedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Người bán xác nhận đã nhận tiền'**
  String get notificationPaymentConfirmedTitle;

  /// No description provided for @notificationPaymentConfirmedBody.
  ///
  /// In vi, this message translates to:
  /// **'Người bán xác nhận đã nhận tiền.'**
  String get notificationPaymentConfirmedBody;

  /// No description provided for @notificationRefundReportedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Có báo đã hoàn tiền'**
  String get notificationRefundReportedTitle;

  /// No description provided for @notificationRefundReportedBody.
  ///
  /// In vi, this message translates to:
  /// **'Người bán báo đã hoàn tiền. Người mua cần kiểm tra ngoài ứng dụng.'**
  String get notificationRefundReportedBody;

  /// No description provided for @notificationRefundConfirmedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tiền đã được xác nhận'**
  String get notificationRefundConfirmedTitle;

  /// No description provided for @notificationRefundConfirmedBody.
  ///
  /// In vi, this message translates to:
  /// **'Người mua xác nhận đã nhận tiền hoàn.'**
  String get notificationRefundConfirmedBody;

  /// No description provided for @notificationCancellationProposedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Có đề nghị hủy giao dịch'**
  String get notificationCancellationProposedTitle;

  /// No description provided for @notificationCancellationProposedBody.
  ///
  /// In vi, this message translates to:
  /// **'Có đề nghị hủy giao dịch cần phản hồi.'**
  String get notificationCancellationProposedBody;

  /// No description provided for @notificationCancellationWithdrawnTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đề nghị hủy đã được rút lại'**
  String get notificationCancellationWithdrawnTitle;

  /// No description provided for @notificationCancellationWithdrawnBody.
  ///
  /// In vi, this message translates to:
  /// **'Đề nghị hủy giao dịch đã được rút lại.'**
  String get notificationCancellationWithdrawnBody;

  /// No description provided for @notificationCancellationDeclinedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đề nghị hủy bị từ chối'**
  String get notificationCancellationDeclinedTitle;

  /// No description provided for @notificationCancellationDeclinedBody.
  ///
  /// In vi, this message translates to:
  /// **'Đề nghị hủy giao dịch không được chấp nhận.'**
  String get notificationCancellationDeclinedBody;

  /// No description provided for @notificationTransactionCancelledTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch đã hủy'**
  String get notificationTransactionCancelledTitle;

  /// No description provided for @notificationTransactionCancelledBody.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch đã hủy.'**
  String get notificationTransactionCancelledBody;

  /// No description provided for @notificationTransactionCompletedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch đã hoàn tất'**
  String get notificationTransactionCompletedTitle;

  /// No description provided for @notificationTransactionCompletedBody.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch đã hoàn tất.'**
  String get notificationTransactionCompletedBody;

  /// No description provided for @notificationIssueOpenedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Có sự cố mới'**
  String get notificationIssueOpenedTitle;

  /// No description provided for @notificationIssueOpenedBody.
  ///
  /// In vi, this message translates to:
  /// **'Có sự cố mới cần kiểm tra.'**
  String get notificationIssueOpenedBody;

  /// No description provided for @notificationResolutionProposedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Có phương án giải quyết sự cố'**
  String get notificationResolutionProposedTitle;

  /// No description provided for @notificationResolutionProposedBody.
  ///
  /// In vi, this message translates to:
  /// **'Có phương án giải quyết sự cố cần xem xét.'**
  String get notificationResolutionProposedBody;

  /// No description provided for @notificationResolutionConfirmedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phương án giải quyết được xác nhận'**
  String get notificationResolutionConfirmedTitle;

  /// No description provided for @notificationResolutionConfirmedBody.
  ///
  /// In vi, this message translates to:
  /// **'Một bên đã xác nhận phương án giải quyết sự cố.'**
  String get notificationResolutionConfirmedBody;

  /// No description provided for @notificationIssueResolvedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố đã được giải quyết'**
  String get notificationIssueResolvedTitle;

  /// No description provided for @notificationIssueResolvedBody.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố đã được giải quyết theo xác nhận của các bên.'**
  String get notificationIssueResolvedBody;

  /// No description provided for @profileNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get profileNotifications;

  /// No description provided for @profileNotificationsHint.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật về giao dịch, thanh toán và sự cố'**
  String get profileNotificationsHint;

  /// No description provided for @matTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu của tôi'**
  String get matTitle;

  /// No description provided for @matSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi cuốn sách, một hành trình tri thức.'**
  String get matSubtitle;

  /// No description provided for @matAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm tài liệu'**
  String get matAdd;

  /// No description provided for @matEdit.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa'**
  String get matEdit;

  /// No description provided for @matDetails.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết tài liệu'**
  String get matDetails;

  /// No description provided for @matSearch.
  ///
  /// In vi, this message translates to:
  /// **'Tìm tên tài liệu hoặc ISBN'**
  String get matSearch;

  /// No description provided for @matAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get matAll;

  /// No description provided for @matReady.
  ///
  /// In vi, this message translates to:
  /// **'Có thể đăng'**
  String get matReady;

  /// No description provided for @matActive.
  ///
  /// In vi, this message translates to:
  /// **'Đang giao dịch'**
  String get matActive;

  /// No description provided for @matEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu từ một cuốn sách'**
  String get matEmpty;

  /// No description provided for @matEmptyBody.
  ///
  /// In vi, this message translates to:
  /// **'Thêm tài liệu bạn sở hữu để lưu giữ và sẵn sàng chia sẻ.'**
  String get matEmptyBody;

  /// No description provided for @matNoResults.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tìm thấy tài liệu phù hợp.'**
  String get matNoResults;

  /// No description provided for @matTryAgain.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get matTryAgain;

  /// No description provided for @matLoadMore.
  ///
  /// In vi, this message translates to:
  /// **'Xem thêm'**
  String get matLoadMore;

  /// No description provided for @matNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu không còn tồn tại hoặc bạn không có quyền xem.'**
  String get matNotFound;

  /// No description provided for @matNoImage.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ảnh'**
  String get matNoImage;

  /// No description provided for @matNoImageHint.
  ///
  /// In vi, this message translates to:
  /// **'Thêm ít nhất một ảnh để có thể đăng tin.'**
  String get matNoImageHint;

  /// No description provided for @matHeldByYou.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang giữ'**
  String get matHeldByYou;

  /// No description provided for @matHeldOther.
  ///
  /// In vi, this message translates to:
  /// **'Người khác đang giữ'**
  String get matHeldOther;

  /// No description provided for @matReserved.
  ///
  /// In vi, this message translates to:
  /// **'Đã được đặt'**
  String get matReserved;

  /// No description provided for @matUnlisted.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đăng tin'**
  String get matUnlisted;

  /// No description provided for @matPublished.
  ///
  /// In vi, this message translates to:
  /// **'Đang công khai'**
  String get matPublished;

  /// No description provided for @matDraftListing.
  ///
  /// In vi, this message translates to:
  /// **'Tin nháp'**
  String get matDraftListing;

  /// No description provided for @matHiddenListing.
  ///
  /// In vi, this message translates to:
  /// **'Đã ẩn tin'**
  String get matHiddenListing;

  /// No description provided for @matReadyLabel.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng chia sẻ'**
  String get matReadyLabel;

  /// No description provided for @matLockedTransaction.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu đang có giao dịch. Bạn có thể xem, nhưng chưa thể sửa thông tin và ảnh.'**
  String get matLockedTransaction;

  /// No description provided for @matLockedListing.
  ///
  /// In vi, this message translates to:
  /// **'Hãy ẩn tin đăng trước khi chỉnh sửa tài liệu.'**
  String get matLockedListing;

  /// No description provided for @matLockedRequest.
  ///
  /// In vi, this message translates to:
  /// **'Cần xử lý các yêu cầu đang chờ trước khi chỉnh sửa.'**
  String get matLockedRequest;

  /// No description provided for @matLockedHolder.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ chỉnh sửa khi tài liệu đã được ghi nhận về người sở hữu.'**
  String get matLockedHolder;

  /// No description provided for @matSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu tài liệu'**
  String get matSave;

  /// No description provided for @matSaveChanges.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thay đổi'**
  String get matSaveChanges;

  /// No description provided for @matSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu tài liệu.'**
  String get matSaved;

  /// No description provided for @matConfirmCreate.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận thêm tài liệu'**
  String get matConfirmCreate;

  /// No description provided for @matConfirmEdit.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận thay đổi'**
  String get matConfirmEdit;

  /// No description provided for @matConfirmBody.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin và thứ tự ảnh dưới đây sẽ được lưu:'**
  String get matConfirmBody;

  /// No description provided for @matName.
  ///
  /// In vi, this message translates to:
  /// **'Tên tài liệu'**
  String get matName;

  /// No description provided for @matSubject.
  ///
  /// In vi, this message translates to:
  /// **'Môn học / loại'**
  String get matSubject;

  /// No description provided for @matCondition.
  ///
  /// In vi, this message translates to:
  /// **'Tình trạng'**
  String get matCondition;

  /// No description provided for @matDescription.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả'**
  String get matDescription;

  /// No description provided for @matIsbn.
  ///
  /// In vi, this message translates to:
  /// **'ISBN (không bắt buộc)'**
  String get matIsbn;

  /// No description provided for @matRequired200.
  ///
  /// In vi, this message translates to:
  /// **'Nhập từ 1 đến 200 ký tự hợp lệ.'**
  String get matRequired200;

  /// No description provided for @matRequired100.
  ///
  /// In vi, this message translates to:
  /// **'Nhập từ 1 đến 100 ký tự hợp lệ.'**
  String get matRequired100;

  /// No description provided for @matDescriptionLimit.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả tối đa 2.000 ký tự hợp lệ.'**
  String get matDescriptionLimit;

  /// No description provided for @matInvalidIsbn.
  ///
  /// In vi, this message translates to:
  /// **'ISBN phải là mã ISBN-10 hoặc ISBN-13 hợp lệ.'**
  String get matInvalidIsbn;

  /// No description provided for @matImages.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh tài liệu'**
  String get matImages;

  /// No description provided for @matImagesHint.
  ///
  /// In vi, this message translates to:
  /// **'Tối đa 5 ảnh • JPEG, PNG, WebP • 5 MiB/ảnh'**
  String get matImagesHint;

  /// No description provided for @matAddImage.
  ///
  /// In vi, this message translates to:
  /// **'Thêm ảnh'**
  String get matAddImage;

  /// No description provided for @matCamera.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh'**
  String get matCamera;

  /// No description provided for @matGallery.
  ///
  /// In vi, this message translates to:
  /// **'Chọn từ thư viện'**
  String get matGallery;

  /// No description provided for @matCover.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh bìa'**
  String get matCover;

  /// No description provided for @matMakeCover.
  ///
  /// In vi, this message translates to:
  /// **'Đặt làm ảnh bìa'**
  String get matMakeCover;

  /// No description provided for @matRemoveImage.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ ảnh'**
  String get matRemoveImage;

  /// No description provided for @matRemoveImageBody.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh sẽ được gỡ khỏi tài liệu khi bạn lưu thay đổi.'**
  String get matRemoveImageBody;

  /// No description provided for @matImageInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh không hợp lệ. Chọn JPEG, PNG hoặc WebP không quá 5 MiB.'**
  String get matImageInvalid;

  /// No description provided for @matImageFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải ảnh. Nội dung đã được giữ lại; hãy thử lại.'**
  String get matImageFailed;

  /// No description provided for @matUploadProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải ảnh'**
  String get matUploadProgress;

  /// No description provided for @matSaveProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu tài liệu…'**
  String get matSaveProgress;

  /// No description provided for @matConflict.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu đã thay đổi. Tải lại bản mới trước khi lưu; nội dung bạn nhập vẫn được giữ.'**
  String get matConflict;

  /// No description provided for @matForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền thực hiện thao tác này.'**
  String get matForbidden;

  /// No description provided for @matNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kết nối được. Hãy kiểm tra mạng hoặc lưu bản nháp.'**
  String get matNetwork;

  /// No description provided for @matUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác định kết quả lưu. Thử lại để kiểm tra cùng thao tác, không tạo tài liệu trùng.'**
  String get matUnknown;

  /// No description provided for @matRefresh.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại dữ liệu'**
  String get matRefresh;

  /// No description provided for @matLeaveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thay đổi chưa lưu'**
  String get matLeaveTitle;

  /// No description provided for @matLeaveBody.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể giữ bản nháp trên thiết bị để tiếp tục sau.'**
  String get matLeaveBody;

  /// No description provided for @matKeepEditing.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục sửa'**
  String get matKeepEditing;

  /// No description provided for @matSaveDraft.
  ///
  /// In vi, this message translates to:
  /// **'Lưu nháp trên máy'**
  String get matSaveDraft;

  /// No description provided for @matDiscard.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ thay đổi'**
  String get matDiscard;

  /// No description provided for @matDraftSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu nháp trên thiết bị.'**
  String get matDraftSaved;

  /// No description provided for @matDraftFound.
  ///
  /// In vi, this message translates to:
  /// **'Có bản nháp chưa hoàn tất'**
  String get matDraftFound;

  /// No description provided for @matResumeDraft.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục bản nháp'**
  String get matResumeDraft;

  /// No description provided for @matNewInstead.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu lại'**
  String get matNewInstead;

  /// No description provided for @matDraftError.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được bản nháp. Hãy giữ màn hình này và thử lại.'**
  String get matDraftError;

  /// No description provided for @matCopyId.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép mã tài liệu'**
  String get matCopyId;

  /// No description provided for @matIdCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép mã tài liệu.'**
  String get matIdCopied;

  /// No description provided for @matOwner.
  ///
  /// In vi, this message translates to:
  /// **'Chủ sở hữu'**
  String get matOwner;

  /// No description provided for @matHolder.
  ///
  /// In vi, this message translates to:
  /// **'Người đang giữ'**
  String get matHolder;

  /// No description provided for @matYou.
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get matYou;

  /// No description provided for @matDemo.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu mô phỏng • không lưu lên Supabase'**
  String get matDemo;

  /// No description provided for @matDetailsHint.
  ///
  /// In vi, this message translates to:
  /// **'Một bản sách riêng, được lưu cùng bạn.'**
  String get matDetailsHint;

  /// No description provided for @matReloadUrls.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại ảnh'**
  String get matReloadUrls;

  /// No description provided for @matTip.
  ///
  /// In vi, this message translates to:
  /// **'Chụp rõ bìa và những trang có ghi chú để người nhận hiểu đúng tình trạng sách.'**
  String get matTip;

  /// No description provided for @matNewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm một cuốn sách,\nmở thêm cơ hội sẻ chia.'**
  String get matNewTitle;

  /// No description provided for @matFormHint.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thông tin bản sách bạn sở hữu. Bạn có thể đăng tin sau.'**
  String get matFormHint;

  /// No description provided for @matPhotoPermission.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được camera hoặc thư viện. Kiểm tra quyền truy cập và thử lại.'**
  String get matPhotoPermission;

  /// No description provided for @matSnapshotChanged.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung mới nhất đã được tải. Bạn có thể tiếp tục chỉnh sửa từ bản này.'**
  String get matSnapshotChanged;

  /// No description provided for @matCached.
  ///
  /// In vi, this message translates to:
  /// **'Đang xem dữ liệu lưu trên thiết bị. Kết nối mạng để tải dữ liệu mới và chỉnh sửa.'**
  String get matCached;

  /// No description provided for @homeHello.
  ///
  /// In vi, this message translates to:
  /// **'Chào {name}!'**
  String homeHello(String name);

  /// No description provided for @homeFallbackName.
  ///
  /// In vi, this message translates to:
  /// **'bạn'**
  String get homeFallbackName;

  /// No description provided for @homeIntro.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý tài liệu và tiếp tục việc bạn đang làm.'**
  String get homeIntro;

  /// No description provided for @homeAddMaterial.
  ///
  /// In vi, this message translates to:
  /// **'Thêm tài liệu'**
  String get homeAddMaterial;

  /// No description provided for @homeMyMaterials.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu của tôi'**
  String get homeMyMaterials;

  /// No description provided for @homeManageListings.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý tin đăng'**
  String get homeManageListings;

  /// No description provided for @homeOverviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan của bạn'**
  String get homeOverviewTitle;

  /// No description provided for @homeOwnedCount.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu đang sở hữu'**
  String get homeOwnedCount;

  /// No description provided for @homePublishedCount.
  ///
  /// In vi, this message translates to:
  /// **'Tin đang công bố'**
  String get homePublishedCount;

  /// No description provided for @homeDraftCount.
  ///
  /// In vi, this message translates to:
  /// **'Nháp trên máy chủ'**
  String get homeDraftCount;

  /// No description provided for @homeActiveCount.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch đang diễn ra'**
  String get homeActiveCount;

  /// No description provided for @homeContinueDraft.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục nháp đăng tin'**
  String get homeContinueDraft;

  /// No description provided for @homeNoDrafts.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có nháp đăng tin trên máy chủ. Nháp trên thiết bị nằm trong mục Đăng tin.'**
  String get homeNoDrafts;

  /// No description provided for @homeRecentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu mới chia sẻ'**
  String get homeRecentTitle;

  /// No description provided for @homeNoListings.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tin công khai. Bạn có thể thêm tài liệu và tạo tin đầu tiên.'**
  String get homeNoListings;

  /// No description provided for @homeRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get homeRetry;

  /// No description provided for @qrTitle.
  ///
  /// In vi, this message translates to:
  /// **'QR tài liệu'**
  String get qrTitle;

  /// No description provided for @qrShow.
  ///
  /// In vi, this message translates to:
  /// **'Xem QR tài liệu'**
  String get qrShow;

  /// No description provided for @qrRetry.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại QR'**
  String get qrRetry;

  /// No description provided for @qrEnlarge.
  ///
  /// In vi, this message translates to:
  /// **'Mở QR lớn'**
  String get qrEnlarge;

  /// No description provided for @qrNotice.
  ///
  /// In vi, this message translates to:
  /// **'Mã định danh bản vật lý; giữ nguyên khi đăng lại. Quét đúng mã chưa xác nhận đã giao hoặc nhận sách.'**
  String get qrNotice;

  /// No description provided for @qrDemoNotice.
  ///
  /// In vi, this message translates to:
  /// **'QR mô phỏng, không dùng để xác nhận bàn giao thật.'**
  String get qrDemoNotice;

  /// No description provided for @qrOffline.
  ///
  /// In vi, this message translates to:
  /// **'Cần kết nối và kiểm tra quyền hiện tại để mở QR. Ứng dụng không lưu QR để dùng offline.'**
  String get qrOffline;

  /// No description provided for @qrUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Không thể truy cập QR tài liệu này. Hãy tải lại thông tin tài liệu hoặc đăng nhập lại.'**
  String get qrUnavailable;

  /// No description provided for @qrBackendUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'QR tạm chưa sẵn sàng. Vui lòng thử lại sau.'**
  String get qrBackendUnavailable;

  /// No description provided for @qrUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ máy chủ đã phát hành mã hay chưa. Thử lại sẽ kiểm tra cùng yêu cầu và giữ nguyên mã.'**
  String get qrUnknown;

  /// No description provided for @qrFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được QR. Vui lòng thử lại.'**
  String get qrFailed;

  /// No description provided for @demoScreenCatalog.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục 26 màn hình (demo)'**
  String get demoScreenCatalog;

  /// No description provided for @demoPlaceholder.
  ///
  /// In vi, this message translates to:
  /// **'Đây là màn hình mẫu để kiểm tra điều hướng. Chức năng nghiệp vụ chưa được triển khai.'**
  String get demoPlaceholder;

  /// No description provided for @demoRecordId.
  ///
  /// In vi, this message translates to:
  /// **'ID thử nghiệm: {value1}'**
  String demoRecordId(String value1);

  /// No description provided for @demoData.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu mô phỏng (demo)'**
  String get demoData;

  /// No description provided for @demoDataDisclaimer.
  ///
  /// In vi, this message translates to:
  /// **'CHỈ DỮ LIỆU GIẢ: tài khoản mô phỏng A. Không phải dữ liệu Supabase; không thực hiện giao dịch thật.'**
  String get demoDataDisclaimer;

  /// No description provided for @demoPublicListings.
  ///
  /// In vi, this message translates to:
  /// **'Tin đăng công khai'**
  String get demoPublicListings;

  /// No description provided for @demoReserved.
  ///
  /// In vi, this message translates to:
  /// **'Đã được đặt – không thể gửi yêu cầu'**
  String get demoReserved;

  /// No description provided for @demoViewDetails.
  ///
  /// In vi, this message translates to:
  /// **'Có thể xem chi tiết'**
  String get demoViewDetails;

  /// No description provided for @demoAccountMaterials.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu của tài khoản A (demo)'**
  String get demoAccountMaterials;

  /// No description provided for @demoAccountTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch liên quan tài khoản A (demo)'**
  String get demoAccountTransactions;

  /// No description provided for @demoTransaction.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch {value1}'**
  String demoTransaction(String value1);

  /// No description provided for @commonStatusValue.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái: {value1}'**
  String commonStatusValue(String value1);

  /// No description provided for @demoViewData.
  ///
  /// In vi, this message translates to:
  /// **'Xem dữ liệu mô phỏng (demo)'**
  String get demoViewData;

  /// No description provided for @transactionsEmptyActive.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giao dịch đang xử lý.\nKhi yêu cầu được duyệt, giao dịch sẽ xuất hiện ở đây.'**
  String get transactionsEmptyActive;

  /// No description provided for @transactionsEmptyCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giao dịch đã hoàn tất hoặc đã hủy.'**
  String get transactionsEmptyCompleted;

  /// No description provided for @transactionsEmptyIssues.
  ///
  /// In vi, this message translates to:
  /// **'Không có giao dịch nào đang có sự cố.'**
  String get transactionsEmptyIssues;

  /// No description provided for @transactionNoAccess.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy giao dịch hoặc bạn không có quyền xem.'**
  String get transactionNoAccess;

  /// No description provided for @transactionDetailsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết giao dịch'**
  String get transactionDetailsTitle;

  /// No description provided for @commonRefresh.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại'**
  String get commonRefresh;

  /// No description provided for @commonCreatedAt.
  ///
  /// In vi, this message translates to:
  /// **'Tạo lúc {value1}'**
  String commonCreatedAt(String value1);

  /// No description provided for @transactionOpenIssues.
  ///
  /// In vi, this message translates to:
  /// **'Có {value1} sự cố đang mở'**
  String transactionOpenIssues(String value1);

  /// No description provided for @transactionIssueBlockingHint.
  ///
  /// In vi, this message translates to:
  /// **'Một số thao tác có thể bị chặn cho tới khi các bên thống nhất phương án.'**
  String get transactionIssueBlockingHint;

  /// No description provided for @transactionProposeCancellation.
  ///
  /// In vi, this message translates to:
  /// **'Đề nghị hủy giao dịch'**
  String get transactionProposeCancellation;

  /// No description provided for @transactionCancellationTime.
  ///
  /// In vi, this message translates to:
  /// **'{value1} đề nghị lúc {value2}'**
  String transactionCancellationTime(String value1, String value2);

  /// No description provided for @commonYou.
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get commonYou;

  /// No description provided for @commonOtherParty.
  ///
  /// In vi, this message translates to:
  /// **'Bên còn lại'**
  String get commonOtherParty;

  /// No description provided for @commonReasonValue.
  ///
  /// In vi, this message translates to:
  /// **'Lý do: {value1}'**
  String commonReasonValue(String value1);

  /// No description provided for @transactionCancellationRequirements.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ hủy được khi tài liệu đã ở người đăng, không còn tiền cần hoàn và không có sự cố đang mở.'**
  String get transactionCancellationRequirements;

  /// No description provided for @transactionLender.
  ///
  /// In vi, this message translates to:
  /// **'Người cho mượn'**
  String get transactionLender;

  /// No description provided for @transactionSeller.
  ///
  /// In vi, this message translates to:
  /// **'Người bán'**
  String get transactionSeller;

  /// No description provided for @transactionDonor.
  ///
  /// In vi, this message translates to:
  /// **'Người tặng'**
  String get transactionDonor;

  /// No description provided for @transactionBorrower.
  ///
  /// In vi, this message translates to:
  /// **'Người mượn'**
  String get transactionBorrower;

  /// No description provided for @transactionBuyer.
  ///
  /// In vi, this message translates to:
  /// **'Người mua'**
  String get transactionBuyer;

  /// No description provided for @transactionReceiver.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận'**
  String get transactionReceiver;

  /// No description provided for @transactionParties.
  ///
  /// In vi, this message translates to:
  /// **'Các bên'**
  String get transactionParties;

  /// No description provided for @commonYouSuffix.
  ///
  /// In vi, this message translates to:
  /// **' (bạn)'**
  String get commonYouSuffix;

  /// No description provided for @transactionBorrowInfo.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin mượn'**
  String get transactionBorrowInfo;

  /// No description provided for @transactionBorrowDays.
  ///
  /// In vi, this message translates to:
  /// **'Số ngày mượn'**
  String get transactionBorrowDays;

  /// No description provided for @commonDaysValue.
  ///
  /// In vi, this message translates to:
  /// **'{value1} ngày'**
  String commonDaysValue(String value1);

  /// No description provided for @transactionBorrowStartHint.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ mượn chỉ bắt đầu khi người mượn xác nhận đã nhận tài liệu.'**
  String get transactionBorrowStartHint;

  /// No description provided for @transactionStarted.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu'**
  String get transactionStarted;

  /// No description provided for @transactionDueDate.
  ///
  /// In vi, this message translates to:
  /// **'Hạn trả'**
  String get transactionDueDate;

  /// No description provided for @transactionDueEndOfDay.
  ///
  /// In vi, this message translates to:
  /// **'{value1} (hết ngày, giờ Việt Nam){value2}'**
  String transactionDueEndOfDay(String value1, String value2);

  /// No description provided for @transactionOverdueSuffix.
  ///
  /// In vi, this message translates to:
  /// **' – đã quá hạn'**
  String get transactionOverdueSuffix;

  /// No description provided for @transactionReturnedToCourier.
  ///
  /// In vi, this message translates to:
  /// **'Đã giao cho người giao hộ'**
  String get transactionReturnedToCourier;

  /// No description provided for @transactionRehandoverDue.
  ///
  /// In vi, this message translates to:
  /// **'Hạn tái bàn giao'**
  String get transactionRehandoverDue;

  /// No description provided for @transactionPaymentConfirmedAt.
  ///
  /// In vi, this message translates to:
  /// **'Người bán đã xác nhận nhận tiền lúc {value1}.'**
  String transactionPaymentConfirmedAt(String value1);

  /// No description provided for @transactionPaymentReportedAt.
  ///
  /// In vi, this message translates to:
  /// **'Người mua đã báo chuyển khoản lúc {value1}. Chưa có xác nhận của người bán.'**
  String transactionPaymentReportedAt(String value1);

  /// No description provided for @transactionPaymentNotReported.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo chuyển khoản.'**
  String get transactionPaymentNotReported;

  /// No description provided for @transactionPaymentOutsideApp.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán (ngoài ứng dụng)'**
  String get transactionPaymentOutsideApp;

  /// No description provided for @transactionAgreedPrice.
  ///
  /// In vi, this message translates to:
  /// **'Giá đã chốt'**
  String get transactionAgreedPrice;

  /// No description provided for @transactionPaymentStatus.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái tiền'**
  String get transactionPaymentStatus;

  /// No description provided for @transactionRefund.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tiền'**
  String get transactionRefund;

  /// No description provided for @transactionPaymentLocked.
  ///
  /// In vi, this message translates to:
  /// **'Mọi bàn giao bị khóa cho tới khi người bán xác nhận đã nhận tiền.'**
  String get transactionPaymentLocked;

  /// No description provided for @transactionPaymentDisclaimer.
  ///
  /// In vi, this message translates to:
  /// **'StudyShare không chuyển tiền và không kiểm tra giao dịch ngân hàng.'**
  String get transactionPaymentDisclaimer;

  /// No description provided for @transactionHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử giao dịch'**
  String get transactionHistory;

  /// No description provided for @commonNoEvents.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có sự kiện nào.'**
  String get commonNoEvents;

  /// No description provided for @handoverDirect.
  ///
  /// In vi, this message translates to:
  /// **'Bàn giao trực tiếp'**
  String get handoverDirect;

  /// No description provided for @handoverReviewEvidenceHint.
  ///
  /// In vi, this message translates to:
  /// **'Người giao đã nộp minh chứng. Hãy xem ảnh trước khi xác nhận nhận tài liệu.'**
  String get handoverReviewEvidenceHint;

  /// No description provided for @handoverWaitingForReceiver.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ người nhận xác nhận.'**
  String get handoverWaitingForReceiver;

  /// No description provided for @handoverPreparingEvidence.
  ///
  /// In vi, this message translates to:
  /// **'Người giao đang chuẩn bị ảnh minh chứng và đối chiếu QR.'**
  String get handoverPreparingEvidence;

  /// No description provided for @handoverReviewAndConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Xem minh chứng và xác nhận nhận'**
  String get handoverReviewAndConfirm;

  /// No description provided for @handoverContinuePreparation.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục chuẩn bị bàn giao'**
  String get handoverContinuePreparation;

  /// No description provided for @transactionUnknownRefreshing.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ kết quả. Đang tải lại trạng thái từ máy chủ.'**
  String get transactionUnknownRefreshing;

  /// No description provided for @commonLater.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get commonLater;

  /// No description provided for @transactionAgreedAmount.
  ///
  /// In vi, this message translates to:
  /// **'số tiền đã chốt'**
  String get transactionAgreedAmount;

  /// No description provided for @transactionReportTransferTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo đã chuyển khoản?'**
  String get transactionReportTransferTitle;

  /// No description provided for @transactionReportTransferHint.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác này chỉ thông báo cho người bán. Giao dịch tiếp tục khi người bán tự kiểm tra tài khoản và xác nhận đã nhận {value1}.'**
  String transactionReportTransferHint(String value1);

  /// No description provided for @transactionTransferred.
  ///
  /// In vi, this message translates to:
  /// **'Tôi đã chuyển'**
  String get transactionTransferred;

  /// No description provided for @transactionTransferReported.
  ///
  /// In vi, this message translates to:
  /// **'Đã báo người bán. Chờ người bán xác nhận đã nhận tiền.'**
  String get transactionTransferReported;

  /// No description provided for @transactionConfirmPaymentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đã nhận tiền?'**
  String get transactionConfirmPaymentTitle;

  /// No description provided for @transactionConfirmPaymentHint.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ xác nhận khi bạn đã tự kiểm tra tài khoản ngân hàng và thấy đủ {value1}. StudyShare không kiểm tra giao dịch ngân hàng. Sau khi xác nhận, giao dịch chuyển sang bước bàn giao.'**
  String transactionConfirmPaymentHint(String value1);

  /// No description provided for @transactionReceivedFullAmount.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhận đủ tiền'**
  String get transactionReceivedFullAmount;

  /// No description provided for @transactionPaymentRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận bạn nhận đủ tiền. Có thể bắt đầu bàn giao.'**
  String get transactionPaymentRecorded;

  /// No description provided for @transactionReportRefundTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo đã hoàn tiền?'**
  String get transactionReportRefundTitle;

  /// No description provided for @transactionReportRefundHint.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ bấm khi bạn đã chuyển trả {value1} cho người mua ngoài ứng dụng. Người mua sẽ tự kiểm tra và xác nhận.'**
  String transactionReportRefundHint(String value1);

  /// No description provided for @transactionRefunded.
  ///
  /// In vi, this message translates to:
  /// **'Tôi đã hoàn tiền'**
  String get transactionRefunded;

  /// No description provided for @transactionRefundReported.
  ///
  /// In vi, this message translates to:
  /// **'Đã báo hoàn tiền. Chờ người mua xác nhận.'**
  String get transactionRefundReported;

  /// No description provided for @transactionConfirmRefundTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đã nhận lại tiền?'**
  String get transactionConfirmRefundTitle;

  /// No description provided for @transactionConfirmRefundHint.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ bấm khi bạn đã kiểm tra tài khoản và nhận đủ {value1} hoàn lại.'**
  String transactionConfirmRefundHint(String value1);

  /// No description provided for @transactionRefundReceived.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhận lại tiền'**
  String get transactionRefundReceived;

  /// No description provided for @transactionRefundRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận bạn nhận lại tiền.'**
  String get transactionRefundRecorded;

  /// No description provided for @transactionCancellationSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi đề nghị hủy. Chờ bên còn lại phản hồi.'**
  String get transactionCancellationSent;

  /// No description provided for @transactionCancellationWithdrawn.
  ///
  /// In vi, this message translates to:
  /// **'Đã rút lại đề nghị hủy.'**
  String get transactionCancellationWithdrawn;

  /// No description provided for @transactionCancellationDeclined.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã không đồng ý hủy. Giao dịch tiếp tục.'**
  String get transactionCancellationDeclined;

  /// No description provided for @transactionAcceptCancellationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đồng ý hủy giao dịch?'**
  String get transactionAcceptCancellationTitle;

  /// No description provided for @transactionAcceptCancellationHint.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch chỉ được hủy khi tài liệu đã ở người đăng, không còn tiền cần hoàn và không có sự cố đang mở. Lịch sử giao dịch vẫn được giữ.'**
  String get transactionAcceptCancellationHint;

  /// No description provided for @transactionAgreeCancellation.
  ///
  /// In vi, this message translates to:
  /// **'Đồng ý hủy'**
  String get transactionAgreeCancellation;

  /// No description provided for @transactionCancelledMessage.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch đã được hủy.'**
  String get transactionCancelledMessage;

  /// No description provided for @transactionConfirmPayment.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đã nhận tiền'**
  String get transactionConfirmPayment;

  /// No description provided for @transactionTransferredAction.
  ///
  /// In vi, this message translates to:
  /// **'Tôi đã chuyển khoản'**
  String get transactionTransferredAction;

  /// No description provided for @transactionRefundReceivedAction.
  ///
  /// In vi, this message translates to:
  /// **'Tôi đã nhận lại tiền'**
  String get transactionRefundReceivedAction;

  /// No description provided for @deliveryChooseMethod.
  ///
  /// In vi, this message translates to:
  /// **'Chọn cách giao và điểm hẹn'**
  String get deliveryChooseMethod;

  /// No description provided for @transactionDeclineCancellation.
  ///
  /// In vi, this message translates to:
  /// **'Không đồng ý hủy'**
  String get transactionDeclineCancellation;

  /// No description provided for @transactionWithdrawCancellation.
  ///
  /// In vi, this message translates to:
  /// **'Rút đề nghị hủy'**
  String get transactionWithdrawCancellation;

  /// No description provided for @issueReport.
  ///
  /// In vi, this message translates to:
  /// **'Báo sự cố'**
  String get issueReport;

  /// No description provided for @transactionProposeCancellationAction.
  ///
  /// In vi, this message translates to:
  /// **'Đề nghị hủy'**
  String get transactionProposeCancellationAction;

  /// No description provided for @commonActions.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác'**
  String get commonActions;

  /// No description provided for @transactionRefundRequiredHint.
  ///
  /// In vi, this message translates to:
  /// **'Người bán đã nhận tiền: cần hoàn tiền ngoài ứng dụng và người mua xác nhận đã nhận lại thì mới hủy được.'**
  String get transactionRefundRequiredHint;

  /// No description provided for @transactionTransferBeforeCancelHint.
  ///
  /// In vi, this message translates to:
  /// **'Người mua đã báo chuyển khoản. Nếu tiền đã chuyển, hãy thống nhất hoàn tiền trước khi đồng ý hủy.'**
  String get transactionTransferBeforeCancelHint;

  /// No description provided for @transactionCancellationReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập lý do hủy.'**
  String get transactionCancellationReasonRequired;

  /// No description provided for @transactionCancellationConsentHint.
  ///
  /// In vi, this message translates to:
  /// **'Bên còn lại cần đồng ý thì giao dịch mới được hủy.'**
  String get transactionCancellationConsentHint;

  /// No description provided for @commonReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do'**
  String get commonReason;

  /// No description provided for @transactionSendCancellation.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đề nghị'**
  String get transactionSendCancellation;

  /// No description provided for @transactionCounterpart.
  ///
  /// In vi, this message translates to:
  /// **'{value1} · Với {value2}'**
  String transactionCounterpart(String value1, String value2);

  /// No description provided for @transactionYouAreOwner.
  ///
  /// In vi, this message translates to:
  /// **'Bạn là người đăng'**
  String get transactionYouAreOwner;

  /// No description provided for @transactionYouAreReceiver.
  ///
  /// In vi, this message translates to:
  /// **'Bạn là người nhận'**
  String get transactionYouAreReceiver;

  /// No description provided for @transactionOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn'**
  String get transactionOverdue;

  /// No description provided for @transactionRehandoverOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn tái bàn giao'**
  String get transactionRehandoverOverdue;

  /// No description provided for @transactionHasIssue.
  ///
  /// In vi, this message translates to:
  /// **'Có sự cố'**
  String get transactionHasIssue;

  /// No description provided for @transactionCancellationPending.
  ///
  /// In vi, this message translates to:
  /// **'Đang đề nghị hủy'**
  String get transactionCancellationPending;

  /// No description provided for @requestBorrowDaysRange.
  ///
  /// In vi, this message translates to:
  /// **'Số ngày mượn phải từ {value1} đến {value2}.'**
  String requestBorrowDaysRange(String value1, String value2);

  /// No description provided for @requestUnknownResult.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ máy chủ đã ghi nhận hay chưa. Hãy bấm gửi lại để đối soát.'**
  String get requestUnknownResult;

  /// No description provided for @requestSentMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi yêu cầu. Chờ chủ tài liệu duyệt.'**
  String get requestSentMessage;

  /// No description provided for @requestBackendRequired.
  ///
  /// In vi, this message translates to:
  /// **'Chức năng yêu cầu cần đăng nhập và kết nối Supabase.'**
  String get requestBackendRequired;

  /// No description provided for @requestSend.
  ///
  /// In vi, this message translates to:
  /// **'Gửi yêu cầu'**
  String get requestSend;

  /// No description provided for @requestListingLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được tin đăng. Vui lòng thử lại.'**
  String get requestListingLoadError;

  /// No description provided for @commonRetryAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get commonRetryAction;

  /// No description provided for @requestListingUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Tin đăng không còn được chia sẻ công khai.'**
  String get requestListingUnavailable;

  /// No description provided for @requestOwnMaterial.
  ///
  /// In vi, this message translates to:
  /// **'Đây là tài liệu của bạn, không thể gửi yêu cầu.'**
  String get requestOwnMaterial;

  /// No description provided for @requestReservedMaterial.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu đang được giữ chỗ cho một giao dịch khác.'**
  String get requestReservedMaterial;

  /// No description provided for @requestAlreadyPending.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã có một yêu cầu đang chờ cho tin đăng này.'**
  String get requestAlreadyPending;

  /// No description provided for @requestMaterialUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu hiện không thể nhận yêu cầu.'**
  String get requestMaterialUnavailable;

  /// No description provided for @requestOwnerValue.
  ///
  /// In vi, this message translates to:
  /// **'Chủ tài liệu: {value1}'**
  String requestOwnerValue(String value1);

  /// No description provided for @requestMeetingAreaValue.
  ///
  /// In vi, this message translates to:
  /// **'Khu vực gặp: {value1}'**
  String requestMeetingAreaValue(String value1);

  /// No description provided for @requestOfferValue.
  ///
  /// In vi, this message translates to:
  /// **'Hình thức: {value1}'**
  String requestOfferValue(String value1);

  /// No description provided for @requestPriceValue.
  ///
  /// In vi, this message translates to:
  /// **'Giá: {value1}'**
  String requestPriceValue(String value1);

  /// No description provided for @requestViewMine.
  ///
  /// In vi, this message translates to:
  /// **'Xem yêu cầu của tôi'**
  String get requestViewMine;

  /// No description provided for @requestBorrowDaysLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số ngày muốn mượn'**
  String get requestBorrowDaysLabel;

  /// No description provided for @requestBorrowDaysHint.
  ///
  /// In vi, this message translates to:
  /// **'Từ {value1} đến {value2} ngày. Chủ tài liệu duyệt đúng số ngày bạn đề xuất.'**
  String requestBorrowDaysHint(String value1, String value2);

  /// No description provided for @requestSendOffer.
  ///
  /// In vi, this message translates to:
  /// **'Gửi yêu cầu {value1}'**
  String requestSendOffer(String value1);

  /// No description provided for @requestBorrowApprovalHint.
  ///
  /// In vi, this message translates to:
  /// **'Khi được duyệt, giao dịch mượn được tạo và hai bên hẹn bàn giao.'**
  String get requestBorrowApprovalHint;

  /// No description provided for @requestSellApprovalHint.
  ///
  /// In vi, this message translates to:
  /// **'Gửi yêu cầu chưa phải thanh toán. Chỉ chuyển khoản sau khi người bán duyệt và giao dịch hiển thị bước thanh toán.'**
  String get requestSellApprovalHint;

  /// No description provided for @requestDonateApprovalHint.
  ///
  /// In vi, this message translates to:
  /// **'Khi được duyệt, chủ tài liệu sẽ bàn giao miễn phí cho bạn.'**
  String get requestDonateApprovalHint;

  /// No description provided for @workflowUnknownRetry.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ máy chủ đã ghi nhận hay chưa. Hãy thử lại cùng thao tác.'**
  String get workflowUnknownRetry;

  /// No description provided for @requestAcceptTitle.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt yêu cầu?'**
  String get requestAcceptTitle;

  /// No description provided for @requestAcceptHint.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt yêu cầu {value1} của {value2}{value3}. Các yêu cầu khác đang chờ cho tài liệu này sẽ tự động bị từ chối.'**
  String requestAcceptHint(String value1, String value2, String value3);

  /// No description provided for @requestForDays.
  ///
  /// In vi, this message translates to:
  /// **' trong {value1} ngày'**
  String requestForDays(String value1);

  /// No description provided for @requestApprove.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt'**
  String get requestApprove;

  /// No description provided for @requestAcceptedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đã duyệt. Giao dịch đã được tạo.'**
  String get requestAcceptedMessage;

  /// No description provided for @requestRejectedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đã từ chối yêu cầu.'**
  String get requestRejectedMessage;

  /// No description provided for @requestWithdrawTitle.
  ///
  /// In vi, this message translates to:
  /// **'Rút yêu cầu?'**
  String get requestWithdrawTitle;

  /// No description provided for @requestWithdrawHint.
  ///
  /// In vi, this message translates to:
  /// **'Chủ tài liệu sẽ không thể duyệt yêu cầu này nữa.'**
  String get requestWithdrawHint;

  /// No description provided for @requestWithdraw.
  ///
  /// In vi, this message translates to:
  /// **'Rút yêu cầu'**
  String get requestWithdraw;

  /// No description provided for @requestWithdrawnMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đã rút yêu cầu.'**
  String get requestWithdrawnMessage;

  /// No description provided for @requestCenterTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trung tâm yêu cầu'**
  String get requestCenterTitle;

  /// No description provided for @requestListLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được danh sách yêu cầu. Hãy kiểm tra đăng nhập, kết nối và thử lại.'**
  String get requestListLoadError;

  /// No description provided for @requestIncoming.
  ///
  /// In vi, this message translates to:
  /// **'Nhận được'**
  String get requestIncoming;

  /// No description provided for @requestIncomingCount.
  ///
  /// In vi, this message translates to:
  /// **'Nhận được ({value1})'**
  String requestIncomingCount(String value1);

  /// No description provided for @requestOutgoing.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi'**
  String get requestOutgoing;

  /// No description provided for @requestEmptyIncoming.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ai gửi yêu cầu cho tài liệu của bạn.'**
  String get requestEmptyIncoming;

  /// No description provided for @requestEmptyOutgoing.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa gửi yêu cầu nào. Hãy vào Khám phá để tìm tài liệu.'**
  String get requestEmptyOutgoing;

  /// No description provided for @requestDaysSuffix.
  ///
  /// In vi, this message translates to:
  /// **' · {value1} ngày'**
  String requestDaysSuffix(String value1);

  /// No description provided for @requestSenderValue.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi: {value1}'**
  String requestSenderValue(String value1);

  /// No description provided for @requestSentAt.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lúc {value1}'**
  String requestSentAt(String value1);

  /// No description provided for @requestViewTransaction.
  ///
  /// In vi, this message translates to:
  /// **'Xem trong Giao dịch'**
  String get requestViewTransaction;

  /// No description provided for @commonRejectAction.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối'**
  String get commonRejectAction;

  /// No description provided for @requestRejectionReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập lý do từ chối.'**
  String get requestRejectionReasonRequired;

  /// No description provided for @requestRejectTitle.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối yêu cầu'**
  String get requestRejectTitle;

  /// No description provided for @requestRejectionReasonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lý do (người gửi sẽ thấy)'**
  String get requestRejectionReasonLabel;

  /// No description provided for @listingPhotosSection.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh tài liệu'**
  String get listingPhotosSection;

  /// No description provided for @listingReservedHint.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu đã được giữ chỗ. Hiện chưa thể gửi yêu cầu mới.'**
  String get listingReservedHint;

  /// No description provided for @listingOwnerSection.
  ///
  /// In vi, this message translates to:
  /// **'Người đăng'**
  String get listingOwnerSection;

  /// No description provided for @commonMember.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên StudyShare'**
  String get commonMember;

  /// No description provided for @listingMaterialIntroduction.
  ///
  /// In vi, this message translates to:
  /// **'Giới thiệu tài liệu'**
  String get listingMaterialIntroduction;

  /// No description provided for @listingOwnerInformation.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin từ người đăng'**
  String get listingOwnerInformation;

  /// No description provided for @listingBorrowTerms.
  ///
  /// In vi, this message translates to:
  /// **'Điều kiện cho mượn'**
  String get listingBorrowTerms;

  /// No description provided for @listingBorrowTermsHint.
  ///
  /// In vi, this message translates to:
  /// **'Thời hạn mượn: {value1}–{value2} ngày.\nBạn đề xuất số ngày khi gửi yêu cầu; người đăng sẽ xem xét và chấp thuận.'**
  String listingBorrowTermsHint(String value1, String value2);

  /// No description provided for @listingMeetingAreaSection.
  ///
  /// In vi, this message translates to:
  /// **'Khu vực gặp dự kiến'**
  String get listingMeetingAreaSection;

  /// No description provided for @listingMeetingPointHint.
  ///
  /// In vi, this message translates to:
  /// **'Điểm hẹn cụ thể được thống nhất riêng khi tạo lượt bàn giao.'**
  String get listingMeetingPointHint;

  /// No description provided for @issueReportNoAccess.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy giao dịch hoặc bạn không có quyền báo sự cố.'**
  String get issueReportNoAccess;

  /// No description provided for @issueReportUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch này hiện không nhận báo sự cố.'**
  String get issueReportUnavailable;

  /// No description provided for @issueDescriptionRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng mô tả sự cố.'**
  String get issueDescriptionRequired;

  /// No description provided for @issueUnknownRetry.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ kết quả. Hãy bấm gửi lại để kiểm tra với máy chủ.'**
  String get issueUnknownRetry;

  /// No description provided for @issueTransactionScope.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố của giao dịch này'**
  String get issueTransactionScope;

  /// No description provided for @issueHandoverScope.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố của một lượt bàn giao trong giao dịch này'**
  String get issueHandoverScope;

  /// No description provided for @issueTypeField.
  ///
  /// In vi, this message translates to:
  /// **'Loại sự cố'**
  String get issueTypeField;

  /// No description provided for @issueDescriptionField.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả sự cố'**
  String get issueDescriptionField;

  /// No description provided for @issueReportDisclaimer.
  ///
  /// In vi, this message translates to:
  /// **'Báo sự cố không thay đổi người sở hữu, người đang giữ tài liệu, hạn trả hay thanh toán. Các bên sẽ cùng thống nhất phương án giải quyết.'**
  String get issueReportDisclaimer;

  /// No description provided for @issueEvidenceHint.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh bằng chứng (tùy chọn) sẽ được bổ sung cùng phần bàn giao. Ảnh luôn được lưu riêng tư, chỉ các bên liên quan mới xem được.'**
  String get issueEvidenceHint;

  /// No description provided for @issueSubmitReport.
  ///
  /// In vi, this message translates to:
  /// **'Gửi báo cáo'**
  String get issueSubmitReport;

  /// No description provided for @issueTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố'**
  String get issueTitle;

  /// No description provided for @issueEmptyOpen.
  ///
  /// In vi, this message translates to:
  /// **'Không có sự cố nào đang mở.\nBạn có thể báo sự cố từ màn hình chi tiết giao dịch.'**
  String get issueEmptyOpen;

  /// No description provided for @issueEmptyResolved.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có sự cố nào được giải quyết.'**
  String get issueEmptyResolved;

  /// No description provided for @issueNoAccess.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy sự cố hoặc bạn không có quyền xem.'**
  String get issueNoAccess;

  /// No description provided for @issueDetailsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết sự cố'**
  String get issueDetailsTitle;

  /// No description provided for @issueOpenedAt.
  ///
  /// In vi, this message translates to:
  /// **'{value1} · mở lúc {value2}'**
  String issueOpenedAt(String value1, String value2);

  /// No description provided for @issueResolvedAt.
  ///
  /// In vi, this message translates to:
  /// **'Giải quyết lúc {value1}'**
  String issueResolvedAt(String value1);

  /// No description provided for @issueViewTransaction.
  ///
  /// In vi, this message translates to:
  /// **'Xem giao dịch'**
  String get issueViewTransaction;

  /// No description provided for @issueResolutionRevision.
  ///
  /// In vi, this message translates to:
  /// **'Phương án giải quyết (bản {value1})'**
  String issueResolutionRevision(String value1);

  /// No description provided for @issueProposedAt.
  ///
  /// In vi, this message translates to:
  /// **'{value1} đề xuất lúc {value2}'**
  String issueProposedAt(String value1, String value2);

  /// No description provided for @issueConsentAt.
  ///
  /// In vi, this message translates to:
  /// **'{value1} đã xác nhận lúc {value2}'**
  String issueConsentAt(String value1, String value2);

  /// No description provided for @issueConsentPending.
  ///
  /// In vi, this message translates to:
  /// **'{value1} chưa xác nhận'**
  String issueConsentPending(String value1);

  /// No description provided for @issueHistory.
  ///
  /// In vi, this message translates to:
  /// **'Diễn biến'**
  String get issueHistory;

  /// No description provided for @issueProposalSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi phương án. Các bên cần xác nhận để giải quyết sự cố.'**
  String get issueProposalSent;

  /// No description provided for @issueConfirmResolutionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận phương án?'**
  String get issueConfirmResolutionTitle;

  /// No description provided for @issueResolutionVersion.
  ///
  /// In vi, this message translates to:
  /// **'Phương án (bản {value1}):'**
  String issueResolutionVersion(String value1);

  /// No description provided for @issueConfirmationDisclaimer.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố chỉ được đóng khi tất cả các bên cùng xác nhận. Việc xác nhận không thay đổi người sở hữu, người đang giữ tài liệu, hạn trả hay thanh toán.'**
  String get issueConfirmationDisclaimer;

  /// No description provided for @commonIAgree.
  ///
  /// In vi, this message translates to:
  /// **'Tôi đồng ý'**
  String get commonIAgree;

  /// No description provided for @issueConsentRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận xác nhận của bạn.'**
  String get issueConsentRecorded;

  /// No description provided for @issueConfirmResolution.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận phương án'**
  String get issueConfirmResolution;

  /// No description provided for @issueProposeResolution.
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất phương án'**
  String get issueProposeResolution;

  /// No description provided for @issueProposeAlternative.
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất phương án khác'**
  String get issueProposeAlternative;

  /// No description provided for @issueResolutionRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập phương án.'**
  String get issueResolutionRequired;

  /// No description provided for @issueProposeResolutionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất phương án giải quyết'**
  String get issueProposeResolutionTitle;

  /// No description provided for @issueReplaceResolutionHint.
  ///
  /// In vi, this message translates to:
  /// **'Phương án mới sẽ thay thế phương án cũ và các xác nhận trước đó phải làm lại. Bạn cũng cần tự xác nhận sau khi đề xuất.'**
  String get issueReplaceResolutionHint;

  /// No description provided for @issueResolutionField.
  ///
  /// In vi, this message translates to:
  /// **'Phương án'**
  String get issueResolutionField;

  /// No description provided for @issueSendProposal.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đề xuất'**
  String get issueSendProposal;

  /// No description provided for @issueNeedsResponse.
  ///
  /// In vi, this message translates to:
  /// **'Cần phản hồi'**
  String get issueNeedsResponse;

  /// No description provided for @meetingUnknownRetry.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ kết quả. Hãy thử lại với cùng điểm hẹn.'**
  String get meetingUnknownRetry;

  /// No description provided for @meetingAgreedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điểm hẹn đã thống nhất'**
  String get meetingAgreedTitle;

  /// No description provided for @meetingSharedPoint.
  ///
  /// In vi, this message translates to:
  /// **'Điểm gặp chung *'**
  String get meetingSharedPoint;

  /// No description provided for @meetingMaxLength.
  ///
  /// In vi, this message translates to:
  /// **'Tối đa 500 ký tự.'**
  String get meetingMaxLength;

  /// No description provided for @meetingNoteField.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú / thời gian đã hẹn (tùy chọn)'**
  String get meetingNoteField;

  /// No description provided for @commonCloseAction.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get commonCloseAction;

  /// No description provided for @meetingSaving.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu…'**
  String get meetingSaving;

  /// No description provided for @meetingSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu điểm hẹn'**
  String get meetingSave;

  /// No description provided for @handoverInformation.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin bàn giao'**
  String get handoverInformation;

  /// No description provided for @handoverSenderValue.
  ///
  /// In vi, this message translates to:
  /// **'Người giao: {value1}'**
  String handoverSenderValue(String value1);

  /// No description provided for @handoverReceiverValue.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận: {value1}'**
  String handoverReceiverValue(String value1);

  /// No description provided for @handoverReference.
  ///
  /// In vi, this message translates to:
  /// **'Mã bàn giao'**
  String get handoverReference;

  /// No description provided for @transactionReference.
  ///
  /// In vi, this message translates to:
  /// **'Mã giao dịch'**
  String get transactionReference;

  /// No description provided for @handoverCameraError.
  ///
  /// In vi, this message translates to:
  /// **'Không thể mở camera hoặc ảnh. Kiểm tra quyền truy cập và thử lại.'**
  String get handoverCameraError;

  /// No description provided for @handoverPhotoDraftSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu ảnh minh chứng {value1} vào bản nháp!'**
  String handoverPhotoDraftSaved(String value1);

  /// No description provided for @handoverEvidenceRequiredHint.
  ///
  /// In vi, this message translates to:
  /// **'Bất biến INV-04: Bắt buộc phải chụp ít nhất 1 ảnh minh chứng trước khi giao sách.'**
  String get handoverEvidenceRequiredHint;

  /// No description provided for @handoverDraftUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh nháp không còn hoặc phiên đăng nhập đã thay đổi.'**
  String get handoverDraftUnavailable;

  /// No description provided for @handoverUploadError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được ảnh. Giữ bản nháp để thử lại hoặc chụp lại ảnh bị mất.'**
  String get handoverUploadError;

  /// No description provided for @handoverEvidenceSubmitted.
  ///
  /// In vi, this message translates to:
  /// **'Đã nộp minh chứng bàn giao thành công! Chờ người nhận xác nhận.'**
  String get handoverEvidenceSubmitted;

  /// No description provided for @handoverPrepareTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chuẩn bị bàn giao'**
  String get handoverPrepareTitle;

  /// No description provided for @handoverNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy lượt bàn giao này.'**
  String get handoverNotFound;

  /// No description provided for @handoverQrMismatchHint.
  ///
  /// In vi, this message translates to:
  /// **'Mã QR từng bị quét sai (QR_MISMATCH). Vui lòng mở màn Quét mã để đối chiếu lại đúng mã QR trước khi nộp minh chứng.'**
  String get handoverQrMismatchHint;

  /// No description provided for @handoverAlreadySubmitted.
  ///
  /// In vi, this message translates to:
  /// **'Lượt bàn giao này đã nộp minh chứng và đang chờ người nhận xác nhận.'**
  String get handoverAlreadySubmitted;

  /// No description provided for @handoverPhotoStep.
  ///
  /// In vi, this message translates to:
  /// **'1. Ảnh minh chứng bàn giao *'**
  String get handoverPhotoStep;

  /// No description provided for @handoverPhotoMinimum.
  ///
  /// In vi, this message translates to:
  /// **'{value1} ảnh (Tối thiểu 1)'**
  String handoverPhotoMinimum(String value1);

  /// No description provided for @handoverDraftStatus.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái bản nháp: {value1}'**
  String handoverDraftStatus(String value1);

  /// No description provided for @handoverPhotoIndex.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh {value1}'**
  String handoverPhotoIndex(String value1);

  /// No description provided for @handoverTakeMorePhotos.
  ///
  /// In vi, this message translates to:
  /// **'Chụp thêm ảnh minh chứng'**
  String get handoverTakeMorePhotos;

  /// No description provided for @handoverChooseGallery.
  ///
  /// In vi, this message translates to:
  /// **'Chọn từ thư viện'**
  String get handoverChooseGallery;

  /// No description provided for @handoverQrStep.
  ///
  /// In vi, this message translates to:
  /// **'2. Đối chiếu mã QR tài liệu'**
  String get handoverQrStep;

  /// No description provided for @handoverScanPhysicalHint.
  ///
  /// In vi, this message translates to:
  /// **'Quét mã QR dán trên bản sách vật lý để đối chiếu chính xác tài liệu.'**
  String get handoverScanPhysicalHint;

  /// No description provided for @handoverQrVerified.
  ///
  /// In vi, this message translates to:
  /// **'Đã đối chiếu mã QR thành công'**
  String get handoverQrVerified;

  /// No description provided for @handoverQrUnverified.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đối chiếu mã QR'**
  String get handoverQrUnverified;

  /// No description provided for @handoverQrMatches.
  ///
  /// In vi, this message translates to:
  /// **'Mã khớp với giao dịch.'**
  String get handoverQrMatches;

  /// No description provided for @handoverOpenCameraHint.
  ///
  /// In vi, this message translates to:
  /// **'Bấm để mở máy ảnh quét QR.'**
  String get handoverOpenCameraHint;

  /// No description provided for @handoverScanAgain.
  ///
  /// In vi, this message translates to:
  /// **'Quét lại'**
  String get handoverScanAgain;

  /// No description provided for @handoverScan.
  ///
  /// In vi, this message translates to:
  /// **'Quét mã'**
  String get handoverScan;

  /// No description provided for @handoverUploading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải lên...'**
  String get handoverUploading;

  /// No description provided for @handoverSubmitEvidence.
  ///
  /// In vi, this message translates to:
  /// **'Nộp minh chứng & Chờ xác nhận'**
  String get handoverSubmitEvidence;

  /// No description provided for @handoverQrVerifiedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đã đối chiếu đúng QR tài liệu.'**
  String get handoverQrVerifiedMessage;

  /// No description provided for @handoverScanTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quét mã QR tài liệu'**
  String get handoverScanTitle;

  /// No description provided for @handoverFlashOn.
  ///
  /// In vi, this message translates to:
  /// **'Đã bật đèn Flash'**
  String get handoverFlashOn;

  /// No description provided for @handoverFlashOff.
  ///
  /// In vi, this message translates to:
  /// **'Đã tắt đèn Flash'**
  String get handoverFlashOff;

  /// No description provided for @handoverQrChecking.
  ///
  /// In vi, this message translates to:
  /// **'Đang đối chiếu mã...'**
  String get handoverQrChecking;

  /// No description provided for @handoverQrPositionHint.
  ///
  /// In vi, this message translates to:
  /// **'Đưa mã QR tài liệu\nvào giữa khung ngắm'**
  String get handoverQrPositionHint;

  /// No description provided for @handoverConfirmQrContinue.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận mã và Tiếp tục'**
  String get handoverConfirmQrContinue;

  /// No description provided for @handoverQrMismatchWarning.
  ///
  /// In vi, this message translates to:
  /// **'CẢNH BÁO: QR_MISMATCH'**
  String get handoverQrMismatchWarning;

  /// No description provided for @handoverQrNotVerified.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đối chiếu được'**
  String get handoverQrNotVerified;

  /// No description provided for @handoverQrWrongMaterial.
  ///
  /// In vi, this message translates to:
  /// **'Mã đã đọc không khớp tài liệu. Hãy quét lại đúng mã để tiếp tục.'**
  String get handoverQrWrongMaterial;

  /// No description provided for @handoverQrCannotSkip.
  ///
  /// In vi, this message translates to:
  /// **'Quy tắc bất biến: Không cho phép bỏ qua mã sai. Vui lòng kiểm tra lại đúng cuốn sách!'**
  String get handoverQrCannotSkip;

  /// No description provided for @handoverQrSimulation.
  ///
  /// In vi, this message translates to:
  /// **'Thử nghiệm quét mã (Mô phỏng camera):'**
  String get handoverQrSimulation;

  /// No description provided for @handoverQrCorrectDemo.
  ///
  /// In vi, this message translates to:
  /// **'Mã đúng: mat-borrow-01'**
  String get handoverQrCorrectDemo;

  /// No description provided for @handoverQrWrongDemo.
  ///
  /// In vi, this message translates to:
  /// **'Mã sai: mat-wrong-isbn'**
  String get handoverQrWrongDemo;

  /// No description provided for @handoverQrManualField.
  ///
  /// In vi, this message translates to:
  /// **'Nhập chuỗi mã QR thủ công'**
  String get handoverQrManualField;

  /// No description provided for @commonCheckAction.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra'**
  String get commonCheckAction;

  /// No description provided for @handoverQrDamagedAction.
  ///
  /// In vi, this message translates to:
  /// **'Mã QR bị mờ/rách không quét được?'**
  String get handoverQrDamagedAction;

  /// No description provided for @handoverQrManualReasonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lý do đối chiếu thủ công (Chỉ dùng khi mã hỏng):'**
  String get handoverQrManualReasonLabel;

  /// No description provided for @handoverQrManualReasonHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Mã QR trên bìa sau bị xước mờ không thể đọc camera.'**
  String get handoverQrManualReasonHint;

  /// No description provided for @handoverQrManualReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập lý do giải trình cụ thể.'**
  String get handoverQrManualReasonRequired;

  /// No description provided for @handoverQrConfirmManual.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận dùng đối chiếu thủ công'**
  String get handoverQrConfirmManual;

  /// No description provided for @handoverConfirmReceiptTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận nhận tài liệu'**
  String get handoverConfirmReceiptTitle;

  /// No description provided for @handoverConfirmReceiptHint.
  ///
  /// In vi, this message translates to:
  /// **'Bạn xác nhận đã gặp người giao, nhận đúng tài liệu và kiểm tra tình trạng sách?\n\nSau khi xác nhận, quyền giữ sách (holder) sẽ chính thức được chuyển sang bạn.'**
  String get handoverConfirmReceiptHint;

  /// No description provided for @commonCancelAction.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get commonCancelAction;

  /// No description provided for @handoverConfirmReceived.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đã nhận'**
  String get handoverConfirmReceived;

  /// No description provided for @handoverReceiptConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận nhận tài liệu thành công!'**
  String get handoverReceiptConfirmed;

  /// No description provided for @handoverRejectTitle.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối nhận tài liệu & Báo sự cố'**
  String get handoverRejectTitle;

  /// No description provided for @handoverRejectHint.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập rõ lý do từ chối (sai sách, sách hư hỏng, chưa gặp người giao...):'**
  String get handoverRejectHint;

  /// No description provided for @handoverRejectReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do từ chối *'**
  String get handoverRejectReason;

  /// No description provided for @handoverRejectReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập lý do từ chối cụ thể.'**
  String get handoverRejectReasonRequired;

  /// No description provided for @handoverConfirmRejection.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận từ chối'**
  String get handoverConfirmRejection;

  /// No description provided for @handoverRejectedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận từ chối nhận và tạo sự cố.'**
  String get handoverRejectedMessage;

  /// No description provided for @handoverSenderEvidence.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh minh chứng người giao'**
  String get handoverSenderEvidence;

  /// No description provided for @handoverEvidencePhotoCount.
  ///
  /// In vi, this message translates to:
  /// **'{value1} ảnh minh chứng'**
  String handoverEvidencePhotoCount(String value1);

  /// No description provided for @handoverNoPhotos.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ảnh'**
  String get handoverNoPhotos;

  /// No description provided for @handoverEvidenceStorageError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được ảnh minh chứng từ Storage. Vui lòng thử lại.'**
  String get handoverEvidenceStorageError;

  /// No description provided for @handoverEvidenceIndex.
  ///
  /// In vi, this message translates to:
  /// **'Minh chứng {value1}'**
  String handoverEvidenceIndex(String value1);

  /// No description provided for @handoverEvidenceLinkError.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải liên kết ảnh minh chứng. Vui lòng thử lại.'**
  String get handoverEvidenceLinkError;

  /// No description provided for @handoverEvidenceExpired.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được ảnh. Liên kết có thể đã hết hạn.'**
  String get handoverEvidenceExpired;

  /// No description provided for @handoverEvidenceFailedCount.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được {value1} ảnh minh chứng. Vui lòng thử lại.'**
  String handoverEvidenceFailedCount(String value1);

  /// No description provided for @handoverNoEvidenceWarning.
  ///
  /// In vi, this message translates to:
  /// **'Người giao chưa nộp ảnh minh chứng thực tế. Bạn không nên xác nhận nhận sách trước khi có ảnh.'**
  String get handoverNoEvidenceWarning;

  /// No description provided for @handoverConfirmMaterialReceived.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đã nhận tài liệu'**
  String get handoverConfirmMaterialReceived;

  /// No description provided for @handoverRejectAction.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối / Báo sự cố'**
  String get handoverRejectAction;

  /// No description provided for @handoverCompletedHint.
  ///
  /// In vi, this message translates to:
  /// **'Lượt bàn giao này đã hoàn tất thành công.'**
  String get handoverCompletedHint;

  /// No description provided for @exploreEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tin đăng công khai.'**
  String get exploreEmpty;

  /// No description provided for @exploreNoResults.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy tài liệu phù hợp.'**
  String get exploreNoResults;

  /// No description provided for @exploreHeading.
  ///
  /// In vi, this message translates to:
  /// **'Khám phá tài liệu'**
  String get exploreHeading;

  /// No description provided for @exploreDescription.
  ///
  /// In vi, this message translates to:
  /// **'Tìm sách, giáo trình và tài liệu đang được chia sẻ.'**
  String get exploreDescription;

  /// No description provided for @exploreMyRequests.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu của tôi'**
  String get exploreMyRequests;

  /// No description provided for @exploreSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm theo tên hoặc môn học'**
  String get exploreSearchHint;

  /// No description provided for @exploreClearSearch.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tìm kiếm'**
  String get exploreClearSearch;

  /// No description provided for @commonAllItems.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get commonAllItems;

  /// No description provided for @offerBorrow.
  ///
  /// In vi, this message translates to:
  /// **'Mượn'**
  String get offerBorrow;

  /// No description provided for @offerDonate.
  ///
  /// In vi, this message translates to:
  /// **'Tặng'**
  String get offerDonate;

  /// No description provided for @offerSell.
  ///
  /// In vi, this message translates to:
  /// **'Bán'**
  String get offerSell;

  /// No description provided for @exploreReserved.
  ///
  /// In vi, this message translates to:
  /// **'Đã giữ chỗ'**
  String get exploreReserved;

  /// No description provided for @exploreRequestAvailable.
  ///
  /// In vi, this message translates to:
  /// **'Có thể yêu cầu'**
  String get exploreRequestAvailable;

  /// No description provided for @exploreLending.
  ///
  /// In vi, this message translates to:
  /// **'Cho mượn'**
  String get exploreLending;

  /// No description provided for @exploreFreeDonation.
  ///
  /// In vi, this message translates to:
  /// **'Tặng miễn phí'**
  String get exploreFreeDonation;

  /// No description provided for @exploreResale.
  ///
  /// In vi, this message translates to:
  /// **'Bán lại'**
  String get exploreResale;

  /// No description provided for @explorePriceMissing.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giá'**
  String get explorePriceMissing;

  /// No description provided for @commonVndAmount.
  ///
  /// In vi, this message translates to:
  /// **'{value1} đ'**
  String commonVndAmount(String value1);

  /// No description provided for @deliveryTransactionLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được giao dịch. Hãy tải lại.'**
  String get deliveryTransactionLoadError;

  /// No description provided for @meetingInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Điểm hẹn không hợp lệ.'**
  String get meetingInvalid;

  /// No description provided for @deliveryUnknownRetry.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ kết quả. Bấm thử lại với cùng điểm hẹn.'**
  String get deliveryUnknownRetry;

  /// No description provided for @deliveryMeetingPrivacyHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập điểm hẹn đã thống nhất với bên nhận. Địa chỉ chỉ được chia sẻ cho các bên có quyền.'**
  String get deliveryMeetingPrivacyHint;

  /// No description provided for @deliveryCourierMethod.
  ///
  /// In vi, this message translates to:
  /// **'Giao hộ'**
  String get deliveryCourierMethod;

  /// No description provided for @deliveryDirectMethod.
  ///
  /// In vi, this message translates to:
  /// **'Giao trực tiếp'**
  String get deliveryDirectMethod;

  /// No description provided for @meetingPickupField.
  ///
  /// In vi, this message translates to:
  /// **'Điểm lấy tài liệu *'**
  String get meetingPickupField;

  /// No description provided for @meetingDropoffField.
  ///
  /// In vi, this message translates to:
  /// **'Điểm giao tài liệu *'**
  String get meetingDropoffField;

  /// No description provided for @deliveryTransactionLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải thông tin giao dịch…'**
  String get deliveryTransactionLoading;

  /// No description provided for @deliveryTransactionNoAccess.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch không tồn tại hoặc bạn không có quyền xem.'**
  String get deliveryTransactionNoAccess;

  /// No description provided for @deliveryRefreshTransaction.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại giao dịch'**
  String get deliveryRefreshTransaction;

  /// No description provided for @deliveryRetryPreservesInput.
  ///
  /// In vi, this message translates to:
  /// **'Khi chưa rõ kết quả, thử lại sẽ giữ nguyên điểm hẹn và mã lệnh.'**
  String get deliveryRetryPreservesInput;

  /// No description provided for @deliveryStartDirect.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu chuẩn bị bàn giao trực tiếp'**
  String get deliveryStartDirect;

  /// No description provided for @deliveryCreateTask.
  ///
  /// In vi, this message translates to:
  /// **'Tạo nhiệm vụ giao hộ'**
  String get deliveryCreateTask;

  /// No description provided for @deliveryApplicationSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi đơn ứng tuyển giao hộ thành công!'**
  String get deliveryApplicationSent;

  /// No description provided for @deliveryWithdrawTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận rút đơn giao hộ'**
  String get deliveryWithdrawTitle;

  /// No description provided for @deliveryWithdrawHint.
  ///
  /// In vi, this message translates to:
  /// **'Nếu bạn chưa nhận sách, đơn ứng tuyển sẽ rút (hoặc nhiệm vụ bị hủy nếu đã được phân công).'**
  String get deliveryWithdrawHint;

  /// No description provided for @deliveryConfirmWithdraw.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận rút'**
  String get deliveryConfirmWithdraw;

  /// No description provided for @deliveryApplicationWithdrawn.
  ///
  /// In vi, this message translates to:
  /// **'Đã rút đơn giao hộ thành công.'**
  String get deliveryApplicationWithdrawn;

  /// No description provided for @deliveryReportFailure.
  ///
  /// In vi, this message translates to:
  /// **'Báo giao thất bại'**
  String get deliveryReportFailure;

  /// No description provided for @deliveryFailureHint.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã nhận sách nhưng không thể giao được cho người nhận cuối? Hệ thống sẽ đánh dấu nhiệm vụ THẤT BẠI và mở lượt bàn giao trả lại cho người đã giao sách cho bạn.'**
  String get deliveryFailureHint;

  /// No description provided for @deliveryFailureReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do giao thất bại *'**
  String get deliveryFailureReason;

  /// No description provided for @deliveryFailureReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập lý do giao thất bại.'**
  String get deliveryFailureReasonRequired;

  /// No description provided for @deliveryConfirmFailure.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận thất bại'**
  String get deliveryConfirmFailure;

  /// No description provided for @deliveryFailureRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận giao thất bại. Vui lòng bàn giao trả lại sách cho người gửi.'**
  String get deliveryFailureRecorded;

  /// No description provided for @deliverySelectCourierTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận chọn người giao hộ'**
  String get deliverySelectCourierTitle;

  /// No description provided for @deliverySelectCourierHint.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có thể chọn đúng một sinh viên giao hộ. Các đơn ứng tuyển khác sẽ bị từ chối.'**
  String get deliverySelectCourierHint;

  /// No description provided for @commonAgreeAction.
  ///
  /// In vi, this message translates to:
  /// **'Đồng ý'**
  String get commonAgreeAction;

  /// No description provided for @deliveryCourierSelected.
  ///
  /// In vi, this message translates to:
  /// **'Đã chọn người giao hộ thành công!'**
  String get deliveryCourierSelected;

  /// No description provided for @deliveryRatingSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi đánh giá {value1} sao cho người giao hộ!'**
  String deliveryRatingSent(String value1);

  /// No description provided for @deliveryDetailsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết giao hộ'**
  String get deliveryDetailsTitle;

  /// No description provided for @deliveryTaskNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy nhiệm vụ giao hộ này.'**
  String get deliveryTaskNotFound;

  /// No description provided for @deliveryTaskStatus.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái nhiệm vụ'**
  String get deliveryTaskStatus;

  /// No description provided for @deliverySenderLabel.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi:'**
  String get deliverySenderLabel;

  /// No description provided for @deliveryReceiverLabel.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận:'**
  String get deliveryReceiverLabel;

  /// No description provided for @deliveryCourierLabel.
  ///
  /// In vi, this message translates to:
  /// **'Người giao hộ:'**
  String get deliveryCourierLabel;

  /// No description provided for @deliveryUnassigned.
  ///
  /// In vi, this message translates to:
  /// **'Chưa phân công'**
  String get deliveryUnassigned;

  /// No description provided for @deliveryMeetingRoute.
  ///
  /// In vi, this message translates to:
  /// **'Điểm hẹn và tuyến đường'**
  String get deliveryMeetingRoute;

  /// No description provided for @deliveryNoMeetingHint.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có điểm hẹn. Hãy trao đổi với các bên trước khi bàn giao.'**
  String get deliveryNoMeetingHint;

  /// No description provided for @deliveryMeetingRestricted.
  ///
  /// In vi, this message translates to:
  /// **'Bạn sẽ thấy điểm nhận và giao sau khi được chọn.'**
  String get deliveryMeetingRestricted;

  /// No description provided for @deliveryHandoverProgress.
  ///
  /// In vi, this message translates to:
  /// **'Tiến trình các chặng bàn giao'**
  String get deliveryHandoverProgress;

  /// No description provided for @deliveryPickupTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhận tài liệu từ người gửi'**
  String get deliveryPickupTitle;

  /// No description provided for @deliveryWaitingPickup.
  ///
  /// In vi, this message translates to:
  /// **'Chờ người giao hộ nhận tài liệu'**
  String get deliveryWaitingPickup;

  /// No description provided for @deliveryPickedUpHint.
  ///
  /// In vi, this message translates to:
  /// **'Người giao hộ đã nhận tài liệu'**
  String get deliveryPickedUpHint;

  /// No description provided for @deliveryLegStopped.
  ///
  /// In vi, this message translates to:
  /// **'Chặng giao đã dừng; xem lịch sử giao dịch'**
  String get deliveryLegStopped;

  /// No description provided for @deliveryDropoffTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giao tài liệu cho người nhận'**
  String get deliveryDropoffTitle;

  /// No description provided for @deliveryDelivered.
  ///
  /// In vi, this message translates to:
  /// **'Đã giao thành công'**
  String get deliveryDelivered;

  /// No description provided for @deliveryWaitingDropoff.
  ///
  /// In vi, this message translates to:
  /// **'Chờ giao cho người nhận cuối'**
  String get deliveryWaitingDropoff;

  /// No description provided for @deliveryReturnLeg.
  ///
  /// In vi, this message translates to:
  /// **'Chặng hoàn trả (Giao thất bại)'**
  String get deliveryReturnLeg;

  /// No description provided for @deliveryReturnLegHint.
  ///
  /// In vi, this message translates to:
  /// **'Người giao hộ cần trả lại tài liệu cho người gửi'**
  String get deliveryReturnLegHint;

  /// No description provided for @deliveryReturnBook.
  ///
  /// In vi, this message translates to:
  /// **'Trả sách'**
  String get deliveryReturnBook;

  /// No description provided for @deliveryReceiveBack.
  ///
  /// In vi, this message translates to:
  /// **'Nhận lại'**
  String get deliveryReceiveBack;

  /// No description provided for @deliveryNoApplicants.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có sinh viên nào ứng tuyển nhiệm vụ này.'**
  String get deliveryNoApplicants;

  /// No description provided for @deliveryApplicantsCount.
  ///
  /// In vi, this message translates to:
  /// **'Người đăng ký giao hộ ({value1})'**
  String deliveryApplicantsCount(String value1);

  /// No description provided for @deliveryYourApplication.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký giao hộ của bạn'**
  String get deliveryYourApplication;

  /// No description provided for @deliverySelectApplicant.
  ///
  /// In vi, this message translates to:
  /// **'Chọn người này'**
  String get deliverySelectApplicant;

  /// No description provided for @deliveryRateCourier.
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá người giao hộ'**
  String get deliveryRateCourier;

  /// No description provided for @deliveryAlreadyRated.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã gửi đánh giá cho người giao hộ này!'**
  String get deliveryAlreadyRated;

  /// No description provided for @deliverySubmitRating.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đánh giá'**
  String get deliverySubmitRating;

  /// No description provided for @deliveryApply.
  ///
  /// In vi, this message translates to:
  /// **'Ứng tuyển nhận nhiệm vụ giao hộ này'**
  String get deliveryApply;

  /// No description provided for @deliveryWithdrawApplication.
  ///
  /// In vi, this message translates to:
  /// **'Rút đơn giao hộ'**
  String get deliveryWithdrawApplication;

  /// No description provided for @deliveryReportFailureAction.
  ///
  /// In vi, this message translates to:
  /// **'Báo giao thất bại (Trả sách lại)'**
  String get deliveryReportFailureAction;

  /// No description provided for @handoverAction.
  ///
  /// In vi, this message translates to:
  /// **'Bàn giao'**
  String get handoverAction;

  /// No description provided for @handoverReceiveAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận nhận'**
  String get handoverReceiveAction;

  /// No description provided for @deliveryTasksTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ giao hộ'**
  String get deliveryTasksTitle;

  /// No description provided for @commonLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải dữ liệu. Vui lòng thử lại.'**
  String get commonLoadFailed;

  /// No description provided for @deliveryEmptyAvailable.
  ///
  /// In vi, this message translates to:
  /// **'Hiện chưa có nhiệm vụ giao hộ nào đang mở.'**
  String get deliveryEmptyAvailable;

  /// No description provided for @deliveryLookingForCourier.
  ///
  /// In vi, this message translates to:
  /// **'Đang tìm người giao hộ'**
  String get deliveryLookingForCourier;

  /// No description provided for @deliveryEmptyApplications.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa nộp đơn ứng tuyển nhiệm vụ nào.'**
  String get deliveryEmptyApplications;

  /// No description provided for @deliveryEmptyActive.
  ///
  /// In vi, this message translates to:
  /// **'Không có nhiệm vụ giao hộ nào đang thực hiện.'**
  String get deliveryEmptyActive;

  /// No description provided for @deliveryEmptyHistory.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lịch sử nhiệm vụ giao hộ.'**
  String get deliveryEmptyHistory;

  /// No description provided for @deliveryMaterialTask.
  ///
  /// In vi, this message translates to:
  /// **'Giao hộ tài liệu'**
  String get deliveryMaterialTask;

  /// No description provided for @deliveryTrackPickupDropoff.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi nhận và giao tài liệu'**
  String get deliveryTrackPickupDropoff;

  /// No description provided for @deliveryNoCourier.
  ///
  /// In vi, this message translates to:
  /// **'Người giao hộ: Chưa có'**
  String get deliveryNoCourier;

  /// No description provided for @deliveryCourierValue.
  ///
  /// In vi, this message translates to:
  /// **'Người giao hộ: {value1}'**
  String deliveryCourierValue(String value1);

  /// No description provided for @deliveryAssignedFallback.
  ///
  /// In vi, this message translates to:
  /// **'Đã phân công'**
  String get deliveryAssignedFallback;

  /// No description provided for @deliveryViewDetails.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết & chặng giao →'**
  String get deliveryViewDetails;

  /// No description provided for @borrowBackendRequired.
  ///
  /// In vi, this message translates to:
  /// **'Chức năng mượn/trả cần đăng nhập và kết nối Supabase.'**
  String get borrowBackendRequired;

  /// No description provided for @borrowReturnTitle.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu trả tài liệu?'**
  String get borrowReturnTitle;

  /// No description provided for @borrowReturnHint.
  ///
  /// In vi, this message translates to:
  /// **'Chủ tài liệu sẽ được thông báo. Bạn vẫn là người giữ sách cho đến khi bàn giao trả được xác nhận.'**
  String get borrowReturnHint;

  /// No description provided for @borrowRequestReturn.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu trả'**
  String get borrowRequestReturn;

  /// No description provided for @borrowReturnRequested.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi yêu cầu trả. Hãy hẹn bàn giao trả với chủ tài liệu.'**
  String get borrowReturnRequested;

  /// No description provided for @borrowRequestReturnAction.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu trả tài liệu'**
  String get borrowRequestReturnAction;

  /// No description provided for @commonParticipantYou.
  ///
  /// In vi, this message translates to:
  /// **'{value1} (Bạn)'**
  String commonParticipantYou(String value1);

  /// No description provided for @supportInformation.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin hỗ trợ'**
  String get supportInformation;

  /// No description provided for @supportCopyReference.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép mã tham chiếu'**
  String get supportCopyReference;

  /// No description provided for @supportReferenceCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép mã tham chiếu.'**
  String get supportReferenceCopied;

  /// No description provided for @commonEmptyData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu.'**
  String get commonEmptyData;

  /// No description provided for @commonLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được dữ liệu. Vui lòng thử lại.'**
  String get commonLoadError;

  /// No description provided for @commonLoadingData.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải dữ liệu...'**
  String get commonLoadingData;

  /// No description provided for @meetingUseLocationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dùng vị trí này làm điểm hẹn?'**
  String get meetingUseLocationTitle;

  /// No description provided for @meetingCoordinatesHint.
  ///
  /// In vi, this message translates to:
  /// **'Tọa độ {value1}, {value2}.\nHãy nhập thêm địa chỉ hoặc mốc dễ tìm.'**
  String meetingCoordinatesHint(String value1, String value2);

  /// No description provided for @meetingSkip.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua'**
  String get meetingSkip;

  /// No description provided for @meetingUseLocation.
  ///
  /// In vi, this message translates to:
  /// **'Dùng vị trí này'**
  String get meetingUseLocation;

  /// No description provided for @meetingLocationError.
  ///
  /// In vi, this message translates to:
  /// **'Không lấy được vị trí. Bạn vẫn có thể nhập địa chỉ.'**
  String get meetingLocationError;

  /// No description provided for @meetingAddressHint.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ và mốc dễ nhận biết'**
  String get meetingAddressHint;

  /// No description provided for @meetingPointRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập điểm hẹn.'**
  String get meetingPointRequired;

  /// No description provided for @meetingLocating.
  ///
  /// In vi, this message translates to:
  /// **'Đang lấy vị trí…'**
  String get meetingLocating;

  /// No description provided for @meetingUseMyLocation.
  ///
  /// In vi, this message translates to:
  /// **'Dùng vị trí của tôi'**
  String get meetingUseMyLocation;

  /// No description provided for @meetingRemoveCoordinates.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ tọa độ'**
  String get meetingRemoveCoordinates;

  /// No description provided for @meetingHandoverTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điểm hẹn bàn giao'**
  String get meetingHandoverTitle;

  /// No description provided for @meetingNotSet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thiết lập điểm hẹn'**
  String get meetingNotSet;

  /// No description provided for @meetingMapError.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được bản đồ. Bạn có thể sao chép địa chỉ.'**
  String get meetingMapError;

  /// No description provided for @meetingSharedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Điểm gặp'**
  String get meetingSharedLabel;

  /// No description provided for @meetingPickupLabel.
  ///
  /// In vi, this message translates to:
  /// **'Điểm lấy'**
  String get meetingPickupLabel;

  /// No description provided for @meetingDropoffLabel.
  ///
  /// In vi, this message translates to:
  /// **'Điểm giao'**
  String get meetingDropoffLabel;

  /// No description provided for @meetingCopyAddress.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép địa chỉ'**
  String get meetingCopyAddress;

  /// No description provided for @meetingDirections.
  ///
  /// In vi, this message translates to:
  /// **'Mở chỉ đường'**
  String get meetingDirections;

  /// No description provided for @meetingNoteValue.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú: {value1}'**
  String meetingNoteValue(String value1);

  /// No description provided for @meetingSetup.
  ///
  /// In vi, this message translates to:
  /// **'Thiết lập điểm hẹn'**
  String get meetingSetup;

  /// No description provided for @meetingEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa điểm hẹn'**
  String get meetingEdit;

  /// No description provided for @deliveryStatusOpen.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở tìm người giao'**
  String get deliveryStatusOpen;

  /// No description provided for @deliveryStatusAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Đã chọn người giao'**
  String get deliveryStatusAssigned;

  /// No description provided for @deliveryStatusPickedUp.
  ///
  /// In vi, this message translates to:
  /// **'Đã lấy tài liệu'**
  String get deliveryStatusPickedUp;

  /// No description provided for @deliveryStatusWaitingConfirmation.
  ///
  /// In vi, this message translates to:
  /// **'Chờ người nhận xác nhận'**
  String get deliveryStatusWaitingConfirmation;

  /// No description provided for @deliveryStatusCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Giao thành công'**
  String get deliveryStatusCompleted;

  /// No description provided for @deliveryStatusFailed.
  ///
  /// In vi, this message translates to:
  /// **'Giao thất bại'**
  String get deliveryStatusFailed;

  /// No description provided for @deliveryStatusCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy nhiệm vụ'**
  String get deliveryStatusCancelled;

  /// No description provided for @deliveryApplicationPending.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ người gửi duyệt'**
  String get deliveryApplicationPending;

  /// No description provided for @deliveryApplicationAccepted.
  ///
  /// In vi, this message translates to:
  /// **'Đã được chọn giao hộ'**
  String get deliveryApplicationAccepted;

  /// No description provided for @deliveryApplicationRejected.
  ///
  /// In vi, this message translates to:
  /// **'Chưa được chọn'**
  String get deliveryApplicationRejected;

  /// No description provided for @deliveryApplicationWithdrawnStatus.
  ///
  /// In vi, this message translates to:
  /// **'Đã rút đơn'**
  String get deliveryApplicationWithdrawnStatus;

  /// No description provided for @deliveryTabAvailable.
  ///
  /// In vi, this message translates to:
  /// **'Có thể nhận'**
  String get deliveryTabAvailable;

  /// No description provided for @deliveryTabApplied.
  ///
  /// In vi, this message translates to:
  /// **'Đã ứng tuyển'**
  String get deliveryTabApplied;

  /// No description provided for @deliveryTabActive.
  ///
  /// In vi, this message translates to:
  /// **'Đang giao'**
  String get deliveryTabActive;

  /// No description provided for @deliveryTabHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử'**
  String get deliveryTabHistory;

  /// No description provided for @handoverStatusPending.
  ///
  /// In vi, this message translates to:
  /// **'Chờ nộp minh chứng'**
  String get handoverStatusPending;

  /// No description provided for @handoverStatusAwaitingReceipt.
  ///
  /// In vi, this message translates to:
  /// **'Chờ bên nhận xác nhận'**
  String get handoverStatusAwaitingReceipt;

  /// No description provided for @handoverStatusConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận nhận sách'**
  String get handoverStatusConfirmed;

  /// No description provided for @handoverStatusDisputed.
  ///
  /// In vi, this message translates to:
  /// **'Đã từ chối / Khiếu nại'**
  String get handoverStatusDisputed;

  /// No description provided for @issueTypeWrongMaterial.
  ///
  /// In vi, this message translates to:
  /// **'Sai tài liệu'**
  String get issueTypeWrongMaterial;

  /// No description provided for @issueTypeWrongCondition.
  ///
  /// In vi, this message translates to:
  /// **'Sai tình trạng / hư hỏng'**
  String get issueTypeWrongCondition;

  /// No description provided for @issueTypeNotReceived.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nhận được tài liệu'**
  String get issueTypeNotReceived;

  /// No description provided for @issueTypeUncooperative.
  ///
  /// In vi, this message translates to:
  /// **'Bên còn lại không hợp tác'**
  String get issueTypeUncooperative;

  /// No description provided for @issueTypeOther.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get issueTypeOther;

  /// No description provided for @issueStatusOpen.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở'**
  String get issueStatusOpen;

  /// No description provided for @issueStatusResolved.
  ///
  /// In vi, this message translates to:
  /// **'Đã giải quyết'**
  String get issueStatusResolved;

  /// No description provided for @issueYouReported.
  ///
  /// In vi, this message translates to:
  /// **'Bạn là người báo'**
  String get issueYouReported;

  /// No description provided for @issueReportedBy.
  ///
  /// In vi, this message translates to:
  /// **'{value1} báo sự cố'**
  String issueReportedBy(String value1);

  /// No description provided for @issueProgressResolved.
  ///
  /// In vi, this message translates to:
  /// **'Các bên đã thống nhất phương án giải quyết.'**
  String get issueProgressResolved;

  /// No description provided for @issueProgressNoProposal.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có phương án giải quyết. Hãy đề xuất để các bên xác nhận.'**
  String get issueProgressNoProposal;

  /// No description provided for @issueProgressNeedsResponse.
  ///
  /// In vi, this message translates to:
  /// **'Phương án đang chờ bạn xác nhận.'**
  String get issueProgressNeedsResponse;

  /// No description provided for @issueProgressConsents.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận {value1}/{value2} bên. Chờ bên còn lại.'**
  String issueProgressConsents(String value1, String value2);

  /// No description provided for @requestStatusPending.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ duyệt'**
  String get requestStatusPending;

  /// No description provided for @requestStatusAccepted.
  ///
  /// In vi, this message translates to:
  /// **'Đã được duyệt'**
  String get requestStatusAccepted;

  /// No description provided for @requestStatusRejected.
  ///
  /// In vi, this message translates to:
  /// **'Bị từ chối'**
  String get requestStatusRejected;

  /// No description provided for @requestStatusCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã rút'**
  String get requestStatusCancelled;

  /// No description provided for @requestOfferDonation.
  ///
  /// In vi, this message translates to:
  /// **'Nhận tặng'**
  String get requestOfferDonation;

  /// No description provided for @requestMaterialReservedOrClosed.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu hiện không thể nhận yêu cầu (đã được giữ chỗ hoặc ngừng chia sẻ).'**
  String get requestMaterialReservedOrClosed;

  /// No description provided for @requestNoLongerPending.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu không còn ở trạng thái chờ. Danh sách đã được tải lại.'**
  String get requestNoLongerPending;

  /// No description provided for @requestActiveTransactionExists.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu đã có một giao dịch đang hoạt động.'**
  String get requestActiveTransactionExists;

  /// No description provided for @transactionStatusAwaitingPayment.
  ///
  /// In vi, this message translates to:
  /// **'Chờ xác nhận tiền'**
  String get transactionStatusAwaitingPayment;

  /// No description provided for @transactionStatusAwaitingHandover.
  ///
  /// In vi, this message translates to:
  /// **'Chờ bàn giao'**
  String get transactionStatusAwaitingHandover;

  /// No description provided for @transactionStatusHandover.
  ///
  /// In vi, this message translates to:
  /// **'Đang bàn giao'**
  String get transactionStatusHandover;

  /// No description provided for @transactionStatusBorrowing.
  ///
  /// In vi, this message translates to:
  /// **'Đang mượn'**
  String get transactionStatusBorrowing;

  /// No description provided for @transactionStatusReturnPending.
  ///
  /// In vi, this message translates to:
  /// **'Chờ trả'**
  String get transactionStatusReturnPending;

  /// No description provided for @transactionStatusReturning.
  ///
  /// In vi, this message translates to:
  /// **'Đang trả'**
  String get transactionStatusReturning;

  /// No description provided for @transactionStatusCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất'**
  String get transactionStatusCompleted;

  /// No description provided for @transactionStatusCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy'**
  String get transactionStatusCancelled;

  /// No description provided for @transactionCancellationSentStatus.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã đề nghị hủy. Đang chờ bên còn lại phản hồi.'**
  String get transactionCancellationSentStatus;

  /// No description provided for @transactionCancellationReceivedStatus.
  ///
  /// In vi, this message translates to:
  /// **'Bên còn lại đề nghị hủy giao dịch. Bạn có thể đồng ý hoặc không đồng ý.'**
  String get transactionCancellationReceivedStatus;

  /// No description provided for @transactionRefundConfirmedStatus.
  ///
  /// In vi, this message translates to:
  /// **'Người mua đã xác nhận nhận lại đủ tiền.'**
  String get transactionRefundConfirmedStatus;

  /// No description provided for @transactionRefundReportedStatus.
  ///
  /// In vi, this message translates to:
  /// **'Người bán báo đã hoàn tiền – chờ người mua xác nhận đã nhận.'**
  String get transactionRefundReportedStatus;

  /// No description provided for @transactionRefundRequiredStatus.
  ///
  /// In vi, this message translates to:
  /// **'Người bán cần hoàn tiền ngoài ứng dụng trước khi hủy.'**
  String get transactionRefundRequiredStatus;

  /// No description provided for @transactionWaitingSellerVerify.
  ///
  /// In vi, this message translates to:
  /// **'Người mua đã báo chuyển khoản. Bạn hãy tự kiểm tra tài khoản rồi xác nhận đã nhận tiền.'**
  String get transactionWaitingSellerVerify;

  /// No description provided for @transactionWaitingBuyerTransfer.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ người mua chuyển khoản.'**
  String get transactionWaitingBuyerTransfer;

  /// No description provided for @transactionWaitingSellerConfirmation.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã báo chuyển khoản. Đang chờ người bán xác nhận đã nhận tiền.'**
  String get transactionWaitingSellerConfirmation;

  /// No description provided for @transactionTransferInstruction.
  ///
  /// In vi, this message translates to:
  /// **'Hãy chuyển khoản theo thông tin của người bán rồi báo đã chuyển.'**
  String get transactionTransferInstruction;

  /// No description provided for @transactionOwnerStartHandover.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần bắt đầu bàn giao tài liệu.'**
  String get transactionOwnerStartHandover;

  /// No description provided for @transactionWaitingOwnerHandover.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ người đăng bàn giao tài liệu.'**
  String get transactionWaitingOwnerHandover;

  /// No description provided for @transactionWaitingHandoverLegs.
  ///
  /// In vi, this message translates to:
  /// **'Đang bàn giao – chờ người nhận xác nhận từng chặng.'**
  String get transactionWaitingHandoverLegs;

  /// No description provided for @transactionOwnerBorrowingHint.
  ///
  /// In vi, this message translates to:
  /// **'Người mượn đang giữ tài liệu – hạn trả {value1}.'**
  String transactionOwnerBorrowingHint(String value1);

  /// No description provided for @transactionReceiverBorrowingHint.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang mượn – hạn trả {value1}.'**
  String transactionReceiverBorrowingHint(String value1);

  /// No description provided for @transactionOwnerReturnPendingHint.
  ///
  /// In vi, this message translates to:
  /// **'Người mượn đã báo trả – chờ bàn giao trả.'**
  String get transactionOwnerReturnPendingHint;

  /// No description provided for @transactionReceiverReturnPendingHint.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã báo trả – hãy bắt đầu bàn giao trả.'**
  String get transactionReceiverReturnPendingHint;

  /// No description provided for @transactionOwnerReturningHint.
  ///
  /// In vi, this message translates to:
  /// **'Đang trả – bạn xác nhận khi nhận lại đúng tài liệu.'**
  String get transactionOwnerReturningHint;

  /// No description provided for @transactionReceiverReturningHint.
  ///
  /// In vi, this message translates to:
  /// **'Đang trả – chờ chủ tài liệu xác nhận nhận lại.'**
  String get transactionReceiverReturningHint;

  /// No description provided for @transactionCompletedHint.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch đã hoàn tất.'**
  String get transactionCompletedHint;

  /// No description provided for @transactionCancelledHint.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch đã hủy.'**
  String get transactionCancelledHint;

  /// No description provided for @transactionTabActive.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý'**
  String get transactionTabActive;

  /// No description provided for @transactionTabCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã kết thúc'**
  String get transactionTabCompleted;

  /// No description provided for @workflowAuthRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng đăng nhập lại để tiếp tục.'**
  String get workflowAuthRequired;

  /// No description provided for @workflowForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền thực hiện thao tác này.'**
  String get workflowForbidden;

  /// No description provided for @workflowInvalidInput.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin chưa hợp lệ. Vui lòng kiểm tra lại.'**
  String get workflowInvalidInput;

  /// No description provided for @workflowConflict.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu hoặc phương án đã thay đổi. Hãy tải lại và kiểm tra trước khi tiếp tục.'**
  String get workflowConflict;

  /// No description provided for @workflowInvalidHandover.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không phải bên giao hoặc nhận của lượt bàn giao này.'**
  String get workflowInvalidHandover;

  /// No description provided for @workflowQrMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Mã QR không khớp tài liệu. Hãy quét đúng mã để tiếp tục.'**
  String get workflowQrMismatch;

  /// No description provided for @workflowEvidenceRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần ít nhất một ảnh minh chứng trước khi tiếp tục.'**
  String get workflowEvidenceRequired;

  /// No description provided for @workflowEvidenceUploadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được ảnh minh chứng. Hãy giữ bản nháp và thử lại.'**
  String get workflowEvidenceUploadFailed;

  /// No description provided for @workflowReceiverRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần người nhận xác nhận đã nhận tài liệu.'**
  String get workflowReceiverRequired;

  /// No description provided for @workflowPaymentRequired.
  ///
  /// In vi, this message translates to:
  /// **'Người bán chưa xác nhận đã nhận đủ tiền.'**
  String get workflowPaymentRequired;

  /// No description provided for @workflowIssueBlocking.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch còn sự cố đang mở. Hãy giải quyết trước khi tiếp tục.'**
  String get workflowIssueBlocking;

  /// No description provided for @workflowCancellationObligations.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể hủy vì còn nghĩa vụ bàn giao, trả sách hoặc hoàn tiền.'**
  String get workflowCancellationObligations;

  /// No description provided for @workflowNetworkError.
  ///
  /// In vi, this message translates to:
  /// **'Không thể kết nối. Kiểm tra mạng và thử lại.'**
  String get workflowNetworkError;

  /// No description provided for @workflowBackendUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chức năng tạm thời chưa sẵn sàng. Vui lòng thử lại sau.'**
  String get workflowBackendUnavailable;

  /// No description provided for @workflowUnexpectedError.
  ///
  /// In vi, this message translates to:
  /// **'Không thể hoàn tất thao tác. Vui lòng thử lại sau.'**
  String get workflowUnexpectedError;

  /// No description provided for @workflowUnknownResult.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ máy chủ đã ghi nhận hay chưa. Hãy thử lại cùng thao tác để đối soát, không gửi yêu cầu mới.'**
  String get workflowUnknownResult;

  /// No description provided for @workflowEventRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận sự kiện giao dịch.'**
  String get workflowEventRecorded;

  /// No description provided for @workflowTransactionCreated.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch được tạo sau khi yêu cầu được duyệt.'**
  String get workflowTransactionCreated;

  /// No description provided for @workflowHandoverCreated.
  ///
  /// In vi, this message translates to:
  /// **'Đã mở lượt bàn giao.'**
  String get workflowHandoverCreated;

  /// No description provided for @workflowDeliveryCreated.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo nhiệm vụ giao hộ.'**
  String get workflowDeliveryCreated;

  /// No description provided for @workflowDeliveryPickup.
  ///
  /// In vi, this message translates to:
  /// **'Người giao hộ đã nhận tài liệu.'**
  String get workflowDeliveryPickup;

  /// No description provided for @workflowQrVerified.
  ///
  /// In vi, this message translates to:
  /// **'Đã đối chiếu mã QR tài liệu.'**
  String get workflowQrVerified;

  /// No description provided for @handoverDraftLocal.
  ///
  /// In vi, this message translates to:
  /// **'Bản nháp trên thiết bị'**
  String get handoverDraftLocal;

  /// No description provided for @handoverDraftQueued.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ tải lên'**
  String get handoverDraftQueued;

  /// No description provided for @handoverDraftFailed.
  ///
  /// In vi, this message translates to:
  /// **'Tải lên thất bại'**
  String get handoverDraftFailed;

  /// No description provided for @handoverDraftSynced.
  ///
  /// In vi, this message translates to:
  /// **'Đã đồng bộ minh chứng'**
  String get handoverDraftSynced;

  /// No description provided for @meetingLocationDisabled.
  ///
  /// In vi, this message translates to:
  /// **'Định vị đang tắt. Bạn vẫn có thể nhập địa chỉ.'**
  String get meetingLocationDisabled;

  /// No description provided for @meetingLocationDenied.
  ///
  /// In vi, this message translates to:
  /// **'Chưa được cấp quyền vị trí. Hãy nhập địa chỉ thủ công.'**
  String get meetingLocationDenied;

  /// No description provided for @screenMaterialQr.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết tài liệu và QR'**
  String get screenMaterialQr;

  /// No description provided for @screenListingEditor.
  ///
  /// In vi, this message translates to:
  /// **'Tạo/sửa tin đăng'**
  String get screenListingEditor;

  /// No description provided for @screenMaterialEditor.
  ///
  /// In vi, this message translates to:
  /// **'Tạo/sửa tài liệu'**
  String get screenMaterialEditor;

  /// No description provided for @screenReceiverAck.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận nhận / từ chối'**
  String get screenReceiverAck;

  /// No description provided for @offerBuy.
  ///
  /// In vi, this message translates to:
  /// **'Mua'**
  String get offerBuy;

  /// No description provided for @handoverQrMismatchDetail.
  ///
  /// In vi, this message translates to:
  /// **'Mã QR không khớp với tài liệu hoặc chặng bàn giao này. Vui lòng kiểm tra lại tài liệu vật lý.'**
  String get handoverQrMismatchDetail;

  /// No description provided for @handoverCameraFlashUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị không hỗ trợ bật đèn Flash lúc này.'**
  String get handoverCameraFlashUnavailable;

  /// No description provided for @handoverCameraSwitchFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể chuyển đổi camera trên thiết bị này.'**
  String get handoverCameraSwitchFailed;

  /// No description provided for @handoverCameraOpenFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được camera. Hãy kiểm tra quyền Camera trong cài đặt hoặc nhập mã thủ công.'**
  String get handoverCameraOpenFailed;

  /// No description provided for @handoverCameraPermissionDenied.
  ///
  /// In vi, this message translates to:
  /// **'Chưa được cấp quyền Camera. Hãy cấp quyền Camera trong cài đặt hoặc nhập mã thủ công bên dưới.'**
  String get handoverCameraPermissionDenied;

  /// No description provided for @handoverCameraUnsupported.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị/trình duyệt không hỗ trợ quét QR bằng camera. Bạn có thể nhập mã thủ công bên dưới.'**
  String get handoverCameraUnsupported;

  /// No description provided for @handoverCameraStartFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không khởi động được camera. Vui lòng thử lại hoặc nhập mã thủ công bên dưới.'**
  String get handoverCameraStartFailed;

  /// No description provided for @handoverCameraRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử mở lại camera'**
  String get handoverCameraRetry;

  /// No description provided for @handoverCameraFlash.
  ///
  /// In vi, this message translates to:
  /// **'Đèn Flash'**
  String get handoverCameraFlash;

  /// No description provided for @handoverCameraFlashOff.
  ///
  /// In vi, this message translates to:
  /// **'Tắt đèn Flash'**
  String get handoverCameraFlashOff;

  /// No description provided for @handoverCameraFlashOn.
  ///
  /// In vi, this message translates to:
  /// **'Bật đèn Flash'**
  String get handoverCameraFlashOn;

  /// No description provided for @handoverCameraSwitch.
  ///
  /// In vi, this message translates to:
  /// **'Đổi camera'**
  String get handoverCameraSwitch;

  /// No description provided for @handoverCameraStarting.
  ///
  /// In vi, this message translates to:
  /// **'Đang khởi động camera...'**
  String get handoverCameraStarting;

  /// No description provided for @handoverCameraMatched.
  ///
  /// In vi, this message translates to:
  /// **'Đã khớp mã QR'**
  String get handoverCameraMatched;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
