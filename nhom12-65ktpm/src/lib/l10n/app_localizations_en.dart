// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get authChangePasswordTitle => 'Change password';

  @override
  String get authCurrentPassword => 'Current password';

  @override
  String get authNewPassword => 'New password';

  @override
  String get authRepeatNewPassword => 'Confirm new password';

  @override
  String get authChangePasswordHint =>
      'You will need to sign in again after changing your password. Other devices must sign in again when their sessions expire.';

  @override
  String get authCurrentPasswordWrong =>
      'The current password is incorrect. Please enter it again.';

  @override
  String get authPasswordDifferent =>
      'Choose a password different from your current password.';

  @override
  String get authPasswordChangeUnknown =>
      'The password change result is unknown. End the session and sign in again; use password recovery if needed.';

  @override
  String get authPasswordChangeSignOutPending =>
      'Your password has changed. Ending all sessions has not been confirmed; please retry signing out.';

  @override
  String get authFinishSignOut => 'End session and sign in again';

  @override
  String get authPasswordProviderOnly =>
      'This account uses a sign-in provider. Manage its password with that provider; setting an initial StudyShare password requires a separate verification flow.';

  @override
  String get authPasswordRecoveryLink => 'Forgot your current password?';

  @override
  String get authPasswordChangeSessionExpired =>
      'The account session has changed or expired. Please sign in again.';

  @override
  String get authReauthenticationRequired =>
      'Additional verification is required. Sign out and sign in again before changing your password.';

  @override
  String get listingTitle => 'Publish';

  @override
  String get listingCreate => 'New listing';

  @override
  String get listingCreateFormTitle => 'Create listing';

  @override
  String get listingEditDraftTitle => 'Edit draft';

  @override
  String get listingDetailsTitle => 'Listing details';

  @override
  String get listingPickerTitle => 'Choose material';

  @override
  String get listingPickerHint =>
      'Choose material to create or continue a listing.';

  @override
  String get listingMaterialSearch => 'Search materials';

  @override
  String get listingFilterTitle => 'Filter by status';

  @override
  String listingFilterLabel(String status) {
    return 'Status: $status ▾';
  }

  @override
  String get listingLocalSection => 'Drafts on this device';

  @override
  String get listingNoResults => 'No matching results.';

  @override
  String get listingNoMaterials =>
      'You have no materials. Add one to start a listing.';

  @override
  String get listingClearFilters => 'Clear filters and search';

  @override
  String get listingClearSearch => 'Clear search';

  @override
  String get listingContinueDraft => 'Continue draft';

  @override
  String get listingManagePublished => 'Manage published listing';

  @override
  String get listingManageHidden => 'Manage hidden listing';

  @override
  String get listingMaterialUnavailable =>
      'Material is held or has an ongoing transaction; open it for details.';

  @override
  String get listingBackendUnavailable =>
      'Publishing is temporarily unavailable. Please try again later.';

  @override
  String get listingUnexpectedError =>
      'Could not load or save the listing. Please try again later.';

  @override
  String get listingSaveBeforeShow =>
      'Save your changes to the server before showing the listing again.';

  @override
  String get listingFormTitle => 'Manage listing';

  @override
  String get listingChoose => 'Choose a material';

  @override
  String get listingMine => 'My listings';

  @override
  String get listingEmpty => 'No listings in this section.';

  @override
  String get listingAddMaterial => 'Add material';

  @override
  String get listingOffer => 'Offer type';

  @override
  String get listingBorrow => 'Lend';

  @override
  String get listingDonate => 'Donate';

  @override
  String get listingSell => 'Sell';

  @override
  String get listingPrice => 'Price (VND)';

  @override
  String get listingDescription => 'Listing description';

  @override
  String get listingArea => 'General meeting area (optional)';

  @override
  String get listingSave => 'Save draft';

  @override
  String get listingLocal => 'Save on device';

  @override
  String get listingPublish => 'Publish listing';

  @override
  String get listingHide => 'Hide';

  @override
  String get listingShow => 'Show again';

  @override
  String get listingDraft => 'Draft';

  @override
  String get listingPublished => 'Published';

  @override
  String get listingHidden => 'Hidden';

  @override
  String get listingArchived => 'Archived';

  @override
  String get listingAll => 'All';

  @override
  String get listingNoImages =>
      'Save at least one material image before publishing.';

  @override
  String get listingLocked =>
      'Editing is blocked: published listing, pending requests or unavailable material.';

  @override
  String get listingUnknown =>
      'Result unknown. Check the previous command before starting another.';

  @override
  String get listingCheck => 'Check result / retry';

  @override
  String get listingSaved => 'Saved on server.';

  @override
  String get listingLocalSaved => 'Saved on device; not published.';

  @override
  String get listingLeave => 'Keep a device draft before leaving?';

  @override
  String get listingDiscard => 'Discard changes';

  @override
  String get listingStay => 'Keep editing';

  @override
  String get listingNotFound =>
      'Listing is unavailable or you do not have access.';

  @override
  String get listingHideConfirm =>
      'The listing leaves Explore. Existing requests and transactions remain.';

  @override
  String get listingReserved => 'Reserved';

  @override
  String get listingManage => 'Manage listing';

  @override
  String get listingRequest => 'Send request';

  @override
  String get listingOwnRequest => 'View request';

  @override
  String listingBorrowPolicy(int minDays, int maxDays) {
    return 'Borrow for $minDays–$maxDays days. The borrower proposes the duration; the owner accepts those exact days or declines.';
  }

  @override
  String get listingRestore =>
      'Restore the device draft? Permissions and revisions must still be checked.';

  @override
  String get listingMaterialChanged =>
      'Data changed. Reload and review before submitting.';

  @override
  String get listingDemo => 'Read-only demo; connect Supabase to publish.';

  @override
  String get listingInvalid =>
      'Check offer, price, text length and saved images.';

  @override
  String get listingOfferRequired => 'Choose an offer type.';

  @override
  String get listingInvalidPrice =>
      'The price must be a positive whole amount in VND within the supported range.';

  @override
  String get listingUnexpectedPrice =>
      'Borrow and donation listings cannot have a price.';

  @override
  String get listingInvalidDescription =>
      'The description must not exceed 2,000 characters or contain control characters.';

  @override
  String get listingInvalidMeetingArea =>
      'The meeting area must not exceed 200 characters or contain control characters.';

  @override
  String get listingLockedByTransaction =>
      'This listing has an ongoing transaction. Follow its progress in Transactions.';

  @override
  String get listingLockedByRequests =>
      'This listing has pending requests. Resolve them before editing its content.';

  @override
  String get listingLockedByPublication =>
      'This listing is published. Hide it before editing.';

  @override
  String get listingEditingUnavailable =>
      'This listing cannot be edited right now. Reload to check the material\'s status.';

  @override
  String get listingDraftOptions => 'Draft options';

  @override
  String get listingMaterialSection => 'Listing material';

  @override
  String get listingUnsavedChanges => 'Unsaved changes';

  @override
  String get listingDeviceOnly => 'Saved on this device · Not synced';

  @override
  String get listingContentSynced => 'Content saved on the server';

  @override
  String get listingNotPublishedYet => 'New listing · Not published';

  @override
  String get listingPriceHint => 'Enter a whole amount, for example: 50000';

  @override
  String get listingDescriptionHint =>
      'Information for people who want to borrow, buy or receive this material.';

  @override
  String get listingAreaHint =>
      'Enter only a general area. Agree on the exact meeting point during handover.';

  @override
  String get listingInformationSection => 'Listing information';

  @override
  String get listingOfferNotSelected => 'No offer type selected';

  @override
  String listingAreaPreview(String area) {
    return 'General meeting area: $area';
  }

  @override
  String get listingEditMaterial => 'Edit material details';

  @override
  String get listingMore => 'Load more';

  @override
  String get listingSearch => 'Search material title';

  @override
  String get listingRetry => 'Reload';

  @override
  String get listingOwner => 'Posted by';

  @override
  String get navHome => 'Home';

  @override
  String get navExplore => 'Explore';

  @override
  String get navPublish => 'Post';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get navProfile => 'Profile';

  @override
  String get welcomeMessage =>
      'Welcome to StudyShare. Business features will be implemented in subsequent pull requests.';

  @override
  String get placeholderMessage =>
      'Foundation placeholder; no Supabase connection or transaction actions yet.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get themeLabel => 'Display mode';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get paletteLabel => 'Color palette';

  @override
  String get languageLabel => 'Language';

  @override
  String get gridLabel => 'Grid paper background';

  @override
  String get leavesLabel => 'Falling leaves';

  @override
  String get leavesHint => 'Home only; hidden when reduced motion is enabled.';

  @override
  String get sessionOnlyNotice =>
      'Prototype: choices are stored in memory only. Local persistence will be added in a later task.';

  @override
  String get authWelcome => 'Welcome back';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authDisplayName => 'Display name';

  @override
  String get authConfirmPassword => 'Confirm password';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authSignUp => 'Create account';

  @override
  String get authForgot => 'Forgot password?';

  @override
  String get authResetTitle => 'Recover password';

  @override
  String get authSendReset => 'Send recovery email';

  @override
  String get authUpdateTitle => 'Set a new password';

  @override
  String get authUpdatePassword => 'Save new password';

  @override
  String get authBackToLogin => 'Back to sign in';

  @override
  String get authCheckEmail => 'Check your email';

  @override
  String get authCheckEmailHint =>
      'Open the verification link in your email to finish registration, then sign in.';

  @override
  String get authResend => 'Resend verification email';

  @override
  String get authCooldown => 'Please wait one minute before sending again.';

  @override
  String get authResetSent =>
      'If the email is eligible, recovery instructions have been sent. Please check your inbox.';

  @override
  String get authConfirmationSent =>
      'If verification is required, a verification email has been sent.';

  @override
  String get authPasswordUpdated => 'Password updated. Please sign in again.';

  @override
  String get authInvalidEmail => 'Enter a valid email address.';

  @override
  String get authRequiredPassword => 'Enter your password.';

  @override
  String get authWeakPassword =>
      'The password does not meet the server\'s security policy.';

  @override
  String get authPasswordMismatch => 'The passwords do not match.';

  @override
  String get authInvalidName =>
      'Display name must contain 1 to 100 characters.';

  @override
  String get authInvalidCredentials => 'Invalid email or password.';

  @override
  String get authEmailUnconfirmed => 'Verify your email before signing in.';

  @override
  String get authRateLimit => 'Too many attempts. Please try again later.';

  @override
  String get authNetworkError =>
      'Unable to connect. Check your network and try again.';

  @override
  String get authGenericError =>
      'Unable to complete this action. Please try again.';

  @override
  String get authRecoveryExpired =>
      'The recovery link is no longer valid. Request a new email.';

  @override
  String get authNotConfigured =>
      'Sign in is not available yet. You can explore the demo.';

  @override
  String get authInitializationError =>
      'Unable to initialize sign in. Please reopen the app.';

  @override
  String get authDemo => 'Explore demo';

  @override
  String get authDemoNotice => 'Demo: simulated data; no Supabase sign-in.';

  @override
  String get authExitDemo => 'Exit demo';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authSplash => 'Starting StudyShare…';

  @override
  String get authRetry => 'Retry';

  @override
  String get profileTitle => 'My profile';

  @override
  String get profileEdit => 'Edit display name';

  @override
  String get profileSave => 'Save changes';

  @override
  String get profileSaved => 'Profile saved.';

  @override
  String get profileLoadError =>
      'Unable to load your profile. Please try again.';

  @override
  String get profileMyMaterials => 'My materials';

  @override
  String get profileMyTransactions => 'My transactions';

  @override
  String get profileMyDeliveries => 'Deliveries';

  @override
  String get profileMyIssues => 'Issues';

  @override
  String get profileLogout => 'Sign out';

  @override
  String get profileLogoutConfirm => 'Sign out of this device?';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get preferencesSavedNotice =>
      'Appearance choices are saved on this device.';

  @override
  String get preferencesSaveError =>
      'Unable to save this choice. Please try again.';

  @override
  String get authLoginNeeded => 'Sign in to view your profile.';

  @override
  String get brandTagline => 'A community for sharing study materials';

  @override
  String get brandHeading => 'Share a book.\nStart a new chapter.';

  @override
  String get brandDescription =>
      'Connect with students, share your books and keep learning together.';

  @override
  String get brandBooks => 'Find the materials you need';

  @override
  String get brandExchange => 'Buy, give and borrow books';

  @override
  String get brandCommunity => 'Connect with fellow students';

  @override
  String get authSignInSubtitle => 'Sign in to continue your sharing journey.';

  @override
  String get authSignUpSubtitle =>
      'One account. More opportunities to learn together.';

  @override
  String get authResetSubtitle =>
      'Enter your account email to receive recovery instructions.';

  @override
  String get authNewPasswordSubtitle =>
      'Choose a new password to protect your account.';

  @override
  String get authCreateConfirm => 'Confirm account creation';

  @override
  String authCreateConfirmBody(String name, String email) {
    return 'Create an account as “$name” with email $email?';
  }

  @override
  String get authPasswordConfirm => 'Confirm password change';

  @override
  String get authPasswordConfirmBody =>
      'You will need to sign in again with your new password after saving.';

  @override
  String get authCreated => 'Account created successfully.';

  @override
  String get authSignedIn => 'Signed in successfully.';

  @override
  String authPasswordHint(int count) {
    return 'At least $count characters';
  }

  @override
  String get authPasswordUppercase => 'Uppercase letter (A–Z)';

  @override
  String get authPasswordLowercase => 'Lowercase letter (a–z)';

  @override
  String get authPasswordDigit => 'Digit (0–9)';

  @override
  String get authPasswordSymbol => 'Special character (for example !@#)';

  @override
  String authPasswordNeeds(String requirements) {
    return 'Password still needs: $requirements.';
  }

  @override
  String get commonBack => 'Back';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonDiscardTitle => 'Discard unsaved changes?';

  @override
  String get commonDiscardBody => 'Your changes will not be saved.';

  @override
  String get commonDiscard => 'Discard changes';

  @override
  String get profileSubtitle => 'Manage your details and sharing activity.';

  @override
  String get profileActivity => 'My activity';

  @override
  String get profileAccount => 'Account';

  @override
  String get profileEditHint =>
      'This name is visible to the people you exchange with.';

  @override
  String get profileEmailHint => 'Sign-in email';

  @override
  String profileNameConfirm(String name) {
    return 'Change your display name to “$name”?';
  }

  @override
  String get settingsSubtitle => 'Make your study space feel like your own.';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsAppearanceHint =>
      'Choose a display mode and your favorite color.';

  @override
  String get settingsEffects => 'Effects';

  @override
  String get gridHint => 'Show subtle grid lines on Home.';

  @override
  String get settingsDraftHint =>
      'Changes apply only after you choose Save changes.';

  @override
  String get preferencesSaved => 'Settings saved.';

  @override
  String get preferencesSaving => 'Saving…';

  @override
  String get preferencesAutoSaveHint =>
      'Changes apply instantly and save on this device.';

  @override
  String get preferencesSaveRestored =>
      'Unable to save your choice. Your last saved settings have been restored.';

  @override
  String get authJoinPrompt => 'New to StudyShare?';

  @override
  String get authOAuthDivider => 'Or continue with';

  @override
  String get authContinueGoogle => 'Google';

  @override
  String get authContinueGithub => 'GitHub';

  @override
  String get authSocialDeveloping => 'This feature is under development.';

  @override
  String get authPasswordsMatch => 'Passwords match';

  @override
  String get authSocialUnavailable =>
      'This sign-in method is currently unavailable. Please try again later.';

  @override
  String get authContinueSharing => 'Continue your sharing journey.';

  @override
  String get settingsConfirm => 'Apply your new settings?';

  @override
  String get settingsConfirmBody =>
      'Save the selected appearance, language and effects on this device.';

  @override
  String get paletteGreen => 'Green';

  @override
  String get paletteBlue => 'Blue';

  @override
  String get palettePurple => 'Purple';

  @override
  String get paletteOrange => 'Orange';

  @override
  String get profileMaterialsHint => 'The books and materials you manage';

  @override
  String get profileTransactionsHint => 'Track purchases, gifts and loans';

  @override
  String get profileDeliveriesHint => 'Your material deliveries';

  @override
  String get profileIssuesHint => 'Keep track of reported problems';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsUnread => 'Unread';

  @override
  String get notificationsRead => 'Read';

  @override
  String notificationsUnreadCount(int count) {
    return 'Unread ($count)';
  }

  @override
  String notificationsUnreadTooltip(int count) {
    return 'Notifications ($count unread)';
  }

  @override
  String get notificationsMarkAllRead => 'Mark all as read';

  @override
  String get notificationsLoadMore => 'Load more notifications';

  @override
  String notificationsOlderUnread(int count) {
    return 'Older unread notifications outside this page: $count.';
  }

  @override
  String get notificationsEmpty =>
      'No notifications yet.\nUpdates about transactions, payments and issues will appear here.';

  @override
  String get notificationsNoTarget =>
      'This notification has no content to open.';

  @override
  String notificationsMarkedRead(int count) {
    return 'Notifications marked as read: $count.';
  }

  @override
  String get notificationsNothingToMark =>
      'No additional notifications need to be marked as read.';

  @override
  String notificationsNewUnreadRemaining(int count) {
    return 'New unread notifications remaining: $count.';
  }

  @override
  String get notificationsLoadMoreError =>
      'Could not load more notifications. Check your connection and try again.';

  @override
  String get notificationLoadError =>
      'Could not load notifications. Check your connection and try again.';

  @override
  String get notificationNetworkError =>
      'Could not load data. Check your connection and try again.';

  @override
  String get notificationAccessError =>
      'Your session has changed or you do not have access to this notification.';

  @override
  String get notificationInvalidAction =>
      'This notification action is invalid. Reload and try again.';

  @override
  String get notificationChangedError =>
      'The notification has changed. Reload before trying again.';

  @override
  String get notificationUnknownResult =>
      'The result is unknown. Retry the same action to check whether it was recorded.';

  @override
  String get notificationBackendUnavailable =>
      'Notifications are temporarily unavailable. Please try again later.';

  @override
  String get notificationRequestCreatedTitle => 'New request';

  @override
  String get notificationRequestCreatedBody =>
      'There is a new request for your material.';

  @override
  String get notificationRequestAcceptedTitle => 'Request accepted';

  @override
  String get notificationRequestAcceptedBody =>
      'Your request has been accepted.';

  @override
  String get notificationRequestRejectedTitle => 'Request declined';

  @override
  String get notificationRequestRejectedBody =>
      'Your request has been declined.';

  @override
  String get notificationRequestCancelledTitle => 'Request withdrawn';

  @override
  String get notificationRequestCancelledBody =>
      'The requester has withdrawn the request.';

  @override
  String get notificationDeliveryApplicationCreatedTitle =>
      'New courier application';

  @override
  String get notificationDeliveryApplicationCreatedBody =>
      'Someone has applied to deliver the material.';

  @override
  String get notificationDeliveryApplicationRejectedTitle =>
      'Courier application declined';

  @override
  String get notificationDeliveryApplicationRejectedBody =>
      'Your courier application was not selected.';

  @override
  String get notificationDeliveryApplicationWithdrawnTitle =>
      'Courier application withdrawn';

  @override
  String get notificationDeliveryApplicationWithdrawnBody =>
      'An applicant has withdrawn their courier application.';

  @override
  String get notificationDeliveryAssignedTitle => 'Courier assigned';

  @override
  String get notificationDeliveryAssignedBody =>
      'The delivery task has been assigned to a courier.';

  @override
  String get notificationDeliveryFailedTitle => 'Delivery reported as failed';

  @override
  String get notificationDeliveryFailedBody =>
      'The delivery was reported as failed. Check the next steps.';

  @override
  String get notificationDeliveryCancelledTitle => 'Delivery task cancelled';

  @override
  String get notificationDeliveryCancelledBody =>
      'The delivery task has been cancelled.';

  @override
  String get notificationDeliveryCompletedTitle => 'Delivery task completed';

  @override
  String get notificationDeliveryCompletedBody =>
      'The delivery task has been completed.';

  @override
  String get notificationHandoverConfirmedTitle => 'Handover confirmed';

  @override
  String get notificationHandoverConfirmedBody =>
      'The recipient has confirmed receiving the material.';

  @override
  String get notificationHandoverDisputedTitle =>
      'Handover confirmation declined';

  @override
  String get notificationHandoverDisputedBody =>
      'The recipient declined to confirm the handover. Review the issue.';

  @override
  String get notificationHandoverEvidenceTitle => 'New handover evidence';

  @override
  String get notificationHandoverEvidenceBody =>
      'The sender has submitted photos. Review them and confirm receipt of the material.';

  @override
  String get notificationBorrowStartedTitle => 'Borrowing period started';

  @override
  String get notificationBorrowStartedBody =>
      'The borrowing period has started.';

  @override
  String get notificationReturnRequestedTitle => 'Material return requested';

  @override
  String get notificationReturnRequestedBody =>
      'The borrower has requested to return the material.';

  @override
  String get notificationPaymentReportedTitle => 'Buyer reported a transfer';

  @override
  String get notificationPaymentReportedBody =>
      'The buyer reported a transfer. The seller needs to verify it outside the app.';

  @override
  String get notificationPaymentConfirmedTitle =>
      'Seller confirmed payment received';

  @override
  String get notificationPaymentConfirmedBody =>
      'The seller has confirmed receiving the payment.';

  @override
  String get notificationRefundReportedTitle => 'Seller reported a refund';

  @override
  String get notificationRefundReportedBody =>
      'The seller reported a refund. The buyer needs to verify it outside the app.';

  @override
  String get notificationRefundConfirmedTitle => 'Refund receipt confirmed';

  @override
  String get notificationRefundConfirmedBody =>
      'The buyer has confirmed receiving the refund.';

  @override
  String get notificationCancellationProposedTitle =>
      'Transaction cancellation requested';

  @override
  String get notificationCancellationProposedBody =>
      'A transaction cancellation request needs your response.';

  @override
  String get notificationCancellationWithdrawnTitle =>
      'Cancellation request withdrawn';

  @override
  String get notificationCancellationWithdrawnBody =>
      'The transaction cancellation request has been withdrawn.';

  @override
  String get notificationCancellationDeclinedTitle =>
      'Cancellation request declined';

  @override
  String get notificationCancellationDeclinedBody =>
      'The transaction cancellation request has been declined.';

  @override
  String get notificationTransactionCancelledTitle => 'Transaction cancelled';

  @override
  String get notificationTransactionCancelledBody =>
      'The transaction has been cancelled.';

  @override
  String get notificationTransactionCompletedTitle => 'Transaction completed';

  @override
  String get notificationTransactionCompletedBody =>
      'The transaction has been completed.';

  @override
  String get notificationIssueOpenedTitle => 'New issue reported';

  @override
  String get notificationIssueOpenedBody => 'A new issue needs your attention.';

  @override
  String get notificationResolutionProposedTitle => 'Issue resolution proposed';

  @override
  String get notificationResolutionProposedBody =>
      'An issue resolution proposal needs your review.';

  @override
  String get notificationResolutionConfirmedTitle =>
      'Resolution proposal confirmed';

  @override
  String get notificationResolutionConfirmedBody =>
      'A participant has confirmed the issue resolution proposal.';

  @override
  String get notificationIssueResolvedTitle => 'Issue resolved';

  @override
  String get notificationIssueResolvedBody =>
      'The issue has been resolved with the participants\' confirmation.';

  @override
  String get profileNotifications => 'Notifications';

  @override
  String get profileNotificationsHint =>
      'Updates on transactions, payments and issues';

  @override
  String get matTitle => 'My materials';

  @override
  String get matSubtitle => 'Every book has a story to share.';

  @override
  String get matAdd => 'Add material';

  @override
  String get matEdit => 'Edit';

  @override
  String get matDetails => 'Material details';

  @override
  String get matSearch => 'Search title or ISBN';

  @override
  String get matAll => 'All';

  @override
  String get matReady => 'Ready to list';

  @override
  String get matActive => 'In a transaction';

  @override
  String get matEmpty => 'Start with a book';

  @override
  String get matEmptyBody => 'Add a book you own and get ready to share it.';

  @override
  String get matNoResults => 'No matching materials.';

  @override
  String get matTryAgain => 'Try again';

  @override
  String get matLoadMore => 'Load more';

  @override
  String get matNotFound =>
      'This material is unavailable or you do not have access.';

  @override
  String get matNoImage => 'No photos yet';

  @override
  String get matNoImageHint =>
      'Add at least one photo before publishing a listing.';

  @override
  String get matHeldByYou => 'In your possession';

  @override
  String get matHeldOther => 'Held by another person';

  @override
  String get matReserved => 'Reserved';

  @override
  String get matUnlisted => 'Not listed';

  @override
  String get matPublished => 'Published';

  @override
  String get matDraftListing => 'Draft listing';

  @override
  String get matHiddenListing => 'Hidden listing';

  @override
  String get matReadyLabel => 'Ready to share';

  @override
  String get matLockedTransaction =>
      'An active transaction prevents editing this material and its photos.';

  @override
  String get matLockedListing =>
      'Hide the published listing before editing this material.';

  @override
  String get matLockedRequest =>
      'Resolve pending requests before editing this material.';

  @override
  String get matLockedHolder =>
      'Editing is available once the owner holds the material.';

  @override
  String get matSave => 'Save material';

  @override
  String get matSaveChanges => 'Save changes';

  @override
  String get matSaved => 'Material saved.';

  @override
  String get matConfirmCreate => 'Confirm new material';

  @override
  String get matConfirmEdit => 'Confirm changes';

  @override
  String get matConfirmBody =>
      'The following details and photo order will be saved:';

  @override
  String get matName => 'Title';

  @override
  String get matSubject => 'Subject / category';

  @override
  String get matCondition => 'Condition';

  @override
  String get matDescription => 'Description';

  @override
  String get matIsbn => 'ISBN (optional)';

  @override
  String get matRequired200 => 'Enter 1–200 valid characters.';

  @override
  String get matRequired100 => 'Enter 1–100 valid characters.';

  @override
  String get matDescriptionLimit => 'Use up to 2,000 valid characters.';

  @override
  String get matInvalidIsbn => 'Enter a valid ISBN-10 or ISBN-13.';

  @override
  String get matImages => 'Material photos';

  @override
  String get matImagesHint => 'Up to 5 photos • JPEG, PNG, WebP • 5 MiB each';

  @override
  String get matAddImage => 'Add photo';

  @override
  String get matCamera => 'Take photo';

  @override
  String get matGallery => 'Choose from library';

  @override
  String get matCover => 'Cover';

  @override
  String get matMakeCover => 'Set as cover';

  @override
  String get matRemoveImage => 'Remove photo';

  @override
  String get matRemoveImageBody =>
      'This photo will be removed from the material when you save.';

  @override
  String get matImageInvalid =>
      'Invalid photo. Choose a JPEG, PNG or WebP up to 5 MiB.';

  @override
  String get matImageFailed =>
      'Photo upload failed. Your changes are kept; please retry.';

  @override
  String get matUploadProgress => 'Uploading photos';

  @override
  String get matSaveProgress => 'Saving material…';

  @override
  String get matConflict =>
      'This material changed. Reload before saving; your edits are kept.';

  @override
  String get matForbidden => 'You do not have permission for this action.';

  @override
  String get matNetwork =>
      'Connection failed. Check your network or save a draft.';

  @override
  String get matUnknown =>
      'The save result is unknown. Retry to check the same operation without creating a duplicate.';

  @override
  String get matRefresh => 'Reload data';

  @override
  String get matLeaveTitle => 'Unsaved changes';

  @override
  String get matLeaveBody => 'Keep a draft on this device to continue later.';

  @override
  String get matKeepEditing => 'Keep editing';

  @override
  String get matSaveDraft => 'Save device draft';

  @override
  String get matDiscard => 'Discard changes';

  @override
  String get matDraftSaved => 'Draft saved on this device.';

  @override
  String get matDraftFound => 'An unfinished draft is available';

  @override
  String get matResumeDraft => 'Resume draft';

  @override
  String get matNewInstead => 'Start over';

  @override
  String get matDraftError =>
      'Could not save the draft. Keep this screen open and try again.';

  @override
  String get matCopyId => 'Copy material ID';

  @override
  String get matIdCopied => 'Material ID copied.';

  @override
  String get matOwner => 'Owner';

  @override
  String get matHolder => 'Current holder';

  @override
  String get matYou => 'You';

  @override
  String get matDemo => 'Demo data • not saved to Supabase';

  @override
  String get matDetailsHint => 'One physical book, saved in your collection.';

  @override
  String get matReloadUrls => 'Reload photos';

  @override
  String get matTip =>
      'Show the cover and any marked pages so others can see the book\'s condition.';

  @override
  String get matNewTitle => 'Add a book.\nOpen a new chapter.';

  @override
  String get matFormHint =>
      'Save a physical book you own. You can publish a listing later.';

  @override
  String get matPhotoPermission =>
      'Could not open the camera or library. Check permissions and try again.';

  @override
  String get matSnapshotChanged =>
      'The latest version is loaded. You can edit this version.';

  @override
  String get matCached => 'Showing a device copy. Connect to refresh and edit.';

  @override
  String homeHello(String name) {
    return 'Hello, $name!';
  }

  @override
  String get homeFallbackName => 'there';

  @override
  String get homeIntro =>
      'Manage your materials and continue where you left off.';

  @override
  String get homeAddMaterial => 'Add material';

  @override
  String get homeMyMaterials => 'My materials';

  @override
  String get homeManageListings => 'Manage listings';

  @override
  String get homeOverviewTitle => 'Your overview';

  @override
  String get homeOwnedCount => 'Materials owned';

  @override
  String get homePublishedCount => 'Published listings';

  @override
  String get homeDraftCount => 'Server drafts';

  @override
  String get homeActiveCount => 'Active transactions';

  @override
  String get homeContinueDraft => 'Continue listing drafts';

  @override
  String get homeNoDrafts =>
      'No server drafts. Device drafts are available in Publish.';

  @override
  String get homeRecentTitle => 'Recently shared materials';

  @override
  String get homeNoListings =>
      'No published listings yet. Add a material to create your first listing.';

  @override
  String get homeRetry => 'Retry';

  @override
  String get qrTitle => 'Material QR';

  @override
  String get qrShow => 'Show material QR';

  @override
  String get qrRetry => 'Reload QR';

  @override
  String get qrEnlarge => 'Enlarge QR';

  @override
  String get qrNotice =>
      'Identifies this physical copy and stays unchanged when relisted. Scanning does not confirm delivery or receipt.';

  @override
  String get qrDemoNotice => 'Demo QR. Not valid for real handovers.';

  @override
  String get qrOffline =>
      'Connect to verify current access. QR payloads are not stored for offline use.';

  @override
  String get qrUnavailable =>
      'This material QR is unavailable. Refresh material details or sign in again.';

  @override
  String get qrBackendUnavailable =>
      'QR is temporarily unavailable. Please try again later.';

  @override
  String get qrUnknown =>
      'The issuing result is unknown. Retry checks the same request and preserves the QR.';

  @override
  String get qrFailed => 'Could not load the QR. Please retry.';

  @override
  String get demoScreenCatalog => '26-screen catalog (demo)';

  @override
  String get demoPlaceholder =>
      'This is a sample screen for checking navigation. Business features have not been implemented.';

  @override
  String demoRecordId(String value1) {
    return 'Test ID: $value1';
  }

  @override
  String get demoData => 'Mock data (demo)';

  @override
  String get demoDataDisclaimer =>
      'MOCK DATA ONLY: simulated account A. This is not Supabase data; no real transactions are performed.';

  @override
  String get demoPublicListings => 'Public listings';

  @override
  String get demoReserved => 'Reserved – requests unavailable';

  @override
  String get demoViewDetails => 'View details';

  @override
  String get demoAccountMaterials => 'Account A\'s materials (demo)';

  @override
  String get demoAccountTransactions =>
      'Transactions involving account A (demo)';

  @override
  String demoTransaction(String value1) {
    return 'Transaction $value1';
  }

  @override
  String commonStatusValue(String value1) {
    return 'Status: $value1';
  }

  @override
  String get demoViewData => 'View mock data (demo)';

  @override
  String get transactionsEmptyActive =>
      'No active transactions.\nApproved requests will appear here as transactions.';

  @override
  String get transactionsEmptyCompleted =>
      'No completed or cancelled transactions.';

  @override
  String get transactionsEmptyIssues => 'No transactions with open issues.';

  @override
  String get transactionNoAccess =>
      'Transaction not found or you do not have access.';

  @override
  String get transactionDetailsTitle => 'Transaction details';

  @override
  String get commonRefresh => 'Refresh';

  @override
  String commonCreatedAt(String value1) {
    return 'Created at $value1';
  }

  @override
  String transactionOpenIssues(String value1) {
    return '$value1 open issues';
  }

  @override
  String get transactionIssueBlockingHint =>
      'Some actions may be blocked until the parties agree on a resolution.';

  @override
  String get transactionProposeCancellation =>
      'Propose transaction cancellation';

  @override
  String transactionCancellationTime(String value1, String value2) {
    return '$value1 proposed at $value2';
  }

  @override
  String get commonYou => 'You';

  @override
  String get commonOtherParty => 'The other party';

  @override
  String commonReasonValue(String value1) {
    return 'Reason: $value1';
  }

  @override
  String get transactionCancellationRequirements =>
      'Cancellation requires the material to be with its owner, no outstanding refund and no open issues.';

  @override
  String get transactionLender => 'Lender';

  @override
  String get transactionSeller => 'Seller';

  @override
  String get transactionDonor => 'Donor';

  @override
  String get transactionBorrower => 'Borrower';

  @override
  String get transactionBuyer => 'Buyer';

  @override
  String get transactionReceiver => 'Receiver';

  @override
  String get transactionParties => 'Participants';

  @override
  String get commonYouSuffix => ' (you)';

  @override
  String get transactionBorrowInfo => 'Borrowing details';

  @override
  String get transactionBorrowDays => 'Borrowing period';

  @override
  String commonDaysValue(String value1) {
    return '$value1 days';
  }

  @override
  String get transactionBorrowStartHint =>
      'The borrowing period starts only when the borrower confirms receipt.';

  @override
  String get transactionStarted => 'Started';

  @override
  String get transactionDueDate => 'Due date';

  @override
  String transactionDueEndOfDay(String value1, String value2) {
    return '$value1 (end of day, Vietnam time)$value2';
  }

  @override
  String get transactionOverdueSuffix => ' – overdue';

  @override
  String get transactionReturnedToCourier => 'Handed to courier';

  @override
  String get transactionRehandoverDue => 'Re-handover due date';

  @override
  String transactionPaymentConfirmedAt(String value1) {
    return 'The seller confirmed receipt of payment at $value1.';
  }

  @override
  String transactionPaymentReportedAt(String value1) {
    return 'The buyer reported a transfer at $value1. The seller has not confirmed receipt.';
  }

  @override
  String get transactionPaymentNotReported => 'No transfer has been reported.';

  @override
  String get transactionPaymentOutsideApp => 'Payment (outside the app)';

  @override
  String get transactionAgreedPrice => 'Agreed price';

  @override
  String get transactionPaymentStatus => 'Payment status';

  @override
  String get transactionRefund => 'Refund';

  @override
  String get transactionPaymentLocked =>
      'Handovers are blocked until the seller confirms receipt of payment.';

  @override
  String get transactionPaymentDisclaimer =>
      'StudyShare does not transfer money or verify bank transactions.';

  @override
  String get transactionHistory => 'Transaction history';

  @override
  String get commonNoEvents => 'No events yet.';

  @override
  String get handoverDirect => 'Direct handover';

  @override
  String get handoverReviewEvidenceHint =>
      'The sender submitted evidence. Review the photos before confirming receipt.';

  @override
  String get handoverWaitingForReceiver =>
      'Waiting for the receiver\'s confirmation.';

  @override
  String get handoverPreparingEvidence =>
      'The sender is preparing evidence photos and verifying the QR code.';

  @override
  String get handoverReviewAndConfirm => 'Review evidence and confirm receipt';

  @override
  String get handoverContinuePreparation => 'Continue preparing handover';

  @override
  String get transactionUnknownRefreshing =>
      'The result is unknown. Refreshing the server state.';

  @override
  String get commonLater => 'Later';

  @override
  String get transactionAgreedAmount => 'the agreed amount';

  @override
  String get transactionReportTransferTitle => 'Report a bank transfer?';

  @override
  String transactionReportTransferHint(String value1) {
    return 'This only notifies the seller. The transaction continues after the seller checks their account and confirms receipt of $value1.';
  }

  @override
  String get transactionTransferred => 'I have transferred';

  @override
  String get transactionTransferReported =>
      'Seller notified. Waiting for confirmation of payment receipt.';

  @override
  String get transactionConfirmPaymentTitle => 'Confirm payment receipt?';

  @override
  String transactionConfirmPaymentHint(String value1) {
    return 'Confirm only after checking your bank account and receiving the full $value1. StudyShare does not verify bank transactions. Confirmation enables the handover step.';
  }

  @override
  String get transactionReceivedFullAmount => 'Full payment received';

  @override
  String get transactionPaymentRecorded =>
      'Payment receipt recorded. Handover can begin.';

  @override
  String get transactionReportRefundTitle => 'Report a refund?';

  @override
  String transactionReportRefundHint(String value1) {
    return 'Continue only after returning $value1 to the buyer outside the app. The buyer will verify and confirm receipt.';
  }

  @override
  String get transactionRefunded => 'I have refunded';

  @override
  String get transactionRefundReported =>
      'Refund reported. Waiting for the buyer\'s confirmation.';

  @override
  String get transactionConfirmRefundTitle => 'Confirm refund receipt?';

  @override
  String transactionConfirmRefundHint(String value1) {
    return 'Continue only after checking your account and receiving the full refund of $value1.';
  }

  @override
  String get transactionRefundReceived => 'Refund received';

  @override
  String get transactionRefundRecorded => 'Refund receipt recorded.';

  @override
  String get transactionCancellationSent =>
      'Cancellation proposed. Waiting for the other party\'s response.';

  @override
  String get transactionCancellationWithdrawn =>
      'Cancellation proposal withdrawn.';

  @override
  String get transactionCancellationDeclined =>
      'Cancellation declined. The transaction continues.';

  @override
  String get transactionAcceptCancellationTitle =>
      'Agree to cancel the transaction?';

  @override
  String get transactionAcceptCancellationHint =>
      'Cancellation requires the material to be with its owner, no outstanding refund and no open issues. Transaction history is retained.';

  @override
  String get transactionAgreeCancellation => 'Agree to cancel';

  @override
  String get transactionCancelledMessage =>
      'The transaction has been cancelled.';

  @override
  String get transactionConfirmPayment => 'Confirm payment receipt';

  @override
  String get transactionTransferredAction => 'I have transferred the payment';

  @override
  String get transactionRefundReceivedAction => 'I have received the refund';

  @override
  String get deliveryChooseMethod => 'Choose delivery method and meeting point';

  @override
  String get transactionDeclineCancellation => 'Decline cancellation';

  @override
  String get transactionWithdrawCancellation =>
      'Withdraw cancellation proposal';

  @override
  String get issueReport => 'Report an issue';

  @override
  String get transactionProposeCancellationAction => 'Propose cancellation';

  @override
  String get commonActions => 'Actions';

  @override
  String get transactionRefundRequiredHint =>
      'The seller has received payment. A refund outside the app and the buyer\'s confirmation of receipt are required before cancellation.';

  @override
  String get transactionTransferBeforeCancelHint =>
      'The buyer has reported a transfer. If money was transferred, agree on a refund before accepting cancellation.';

  @override
  String get transactionCancellationReasonRequired =>
      'Please enter a cancellation reason.';

  @override
  String get transactionCancellationConsentHint =>
      'The other party must agree before the transaction can be cancelled.';

  @override
  String get commonReason => 'Reason';

  @override
  String get transactionSendCancellation => 'Send proposal';

  @override
  String transactionCounterpart(String value1, String value2) {
    return '$value1 · With $value2';
  }

  @override
  String get transactionYouAreOwner => 'You are the owner';

  @override
  String get transactionYouAreReceiver => 'You are the receiver';

  @override
  String get transactionOverdue => 'Overdue';

  @override
  String get transactionRehandoverOverdue => 'Re-handover overdue';

  @override
  String get transactionHasIssue => 'Has issues';

  @override
  String get transactionCancellationPending => 'Cancellation proposed';

  @override
  String requestBorrowDaysRange(String value1, String value2) {
    return 'The borrowing period must be between $value1 and $value2 days.';
  }

  @override
  String get requestUnknownResult =>
      'It is unknown whether the server recorded the request. Send it again to check.';

  @override
  String get requestSentMessage =>
      'Request sent. Waiting for the material owner\'s approval.';

  @override
  String get requestBackendRequired =>
      'Requests require signing in and a Supabase connection.';

  @override
  String get requestSend => 'Send request';

  @override
  String get requestListingLoadError =>
      'Could not load the listing. Please try again.';

  @override
  String get commonRetryAction => 'Retry';

  @override
  String get requestListingUnavailable =>
      'This listing is no longer publicly shared.';

  @override
  String get requestOwnMaterial => 'You cannot request your own material.';

  @override
  String get requestReservedMaterial =>
      'The material is reserved for another transaction.';

  @override
  String get requestAlreadyPending =>
      'You already have a pending request for this listing.';

  @override
  String get requestMaterialUnavailable =>
      'The material cannot accept requests right now.';

  @override
  String requestOwnerValue(String value1) {
    return 'Material owner: $value1';
  }

  @override
  String requestMeetingAreaValue(String value1) {
    return 'Meeting area: $value1';
  }

  @override
  String requestOfferValue(String value1) {
    return 'Offer: $value1';
  }

  @override
  String requestPriceValue(String value1) {
    return 'Price: $value1';
  }

  @override
  String get requestViewMine => 'View my requests';

  @override
  String get requestBorrowDaysLabel => 'Requested borrowing period';

  @override
  String requestBorrowDaysHint(String value1, String value2) {
    return 'Between $value1 and $value2 days. The owner approves the exact period you propose.';
  }

  @override
  String requestSendOffer(String value1) {
    return 'Send request ($value1)';
  }

  @override
  String get requestBorrowApprovalHint =>
      'Approval creates a borrowing transaction. Both parties then arrange a handover.';

  @override
  String get requestSellApprovalHint =>
      'Sending a request is not payment. Transfer money only after the seller approves and the transaction displays the payment step.';

  @override
  String get requestDonateApprovalHint =>
      'Once approved, the owner will hand over the material to you for free.';

  @override
  String get workflowUnknownRetry =>
      'It is unknown whether the server recorded the action. Retry the same action.';

  @override
  String get requestAcceptTitle => 'Approve this request?';

  @override
  String requestAcceptHint(String value1, String value2, String value3) {
    return 'Approve the request from $value2 ($value1)$value3. Other pending requests for this material will be rejected automatically.';
  }

  @override
  String requestForDays(String value1) {
    return ' for $value1 days';
  }

  @override
  String get requestApprove => 'Approve';

  @override
  String get requestAcceptedMessage =>
      'Request approved. The transaction has been created.';

  @override
  String get requestRejectedMessage => 'Request rejected.';

  @override
  String get requestWithdrawTitle => 'Withdraw this request?';

  @override
  String get requestWithdrawHint =>
      'The owner will no longer be able to approve this request.';

  @override
  String get requestWithdraw => 'Withdraw request';

  @override
  String get requestWithdrawnMessage => 'Request withdrawn.';

  @override
  String get requestCenterTitle => 'Request center';

  @override
  String get requestListLoadError =>
      'Could not load requests. Check your sign-in and connection, then retry.';

  @override
  String get requestIncoming => 'Received';

  @override
  String requestIncomingCount(String value1) {
    return 'Received ($value1)';
  }

  @override
  String get requestOutgoing => 'Sent';

  @override
  String get requestEmptyIncoming => 'No one has requested your materials yet.';

  @override
  String get requestEmptyOutgoing =>
      'You have not sent any requests. Find materials in Explore.';

  @override
  String requestDaysSuffix(String value1) {
    return ' · $value1 days';
  }

  @override
  String requestSenderValue(String value1) {
    return 'Requester: $value1';
  }

  @override
  String requestSentAt(String value1) {
    return 'Sent at $value1';
  }

  @override
  String get requestViewTransaction => 'View in Transactions';

  @override
  String get commonRejectAction => 'Reject';

  @override
  String get requestRejectionReasonRequired =>
      'Please enter a rejection reason.';

  @override
  String get requestRejectTitle => 'Reject request';

  @override
  String get requestRejectionReasonLabel => 'Reason (visible to requester)';

  @override
  String get listingPhotosSection => 'Material photos';

  @override
  String get listingReservedHint =>
      'This material is reserved. New requests are currently unavailable.';

  @override
  String get listingOwnerSection => 'Owner';

  @override
  String get commonMember => 'StudyShare member';

  @override
  String get listingMaterialIntroduction => 'About the material';

  @override
  String get listingOwnerInformation => 'Information from the owner';

  @override
  String get listingBorrowTerms => 'Borrowing terms';

  @override
  String listingBorrowTermsHint(String value1, String value2) {
    return 'Borrowing period: $value1–$value2 days.\nPropose a period when requesting; the owner will review and approve it.';
  }

  @override
  String get listingMeetingAreaSection => 'Suggested meeting area';

  @override
  String get listingMeetingPointHint =>
      'The exact meeting point is agreed separately when creating a handover.';

  @override
  String get issueReportNoAccess =>
      'Transaction not found or you do not have permission to report an issue.';

  @override
  String get issueReportUnavailable =>
      'This transaction cannot accept issue reports right now.';

  @override
  String get issueDescriptionRequired => 'Please describe the issue.';

  @override
  String get issueUnknownRetry =>
      'The result is unknown. Send again to check with the server.';

  @override
  String get issueTransactionScope => 'Issue with this transaction';

  @override
  String get issueHandoverScope => 'Issue with a handover in this transaction';

  @override
  String get issueTypeField => 'Issue type';

  @override
  String get issueDescriptionField => 'Describe the issue';

  @override
  String get issueReportDisclaimer =>
      'Reporting an issue does not change ownership, custody, the due date or payment. The parties will agree on a resolution together.';

  @override
  String get issueEvidenceHint =>
      'Optional evidence photos will be added with the handover. Photos are private and visible only to the parties involved.';

  @override
  String get issueSubmitReport => 'Submit report';

  @override
  String get issueTitle => 'Issues';

  @override
  String get issueEmptyOpen =>
      'No open issues.\nYou can report an issue from transaction details.';

  @override
  String get issueEmptyResolved => 'No resolved issues yet.';

  @override
  String get issueNoAccess => 'Issue not found or you do not have access.';

  @override
  String get issueDetailsTitle => 'Issue details';

  @override
  String issueOpenedAt(String value1, String value2) {
    return '$value1 · opened at $value2';
  }

  @override
  String issueResolvedAt(String value1) {
    return 'Resolved at $value1';
  }

  @override
  String get issueViewTransaction => 'View transaction';

  @override
  String issueResolutionRevision(String value1) {
    return 'Resolution (version $value1)';
  }

  @override
  String issueProposedAt(String value1, String value2) {
    return '$value1 proposed at $value2';
  }

  @override
  String issueConsentAt(String value1, String value2) {
    return '$value1 confirmed at $value2';
  }

  @override
  String issueConsentPending(String value1) {
    return '$value1 has not confirmed';
  }

  @override
  String get issueHistory => 'History';

  @override
  String get issueProposalSent =>
      'Resolution proposed. The parties must confirm to resolve the issue.';

  @override
  String get issueConfirmResolutionTitle => 'Confirm this resolution?';

  @override
  String issueResolutionVersion(String value1) {
    return 'Resolution (version $value1):';
  }

  @override
  String get issueConfirmationDisclaimer =>
      'The issue closes only after all parties confirm. Confirmation does not change ownership, custody, the due date or payment.';

  @override
  String get commonIAgree => 'I agree';

  @override
  String get issueConsentRecorded => 'Your confirmation has been recorded.';

  @override
  String get issueConfirmResolution => 'Confirm resolution';

  @override
  String get issueProposeResolution => 'Propose resolution';

  @override
  String get issueProposeAlternative => 'Propose another resolution';

  @override
  String get issueResolutionRequired => 'Please enter a resolution.';

  @override
  String get issueProposeResolutionTitle => 'Propose an issue resolution';

  @override
  String get issueReplaceResolutionHint =>
      'A new proposal replaces the previous one and resets earlier confirmations. You must also confirm your own proposal.';

  @override
  String get issueResolutionField => 'Resolution';

  @override
  String get issueSendProposal => 'Send proposal';

  @override
  String get issueNeedsResponse => 'Response needed';

  @override
  String get meetingUnknownRetry =>
      'The result is unknown. Retry with the same meeting point.';

  @override
  String get meetingAgreedTitle => 'Agreed meeting point';

  @override
  String get meetingSharedPoint => 'Shared meeting point *';

  @override
  String get meetingMaxLength => 'Maximum 500 characters.';

  @override
  String get meetingNoteField => 'Note / agreed time (optional)';

  @override
  String get commonCloseAction => 'Close';

  @override
  String get meetingSaving => 'Saving…';

  @override
  String get meetingSave => 'Save meeting point';

  @override
  String get handoverInformation => 'Handover details';

  @override
  String handoverSenderValue(String value1) {
    return 'Sender: $value1';
  }

  @override
  String handoverReceiverValue(String value1) {
    return 'Receiver: $value1';
  }

  @override
  String get handoverReference => 'Handover reference';

  @override
  String get transactionReference => 'Transaction reference';

  @override
  String get handoverCameraError =>
      'Could not open the camera or photos. Check access permissions and retry.';

  @override
  String handoverPhotoDraftSaved(String value1) {
    return 'Evidence photo $value1 saved to the draft!';
  }

  @override
  String get handoverEvidenceRequiredHint =>
      'Take at least one evidence photo before handing over the material.';

  @override
  String get handoverDraftUnavailable =>
      'The draft photo is unavailable or the signed-in session has changed.';

  @override
  String get handoverUploadError =>
      'Could not upload photos. Keep the draft to retry or retake missing photos.';

  @override
  String get handoverEvidenceSubmitted =>
      'Handover evidence submitted! Waiting for the receiver\'s confirmation.';

  @override
  String get handoverPrepareTitle => 'Prepare handover';

  @override
  String get handoverNotFound => 'This handover was not found.';

  @override
  String get handoverQrMismatchHint =>
      'A previous scan did not match (QR_MISMATCH). Scan the correct material QR again before submitting evidence.';

  @override
  String get handoverAlreadySubmitted =>
      'Evidence has been submitted. Waiting for the receiver\'s confirmation.';

  @override
  String get handoverPhotoStep => '1. Handover evidence photos *';

  @override
  String handoverPhotoMinimum(String value1) {
    return '$value1 photos (at least 1)';
  }

  @override
  String handoverDraftStatus(String value1) {
    return 'Draft status: $value1';
  }

  @override
  String handoverPhotoIndex(String value1) {
    return 'Photo $value1';
  }

  @override
  String get handoverTakeMorePhotos => 'Take another evidence photo';

  @override
  String get handoverChooseGallery => 'Choose from gallery';

  @override
  String get handoverQrStep => '2. Verify the material QR code';

  @override
  String get handoverScanPhysicalHint =>
      'Scan the QR code attached to the physical book to verify the material.';

  @override
  String get handoverQrVerified => 'QR code verified';

  @override
  String get handoverQrUnverified => 'QR code not yet verified';

  @override
  String get handoverQrMatches => 'The code matches this transaction.';

  @override
  String get handoverOpenCameraHint => 'Tap to open the QR scanner.';

  @override
  String get handoverScanAgain => 'Scan again';

  @override
  String get handoverScan => 'Scan code';

  @override
  String get handoverUploading => 'Uploading...';

  @override
  String get handoverSubmitEvidence => 'Submit evidence & await confirmation';

  @override
  String get handoverQrVerifiedMessage =>
      'The material QR code has been verified.';

  @override
  String get handoverScanTitle => 'Scan material QR code';

  @override
  String get handoverFlashOn => 'Flash on';

  @override
  String get handoverFlashOff => 'Flash off';

  @override
  String get handoverQrChecking => 'Verifying code...';

  @override
  String get handoverQrPositionHint =>
      'Place the material QR code\nin the center of the frame';

  @override
  String get handoverConfirmQrContinue => 'Confirm code and continue';

  @override
  String get handoverQrMismatchWarning => 'WARNING: QR_MISMATCH';

  @override
  String get handoverQrNotVerified => 'Not yet verified';

  @override
  String get handoverQrWrongMaterial =>
      'The scanned code does not match the material. Scan the correct code to continue.';

  @override
  String get handoverQrCannotSkip =>
      'An incorrect code cannot be skipped. Check that you have the correct book.';

  @override
  String get handoverQrSimulation => 'Test scanning (simulated camera):';

  @override
  String get handoverQrCorrectDemo => 'Correct code: mat-borrow-01';

  @override
  String get handoverQrWrongDemo => 'Incorrect code: mat-wrong-isbn';

  @override
  String get handoverQrManualField => 'Enter QR contents manually';

  @override
  String get commonCheckAction => 'Check';

  @override
  String get handoverQrDamagedAction => 'QR code too faint or damaged to scan?';

  @override
  String get handoverQrManualReasonLabel =>
      'Reason for manual verification (damaged codes only):';

  @override
  String get handoverQrManualReasonHint =>
      'Example: The QR code on the back cover is scratched and cannot be scanned.';

  @override
  String get handoverQrManualReasonRequired =>
      'Please provide a specific explanation.';

  @override
  String get handoverQrConfirmManual => 'Confirm manual verification';

  @override
  String get handoverConfirmReceiptTitle => 'Confirm material receipt';

  @override
  String get handoverConfirmReceiptHint =>
      'Have you met the sender, received the correct material and checked its condition?\n\nConfirmation officially transfers custody of the book to you.';

  @override
  String get commonCancelAction => 'Cancel';

  @override
  String get handoverConfirmReceived => 'Confirm receipt';

  @override
  String get handoverReceiptConfirmed => 'Material receipt confirmed!';

  @override
  String get handoverRejectTitle => 'Reject material & report an issue';

  @override
  String get handoverRejectHint =>
      'Please give a specific reason for rejecting it (wrong book, damaged book, sender not met, etc.):';

  @override
  String get handoverRejectReason => 'Rejection reason *';

  @override
  String get handoverRejectReasonRequired =>
      'Please enter a specific rejection reason.';

  @override
  String get handoverConfirmRejection => 'Confirm rejection';

  @override
  String get handoverRejectedMessage =>
      'Rejection recorded and an issue created.';

  @override
  String get handoverSenderEvidence => 'Sender\'s evidence photos';

  @override
  String handoverEvidencePhotoCount(String value1) {
    return '$value1 evidence photos';
  }

  @override
  String get handoverNoPhotos => 'No photos yet';

  @override
  String get handoverEvidenceStorageError =>
      'Could not load evidence photos from storage. Please retry.';

  @override
  String handoverEvidenceIndex(String value1) {
    return 'Evidence $value1';
  }

  @override
  String get handoverEvidenceLinkError =>
      'Could not load evidence photo links. Please retry.';

  @override
  String get handoverEvidenceExpired =>
      'Could not load the photo. Its link may have expired.';

  @override
  String handoverEvidenceFailedCount(String value1) {
    return 'Could not load $value1 evidence photos. Please retry.';
  }

  @override
  String get handoverNoEvidenceWarning =>
      'The sender has not submitted actual evidence photos. Review the photos before confirming receipt.';

  @override
  String get handoverConfirmMaterialReceived => 'Confirm material received';

  @override
  String get handoverRejectAction => 'Reject / report issue';

  @override
  String get handoverCompletedHint => 'This handover has been completed.';

  @override
  String get exploreEmpty => 'No public listings yet.';

  @override
  String get exploreNoResults => 'No matching materials found.';

  @override
  String get exploreHeading => 'Explore materials';

  @override
  String get exploreDescription =>
      'Find books, textbooks and materials being shared.';

  @override
  String get exploreMyRequests => 'My requests';

  @override
  String get exploreSearchHint => 'Search by title or subject';

  @override
  String get exploreClearSearch => 'Clear search';

  @override
  String get commonAllItems => 'All';

  @override
  String get offerBorrow => 'Borrow';

  @override
  String get offerDonate => 'Donate';

  @override
  String get offerSell => 'Sell';

  @override
  String get exploreReserved => 'Reserved';

  @override
  String get exploreRequestAvailable => 'Available to request';

  @override
  String get exploreLending => 'For borrowing';

  @override
  String get exploreFreeDonation => 'Free donation';

  @override
  String get exploreResale => 'For sale';

  @override
  String get explorePriceMissing => 'Price unavailable';

  @override
  String commonVndAmount(String value1) {
    return '$value1 VND';
  }

  @override
  String get deliveryTransactionLoadError =>
      'Could not load the transaction. Refresh and retry.';

  @override
  String get meetingInvalid => 'Invalid meeting point.';

  @override
  String get deliveryUnknownRetry =>
      'The result is unknown. Retry with the same meeting point.';

  @override
  String get deliveryMeetingPrivacyHint =>
      'Enter the meeting point agreed with the receiver. The address is shared only with authorized participants.';

  @override
  String get deliveryCourierMethod => 'Courier';

  @override
  String get deliveryDirectMethod => 'Direct handover';

  @override
  String get meetingPickupField => 'Pickup point *';

  @override
  String get meetingDropoffField => 'Dropoff point *';

  @override
  String get deliveryTransactionLoading => 'Loading transaction details…';

  @override
  String get deliveryTransactionNoAccess =>
      'Transaction not found or you do not have access.';

  @override
  String get deliveryRefreshTransaction => 'Refresh transaction';

  @override
  String get deliveryRetryPreservesInput =>
      'When the result is unknown, retrying keeps the same meeting point and command reference.';

  @override
  String get deliveryStartDirect => 'Start preparing direct handover';

  @override
  String get deliveryCreateTask => 'Create delivery task';

  @override
  String get deliveryApplicationSent => 'Delivery application submitted!';

  @override
  String get deliveryWithdrawTitle => 'Confirm withdrawal';

  @override
  String get deliveryWithdrawHint =>
      'If you have not received the book, your application will be withdrawn (or the task cancelled if you were already assigned).';

  @override
  String get deliveryConfirmWithdraw => 'Confirm withdrawal';

  @override
  String get deliveryApplicationWithdrawn => 'Delivery application withdrawn.';

  @override
  String get deliveryReportFailure => 'Report failed delivery';

  @override
  String get deliveryFailureHint =>
      'Have you picked up the book but cannot deliver it to the final receiver? The task will be marked FAILED and a return handover to the sender will be opened.';

  @override
  String get deliveryFailureReason => 'Delivery failure reason *';

  @override
  String get deliveryFailureReasonRequired =>
      'Please enter a delivery failure reason.';

  @override
  String get deliveryConfirmFailure => 'Confirm failure';

  @override
  String get deliveryFailureRecorded =>
      'Delivery failure recorded. Please hand the book back to the sender.';

  @override
  String get deliverySelectCourierTitle => 'Confirm courier selection';

  @override
  String get deliverySelectCourierHint =>
      'You can choose only one student courier. Other applications will be rejected.';

  @override
  String get commonAgreeAction => 'Agree';

  @override
  String get deliveryCourierSelected => 'Courier selected!';

  @override
  String deliveryRatingSent(String value1) {
    return 'Your $value1-star courier rating has been submitted!';
  }

  @override
  String get deliveryDetailsTitle => 'Delivery details';

  @override
  String get deliveryTaskNotFound => 'This delivery task was not found.';

  @override
  String get deliveryTaskStatus => 'Task status';

  @override
  String get deliverySenderLabel => 'Sender:';

  @override
  String get deliveryReceiverLabel => 'Receiver:';

  @override
  String get deliveryCourierLabel => 'Courier:';

  @override
  String get deliveryUnassigned => 'Not assigned';

  @override
  String get deliveryMeetingRoute => 'Meeting points and route';

  @override
  String get deliveryNoMeetingHint =>
      'No meeting point yet. Contact the participants before handing over.';

  @override
  String get deliveryMeetingRestricted =>
      'Pickup and dropoff points are visible after you are selected.';

  @override
  String get deliveryHandoverProgress => 'Handover progress';

  @override
  String get deliveryPickupTitle => 'Receive material from sender';

  @override
  String get deliveryWaitingPickup =>
      'Waiting for the courier to collect the material';

  @override
  String get deliveryPickedUpHint => 'The courier has received the material';

  @override
  String get deliveryLegStopped =>
      'This delivery leg has stopped; see transaction history';

  @override
  String get deliveryDropoffTitle => 'Deliver material to receiver';

  @override
  String get deliveryDelivered => 'Delivered';

  @override
  String get deliveryWaitingDropoff =>
      'Waiting for delivery to the final receiver';

  @override
  String get deliveryReturnLeg => 'Return leg (failed delivery)';

  @override
  String get deliveryReturnLegHint =>
      'The courier must return the material to the sender';

  @override
  String get deliveryReturnBook => 'Return book';

  @override
  String get deliveryReceiveBack => 'Receive back';

  @override
  String get deliveryNoApplicants =>
      'No students have applied for this task yet.';

  @override
  String deliveryApplicantsCount(String value1) {
    return 'Delivery applicants ($value1)';
  }

  @override
  String get deliveryYourApplication => 'Your delivery application';

  @override
  String get deliverySelectApplicant => 'Select this person';

  @override
  String get deliveryRateCourier => 'Rate the courier';

  @override
  String get deliveryAlreadyRated => 'You have already rated this courier!';

  @override
  String get deliverySubmitRating => 'Submit rating';

  @override
  String get deliveryApply => 'Apply for this delivery task';

  @override
  String get deliveryWithdrawApplication => 'Withdraw application';

  @override
  String get deliveryReportFailureAction =>
      'Report failed delivery (return book)';

  @override
  String get handoverAction => 'Hand over';

  @override
  String get handoverReceiveAction => 'Confirm receipt';

  @override
  String get deliveryTasksTitle => 'Delivery tasks';

  @override
  String get commonLoadFailed => 'Could not load data. Please retry.';

  @override
  String get deliveryEmptyAvailable => 'No open delivery tasks right now.';

  @override
  String get deliveryLookingForCourier => 'Looking for a courier';

  @override
  String get deliveryEmptyApplications => 'You have not applied for any tasks.';

  @override
  String get deliveryEmptyActive => 'No delivery tasks in progress.';

  @override
  String get deliveryEmptyHistory => 'No delivery task history yet.';

  @override
  String get deliveryMaterialTask => 'Material delivery';

  @override
  String get deliveryTrackPickupDropoff => 'Track material pickup and delivery';

  @override
  String get deliveryNoCourier => 'Courier: None yet';

  @override
  String deliveryCourierValue(String value1) {
    return 'Courier: $value1';
  }

  @override
  String get deliveryAssignedFallback => 'Assigned';

  @override
  String get deliveryViewDetails => 'View details & delivery legs →';

  @override
  String get borrowBackendRequired =>
      'Borrowing and returns require signing in and a Supabase connection.';

  @override
  String get borrowReturnTitle => 'Request to return the material?';

  @override
  String get borrowReturnHint =>
      'The owner will be notified. You remain the book\'s holder until the return handover is confirmed.';

  @override
  String get borrowRequestReturn => 'Request return';

  @override
  String get borrowReturnRequested =>
      'Return requested. Arrange a return handover with the owner.';

  @override
  String get borrowRequestReturnAction => 'Request material return';

  @override
  String commonParticipantYou(String value1) {
    return '$value1 (You)';
  }

  @override
  String get supportInformation => 'Support information';

  @override
  String get supportCopyReference => 'Copy reference';

  @override
  String get supportReferenceCopied => 'Reference copied.';

  @override
  String get commonEmptyData => 'No data yet.';

  @override
  String get commonLoadError => 'Could not load data. Please try again.';

  @override
  String get commonLoadingData => 'Loading data...';

  @override
  String get meetingUseLocationTitle =>
      'Use this location as the meeting point?';

  @override
  String meetingCoordinatesHint(String value1, String value2) {
    return 'Coordinates $value1, $value2.\nAdd an address or a recognizable landmark.';
  }

  @override
  String get meetingSkip => 'Skip';

  @override
  String get meetingUseLocation => 'Use this location';

  @override
  String get meetingLocationError =>
      'Could not get your location. You can still enter an address.';

  @override
  String get meetingAddressHint => 'Address and recognizable landmarks';

  @override
  String get meetingPointRequired => 'Please enter a meeting point.';

  @override
  String get meetingLocating => 'Getting location…';

  @override
  String get meetingUseMyLocation => 'Use my location';

  @override
  String get meetingRemoveCoordinates => 'Remove coordinates';

  @override
  String get meetingHandoverTitle => 'Handover meeting point';

  @override
  String get meetingNotSet => 'No meeting point set';

  @override
  String get meetingMapError =>
      'Could not open the map. You can copy the address.';

  @override
  String get meetingSharedLabel => 'Meeting point';

  @override
  String get meetingPickupLabel => 'Pickup';

  @override
  String get meetingDropoffLabel => 'Dropoff';

  @override
  String get meetingCopyAddress => 'Copy address';

  @override
  String get meetingDirections => 'Get directions';

  @override
  String meetingNoteValue(String value1) {
    return 'Note: $value1';
  }

  @override
  String get meetingSetup => 'Set meeting point';

  @override
  String get meetingEdit => 'Edit meeting point';

  @override
  String get deliveryStatusOpen => 'Looking for a courier';

  @override
  String get deliveryStatusAssigned => 'Courier selected';

  @override
  String get deliveryStatusPickedUp => 'Material picked up';

  @override
  String get deliveryStatusWaitingConfirmation =>
      'Awaiting receiver confirmation';

  @override
  String get deliveryStatusCompleted => 'Delivery completed';

  @override
  String get deliveryStatusFailed => 'Delivery failed';

  @override
  String get deliveryStatusCancelled => 'Task cancelled';

  @override
  String get deliveryApplicationPending => 'Awaiting sender approval';

  @override
  String get deliveryApplicationAccepted => 'Selected as courier';

  @override
  String get deliveryApplicationRejected => 'Not selected';

  @override
  String get deliveryApplicationWithdrawnStatus => 'Application withdrawn';

  @override
  String get deliveryTabAvailable => 'Available';

  @override
  String get deliveryTabApplied => 'Applied';

  @override
  String get deliveryTabActive => 'In progress';

  @override
  String get deliveryTabHistory => 'History';

  @override
  String get handoverStatusPending => 'Awaiting evidence';

  @override
  String get handoverStatusAwaitingReceipt => 'Awaiting receiver confirmation';

  @override
  String get handoverStatusConfirmed => 'Receipt confirmed';

  @override
  String get handoverStatusDisputed => 'Rejected / disputed';

  @override
  String get issueTypeWrongMaterial => 'Wrong material';

  @override
  String get issueTypeWrongCondition => 'Wrong condition / damaged';

  @override
  String get issueTypeNotReceived => 'Material not received';

  @override
  String get issueTypeUncooperative => 'Other party uncooperative';

  @override
  String get issueTypeOther => 'Other';

  @override
  String get issueStatusOpen => 'Open';

  @override
  String get issueStatusResolved => 'Resolved';

  @override
  String get issueYouReported => 'You reported this issue';

  @override
  String issueReportedBy(String value1) {
    return '$value1 reported this issue';
  }

  @override
  String get issueProgressResolved =>
      'The parties have agreed on a resolution.';

  @override
  String get issueProgressNoProposal =>
      'No resolution proposed yet. Propose one for the parties to confirm.';

  @override
  String get issueProgressNeedsResponse =>
      'The proposal is waiting for your confirmation.';

  @override
  String issueProgressConsents(String value1, String value2) {
    return '$value1/$value2 parties confirmed. Waiting for the remaining parties.';
  }

  @override
  String get requestStatusPending => 'Pending approval';

  @override
  String get requestStatusAccepted => 'Approved';

  @override
  String get requestStatusRejected => 'Rejected';

  @override
  String get requestStatusCancelled => 'Withdrawn';

  @override
  String get requestOfferDonation => 'Receive donation';

  @override
  String get requestMaterialReservedOrClosed =>
      'The material cannot accept requests (reserved or no longer shared).';

  @override
  String get requestNoLongerPending =>
      'This request is no longer pending. The list has been refreshed.';

  @override
  String get requestActiveTransactionExists =>
      'This material already has an active transaction.';

  @override
  String get transactionStatusAwaitingPayment =>
      'Awaiting payment confirmation';

  @override
  String get transactionStatusAwaitingHandover => 'Awaiting handover';

  @override
  String get transactionStatusHandover => 'Handover in progress';

  @override
  String get transactionStatusBorrowing => 'Borrowing';

  @override
  String get transactionStatusReturnPending => 'Awaiting return';

  @override
  String get transactionStatusReturning => 'Return in progress';

  @override
  String get transactionStatusCompleted => 'Completed';

  @override
  String get transactionStatusCancelled => 'Cancelled';

  @override
  String get transactionCancellationSentStatus =>
      'You proposed cancellation. Waiting for the other party\'s response.';

  @override
  String get transactionCancellationReceivedStatus =>
      'The other party proposed cancellation. You can agree or decline.';

  @override
  String get transactionRefundConfirmedStatus =>
      'The buyer confirmed receipt of the full refund.';

  @override
  String get transactionRefundReportedStatus =>
      'The seller reported a refund – awaiting the buyer\'s confirmation.';

  @override
  String get transactionRefundRequiredStatus =>
      'The seller must refund outside the app before cancellation.';

  @override
  String get transactionWaitingSellerVerify =>
      'The buyer reported a transfer. Check your account yourself, then confirm payment receipt.';

  @override
  String get transactionWaitingBuyerTransfer =>
      'Waiting for the buyer to transfer payment.';

  @override
  String get transactionWaitingSellerConfirmation =>
      'You reported a transfer. Waiting for the seller to confirm receipt.';

  @override
  String get transactionTransferInstruction =>
      'Transfer payment using the seller\'s details, then report the transfer.';

  @override
  String get transactionOwnerStartHandover =>
      'You need to start handing over the material.';

  @override
  String get transactionWaitingOwnerHandover =>
      'Waiting for the owner to hand over the material.';

  @override
  String get transactionWaitingHandoverLegs =>
      'Handover in progress – waiting for the receiver to confirm each leg.';

  @override
  String transactionOwnerBorrowingHint(String value1) {
    return 'The borrower has the material – due $value1.';
  }

  @override
  String transactionReceiverBorrowingHint(String value1) {
    return 'You are borrowing the material – due $value1.';
  }

  @override
  String get transactionOwnerReturnPendingHint =>
      'The borrower requested a return – awaiting return handover.';

  @override
  String get transactionReceiverReturnPendingHint =>
      'You requested a return – start the return handover.';

  @override
  String get transactionOwnerReturningHint =>
      'Return in progress – confirm when you receive the correct material.';

  @override
  String get transactionReceiverReturningHint =>
      'Return in progress – waiting for the owner to confirm receipt.';

  @override
  String get transactionCompletedHint => 'The transaction is complete.';

  @override
  String get transactionCancelledHint => 'The transaction is cancelled.';

  @override
  String get transactionTabActive => 'Active';

  @override
  String get transactionTabCompleted => 'Closed';

  @override
  String get workflowAuthRequired => 'Please sign in again to continue.';

  @override
  String get workflowForbidden =>
      'You do not have permission to perform this action.';

  @override
  String get workflowInvalidInput =>
      'Some information is invalid. Please check your input.';

  @override
  String get workflowConflict =>
      'The data or proposal has changed. Refresh and check before continuing.';

  @override
  String get workflowInvalidHandover =>
      'You are not the sender or receiver of this handover.';

  @override
  String get workflowQrMismatch =>
      'The QR code does not match the material. Scan the correct code to continue.';

  @override
  String get workflowEvidenceRequired =>
      'At least one evidence photo is required before continuing.';

  @override
  String get workflowEvidenceUploadFailed =>
      'Could not upload evidence photos. Keep the draft and retry.';

  @override
  String get workflowReceiverRequired =>
      'The receiver must confirm receipt of the material.';

  @override
  String get workflowPaymentRequired =>
      'The seller has not confirmed receipt of the full payment.';

  @override
  String get workflowIssueBlocking =>
      'This transaction has an open issue. Resolve it before continuing.';

  @override
  String get workflowCancellationObligations =>
      'Cancellation is blocked by outstanding handover, return or refund obligations.';

  @override
  String get workflowNetworkError =>
      'Could not connect. Check your network and retry.';

  @override
  String get workflowBackendUnavailable =>
      'This feature is temporarily unavailable. Please try again later.';

  @override
  String get workflowUnexpectedError =>
      'Could not complete the action. Please try again later.';

  @override
  String get workflowUnknownResult =>
      'It is unknown whether the server recorded the action. Retry the same action to check; do not submit a new request.';

  @override
  String get workflowEventRecorded => 'A transaction event was recorded.';

  @override
  String get workflowTransactionCreated =>
      'Transaction created after request approval.';

  @override
  String get workflowHandoverCreated => 'Handover opened.';

  @override
  String get workflowDeliveryCreated => 'Delivery task created.';

  @override
  String get workflowDeliveryPickup => 'The courier has received the material.';

  @override
  String get workflowQrVerified => 'The material QR code was verified.';

  @override
  String get handoverDraftLocal => 'Draft on this device';

  @override
  String get handoverDraftQueued => 'Queued for upload';

  @override
  String get handoverDraftFailed => 'Upload failed';

  @override
  String get handoverDraftSynced => 'Evidence synced';

  @override
  String get meetingLocationDisabled =>
      'Location services are off. You can still enter an address.';

  @override
  String get meetingLocationDenied =>
      'Location access has not been granted. Enter the address manually.';

  @override
  String get screenMaterialQr => 'Material details and QR';

  @override
  String get screenListingEditor => 'Create/edit listing';

  @override
  String get screenMaterialEditor => 'Create/edit material';

  @override
  String get screenReceiverAck => 'Confirm / reject receipt';

  @override
  String get offerBuy => 'Buy';

  @override
  String get handoverQrMismatchDetail =>
      'The QR code does not match this material or handover leg. Please check the physical material.';

  @override
  String get handoverCameraFlashUnavailable =>
      'The flashlight is unavailable on this device right now.';

  @override
  String get handoverCameraSwitchFailed =>
      'Unable to switch cameras on this device.';

  @override
  String get handoverCameraOpenFailed =>
      'Unable to open the camera. Check camera access in settings or enter the code manually.';

  @override
  String get handoverCameraPermissionDenied =>
      'Camera access has not been granted. Allow camera access in settings or enter the code manually below.';

  @override
  String get handoverCameraUnsupported =>
      'This device or browser does not support camera QR scanning. You can enter the code manually below.';

  @override
  String get handoverCameraStartFailed =>
      'Unable to start the camera. Try again or enter the code manually below.';

  @override
  String get handoverCameraRetry => 'Retry camera';

  @override
  String get handoverCameraFlash => 'Flashlight';

  @override
  String get handoverCameraFlashOff => 'Turn flashlight off';

  @override
  String get handoverCameraFlashOn => 'Turn flashlight on';

  @override
  String get handoverCameraSwitch => 'Switch camera';

  @override
  String get handoverCameraStarting => 'Starting camera...';

  @override
  String get handoverCameraMatched => 'QR code matched';
}
