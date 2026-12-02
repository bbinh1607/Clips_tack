// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get clipFiltersTitle => 'Bộ lọc';

  @override
  String get clipFiltersActiveTooltip => 'Đang áp dụng bộ lọc';

  @override
  String get clearClipFiltersAction => 'Xoá bộ lọc';

  @override
  String get undoAction => 'Hoàn tác';

  @override
  String get clipActionFailedMessage =>
      'Không thể thực hiện thao tác. Hãy thử lại.';

  @override
  String get clipRestoredMessage => 'Đã khôi phục mục';

  @override
  String get clipRestoreConflict => 'Mục này đã tồn tại.';

  @override
  String get clipRestoreFailedMessage => 'Không thể khôi phục mục.';

  @override
  String get appName => 'ClipStack';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get settingsTooltip => 'Cài đặt';

  @override
  String get saveClipTooltip => 'Lưu đoạn sao chép';

  @override
  String get historyTab => 'Lịch sử';

  @override
  String get starredTab => 'Đã ghim';

  @override
  String get folderTab => 'Thư mục';

  @override
  String get foldersTitle => 'Thư mục';

  @override
  String get emptyFoldersMessage =>
      'Chưa có thư mục nào. Hãy thêm thư mục khi tạo hoặc sửa clip.';

  @override
  String get emptyFolderClipsMessage => 'Chưa có clip nào trong thư mục này.';

  @override
  String folderClipCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clip',
      one: '1 clip',
    );
    return '$_temp0';
  }

  @override
  String get drawerDescription =>
      'Những đoạn bạn sao chép được sắp xếp gọn gàng và sẵn sàng để dùng lại.';

  @override
  String savedPinnedSummary(int savedCount, int pinnedCount) {
    return '$savedCount mục đã lưu | $pinnedCount mục đã ghim';
  }

  @override
  String get searchClipboardPlaceholder => 'Tìm trong clipboard...';

  @override
  String get clearSearchTooltip => 'Xóa tìm kiếm';

  @override
  String get recentSnippetsTitle => 'Đoạn mới gần đây';

  @override
  String get recentSnippetsHelper =>
      'Chạm để sao chép nhanh, nhấn giữ để mở thêm thao tác.';

  @override
  String get pinnedSnippetsTitle => 'Đoạn đã ghim';

  @override
  String get pinnedSnippetsHelper =>
      'Những mục đã ghim luôn ở trên cùng để dùng lại nhanh hơn.';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mục',
      one: '1 mục',
    );
    return '$_temp0';
  }

  @override
  String get copiedMessage => 'Đã sao chép';

  @override
  String get copyAction => 'Sao chép';

  @override
  String get pinAction => 'Ghim';

  @override
  String get unpinAction => 'Bỏ ghim';

  @override
  String get lockClipAction => 'Khóa clip';

  @override
  String get unlockClipAction => 'Mở khóa clip';

  @override
  String get pinnedMessage => 'Đã ghim';

  @override
  String get unpinnedMessage => 'Đã bỏ ghim';

  @override
  String get clipLockedMessage => 'Đã khóa clip';

  @override
  String get clipUnlockedMessage => 'Đã mở khóa clip';

  @override
  String get clipLockRequiresAppLockMessage =>
      'Hãy bật khóa app trước để khóa clip.';

  @override
  String get editAction => 'Chỉnh sửa';

  @override
  String get deleteAction => 'Xóa';

  @override
  String get moreActionsTooltip => 'Tác vụ khác';

  @override
  String get deletedMessage => 'Đã xóa';

  @override
  String get savedMessage => 'Đã lưu';

  @override
  String get clipSaveFailedMessage => 'Chưa lưu được clip. Hãy thử lại.';

  @override
  String get saveCurrentClipboardTooltip => 'Lưu nội dung clipboard';

  @override
  String get emptySystemClipboardMessage => 'Clipboard hiện không có văn bản.';

  @override
  String get updatedMessage => 'Đã cập nhật';

  @override
  String get duplicateClipMessage =>
      'Nội dung này đã có trong danh sách của bạn';

  @override
  String get saveClipTitle => 'Lưu đoạn sao chép';

  @override
  String get editClipTitle => 'Chỉnh sửa đoạn sao chép';

  @override
  String get saveClipButton => 'Lưu đoạn sao chép';

  @override
  String get updateClipButton => 'Cập nhật đoạn sao chép';

  @override
  String get editorCreateDescription =>
      'Nhập nội dung mới và sắp xếp bằng thư mục hoặc tag.';

  @override
  String get editorEditDescription =>
      'Điều chỉnh đoạn nội dung và giữ nó sẵn sàng để dùng lại.';

  @override
  String get editorHint => 'Dán hoặc nhập nội dung tại đây';

  @override
  String get editorOrganizationTitle => 'Sắp xếp';

  @override
  String get clipFolderLabel => 'Thư mục';

  @override
  String get clipTagsLabel => 'Tag';

  @override
  String get editorFolderHint => 'VD: Công việc';

  @override
  String get editorSelectFolderHint => 'Chọn thư mục';

  @override
  String get createFolderAction => 'Tạo mới';

  @override
  String get chooseExistingFolderAction => 'Chọn có sẵn';

  @override
  String get editorTagsHint => 'Cách nhau bằng dấu phẩy';

  @override
  String get allClipsFilter => 'Tất cả clip';

  @override
  String get folderFilterTooltip => 'Lọc theo thư mục';

  @override
  String get tagFilterTooltip => 'Lọc theo tag';

  @override
  String get settingsIntro =>
      'Tùy chỉnh trải nghiệm và giữ việc theo dõi clipboard hoạt động mượt mà.';

  @override
  String get appearanceTitle => 'Giao diện';

  @override
  String get darkModeTitle => 'Chế độ tối';

  @override
  String get darkModeSubtitle => 'Chuyển đổi giữa giao diện sáng và tối.';

  @override
  String get languageTitle => 'Ngôn ngữ';

  @override
  String get languageEnglish => 'Tiếng Anh';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get securitySectionTitle => 'Bảo mật';

  @override
  String get appLockSettingTitle => 'Khóa app';

  @override
  String get appLockSettingSubtitle => 'Yêu cầu PIN khi mở ClipStack.';

  @override
  String get biometricLockTitle => 'Vân tay / Khuôn mặt';

  @override
  String get biometricLockSubtitle =>
      'Dùng sinh trắc học để mở khóa nhanh hơn.';

  @override
  String get biometricUnavailableSubtitle =>
      'Thiết bị này chưa có phương thức sinh trắc học khả dụng.';

  @override
  String get changePinAction => 'Đổi PIN';

  @override
  String get changePinSubtitle => 'Cập nhật mã PIN khóa ClipStack.';

  @override
  String get createAppLockPinTitle => 'Tạo PIN khóa app';

  @override
  String get disableAppLockTitle => 'Tắt khóa app';

  @override
  String get appLockPinLabel => 'PIN';

  @override
  String get appLockConfirmPinLabel => 'Xác nhận PIN';

  @override
  String get currentPinLabel => 'PIN hiện tại';

  @override
  String get newPinLabel => 'PIN mới';

  @override
  String get createPinAction => 'Tạo PIN';

  @override
  String get appLockTitle => 'ClipStack đang bị khóa';

  @override
  String get appLockSubtitle => 'Nhập PIN hoặc dùng sinh trắc học để tiếp tục.';

  @override
  String get appLockUnlockAction => 'Mở khóa';

  @override
  String get appLockBiometricAction => 'Dùng sinh trắc học';

  @override
  String get appLockBiometricReason => 'Mở khóa ClipStack';

  @override
  String get clipUnlockBiometricReason => 'Mở khóa clip đã khóa';

  @override
  String get appLockWrongPinMessage => 'Sai PIN';

  @override
  String get appLockInvalidPinMessage => 'PIN phải gồm 4-8 số';

  @override
  String get appLockPinMismatchMessage => 'PIN xác nhận không khớp';

  @override
  String get appLockGenericError => 'Chưa thể cập nhật khóa app';

  @override
  String get appLockBiometricFailed => 'Chưa hoàn tất mở khóa sinh trắc học';

  @override
  String get appLockEnabledMessage => 'Đã bật khóa app';

  @override
  String get appLockDisabledMessage => 'Đã tắt khóa app';

  @override
  String get biometricEnabledMessage => 'Đã bật mở khóa sinh trắc học';

  @override
  String get biometricDisabledMessage => 'Đã tắt mở khóa sinh trắc học';

  @override
  String get pinChangedMessage => 'Đã cập nhật PIN';

  @override
  String get overlaySectionTitle => 'Truy cập nổi';

  @override
  String get overlayBubbleTitle => 'Bong bóng ClipStack';

  @override
  String get overlayBubbleSubtitleOn => 'Đang nổi trên ứng dụng khác';

  @override
  String get overlayBubbleSubtitleOff =>
      'Hiện bong bóng có thể kéo trên ứng dụng khác.';

  @override
  String get overlayBubblePermissionSubtitle =>
      'Cho phép hiển thị trên ứng dụng khác để dùng bong bóng.';

  @override
  String get overlayPermissionMessage =>
      'Bật quyền hiển thị trên ứng dụng khác cho ClipStack, rồi quay lại đây.';

  @override
  String get overlayStartedMessage => 'Đã hiện bong bóng';

  @override
  String get overlayStoppedMessage => 'Đã ẩn bong bóng';

  @override
  String get clipboardSectionTitle => 'Clipboard';

  @override
  String get autoTrackingTitle => 'Tự động theo dõi';

  @override
  String get autoTrackingSubtitle =>
      'Tự lưu văn bản khi ClipStack đang ở phía trước. Khi bạn quay lại, ClipStack có thể lưu nội dung hiện có trong clipboard.';

  @override
  String get shareToClipStackTitle => 'Lưu từ ứng dụng khác';

  @override
  String get shareToClipStackSubtitle =>
      'Chọn văn bản hoặc liên kết, nhấn Chia sẻ rồi chọn ClipStack để lưu vào Lịch sử.';

  @override
  String get savedSnippetsTitle => 'Đoạn đã lưu';

  @override
  String savedSnippetsSubtitle(int count) {
    return '$count mục trong lịch sử của bạn';
  }

  @override
  String pinnedSnippetsSubtitle(int count) {
    return '$count mục sẵn sàng ở trên cùng';
  }

  @override
  String get duplicateProtectionTitle => 'Chống trùng lặp';

  @override
  String get duplicateProtectionSubtitle =>
      'Nội dung lặp lại sẽ được bỏ qua tự động';

  @override
  String get emptyClipboardDescription =>
      'Quay lại ClipStack sau khi sao chép văn bản, hoặc nhấn Lưu nội dung clipboard.';

  @override
  String get pinClipPrompt => 'Hãy ghim một mục để luôn giữ nó ở gần bạn.';

  @override
  String get noSearchResultsMessage =>
      'Chưa có mục nào khớp với tìm kiếm của bạn.';

  @override
  String get linkChip => 'Liên kết';

  @override
  String get phoneChip => 'Số điện thoại';

  @override
  String get pinnedChip => 'Đã ghim';

  @override
  String get lockedClipChip => 'Đã khóa';

  @override
  String get lockedClipTitle => 'Clip đã khóa';

  @override
  String get lockedClipHiddenMessage =>
      'Nội dung đang được ẩn cho tới khi bạn mở khóa clip này.';

  @override
  String get clipUnlockFailedMessage => 'Chưa thể mở khóa clip này';

  @override
  String get justNow => 'Vừa xong';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phút trước',
      one: '1 phút trước',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giờ trước',
      one: '1 giờ trước',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ngày trước',
      one: '1 ngày trước',
    );
    return '$_temp0';
  }

  @override
  String weeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tuần trước',
      one: '1 tuần trước',
    );
    return '$_temp0';
  }

  @override
  String get loginTitle => 'Đăng nhập';

  @override
  String get loginWelcomeMessage => 'Chào mừng bạn quay lại với ClipStack';

  @override
  String get loginEmailLabel => 'Gmail';

  @override
  String get loginEmailHint => 'ten@gmail.com';

  @override
  String get loginPasswordLabel => 'Mật khẩu';

  @override
  String get loginPasswordHint => 'Nhập mật khẩu của bạn';

  @override
  String get loginShowPasswordTooltip => 'Hiện mật khẩu';

  @override
  String get loginHidePasswordTooltip => 'Ẩn mật khẩu';

  @override
  String get loginForgotPasswordButton => 'Quên mật khẩu?';

  @override
  String get loginButton => 'Đăng nhập';

  @override
  String get loginLoadingButton => 'Đang đăng nhập...';

  @override
  String get loginGoogleButton => 'Tiếp tục với Google';

  @override
  String get loginPrivacyNote => 'Bảo vệ dữ liệu clipboard cá nhân của bạn.';

  @override
  String get loginBrandTagline => 'Quản lý ghi chú nhanh gọn, an toàn';

  @override
  String get loginForgotPasswordUnavailable =>
      'Tính năng khôi phục mật khẩu sẽ được cập nhật sau';

  @override
  String get loginEmailRequired => 'Vui lòng nhập Gmail';

  @override
  String get loginEmailInvalid => 'Vui lòng nhập địa chỉ Gmail hợp lệ';

  @override
  String get loginPasswordRequired => 'Vui lòng nhập mật khẩu';

  @override
  String get loginPasswordTooShort => 'Mật khẩu tối thiểu 6 ký tự';

  @override
  String get loginRegisterPrompt => 'Chưa có tài khoản?';

  @override
  String get loginRegisterAction => 'Đăng ký ngay';

  @override
  String get registerTitle => 'Đăng ký';

  @override
  String get registerWelcomeMessage => 'Đăng ký bằng Gmail để bắt đầu lưu clip';

  @override
  String get registerNameLabel => 'Họ tên';

  @override
  String get registerNameHint => 'Tên của bạn';

  @override
  String get registerNameRequired => 'Vui lòng nhập họ tên';

  @override
  String get registerNameTooShort => 'Tên tối thiểu 2 ký tự';

  @override
  String get registerConfirmPasswordLabel => 'Xác nhận mật khẩu';

  @override
  String get registerConfirmPasswordHint => 'Nhập lại mật khẩu';

  @override
  String get registerConfirmPasswordRequired => 'Vui lòng xác nhận mật khẩu';

  @override
  String get registerPasswordsDoNotMatch => 'Mật khẩu không khớp';

  @override
  String get registerButton => 'Tạo tài khoản';

  @override
  String get registerLoadingButton => 'Đang tạo tài khoản...';

  @override
  String get registerGoToLoginButton => 'Đã có tài khoản? Đăng nhập';

  @override
  String get accountSectionTitle => 'Tài khoản';

  @override
  String get logoutAction => 'Đăng xuất';

  @override
  String get logoutSubtitle => 'Thoát tài khoản và quay về màn hình đăng nhập';

  @override
  String get textOr => 'Hoặc';
}
