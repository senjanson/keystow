// ignore_for_file: text_direction_code_point_in_literal

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get commonSave => 'Lưu';

  @override
  String get commonCancel => 'Hủy';

  @override
  String get commonConfirm => 'Xác nhận';

  @override
  String get commonDelete => 'Xóa';

  @override
  String get commonDone => 'Xong';

  @override
  String get commonCopy => 'Sao chép';

  @override
  String get commonEdit => 'Sửa';

  @override
  String get commonNotNow => 'Để sau';

  @override
  String snackCopyFailed(String error) {
    return 'Không sao chép được: $error';
  }

  @override
  String get navVault => 'Kho mật khẩu';

  @override
  String get navGenerator => 'Trình tạo';

  @override
  String get navSettings => 'Cài đặt';

  @override
  String get localeSystem => 'Theo hệ thống';

  @override
  String get localeChooseDialogTitle => 'Chọn ngôn ngữ';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get settingsSectionGeneral => 'Chung';

  @override
  String get settingsSectionSecurity => 'Bảo mật';

  @override
  String get settingsSectionData => 'Dữ liệu';

  @override
  String get settingsSectionAbout => 'Giới thiệu';

  @override
  String get settingsLanguageTitle => 'Ngôn ngữ';

  @override
  String get authSetupTitle => 'Đặt mật khẩu chính';

  @override
  String get authSetupHelp =>
      'Mật khẩu này mở khóa toàn bộ kho mật khẩu của bạn. Không thể khôi phục mật khẩu này.';

  @override
  String get authSetupMasterPasswordLabel => 'Mật khẩu chính';

  @override
  String get authSetupConfirmPasswordLabel => 'Xác nhận mật khẩu';

  @override
  String get authSetupPasswordTooShort => 'Mật khẩu phải có ít nhất 8 ký tự';

  @override
  String get authSetupPasswordRequired => 'Vui lòng nhập mật khẩu';

  @override
  String get authSetupPasswordMismatch => 'Mật khẩu không khớp';

  @override
  String get authSetupStrengthLabel => 'Độ mạnh';

  @override
  String get authSetupStrengthUnknown => 'Chưa nhập';

  @override
  String get authSetupStrengthWeak => 'Yếu';

  @override
  String get authSetupStrengthFair => 'Trung bình';

  @override
  String get authSetupStrengthStrong => 'Mạnh';

  @override
  String get authSetupStrengthVeryStrong => 'Rất mạnh';

  @override
  String get authSetupBiometricUnlock => 'Mở khóa bằng sinh trắc học';

  @override
  String get authSetupBiometricReason =>
      'Xác minh danh tính để bật mở khóa bằng sinh trắc học';

  @override
  String get authSetupBiometricSkipped =>
      'Đã hủy xác minh sinh trắc học; chưa bật mở khóa bằng sinh trắc học.';

  @override
  String get authSetupCreateButton => 'Tạo kho mật khẩu';

  @override
  String get authLockSubtitle => 'Nhập mật khẩu chính';

  @override
  String get authLockPasswordHint => 'Mật khẩu chính';

  @override
  String get authLockWrongPassword => 'Sai mật khẩu, vui lòng thử lại';

  @override
  String authLockWrongPasswordCount(int count) {
    return 'Sai mật khẩu (đã thất bại $count lần)';
  }

  @override
  String authLockThrottled(String wait) {
    return 'Nhập sai quá nhiều lần. Hãy thử lại sau $wait';
  }

  @override
  String authLockWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giây',
    );
    return '$_temp0';
  }

  @override
  String authLockWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phút',
    );
    return '$_temp0';
  }

  @override
  String get authLockUnlockButton => 'Mở khóa';

  @override
  String get authLockFaceId => 'Face ID';

  @override
  String get authLockTouchId => 'Touch ID';

  @override
  String get vaultListTitle => 'Kho mật khẩu';

  @override
  String vaultListItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mục',
    );
    return '$_temp0';
  }

  @override
  String get vaultListSortGrouped => 'Theo nhóm';

  @override
  String get vaultListSortAlphabetical => 'A → Z';

  @override
  String get vaultListSortRecentlyUsed => 'Gần đây';

  @override
  String get vaultListSortAddedTime => 'Mới nhất';

  @override
  String get vaultListSortSheetTitle => 'Sắp xếp';

  @override
  String get vaultListSortLabelGrouped => 'Theo nhóm';

  @override
  String get vaultListSortLabelAlphabetical => 'Theo bảng chữ cái';

  @override
  String get vaultListSortLabelRecentlyUsed => 'Dùng gần đây';

  @override
  String get vaultListSortLabelNewest => 'Mới nhất trước';

  @override
  String get vaultListFilterAll => 'Tất cả';

  @override
  String get vaultListOverflowCategories => 'Danh mục';

  @override
  String get vaultListOverflowTrash => 'Thùng rác';

  @override
  String get vaultListSearchHint => 'Tìm tiêu đề, tên, URL…';

  @override
  String get vaultListSearchEmpty => 'Nhập để bắt đầu tìm';

  @override
  String get vaultListSearchNoResult => 'Không tìm thấy mục phù hợp';

  @override
  String vaultListSearchError(String error) {
    return 'Tìm kiếm thất bại: $error';
  }

  @override
  String get vaultListSectionFavorites => 'Yêu thích';

  @override
  String get vaultListSectionOther => 'Khác';

  @override
  String vaultListErrorLoading(String error) {
    return 'Lỗi: $error';
  }

  @override
  String get vaultListTrashDialogTitle => 'Chuyển vào Thùng rác';

  @override
  String vaultListTrashDialogContent(String title) {
    return '“$title” sẽ được chuyển vào Thùng rác. Tại đó, bạn có thể khôi phục hoặc xóa vĩnh viễn mục này.';
  }

  @override
  String get vaultListTrashConfirm => 'Chuyển vào Thùng rác';

  @override
  String vaultListQuickCopyCopied(String label) {
    return 'Đã sao chép $label (tự xóa sau 30 giây)';
  }

  @override
  String vaultListQuickCopyLoadError(String error) {
    return 'Tải thất bại: $error';
  }

  @override
  String get vaultListQuickCopyNoData => 'Không thể tải dữ liệu';

  @override
  String get vaultListQuickCopyNoFields =>
      'Loại mục này không có trường sao chép nhanh';

  @override
  String get vaultListQuickCopyCopyUsername => 'Sao chép tên người dùng';

  @override
  String get vaultListQuickCopyCopyPassword => 'Sao chép mật khẩu';

  @override
  String get vaultListQuickCopyCopyTotpSecret => 'Sao chép khóa TOTP';

  @override
  String get vaultListQuickCopyCopyCardNumber => 'Sao chép số thẻ';

  @override
  String get vaultListQuickCopyCopyCvv => 'Sao chép CVV';

  @override
  String get vaultListQuickCopyLabelUsername => 'tên người dùng';

  @override
  String get vaultListQuickCopyLabelPassword => 'mật khẩu';

  @override
  String get vaultListQuickCopyLabelTotpSecret => 'khóa TOTP';

  @override
  String get vaultListQuickCopyLabelCardNumber => 'số thẻ';

  @override
  String get vaultListQuickCopyLabelCvv => 'CVV';

  @override
  String get vaultListEmptyTitle => 'Chưa có mục nào';

  @override
  String get vaultListEmptySubtitle => 'Chạm vào + để thêm mục đầu tiên';

  @override
  String get vaultListDbIntegrityTitle =>
      'Kiểm tra tính toàn vẹn của cơ sở dữ liệu thất bại';

  @override
  String get vaultListDbIntegrityContent =>
      'Cơ sở dữ liệu có thể đã bị hỏng.\n\nBạn nên khôi phục từ bản sao lưu ngay, hoặc liên hệ nhà phát triển để được trợ giúp.';

  @override
  String get vaultListDbIntegrityIgnore => 'Bỏ qua';

  @override
  String get vaultListDbIntegrityRestore => 'Khôi phục bản sao lưu';

  @override
  String get vaultListIosBackupTitle => 'Thiết lập sao lưu tự động';

  @override
  String get vaultListIosBackupContent =>
      'Để tránh mất dữ liệu nếu ứng dụng gặp sự cố hoặc bị xóa, bạn nên bật sao lưu tự động ngay bây giờ: chọn một thư mục trong ứng dụng Tệp (nên chọn thư mục trong iCloud Drive hoặc dịch vụ đám mây của bên thứ ba), các bản sao lưu được mã hóa sẽ tự động được ghi vào đó.\n\nBạn có thể thay đổi sau trong Cài đặt.';

  @override
  String get vaultListIosBackupLater => 'Để sau';

  @override
  String get vaultListIosBackupIcloud => 'Bật iCloud';

  @override
  String get vaultListIosBackupChooseDir => 'Chọn thư mục';

  @override
  String get vaultListIosIcloudUnavailable =>
      'iCloud không khả dụng trên thiết bị này. Vui lòng chọn một thư mục bên ngoài.';

  @override
  String get vaultListIosIcloudSignIn =>
      'iCloud không khả dụng. Hãy đảm bảo bạn đã đăng nhập iCloud và bật iCloud Drive. Nếu vẫn không được, bản dựng này không có quyền truy cập iCloud; hãy chọn một thư mục.';

  @override
  String get vaultListIosIcloudEnabled => 'Đã bật sao lưu iCloud Drive';

  @override
  String get vaultListIosNoDirSelected =>
      'Chưa chọn thư mục. Bạn sẽ được nhắc lại vào lần mở tiếp theo.';

  @override
  String vaultListIosDirEnabled(String dir) {
    return 'Đã bật sao lưu tự động: $dir';
  }

  @override
  String get vaultEditNavCancel => 'Hủy';

  @override
  String get vaultEditNavSave => 'Lưu';

  @override
  String get vaultEditNavTitleNew => 'Mục mới';

  @override
  String get vaultEditNavTitleEdit => 'Sửa';

  @override
  String get vaultEditDiscardTitle => 'Bỏ các thay đổi?';

  @override
  String get vaultEditDiscardContent =>
      'Bạn có thay đổi chưa lưu.\nKhông thể hoàn tác sau khi bỏ.';

  @override
  String get vaultEditDiscardKeepEditing => 'Tiếp tục sửa';

  @override
  String get vaultEditDiscardConfirm => 'Bỏ thay đổi';

  @override
  String get vaultDraftLossTitle => 'Bạn có thay đổi chưa lưu';

  @override
  String get vaultDraftLossContent =>
      'Bạn đang sửa một mục trước khi khóa và mục đó chưa được lưu.\nMở khóa để tiếp tục sửa. Nếu thoát bây giờ, các thay đổi sẽ bị mất.';

  @override
  String get vaultDraftLossStay => 'Không thoát';

  @override
  String get vaultDraftLossQuit => 'Vẫn thoát';

  @override
  String get vaultEditLeftoverTitle => 'Một số nội dung sẽ không được lưu';

  @override
  String get vaultEditLeftoverBody =>
      'Sau khi đổi loại, không còn chỗ cho những nội dung này nên chúng sẽ không được lưu:';

  @override
  String get vaultEditLeftoverSave => 'Vẫn lưu';

  @override
  String vaultEditSaveFailed(String error) {
    return 'Lưu thất bại: $error';
  }

  @override
  String get vaultEditFieldTitle => 'Tiêu đề';

  @override
  String get vaultEditFieldTitleHint => 'ví dụ: GitHub';

  @override
  String get vaultEditFieldTitleRequired => 'Vui lòng nhập tiêu đề';

  @override
  String get vaultEditTypeLogin => 'Đăng nhập';

  @override
  String get vaultEditTypeCard => 'Thẻ';

  @override
  String get vaultEditTypeIdentity => 'Danh tính';

  @override
  String get vaultEditTypeNote => 'Ghi chú';

  @override
  String get vaultEditSectionCredentials => 'Thông tin đăng nhập';

  @override
  String get vaultEditSectionNotes => 'Ghi chú';

  @override
  String get vaultEditSectionCard => 'Thẻ';

  @override
  String get vaultEditSectionIdentity => 'Danh tính';

  @override
  String get vaultEditSectionAddress => 'Địa chỉ';

  @override
  String get vaultEditSectionNoteContent => 'Ghi chú';

  @override
  String get vaultEditSectionOrganise => 'Phân loại';

  @override
  String get vaultEditFieldUsername => 'Tên người dùng';

  @override
  String get vaultEditFieldPassword => 'Mật khẩu';

  @override
  String get vaultEditFieldTotp => 'TOTP';

  @override
  String get vaultEditFieldNote => 'Ghi chú';

  @override
  String get vaultEditFieldCardholder => 'Chủ thẻ';

  @override
  String get vaultEditFieldCardNumber => 'Số thẻ';

  @override
  String get vaultEditFieldCardBrand => 'Loại thẻ';

  @override
  String get vaultEditFieldExpMonth => 'Tháng hết hạn';

  @override
  String get vaultEditFieldExpYear => 'Năm hết hạn';

  @override
  String get vaultEditFieldCvv => 'CVV';

  @override
  String get vaultEditFieldFirstName => 'Tên';

  @override
  String get vaultEditFieldLastName => 'Họ';

  @override
  String get vaultEditFieldEmail => 'Email';

  @override
  String get vaultEditFieldPhone => 'Điện thoại';

  @override
  String get vaultEditFieldAddress => 'Địa chỉ';

  @override
  String get vaultEditHintOptional => 'Tùy chọn';

  @override
  String get vaultEditHintCardholderName => 'Tên trên thẻ';

  @override
  String get vaultEditHintCardNumber => '0000 0000 0000 0000';

  @override
  String get vaultEditHintCardBrand => 'Visa / Mastercard…';

  @override
  String get vaultEditHintExpMonth => 'MM';

  @override
  String get vaultEditHintExpYear => 'YYYY';

  @override
  String get vaultEditHintCvv => '•••';

  @override
  String get vaultEditHintSecureNote => 'Nhập ghi chú được mã hóa tại đây…';

  @override
  String get vaultEditNoteRequired => 'Vui lòng nhập nội dung';

  @override
  String get vaultEditPasswordHintAutoGenerate => 'Chạm vào nút để tạo';

  @override
  String get vaultEditTotpHint => 'Quét mã QR hoặc nhập thủ công';

  @override
  String get vaultEditNotesHint => 'Thêm ghi chú…';

  @override
  String get vaultEditAddUrl => 'Thêm URL';

  @override
  String get vaultEditFieldCategory => 'Danh mục';

  @override
  String get vaultEditFieldFavorite => 'Yêu thích';

  @override
  String get vaultEditCategoryNone => 'Không có';

  @override
  String get vaultEditCategoryPickerTitle => 'Chọn danh mục';

  @override
  String get vaultEditCategoryPickerNone => 'Không có';

  @override
  String vaultDetailLoadError(String error) {
    return 'Tải thất bại: $error';
  }

  @override
  String get vaultDetailNotFound => 'Không tìm thấy mục';

  @override
  String get vaultDetailSectionCustom => 'Tùy chỉnh';

  @override
  String get vaultDetailSectionHistory => 'Lịch sử';

  @override
  String get vaultDetailFieldWebsite => 'Trang web';

  @override
  String get vaultDetailFieldExpiry => 'Hết hạn';

  @override
  String get vaultDetailFieldName => 'Tên';

  @override
  String get vaultDetailFieldContent => 'Nội dung';

  @override
  String get vaultDetailTotpInvalidKey => 'Khóa không hợp lệ';

  @override
  String vaultDetailCopiedAutoClear(String label) {
    return 'Đã sao chép $label (tự xóa sau 30 giây)';
  }

  @override
  String get vaultDetailHistoryLastUsed => 'Dùng lần cuối';

  @override
  String get vaultDetailHistoryModified => 'Đã sửa';

  @override
  String get vaultDetailHistoryCreated => 'Đã tạo';

  @override
  String get vaultDetailTimeJustNow => 'vừa xong';

  @override
  String get vaultDetailMoreTooltip => 'Thêm';

  @override
  String get vaultTrashTitle => 'Thùng rác';

  @override
  String get vaultTrashEmpty => 'Dọn sạch';

  @override
  String get vaultTrashBannerText => 'Các mục sẽ tự động bị xóa sau 30 ngày.';

  @override
  String get vaultTrashEmptyTitle => 'Thùng rác trống';

  @override
  String vaultTrashDaysLeft(int days) {
    return 'Còn $days ngày';
  }

  @override
  String get vaultTrashMenuRestore => 'Khôi phục';

  @override
  String get vaultTrashMenuDelete => 'Xóa vĩnh viễn';

  @override
  String get vaultTrashMenuTooltip => 'Thao tác';

  @override
  String get vaultTrashConfirmEmptyTitle => 'Dọn sạch Thùng rác';

  @override
  String get vaultTrashConfirmEmptyContent =>
      'Tất cả các mục trong Thùng rác sẽ bị xóa vĩnh viễn và không thể khôi phục.';

  @override
  String get vaultTrashConfirmEmptyAction => 'Dọn sạch';

  @override
  String get vaultTrashConfirmDeleteTitle => 'Xóa vĩnh viễn';

  @override
  String vaultTrashConfirmDeleteContent(String title) {
    return '“$title” sẽ bị xóa vĩnh viễn và không thể khôi phục.';
  }

  @override
  String vaultTrashRestoredSnack(String title) {
    return 'Đã khôi phục “$title”';
  }

  @override
  String vaultTrashDeletedSnack(String title) {
    return 'Đã xóa vĩnh viễn “$title”';
  }

  @override
  String vaultTrashLoadError(String error) {
    return 'Tải thất bại: $error';
  }

  @override
  String get vaultHealthTitle => 'Tình trạng mật khẩu';

  @override
  String vaultHealthScanError(String error) {
    return 'Quét thất bại: $error';
  }

  @override
  String get vaultHealthScanning => 'Đang quét kho mật khẩu…';

  @override
  String get vaultHealthHeadlineAllClear => 'Mọi thứ ổn';

  @override
  String get vaultHealthHeadlineGood => 'Khá tốt, nhưng…';

  @override
  String get vaultHealthHeadlineNeedsAttention => 'Cần chú ý';

  @override
  String get vaultHealthScoreOf100 => 'TRÊN 100';

  @override
  String vaultHealthIssuesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mục',
    );
    return '$_temp0';
  }

  @override
  String vaultHealthNeedsAttentionDetail(int issues, int total) {
    return '$issues trên $total mục cần chú ý.';
  }

  @override
  String get vaultHealthStatWeak => 'Yếu';

  @override
  String get vaultHealthStatReused => 'Dùng lại';

  @override
  String get vaultHealthKindWeak => 'Yếu';

  @override
  String get vaultHealthKindReused => 'Dùng lại';

  @override
  String get vaultHealthKindUnreadable => 'Không đọc được';

  @override
  String get vaultHealthAllClearTitle => 'Mọi thứ ổn';

  @override
  String get vaultHealthAllClearSubtitle =>
      'Không tìm thấy mật khẩu yếu hoặc dùng lại';

  @override
  String get vaultTotpNavCancel => 'Hủy';

  @override
  String get vaultTotpTitle => 'Quét mã QR';

  @override
  String get vaultTotpFrameHint => 'Đặt mã vào trong khung';

  @override
  String get vaultTotpEnterManually => 'Nhập khóa thủ công';

  @override
  String get vaultIconTitle => 'Chọn biểu tượng';

  @override
  String get vaultIconSearchHint => 'Tìm kiếm';

  @override
  String get vaultIconTabBrands => 'Thương hiệu';

  @override
  String get vaultIconTabUpload => 'Tải lên';

  @override
  String get vaultIconCurrentLabel => 'Hiện tại';

  @override
  String get vaultIconPickFromGallery => 'Chọn từ thư viện ảnh';

  @override
  String get vaultIconAutoCrop => 'Tự động cắt thành hình vuông';

  @override
  String get vaultIconSelectButton => 'Chọn ảnh';

  @override
  String vaultIconUploadError(String error) {
    return 'Xử lý ảnh thất bại: $error';
  }

  @override
  String get vaultIconResetToAuto => 'Đặt lại tự động';

  @override
  String get vaultIconNoMatch => 'Không tìm thấy thương hiệu phù hợp';

  @override
  String get vaultIconCropTitle => 'Cắt biểu tượng';

  @override
  String get catTitle => 'Danh mục';

  @override
  String catCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count danh mục',
    );
    return '$_temp0';
  }

  @override
  String catItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mục',
    );
    return '$_temp0';
  }

  @override
  String get catEmptyTitle => 'Chưa có danh mục nào';

  @override
  String get catEmptyAddFirst => 'Thêm danh mục đầu tiên';

  @override
  String get catDialogTitleNew => 'Danh mục mới';

  @override
  String get catDialogTitleEdit => 'Sửa danh mục';

  @override
  String get catFieldNameLabel => 'Tên danh mục';

  @override
  String get catFieldNameHint => 'ví dụ: Công việc';

  @override
  String get catSectionIcon => 'Biểu tượng';

  @override
  String get catSectionColor => 'Màu';

  @override
  String get catDeleteTitle => 'Xóa danh mục';

  @override
  String catDeleteContent(String name) {
    return 'Xóa danh mục “$name”? Các mục trong danh mục này sẽ trở thành chưa phân loại.';
  }

  @override
  String get genTitle => 'Trình tạo';

  @override
  String get genCopiedSnack => 'Đã sao chép · tự xóa sau 30 giây';

  @override
  String get genGeneratedLabel => 'Đã tạo';

  @override
  String genWordCount(int count) {
    return '$count từ';
  }

  @override
  String genEntropyHint(int chars, int bits) {
    return '$chars ký tự · entropy $bits bit';
  }

  @override
  String get genStrengthLabel => 'Độ mạnh';

  @override
  String get genModeRandom => 'Ngẫu nhiên';

  @override
  String get genModePassphrase => 'Cụm mật khẩu';

  @override
  String get genModePassword => 'Mật khẩu';

  @override
  String get genModePin => 'PIN';

  @override
  String get genLength => 'Độ dài';

  @override
  String get genWords => 'Số từ';

  @override
  String get genUppercase => 'Chữ hoa';

  @override
  String get genLowercase => 'Chữ thường';

  @override
  String get genDigits => 'Chữ số';

  @override
  String get genSymbols => 'Ký hiệu';

  @override
  String get genSeparatorLabel => 'Dấu phân cách';

  @override
  String get genSepHyphen => 'Gạch nối';

  @override
  String get genSepUnderscore => 'Gạch dưới';

  @override
  String get genSepDot => 'Dấu chấm';

  @override
  String get genSepSpace => 'Dấu cách';

  @override
  String genHistoryTitle(int count) {
    return 'Gần đây · $count';
  }

  @override
  String get genClearHistory => 'Xóa lịch sử';

  @override
  String get genUsePassword => 'Dùng';

  @override
  String get genUseTooltip => 'Dùng mật khẩu này';

  @override
  String get genSheetTitle => 'Tạo mật khẩu';

  @override
  String get settingsAutoLockPickerTitle => 'TỰ ĐỘNG KHÓA';

  @override
  String get settingsTimeout30s => '30 giây';

  @override
  String get settingsTimeout1m => '1 phút';

  @override
  String get settingsTimeout5m => '5 phút';

  @override
  String get settingsTimeout15m => '15 phút';

  @override
  String get settingsTimeoutNever => 'Không bao giờ';

  @override
  String get settingsAutoLock => 'Tự động khóa';

  @override
  String get settingsHealthReport => 'Báo cáo tình trạng';

  @override
  String get settingsChangeMasterPassword => 'Đổi mật khẩu chính';

  @override
  String get settingsRebindBiometrics => 'Thiết lập lại sinh trắc học';

  @override
  String get settingsChangePwdTitle => 'Đổi mật khẩu chính';

  @override
  String get settingsChangePwdCurrentLabel => 'Mật khẩu hiện tại';

  @override
  String get settingsChangePwdCurrentRequired =>
      'Vui lòng nhập mật khẩu hiện tại';

  @override
  String get settingsChangePwdNewLabel => 'Mật khẩu mới';

  @override
  String get settingsChangePwdConfirmLabel => 'Xác nhận mật khẩu mới';

  @override
  String get settingsChangePwdInputHint => 'Nhập mật khẩu';

  @override
  String get settingsChangePwdSuccess => 'Đã cập nhật mật khẩu chính';

  @override
  String get settingsBackupFolder => 'Thư mục sao lưu';

  @override
  String get settingsBackupNow => 'Sao lưu ngay';

  @override
  String get settingsResetToDefaultFolder => 'Đặt lại thư mục mặc định';

  @override
  String get settingsCompleteIosSetup => 'Hoàn tất thiết lập iOS';

  @override
  String get settingsBackupNowUnlockFirst =>
      'Vui lòng mở khóa kho mật khẩu trước';

  @override
  String get settingsBackupSuccess => 'Đã sao lưu xong';

  @override
  String get settingsBackupFailed =>
      'Sao lưu thất bại. Hãy kiểm tra quyền thư mục hoặc kết nối đám mây';

  @override
  String get settingsAutoBackupDirSet =>
      'Đã đặt thư mục sao lưu. Đã bật sao lưu tự động trên iOS';

  @override
  String get settingsAutoBackupDirSetGeneric => 'Đã đặt thư mục sao lưu';

  @override
  String get settingsPickFolderDialogTitle => 'Chọn thư mục sao lưu';

  @override
  String get settingsBackupDirCleared =>
      'Đã ngừng sao lưu vào thư mục này. Sao lưu tự động chỉ tiếp tục sau khi bạn thiết lập lại';

  @override
  String get settingsBackupDirClearedGeneric =>
      'Đã khôi phục thư mục sao lưu mặc định';

  @override
  String get settingsSandboxWarningTitle =>
      'Cảnh báo: thư mục nằm trong hộp cát của ứng dụng';

  @override
  String get settingsSandboxWarningContent =>
      'Thư mục bạn chọn nằm trong hộp cát (sandbox) của ứng dụng này. Gỡ cài đặt hoặc cài đặt lại ứng dụng sẽ xóa vĩnh viễn tất cả các tệp sao lưu.\n\nVui lòng chọn một thư mục bên ngoài ứng dụng, ví dụ:\n• macOS: ~/Documents, ổ đĩa ngoài, iCloud Drive\n• Android: Tải xuống, Documents hoặc thư mục công khai trên thẻ SD\n• iOS: dùng ứng dụng Tệp để chọn một thư mục trong iCloud Drive hoặc bên ngoài ứng dụng\n\nVẫn dùng thư mục này?';

  @override
  String get settingsSandboxWarningUseAnyway => 'Vẫn dùng';

  @override
  String get settingsIosAutoBackupSetupTitle => 'Bật sao lưu tự động trên iOS';

  @override
  String get settingsIosAutoBackupSetupContent =>
      'Để tránh việc hệ thống xóa sạch thư mục Tài liệu mặc định khi ứng dụng bị gỡ cài đặt hoặc cài đặt lại, sao lưu tự động trên iOS cần thiết lập một lần.\n\nChọn một trong các cách sau:\n1. Chọn một thư mục bên ngoài hộp cát của ứng dụng (khuyên dùng iCloud Drive)\n2. Bật sao lưu đám mây iCloud Drive';

  @override
  String get settingsIosAutoBackupSetupEnableIcloud => 'Bật iCloud';

  @override
  String get settingsIosAutoBackupSetupChooseFolder => 'Chọn thư mục';

  @override
  String get iosBackupWirelessDataNote =>
      'Sau khi bạn chọn thư mục, iOS có thể hỏi có cho phép dùng dữ liệu không dây hay không. Hệ thống hiển thị thông báo này khi truy cập thư mục; bản sao lưu chỉ được ghi vào thư mục bạn đã chọn, và bước này không cần kết nối mạng.';

  @override
  String get settingsBannerIosNotConfigured =>
      'Sao lưu tự động trên iOS chưa được bật. Trước tiên, bạn phải chọn một thư mục bên ngoài hộp cát của ứng dụng hoặc bật sao lưu đám mây.';

  @override
  String get settingsBannerAndroidDefault =>
      'Khi chưa thiết lập thư mục, sao lưu tự động sẽ ghi vào “PasswordVault Backups” trong thư mục Tải xuống của hệ thống, thư mục này vẫn được giữ lại sau khi gỡ cài đặt. Bản sao lưu sẽ mất nếu điện thoại bị mất hoặc được khôi phục cài đặt gốc, vì vậy thỉnh thoảng hãy sao chép các tệp sao lưu sang máy tính hoặc ổ đám mây.';

  @override
  String get settingsBannerIosCloudOnly =>
      'Trên iOS, sao lưu tự động cục bộ yêu cầu chọn một thư mục bên ngoài qua ứng dụng Tệp. Hiện chỉ bật sao lưu đám mây; hãy cân nhắc chọn thêm một thư mục bên ngoài làm lớp bảo vệ thứ hai.';

  @override
  String get settingsBannerDefault =>
      'Khi chưa thiết lập thư mục, bản sao lưu được ghi vào vị trí mặc định. Bạn nên bật thêm sao lưu đám mây hoặc chọn một thư mục bên ngoài ứng dụng.';

  @override
  String get settingsBannerSandboxWarning =>
      '⚠ Thư mục sao lưu hiện tại nằm trong hộp cát của ứng dụng. Gỡ cài đặt hoặc cài đặt lại ứng dụng sẽ xóa tất cả các bản sao lưu. Hãy chuyển sang thư mục bên ngoài hộp cát hoặc bật sao lưu đám mây.';

  @override
  String get settingsBackupDirDetailNotConfigured => 'Chưa thiết lập';

  @override
  String get settingsBackupDirDetailNoLocalFolder => 'Chưa chọn thư mục cục bộ';

  @override
  String get settingsBackupDirDetailDefault => 'Mặc định';

  @override
  String get settingsBackupDirDetailLoading => 'Đang tải…';

  @override
  String get settingsICloudUploaded => 'Bản sao lưu mới nhất đã có trên iCloud';

  @override
  String get settingsICloudUploading =>
      'Đã lưu trên thiết bị này, đang chờ tải lên';

  @override
  String get settingsICloudQuotaExceeded =>
      'iCloud đã đầy. Chưa tải lên bản sao lưu mới nhất';

  @override
  String get settingsICloudUploadFailed =>
      'Không thể tải lên bản sao lưu mới nhất';

  @override
  String get settingsICloudBackupMissing =>
      'Thiếu bản sao lưu mới nhất. Hãy sao lưu ngay';

  @override
  String get settingsICloudBackup => 'Sao lưu iCloud Drive';

  @override
  String get settingsICloudUnavailableHint =>
      'Không khả dụng. Hãy bật iCloud Drive trong Cài đặt của iOS rồi quay lại đây';

  @override
  String get settingsICloudUnavailable =>
      'iCloud không khả dụng. Hãy đảm bảo bạn đã đăng nhập iCloud và bật iCloud Drive. Nếu vẫn không được, bản dựng này không có quyền truy cập iCloud; hãy dùng thư mục sao lưu.';

  @override
  String get settingsICloudEnabled => 'Đã bật sao lưu iCloud Drive';

  @override
  String get settingsICloudDisabledIosWarning =>
      'Đã tắt sao lưu iCloud Drive. Sao lưu tự động trên iOS hiện đã tạm dừng';

  @override
  String get settingsICloudDisabled => 'Đã tắt sao lưu iCloud Drive';

  @override
  String get settingsGDriveSignInCanceled => 'Chưa hoàn tất đăng nhập Google';

  @override
  String get settingsGDrivePermissionNeeded =>
      'Chưa cấp quyền truy cập Drive. Hãy thử lại và đánh dấu ô Google Drive trên trang của Google';

  @override
  String get settingsGDrivePermissionMissing =>
      'Không có quyền truy cập Drive. Chạm để cấp lại quyền';

  @override
  String get settingsGDriveQuotaExceeded =>
      'Google Drive đã đầy. Chưa tải lên bản sao lưu mới nhất';

  @override
  String get settingsGDriveOffline =>
      'Không kết nối được với Google. Hãy kiểm tra mạng';

  @override
  String get settingsGDriveUploadFailed =>
      'Yêu cầu gần nhất tới Google Drive thất bại. Chạm vào “Sao lưu ngay” để thử lại';

  @override
  String get settingsGDriveDisabledIosWarning =>
      'Đã tắt sao lưu Google Drive. Sao lưu tự động trên iOS hiện đã tạm dừng';

  @override
  String get settingsGDriveBackup => 'Sao lưu Google Drive';

  @override
  String get settingsGDriveConnected => 'Đã kết nối';

  @override
  String get settingsGDriveSignInRequired => 'Cần đăng nhập Google';

  @override
  String get settingsGDriveSignInFailed =>
      'Đăng nhập Google thất bại. Vui lòng thử lại';

  @override
  String get settingsGDriveEnabled => 'Đã bật sao lưu Google Drive';

  @override
  String get settingsGDriveDisabled => 'Đã tắt sao lưu Google Drive';

  @override
  String get settingsExportEncryptedBackup => 'Xuất bản sao lưu được mã hóa';

  @override
  String get settingsImportBackup => 'Nhập từ tệp .pvbak';

  @override
  String get settingsExportBackupHint =>
      'Được bảo vệ bằng mật khẩu chính hiện tại của bạn';

  @override
  String get settingsImportBackupHint =>
      'Nhập mật khẩu chính đã dùng lúc sao lưu';

  @override
  String get settingsImportBitwarden => 'Nhập từ CSV của Bitwarden';

  @override
  String get settingsExportCsv => 'Xuất dưới dạng CSV';

  @override
  String get settingsExportCsvTitle => 'Xuất CSV văn bản thuần';

  @override
  String get settingsExportCsvContent =>
      'Tệp CSV sẽ chứa tất cả mật khẩu ở dạng văn bản thuần (bao gồm tên người dùng, mật khẩu và khóa TOTP).\n\nChỉ làm việc này trong môi trường an toàn. Xóa tệp ngay sau khi xuất và không truyền tệp qua các kênh không an toàn.';

  @override
  String get settingsExportCsvConfirm => 'Xuất';

  @override
  String get settingsExportSubject => 'Bản xuất CSV của Keystow';

  @override
  String get settingsExportJson => 'Xuất dưới dạng JSON';

  @override
  String get settingsExportJsonSubtitle =>
      'Bao gồm thẻ và danh tính; có thể nhập lại';

  @override
  String get settingsExportJsonContent =>
      'Tệp JSON sẽ chứa mọi mục ở dạng văn bản thuần: tên người dùng, mật khẩu, khóa TOTP, số thẻ và mã bảo mật, danh tính và ghi chú.\n\nChỉ làm việc này trong môi trường an toàn. Xóa tệp ngay sau khi xuất và không truyền tệp qua các kênh không an toàn.';

  @override
  String get settingsExportJsonNotIncluded =>
      'Không bao gồm các mục trong Thùng rác và biểu tượng tùy chỉnh. Để chuyển toàn bộ sang thiết bị mới, hãy dùng bản sao lưu được mã hóa.';

  @override
  String get settingsExportJsonSubject => 'Bản xuất JSON của Keystow';

  @override
  String settingsExportFailed(String error) {
    return 'Xuất thất bại: $error';
  }

  @override
  String get settingsImportModeTitle => 'Chọn cách nhập';

  @override
  String get settingsImportModeContent =>
      'Khôi phục ghi đè: các mục trong bản sao lưu sẽ ghi đè dữ liệu hiện có; các mục chỉ có trong kho mật khẩu hiện tại được giữ lại.\n\nGộp bổ sung: chỉ nhập các mục chưa có trong kho mật khẩu; các mục đã có sẽ được bỏ qua.';

  @override
  String get settingsImportModeAppend => 'Gộp bổ sung';

  @override
  String get settingsImportModeOverwrite => 'Khôi phục ghi đè';

  @override
  String get settingsImportPasswordTitle =>
      'Nhập mật khẩu chính của bản sao lưu';

  @override
  String get settingsImportPasswordLabel => 'Mật khẩu chính';

  @override
  String get settingsImportOk => 'OK';

  @override
  String get settingsImportReadFileFailed => 'Không thể đọc tệp';

  @override
  String get settingsImportUnlockFirst => 'Vui lòng mở khóa kho mật khẩu trước';

  @override
  String get settingsImportProgress => 'Đang nhập…';

  @override
  String settingsImportProgressCount(int current, int total) {
    return '$current / $total mục';
  }

  @override
  String get settingsImportAnalyzing => 'Đang phân tích tệp…';

  @override
  String settingsImportBitwardenFailed(String error) {
    return 'Nhập thất bại: $error';
  }

  @override
  String settingsImportSuccess(
      int added, String replaced, String skipped, String errors) {
    return 'Đã khôi phục bản sao lưu: thêm $added$replaced$skipped$errors';
  }

  @override
  String settingsImportSuccessReplaced(int n) {
    return ', ghi đè $n';
  }

  @override
  String settingsImportSuccessSkipped(int n) {
    return ', bỏ qua $n';
  }

  @override
  String settingsImportSuccessErrors(int n) {
    return ', thất bại $n';
  }

  @override
  String settingsImportBitwardenSuccess(
      int imported, String skipped, String errors) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: 'Đã nhập $imported mục$skipped$errors',
    );
    return '$_temp0';
  }

  @override
  String settingsImportLostPasskeys(int n) {
    return 'Khóa truy cập (passkey) của $n mục chưa được nhập. Hãy giữ lại kho mật khẩu cũ, nếu không bạn có thể không đăng nhập được vào các tài khoản này.';
  }

  @override
  String settingsImportLostAttachments(int n) {
    return '$n mục có tệp đính kèm nhưng các tệp chưa được nhập. Hãy giữ lại các tệp gốc.';
  }

  @override
  String get settingsVersionTitle => 'Phiên bản';

  @override
  String vaultDetailTimeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phút trước',
    );
    return '$_temp0';
  }

  @override
  String vaultDetailTimeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giờ trước',
    );
    return '$_temp0';
  }

  @override
  String routerLoadFailed(String error) {
    return 'Tải thất bại: $error';
  }

  @override
  String get routerItemNotFound => 'Mục không tồn tại hoặc đã bị xóa';

  @override
  String routerPageNotFound(String error) {
    return 'Không tìm thấy trang: $error';
  }

  @override
  String get brandCatPopular => 'Phổ biến';

  @override
  String get brandCatCnSocial => 'Mạng xã hội & nhắn tin (Trung Quốc)';

  @override
  String get brandCatCnShopping => 'Mua sắm & đời sống (Trung Quốc)';

  @override
  String get brandCatCnFinance => 'Tài chính (Trung Quốc)';

  @override
  String get brandCatGlobalTech => 'Công nghệ toàn cầu';

  @override
  String get brandCatGlobalSocial => 'Nhắn tin toàn cầu';

  @override
  String get brandCatGlobalFinance => 'Tài chính toàn cầu';

  @override
  String get brandCatGlobalShopping => 'Mua sắm toàn cầu';

  @override
  String get brandCatGlobalMedia => 'Phát trực tuyến & tin tức';

  @override
  String get brandCatTravel => 'Du lịch';

  @override
  String get brandCatFood => 'Ăn uống & giao đồ ăn';

  @override
  String get brandCatCloud => 'Đám mây';

  @override
  String get brandCatEmail => 'Email';

  @override
  String get brandCatGaming => 'Trò chơi';

  @override
  String get brandCatSecurity => 'Bảo mật & công cụ';

  @override
  String get vaultErrorSetupFailed =>
      'Khởi tạo kho mật khẩu thất bại, vui lòng thử lại';

  @override
  String get vaultErrorUnlockUnknown =>
      'Kho mật khẩu gặp lỗi, vui lòng thử lại sau';

  @override
  String get vaultErrorBiometricFailed =>
      'Mở khóa bằng sinh trắc học thất bại, vui lòng dùng mật khẩu chính';

  @override
  String get vaultEditDraftRestored =>
      'Đã khôi phục các chỉnh sửa bạn chưa lưu trước khi kho mật khẩu bị khóa';

  @override
  String get vaultErrorBiometricNeedsPassword =>
      'Bản cập nhật này cần bạn mở khóa một lần bằng mật khẩu chính. Sau đó, mở khóa bằng sinh trắc học sẽ hoạt động trở lại.';

  @override
  String get vaultErrorOldPasswordWrong => 'Mật khẩu hiện tại không đúng';

  @override
  String get vaultErrorSaveNewMasterFailed => 'Lưu mật khẩu chính mới thất bại';

  @override
  String get vaultErrorChangeMasterRollbackFailed =>
      'Đổi mật khẩu chính thất bại và việc khôi phục trạng thái cũ chưa hoàn tất, vui lòng kiểm tra dữ liệu ngay';

  @override
  String get vaultErrorChangeMasterRolledBack =>
      'Đổi mật khẩu chính thất bại, dữ liệu đã được khôi phục về trạng thái trước đó';

  @override
  String get vaultErrorBackupCorrupted =>
      'Tệp sao lưu bị hỏng hoặc không phải bản sao lưu được hỗ trợ';

  @override
  String get authLockBiometricReason =>
      'Xác minh danh tính để mở khóa kho mật khẩu';

  @override
  String get settingsExportShareSubject => 'Bản sao lưu Keystow';

  @override
  String get vaultDetailOpenUrlFailed => 'Không thể mở liên kết này';

  @override
  String get vaultEditLabelUrl => 'URL';

  @override
  String get vaultEditLabelTotp => 'TOTP';

  @override
  String get vaultEditLabelCvv => 'CVV';

  @override
  String get vaultTotpUnsupportedCode =>
      'Mã QR này không được hỗ trợ. Hãy quét mã TOTP xác thực hai yếu tố.';

  @override
  String get catNameRequired => 'Nhập tên danh mục';

  @override
  String get catNameDuplicate => 'Đã có danh mục trùng tên';

  @override
  String catDeleteFailed(String error) {
    return 'Xóa thất bại: $error';
  }

  @override
  String settingsBannerLastBackupFailed(String targets) {
    return '⚠ Lần sao lưu gần nhất thất bại ($targets), nên các thay đổi gần đây có thể chưa được sao lưu. Hãy kiểm tra quyền thư mục sao lưu hoặc kết nối đám mây, rồi chạm vào “Sao lưu ngay” để thử lại.';
  }

  @override
  String get settingsExportCsvNotIncluded =>
      'Không bao gồm thẻ, danh tính và các mục trong Thùng rác, vì định dạng CSV của Bitwarden không hỗ trợ chúng.';

  @override
  String get settingsBackupDirInsideApp =>
      'Không thể dùng thư mục của chính ứng dụng: bản sao lưu ở đó sẽ bị xóa khi gỡ cài đặt ứng dụng. Hãy chọn iCloud Drive hoặc một thư mục khác trong Trên iPhone.';

  @override
  String settingsImportInterrupted(int imported, int total) {
    return 'Việc nhập bị gián đoạn do tự động khóa: đã nhập $imported trên $total dòng. Hãy nhập lại cùng tệp đó để hoàn tất; các mục đã nhập sẽ được bỏ qua.';
  }

  @override
  String get settingsImportBackupInterrupted =>
      'Việc khôi phục bị gián đoạn do tự động khóa và chưa hoàn tất. Vui lòng nhập lại.';

  @override
  String get vaultEditAddCustomField => 'Thêm trường tùy chỉnh';

  @override
  String get vaultEditCustomFieldNameHint => 'Tên trường';

  @override
  String get vaultEditCustomFieldValueHint => 'Giá trị';

  @override
  String get vaultEditCustomFieldHide => 'Ẩn ở trang chi tiết';

  @override
  String get vaultEditExpMonthInvalid => 'Tháng hết hạn phải từ 1 đến 12';

  @override
  String get vaultEditExpYearInvalid => 'Năm hết hạn phải có 2 hoặc 4 chữ số';

  @override
  String get vaultEditKeyboardNext => 'Tiếp';

  @override
  String get vaultEditKeyboardDone => 'Xong';

  @override
  String get settingsRebindBiometricsDone =>
      'Đã thiết lập lại mở khóa bằng sinh trắc học';

  @override
  String get bioPromptTitle => 'Xác minh danh tính';

  @override
  String get bioPromptHint => 'Xác minh sinh trắc học của bạn';

  @override
  String get bioNotRecognized => 'Không nhận dạng được. Hãy thử lại.';

  @override
  String get bioSuccess => 'Đã xác minh';

  @override
  String get bioRequiredTitle => 'Cần sinh trắc học';

  @override
  String get bioScreenLockRequiredTitle => 'Cần khóa màn hình';

  @override
  String get bioScreenLockSetupDescription =>
      'Hãy thiết lập khóa màn hình trong cài đặt hệ thống trước.';

  @override
  String get bioGoToSettings => 'Đi tới cài đặt';

  @override
  String get bioGoToSettingsDescription =>
      'Thiết bị này chưa đăng ký sinh trắc học nào. Hãy thêm trong cài đặt hệ thống.';

  @override
  String get bioLockedOut =>
      'Sinh trắc học đã bị khóa do thử sai quá nhiều lần. Hãy khóa thiết bị rồi mở khóa bằng mật mã để dùng lại.';

  @override
  String get commonErrorGeneric => 'Đã xảy ra lỗi. Vui lòng thử lại.';

  @override
  String get vaultErrorBackupWrongPassword => 'Sai mật khẩu sao lưu';

  @override
  String get vaultErrorBackupNewerVersion =>
      'Bản sao lưu này được tạo bởi phiên bản ứng dụng mới hơn. Hãy cập nhật ứng dụng trước.';

  @override
  String get lockForgotPasswordLink => 'Quên mật khẩu chính?';

  @override
  String get lockForgotTitle => 'Quên mật khẩu chính';

  @override
  String get lockForgotNoRecoveryTitle =>
      'Không thể khôi phục mật khẩu chính của bạn';

  @override
  String get lockForgotNoRecoveryBody =>
      'Chỉ bạn biết mật khẩu chính của mình. Ứng dụng không lưu trữ hay tải lên mật khẩu này, và nhà phát triển không thể xem hay đặt lại nó. Không có nó, kho mật khẩu trên thiết bị này không thể mở được.';

  @override
  String lockForgotBiometricBody(String item) {
    return 'Nếu khuôn mặt hoặc vân tay vẫn mở khóa được Keystow, hãy mở khóa trước, rồi chọn “$item” trong Cài đặt. Bạn có thể nhập tệp đó vào kho mật khẩu mới. Đừng dùng bản sao lưu được mã hóa: bản đó cần mật khẩu chính mà bạn đã quên.';
  }

  @override
  String get lockForgotRestoreTitle =>
      'Bạn có thể xóa dữ liệu và khôi phục từ bản sao lưu';

  @override
  String get lockForgotRestoreBody =>
      'Nếu đã sao lưu, hãy xóa dữ liệu trên thiết bị này (gỡ cài đặt rồi cài đặt lại ứng dụng; trên Android, bạn cũng có thể xóa dữ liệu của ứng dụng trong cài đặt hệ thống), tạo kho mật khẩu mới, rồi khôi phục từ bản sao lưu. Mọi thứ trên thiết bị này chưa được sao lưu sẽ bị mất.';

  @override
  String get lockForgotRestoreIosBody =>
      'Nếu bản sao lưu nằm trong thư mục Keystow của ứng dụng Tệp, hãy chuyển sang nơi khác trước. Gỡ cài đặt ứng dụng sẽ xóa luôn thư mục đó.';

  @override
  String get lockForgotDesktopTitle =>
      'Bạn có thể tạo kho mật khẩu mới và khôi phục từ bản sao lưu';

  @override
  String get lockForgotDesktopBody =>
      'Trên máy tính này, gỡ cài đặt ứng dụng không xóa dữ liệu. Nếu đã sao lưu, hãy thoát hẳn Keystow, đổi tên thư mục bên dưới và giữ lại. Đừng xóa thư mục đó. Mở lại Keystow, tạo kho mật khẩu mới, rồi khôi phục từ bản sao lưu. Những gì chưa sao lưu vẫn nằm trong thư mục đã đổi tên, phòng khi bạn nhớ ra mật khẩu chính.';

  @override
  String get lockForgotDesktopFolder => 'Thư mục dữ liệu';

  @override
  String get lockForgotBackupTitle =>
      'Khôi phục bản sao lưu cần mật khẩu chính đã dùng khi tạo bản đó';

  @override
  String get lockForgotBackupBody =>
      'Bản sao lưu được mã hóa bằng mật khẩu chính đang dùng tại thời điểm tạo, và bạn cần mật khẩu đó để khôi phục. Nếu bản sao lưu được tạo bằng mật khẩu bạn đã quên, bản sao lưu đó cũng không thể khôi phục.';

  @override
  String get lockForgotBack => 'Quay lại mở khóa';

  @override
  String get lockShowPassword => 'Hiện mật khẩu';

  @override
  String get lockHidePassword => 'Ẩn mật khẩu';

  @override
  String get setupNoRecoveryTitle => 'Hãy nhớ mật khẩu chính';

  @override
  String get setupNoRecoveryBody =>
      'Không thể khôi phục hay đặt lại mật khẩu chính. Nếu quên, bạn sẽ không mở được kho mật khẩu lẫn các bản sao lưu được mã hóa bằng nó. Hãy ghi lại và cất ở nơi an toàn.';

  @override
  String get setupWeakTitle => 'Mật khẩu chính này yếu';

  @override
  String get setupWeakBody =>
      'Mật khẩu chính này dễ đoán: bất kỳ ai có được thiết bị hoặc tệp sao lưu của bạn đều có thể thử mật khẩu ngoại tuyến bao nhiêu lần tùy thích. Hãy dùng từ 12 ký tự trở lên kết hợp chữ hoa, chữ thường, chữ số và ký hiệu, hoặc vài từ ngẫu nhiên.';

  @override
  String get setupWeakUseAnyway => 'Vẫn dùng';

  @override
  String get setupWeakChange => 'Đổi mật khẩu';

  @override
  String get setupHaveBackup => 'Đã có bản sao lưu? Khôi phục ngay';

  @override
  String get appErrorTitle => 'Đã xảy ra lỗi ở đây';

  @override
  String get appErrorBody =>
      'Không thể hiển thị phần này của màn hình. Hãy quay lại và thử lại; nếu vẫn tiếp diễn, hãy khởi động lại ứng dụng.';

  @override
  String get settingsLastBackupLocal => 'Sao lưu cục bộ gần nhất';

  @override
  String get settingsLastBackupICloud => 'Sao lưu iCloud gần nhất';

  @override
  String get settingsLastBackupGDrive => 'Sao lưu Google Drive gần nhất';

  @override
  String get settingsLastBackupNever => 'Chưa bao giờ';

  @override
  String get settingsBackupLocalFailed =>
      'Sao lưu cục bộ thất bại. Hãy kiểm tra quyền của thư mục sao lưu.';

  @override
  String get settingsBackupICloudFailed =>
      'Sao lưu iCloud thất bại. Hãy kiểm tra đăng nhập iCloud và dung lượng lưu trữ.';

  @override
  String get settingsBackupGDriveFailed =>
      'Sao lưu Google Drive thất bại. Xem lý do ở dòng Google Drive trong Cài đặt.';

  @override
  String get settingsBackupTargetLocal => 'cục bộ';

  @override
  String get settingsBackupTargetSeparator => ', ';

  @override
  String get settingsBackupUpToDate =>
      'Không có gì thay đổi kể từ lần sao lưu gần nhất. Bản sao lưu đã mới nhất.';

  @override
  String get settingsBackupInProgress => 'Đang sao lưu…';

  @override
  String get settingsGDriveSessionExpired =>
      'Đã đăng xuất. Chạm để đăng nhập lại';

  @override
  String get settingsGDriveChecking => 'Đang kiểm tra…';

  @override
  String settingsBackupAfterSetup(String setting, String result) {
    return '$setting. $result';
  }

  @override
  String restoreBackupInfo(String time, int count) {
    return 'Bản sao lưu lúc $time\n$count mục';
  }

  @override
  String restoreBackupInfoTrash(int n) {
    return ' ($n trong Thùng rác)';
  }

  @override
  String get restoreBackupTimeUnknown => 'không rõ thời gian';

  @override
  String get restoreWrongPasswordRetry =>
      'Sai mật khẩu. Hãy nhập mật khẩu chính đã dùng khi tạo bản sao lưu này.';

  @override
  String restoreFailedTitlesTitle(int n) {
    return 'Không thể khôi phục $n mục';
  }

  @override
  String restoreFailedTitlesMore(int n) {
    return '…và $n mục khác';
  }

  @override
  String get restoreTitle => 'Khôi phục từ bản sao lưu';

  @override
  String get restoreIntro =>
      'Chọn bản sao lưu để khôi phục. Bạn sẽ cần mật khẩu chính đã dùng khi tạo bản sao lưu.';

  @override
  String get restoreNoVaultTitle => 'Hãy tạo kho mật khẩu trước';

  @override
  String get restoreNoVaultAction => 'Đặt mật khẩu chính';

  @override
  String get restoreSectionLocal => 'Thư mục sao lưu';

  @override
  String get restoreSectionICloud => 'iCloud Drive';

  @override
  String get restoreEmpty => 'Không tìm thấy bản sao lưu nào';

  @override
  String get restoreEmptyReinstallHint =>
      'Nếu bạn đã cài đặt lại ứng dụng, các bản sao lưu trước đây vẫn còn trên điện thoại này — chỉ là Android không cho ứng dụng liệt kê chúng. Chạm vào “Chọn tệp sao lưu khác…” bên dưới và chọn tệp mới nhất trong Tải xuống › PasswordVault Backups.';

  @override
  String get restoreLoadFailed => 'Không thể tải danh sách bản sao lưu';

  @override
  String get restoreSignInRequired =>
      'Đăng nhập lại Google Drive để xem các bản sao lưu';

  @override
  String get restoreGoogleSignIn =>
      'Đăng nhập Google để xem các bản sao lưu trên Drive';

  @override
  String get restoreTapToSignIn => 'Chạm để đăng nhập';

  @override
  String get restoreTapToRetry => 'Chạm để thử lại';

  @override
  String get restoreICloudEmptyHint =>
      'Trên điện thoại mới hoặc vừa đặt lại, iCloud có thể cần một lúc mới hiển thị chúng. Chạm để kiểm tra lại';

  @override
  String get restoreICloudSignIn => 'Hãy đăng nhập iCloud trước';

  @override
  String get restoreICloudSignInHint =>
      'Hãy đăng nhập iCloud và bật iCloud Drive trong Cài đặt của iOS rồi quay lại đây';

  @override
  String get restoreSwitchAccountTitle => 'Từ nay sao lưu vào tài khoản này?';

  @override
  String restoreSwitchAccountContent(String email) {
    return '$email không phải là tài khoản mà sao lưu tự động đang dùng. Nếu bạn chọn “Chỉ để khôi phục”, tài khoản này sẽ được đăng xuất khi bạn rời trang. Sao lưu tự động vẫn thuộc về tài khoản trước và chỉ tiếp tục khi bạn đăng nhập lại tài khoản đó trong phần cài đặt.';
  }

  @override
  String get restoreSwitchAccountKeep => 'Chỉ để khôi phục';

  @override
  String get restoreSwitchAccountUse => 'Sao lưu vào tài khoản này';

  @override
  String get restoreThisVault => 'Kho mật khẩu này';

  @override
  String get restoreOtherVault => 'Kho mật khẩu khác';

  @override
  String get restorePickFile => 'Chọn tệp sao lưu khác…';

  @override
  String get restoreReadFailed => 'Không thể đọc bản sao lưu này';

  @override
  String get settingsRestoreFromBackup => 'Khôi phục từ bản sao lưu';

  @override
  String get settingsTimeoutImmediate => 'Ngay lập tức';

  @override
  String get settingsBiometricUnlock => 'Mở khóa bằng sinh trắc học';

  @override
  String get settingsBiometricEnabled => 'Đã bật mở khóa bằng sinh trắc học';

  @override
  String get settingsBiometricDisabled => 'Đã tắt mở khóa bằng sinh trắc học';

  @override
  String get settingsBiometricWeakFace =>
      'Nhận diện khuôn mặt trên điện thoại này có mức bảo mật thấp nên không thể dùng để mở khóa hay tự động điền. Hãy thêm vân tay trong cài đặt hệ thống.';

  @override
  String get settingsAllowScreenshots => 'Cho phép chụp màn hình';

  @override
  String get settingsAllowScreenshotsDetail =>
      'Khi tắt, không thể chụp màn hình hoặc ghi màn hình ứng dụng';

  @override
  String get settingsAutofill => 'Tự động điền';

  @override
  String get settingsAutofillOn => 'Bật';

  @override
  String get settingsAutofillOff => 'Tắt';

  @override
  String get settingsAutofillCopyCode => 'Sao chép mã xác minh';

  @override
  String get settingsAutofillCopyCodeDetail =>
      'Sao chép mã hiện tại của mục đăng nhập khi tự động điền mật khẩu';

  @override
  String get settingsAutofillDialogTitle => 'Tự động điền mật khẩu';

  @override
  String get settingsAutofillStatusOn =>
      'Ứng dụng này là dịch vụ tự động điền của bạn.';

  @override
  String get settingsAutofillStatusOff =>
      'Ứng dụng này chưa là dịch vụ tự động điền của bạn. Hãy chọn nó trong cài đặt hệ thống.';

  @override
  String get settingsAutofillRequirements =>
      'Trước khi dùng:\n1. Bật mở khóa bằng sinh trắc học ở đây trong Cài đặt — bạn sẽ xác nhận bằng nó trước khi điền bất cứ thứ gì.\n2. Với ứng dụng (không phải trang web), hãy thêm địa chỉ của ứng dụng vào mục theo dạng androidapp://tên gói, ví dụ androidapp://com.example.app.\n3. Trong Chrome, mở Cài đặt › Dịch vụ tự động điền và chọn “Tự động điền bằng dịch vụ khác”.\n\nKhi trang web đánh dấu trường mã xác minh, Keystow cũng có thể điền mã.';

  @override
  String get settingsAutofillStatusOnIos =>
      'Keystow đã được bật trong Tự động điền & mật khẩu.';

  @override
  String get settingsAutofillStatusOffIos =>
      'Chưa bật. Hãy vào Cài đặt › Cài đặt chung › Tự động điền & mật khẩu và bật Keystow.';

  @override
  String get settingsAutofillRequirementsIos =>
      'Cách dùng: trong biểu mẫu đăng nhập ở Safari hoặc ứng dụng khác, chạm vào gợi ý phía trên bàn phím, hoặc chạm vào Mật khẩu rồi chọn Keystow, sau đó mở khóa bằng Face ID hoặc mật khẩu chính.\nThêm địa chỉ trang web vào mục đăng nhập để mục đó xuất hiện như gợi ý cho trang web đó.\nTrên iOS 18 trở lên, Keystow cũng có thể điền mã xác minh cho các mục đăng nhập có mã.';

  @override
  String get settingsAutofillOpenSettings => 'Mở cài đặt hệ thống';

  @override
  String get settingsExportBackupNote =>
      'Bản sao lưu này được bảo vệ bằng mật khẩu chính hiện tại của bạn. Bạn sẽ cần mật khẩu đó để khôi phục — kể cả khi sau này bạn đổi mật khẩu chính.';

  @override
  String get settingsExportBackupContinue => 'Xuất';

  @override
  String get settingsBackupInAppFolderTitle =>
      'Bản sao lưu nằm trong thư mục Keystow';

  @override
  String get settingsBackupInAppFolderContent =>
      'Gỡ cài đặt ứng dụng sẽ xóa luôn thư mục này. Hãy chuyển bản sao lưu sang nơi khác trong ứng dụng Tệp.';

  @override
  String get settingsBackupInAppFolderOk => 'OK';

  @override
  String get settingsChangePwdSuccessOldBackups =>
      'Đã cập nhật mật khẩu chính. Các bản sao lưu tạo trước thời điểm này vẫn cần mật khẩu cũ để khôi phục.';

  @override
  String get settingsImportCsv => 'Nhập từ trình quản lý mật khẩu khác';

  @override
  String get settingsImportCsvSources =>
      'Bản xuất từ Bitwarden, 1Password, KeePass, LastPass, Enpass, Chrome, Safari và nhiều ứng dụng khác';

  @override
  String get settingsImportCsvUnrecognized =>
      'Không nhận dạng được tệp này. Được hỗ trợ: Bitwarden (CSV hoặc JSON, kể cả JSON có mật khẩu bảo vệ); 1Password (.1pux hoặc CSV); KeePass / KeePassXC (.kdbx, XML hoặc CSV); Enpass (JSON); Dashlane (tệp zip đã xuất hoặc các tệp CSV trong đó); và bản xuất CSV từ LastPass, Proton Pass, NordPass, RoboForm, Chrome, Edge, Firefox và Safari.';

  @override
  String get settingsImportEncryptedFile =>
      'Bản xuất Bitwarden này được mã hóa bằng khóa tài khoản của bạn và chỉ tài khoản Bitwarden đó mới mở được. Hãy xuất lại từ Bitwarden dưới dạng .json, hoặc .json được mã hóa với mật khẩu tệp.';

  @override
  String get settingsImportFilePasswordBitwarden =>
      'Nhập mật khẩu của tệp xuất';

  @override
  String get settingsImportFilePasswordKeePass =>
      'Nhập mật khẩu chính của KeePass';

  @override
  String get settingsImportFilePasswordLabel => 'Mật khẩu tệp';

  @override
  String get settingsImportFileWrongPassword =>
      'Sai mật khẩu. Vui lòng thử lại.';

  @override
  String get settingsImportKeePassWrongPassword =>
      'Sai mật khẩu chính hoặc tệp khóa. Vui lòng thử lại.';

  @override
  String get settingsImportKeyFile => 'Tệp khóa';

  @override
  String get settingsImportKeyFileNone => 'Không có (tùy chọn)';

  @override
  String get settingsImportKeyFileChoose => 'Chọn';

  @override
  String get settingsImportKeyFileRemove => 'Không dùng tệp khóa';

  @override
  String settingsImportUnsupportedFile(String detail) {
    return 'Tệp này dùng phiên bản hoặc phương thức mã hóa chưa được hỗ trợ ($detail). Hãy xuất tệp dưới dạng XML hoặc CSV từ ứng dụng gốc rồi nhập tệp đó.';
  }

  @override
  String get settingsBackupDirNotWritable =>
      'Không thể ghi vào thư mục này. Hãy chọn thư mục khác.';

  @override
  String get settingsIosStopLocalBackup => 'Ngừng sao lưu vào thư mục này';

  @override
  String get settingsIosStopLocalBackupTitle => 'Ngừng sao lưu cục bộ?';

  @override
  String get settingsIosStopLocalBackupContent =>
      'Bản sao lưu tự động sẽ không còn được ghi vào thư mục này. Các tệp sao lưu đã có ở đó vẫn được giữ lại.';

  @override
  String get settingsIosStopLocalBackupNoCloud =>
      'Sao lưu lên đám mây đang tắt, nên sao lưu tự động sẽ dừng cho đến khi bạn thiết lập lại.';

  @override
  String get settingsIosStopLocalBackupConfirm => 'Ngừng';

  @override
  String get settingsIosLocalBackupStopped =>
      'Đã ngừng sao lưu vào thư mục này. Sao lưu lên đám mây vẫn tiếp tục';

  @override
  String get settingsLicenses => 'Giấy phép nguồn mở';

  @override
  String get settingsFeedback => 'Phản hồi';

  @override
  String get settingsPrivacyPolicy => 'Chính sách quyền riêng tư';

  @override
  String get settingsComingSoon => 'Sắp ra mắt';

  @override
  String get settingsOpenLinkFailed => 'Không thể mở liên kết';

  @override
  String get vaultDetailSectionPasswordHistory => 'Lịch sử mật khẩu';

  @override
  String vaultDetailPasswordHistoryShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hiện $count mật khẩu trước đây',
    );
    return '$_temp0';
  }

  @override
  String get vaultDetailPasswordHistoryHide => 'Ẩn mật khẩu trước đây';

  @override
  String vaultDetailPasswordHistoryEntry(String date) {
    return 'Đã thay: $date';
  }

  @override
  String get vaultListQuickCopyCopyTotpCode => 'Sao chép mã xác minh';

  @override
  String get vaultListQuickCopyLabelTotpCode => 'mã xác minh';

  @override
  String get vaultListEmptyRestoreHint => 'Đã có bản sao lưu? Khôi phục ngay';

  @override
  String vaultHealthReusedGroup(int count) {
    return '$count mục dùng chung mật khẩu này';
  }

  @override
  String get vaultTotpPermissionDeniedTitle => 'Quyền truy cập camera đang tắt';

  @override
  String get vaultTotpPermissionDeniedBody =>
      'Cần camera để quét. Hãy cho phép ứng dụng này truy cập camera trong cài đặt hệ thống, hoặc nhập khóa thủ công.';

  @override
  String get vaultTotpCameraErrorTitle => 'Camera không khả dụng';

  @override
  String get vaultTotpCameraErrorBody =>
      'Không thể khởi động camera. Bạn có thể nhập khóa thủ công.';

  @override
  String get vaultTotpOpenSettings => 'Mở Cài đặt';

  @override
  String get vaultTotpOpenSettingsFailed =>
      'Không thể mở cài đặt hệ thống. Hãy bật quyền truy cập camera cho ứng dụng này trong cài đặt hệ thống.';

  @override
  String get vaultA11yShow => 'Hiện';

  @override
  String get vaultA11yHide => 'Ẩn';

  @override
  String get vaultA11yOpenUrl => 'Mở trang web';

  @override
  String get vaultA11yFavorite => 'Thêm vào Yêu thích';

  @override
  String get vaultA11yUnfavorite => 'Xóa khỏi Yêu thích';

  @override
  String get vaultA11ySearch => 'Tìm kiếm';

  @override
  String get vaultA11yLock => 'Khóa kho mật khẩu';

  @override
  String get vaultA11yBack => 'Quay lại';

  @override
  String get vaultA11yGeneratePassword => 'Tạo mật khẩu';

  @override
  String get vaultA11yNewItem => 'Mục mới';

  @override
  String get vaultA11yScanQr => 'Quét mã QR';

  @override
  String get vaultA11yRemove => 'Gỡ bỏ';

  @override
  String get catA11yReorder => 'Kéo để sắp xếp lại';

  @override
  String vaultListBackupFailingBanner(int count) {
    return 'Sao lưu đã thất bại $count lần liên tiếp. Chạm để kiểm tra.';
  }

  @override
  String vaultListSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tìm trong $count mục',
      zero: 'Tìm kiếm',
    );
    return '$_temp0';
  }

  @override
  String get vaultListFilterFavorites => 'Yêu thích';

  @override
  String vaultListHealthWeak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mật khẩu yếu',
    );
    return '$_temp0';
  }

  @override
  String vaultListHealthReused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nhóm mật khẩu dùng lại',
    );
    return '$_temp0';
  }

  @override
  String get vaultListRecentlyUsed => 'Dùng gần đây';

  @override
  String vaultA11yCopyPasswordOf(String title) {
    return 'Sao chép mật khẩu của $title';
  }

  @override
  String get vaultA11ySort => 'Sắp xếp';

  @override
  String get vaultA11yRefresh => 'Làm mới';

  @override
  String get vaultDetailTotpCode => 'Mã xác minh';

  @override
  String get settingsSectionVault => 'Kho mật khẩu';

  @override
  String get settingsSectionBackupSync => 'Sao lưu & đồng bộ';

  @override
  String get settingsBackupLocalGroup => 'Trên thiết bị này';

  @override
  String get settingsBackupCloudGroup => 'Đám mây';

  @override
  String get settingsDataTransfer => 'Nhập & xuất';

  @override
  String get genA11yHistory => 'Lịch sử tạo';

  @override
  String get settingsAppearance => 'Giao diện';

  @override
  String get appearanceTitle => 'Giao diện';

  @override
  String get themeModeSystem => 'Theo hệ thống';

  @override
  String get themeModeLight => 'Sáng';

  @override
  String get themeModeDark => 'Tối';

  @override
  String syncJoin(String a, String b) {
    return '$a, $b';
  }

  @override
  String get syncNameSeparator => ', ';

  @override
  String syncTimeToday(String time) {
    return 'hôm nay $time';
  }

  @override
  String syncTimeYesterday(String time) {
    return 'hôm qua $time';
  }

  @override
  String get syncedJustNow => 'vừa đồng bộ xong';

  @override
  String get syncLinkOffline => 'Không ở trên mạng này';

  @override
  String get syncLinkConnecting => 'Đang kết nối';

  @override
  String get syncLinkConnected => 'Đã kết nối';

  @override
  String get syncLinkPeerLocked => 'Thiết bị kia đang khóa';

  @override
  String get syncLinkPeerTooOld => 'Cần cập nhật Keystow trên thiết bị kia';

  @override
  String get syncLinkSelfTooOld => 'Cần cập nhật Keystow trên thiết bị này';

  @override
  String get syncLinkSyncing => 'Đang đồng bộ';

  @override
  String syncHintPeerLocked(String name) {
    return '$name đang khóa. Đồng bộ sẽ tiếp tục sau khi mở khóa.';
  }

  @override
  String syncHintPeerTooOld(String name) {
    return 'Hãy cập nhật Keystow trên $name lên phiên bản mới nhất.';
  }

  @override
  String get syncHintSelfTooOld =>
      'Hãy cập nhật Keystow trên thiết bị này lên phiên bản mới nhất.';

  @override
  String syncHintOffline(String name) {
    return 'Không tìm thấy $name. Cả hai thiết bị phải dùng cùng mạng Wi-Fi.';
  }

  @override
  String get syncUnnamedDevice => 'thiết bị kia';

  @override
  String get syncErrBadCodeTitle => 'Đây không phải mã ghép đôi';

  @override
  String get syncErrBadCodeBody =>
      'Hãy quét mã QR hiển thị trong Keystow trên thiết bị kia.';

  @override
  String get syncErrExpiredTitle => 'Mã QR đã hết hạn';

  @override
  String get syncErrExpiredBody =>
      'Mã QR có hiệu lực trong 2 phút và chỉ dùng được một lần. Hãy lấy mã mới trên thiết bị kia rồi quét lại.';

  @override
  String syncErrUnreachableTitle(String name) {
    return 'Không thể kết nối với $name';
  }

  @override
  String get syncErrUnreachableBody =>
      'Cả hai thiết bị phải dùng cùng mạng Wi-Fi. Mạng khách thường không cho các thiết bị kết nối với nhau, vì vậy hãy thử mạng khác.';

  @override
  String get syncErrRejectedTitle => 'Đã hủy ghép đôi';

  @override
  String syncErrRejectedBody(String name) {
    return '$name chưa xác nhận hoặc xác minh danh tính thất bại. Không có dữ liệu nào được gửi đi.';
  }

  @override
  String get syncErrNotMergedTitle => 'Chưa gộp';

  @override
  String syncErrNotMergedBody(String name) {
    return '$name đã hủy hoặc kết nối bị ngắt. Dữ liệu gửi để xem trước không được lưu và cả hai kho mật khẩu đều không bị thay đổi.';
  }

  @override
  String get syncErrPeerTooOldTitle => 'Phiên bản trên thiết bị kia quá cũ';

  @override
  String get syncErrSelfTooOldTitle => 'Phiên bản trên thiết bị này quá cũ';

  @override
  String get syncErrNoPermissionTitle =>
      'Không có quyền truy cập “Mạng cục bộ”';

  @override
  String get syncErrNoPermissionBody =>
      'Keystow dùng quyền này để tìm các thiết bị khác của bạn trên cùng mạng Wi-Fi. Hãy bật quyền này trong cài đặt hệ thống.';

  @override
  String get syncErrFailedTitle => 'Chưa hoàn tất ghép đôi';

  @override
  String get syncErrFailedBody =>
      'Đã xảy ra lỗi. Kho mật khẩu của bạn không bị thay đổi. Vui lòng thử lại.';

  @override
  String get syncSendTooLong => 'Văn bản quá dài. Giới hạn là 100 KB';

  @override
  String get syncSendEmpty => 'Không có văn bản nào trong bảng nhớ tạm';

  @override
  String get syncSendOffline => 'Chưa gửi được. Thiết bị kia đang ngoại tuyến';

  @override
  String get syncTitle => 'Thiết bị & đồng bộ';

  @override
  String get syncNow => 'Đồng bộ ngay';

  @override
  String get syncNowFailed => 'Đồng bộ chưa hoàn tất. Hãy thử lại';

  @override
  String get syncNowDone => 'Đã đồng bộ';

  @override
  String get syncOtherDevices => 'Các thiết bị khác';

  @override
  String get syncPairedDevices => 'Thiết bị đã ghép đôi';

  @override
  String get syncClipboard => 'Bảng nhớ tạm';

  @override
  String syncClipboardOnWith(String names) {
    return 'Bật, với $names';
  }

  @override
  String get syncClipboardOnNone => 'Bật, chưa chọn thiết bị';

  @override
  String get syncClipboardOff => 'Tắt';

  @override
  String get syncHowTitle => 'Cách đồng bộ';

  @override
  String get syncHowBody =>
      'Kết nối cả hai thiết bị với cùng mạng Wi-Fi, rồi mở và mở khóa Keystow trên từng thiết bị. Chúng sẽ tự động đồng bộ. Dữ liệu được mã hóa và gửi trực tiếp, không qua máy chủ.';

  @override
  String get syncScanToPair => 'Quét để ghép đôi thiết bị';

  @override
  String get syncShowMyCode => 'Hiện mã của điện thoại này';

  @override
  String syncConflictsBanner(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n mục đã bị thay đổi trên cả hai thiết bị',
    );
    return '$_temp0';
  }

  @override
  String get syncEmptyTitle => 'Đồng bộ với máy tính';

  @override
  String get syncEmptyBody =>
      'Kho mật khẩu và bảng nhớ tạm đồng bộ trực tiếp qua cùng mạng Wi-Fi. Dữ liệu được mã hóa, truyền trực tiếp và không qua máy chủ.';

  @override
  String get syncEmptyStep1 => 'Cài đặt Keystow trên máy tính';

  @override
  String get syncEmptyStep1Body =>
      'Máy tính và điện thoại phải dùng cùng mạng Wi-Fi';

  @override
  String get syncEmptyStep2Body => 'Máy tính sẽ hiển thị một mã QR';

  @override
  String get syncEmptyStep3 => 'Quét bằng điện thoại này';

  @override
  String get syncEmptyStep3Body =>
      'Cũng có thể ghép đôi với điện thoại khác theo cách này';

  @override
  String get syncUndoTitle => 'Hoàn tác lần gộp đầu tiên';

  @override
  String get syncUndoConfirm => 'Hoàn tác gộp';

  @override
  String get syncUndoDone =>
      'Đã hoàn tác. Kho mật khẩu đã trở về trước khi gộp';

  @override
  String get syncPausedTitle => 'Đồng bộ đang tạm dừng';

  @override
  String get syncPausedBody =>
      'Bạn vừa khôi phục kho mật khẩu từ bản sao lưu. Hãy chọn xem các thiết bị khác có thay đổi theo hay không.';

  @override
  String get syncPausedPush =>
      'Cập nhật các thiết bị khác theo nội dung đã khôi phục';

  @override
  String get syncPausedPushConfirm => 'Cập nhật';

  @override
  String get syncPausedOnlyHere => 'Chỉ khôi phục thiết bị này';

  @override
  String get syncPausedOnlyHereBody =>
      'Tất cả thiết bị sẽ bị hủy ghép đôi, còn dữ liệu trên các thiết bị khác giữ nguyên. Để đồng bộ lại, bạn cần ghép đôi lại.';

  @override
  String get syncPausedOnlyHereConfirm => 'Hủy ghép đôi';

  @override
  String get syncProblemUnavailable =>
      'Hiện không thể đồng bộ. Hãy thoát và mở lại Keystow. Nếu vẫn không được, hãy khởi động lại thiết bị.';

  @override
  String get syncOpenSettings => 'Mở cài đặt';

  @override
  String get syncOpenSettingsFailed =>
      'Không thể mở cài đặt hệ thống. Hãy tự mở cài đặt hệ thống và tìm Keystow';

  @override
  String get syncDeviceTitle => 'Thiết bị';

  @override
  String get syncConnect => 'Kết nối';

  @override
  String get syncRename => 'Tên';

  @override
  String get syncRenameTitle => 'Đổi tên';

  @override
  String get syncRenameNote => 'Chỉ thay đổi tên bạn thấy trên thiết bị này.';

  @override
  String get syncVaultSwitch => 'Đồng bộ kho mật khẩu';

  @override
  String get syncVaultSwitchBody => 'Mục, danh mục, biểu tượng và thùng rác';

  @override
  String get syncClipboardSwitch => 'Đồng bộ bảng nhớ tạm';

  @override
  String get syncClipboardSwitchBody =>
      'Gửi và nhận văn bản khi Keystow đang mở';

  @override
  String get syncLastSync => 'Lần đồng bộ gần nhất';

  @override
  String get syncLastSyncNever => 'Chưa đồng bộ lần nào';

  @override
  String syncLastSyncCounts(int received, int sent) {
    return 'Đã nhận $received thay đổi, đã gửi $sent thay đổi';
  }

  @override
  String get syncPairedAt => 'Ngày ghép đôi';

  @override
  String syncPairedOn(String date) {
    return 'Ghép đôi ngày $date';
  }

  @override
  String syncNamePaired(String name, String date) {
    return '$name (ghép đôi ngày $date)';
  }

  @override
  String get syncPairedAtBody =>
      'Kết nối được mã hóa, danh tính thiết bị được kiểm tra mỗi lần';

  @override
  String get syncRemoveNote =>
      'Gỡ thiết bị sẽ ngừng đồng bộ. Dữ liệu đã có trên thiết bị đó không bị xóa.';

  @override
  String get syncRemove => 'Gỡ thiết bị';

  @override
  String syncRemoveTitle(String name) {
    return 'Gỡ $name?';
  }

  @override
  String get syncRemoveConfirm => 'Gỡ';

  @override
  String get syncTroubleLink => 'Không kết nối được?';

  @override
  String syncedAt(String time) {
    return 'đã đồng bộ $time';
  }

  @override
  String syncedAgo(String time) {
    return 'đã đồng bộ $time';
  }

  @override
  String get syncScanTitle => 'Quét để ghép đôi';

  @override
  String get syncScanHint =>
      'Hướng vào mã QR hiển thị trong Keystow trên thiết bị kia';

  @override
  String get syncScanCameraDenied =>
      'Cần camera để quét. Hãy cho phép Keystow dùng camera trong cài đặt hệ thống.';

  @override
  String get syncScanCameraError =>
      'Không thể khởi động camera. Bạn có thể hiển thị mã QR trên điện thoại này rồi quét bằng điện thoại kia.';

  @override
  String get syncTorch => 'Đèn pin';

  @override
  String get syncPairTitle => 'Ghép đôi';

  @override
  String get syncPairConnecting => 'Đang kết nối';

  @override
  String syncPairConnectingTo(String name) {
    return 'Đang kết nối với $name';
  }

  @override
  String get syncPairKeepOpen => 'Hãy giữ Keystow mở trên cả hai thiết bị.';

  @override
  String get syncPairTargetComputer => 'Máy tính cần ghép đôi';

  @override
  String get syncPairTargetPhone => 'Điện thoại cần ghép đôi';

  @override
  String get syncPairAfter => 'Sau khi ghép đôi';

  @override
  String get syncPairMergeTitle => 'Kho mật khẩu của hai thiết bị sẽ được gộp';

  @override
  String get syncPairMergeBody =>
      'Sau đó, các thay đổi được đồng bộ sang mọi thiết bị đã ghép đôi';

  @override
  String get syncPairMasterTitle => 'Mỗi thiết bị giữ mật khẩu chính riêng';

  @override
  String get syncPairMasterBody =>
      'Đổi mật khẩu chính trên một thiết bị không ảnh hưởng đến thiết bị kia';

  @override
  String get syncPairSecureTitle => 'Luôn được mã hóa khi truyền';

  @override
  String get syncPairSecureBody =>
      'Người khác trên cùng mạng Wi-Fi không xem được gì';

  @override
  String get syncPairSameCode => 'Thiết bị kia phải hiển thị cùng dãy số';

  @override
  String get syncPairConfirmFace => 'Xác nhận bằng Face ID';

  @override
  String get syncPairConfirmTouch => 'Xác nhận bằng Touch ID';

  @override
  String get syncPairConfirmBiometric => 'Xác minh và ghép đôi';

  @override
  String get syncPairConfirmPassword => 'Xác nhận bằng mật khẩu chính';

  @override
  String syncPairReason(String name) {
    return 'Xác minh danh tính để đồng bộ kho mật khẩu với $name';
  }

  @override
  String get syncPairNotVerified =>
      'Chưa xác minh được danh tính nên chưa ghép đôi';

  @override
  String get syncPairCodeTitle => 'Các số có khớp nhau không?';

  @override
  String syncPairCodeBody(String name) {
    return '$name cũng hiển thị 6 chữ số. Chỉ tiếp tục nếu chúng khớp nhau.';
  }

  @override
  String get syncPairCodeSame => 'Khớp, xác nhận ghép đôi';

  @override
  String get syncPairCodeDifferent => 'Không khớp';

  @override
  String syncPairWaiting(String name) {
    return 'Đang chờ $name xác nhận';
  }

  @override
  String get syncPairWaitingBody => 'Hãy xác nhận trên thiết bị đó.';

  @override
  String get syncMerging => 'Đang gộp';

  @override
  String syncMergingBody(String name) {
    return 'Đang gộp kho mật khẩu với $name, sẽ xong ngay thôi. Đừng đóng Keystow.';
  }

  @override
  String syncDoneTitle(String name) {
    return 'Đã ghép đôi với $name';
  }

  @override
  String get syncDoneBody =>
      'Từ giờ, hai thiết bị sẽ tự động đồng bộ khi cùng mở Keystow trên cùng mạng Wi-Fi. Bạn có thể hoàn tác lần gộp này trong “Thiết bị & đồng bộ” trong vòng 7 ngày.';

  @override
  String get syncPairRescan => 'Quét lại';

  @override
  String get syncPairNewCode => 'Lấy mã mới';

  @override
  String get syncShowCodeTitle => 'Quét bằng điện thoại kia';

  @override
  String get syncShowCodeBody =>
      'Trên điện thoại kia, mở Keystow, vào “Thiết bị & đồng bộ” rồi chạm vào “Quét để ghép đôi thiết bị”.';

  @override
  String syncShowCodeLeft(String time) {
    return 'Hết hạn sau $time, chỉ dùng được một lần';
  }

  @override
  String get syncShowCodeA11y => 'Mã QR ghép đôi';

  @override
  String get syncMergeTitle => 'Gộp kho mật khẩu';

  @override
  String syncMergeSummary(int local, String name, int remote, int total) {
    return 'Điện thoại này có $local mục và $name có $remote mục. Sau khi gộp, cả hai đều có $total mục.';
  }

  @override
  String get syncMergeGainPhone => 'Mới trên điện thoại';

  @override
  String get syncMergeGainComputer => 'Mới trên máy tính';

  @override
  String get syncMergeGainPeer => 'Mới trên thiết bị kia';

  @override
  String get syncMergeSame => 'Giống nhau, gộp lại';

  @override
  String get syncMergeSimilar => 'Có thể trùng lặp';

  @override
  String syncMergeSimilarCount(int n) {
    return '$n mục, giữ tất cả';
  }

  @override
  String get syncMergeRemoved => 'Đã xóa trên một thiết bị';

  @override
  String get syncMergeRemovedBody =>
      'Mục bạn xóa sẽ vào thùng rác trên cả hai thiết bị. Bạn có thể khôi phục trong 30 ngày.';

  @override
  String get syncMergeRemovedPhone => 'Đã xóa trên điện thoại này';

  @override
  String get syncMergeRemovedComputer => 'Đã xóa trên máy tính này';

  @override
  String syncMergeRemovedPeer(String name) {
    return 'Đã xóa trên $name';
  }

  @override
  String get syncMergeKeep => 'Giữ';

  @override
  String get syncMergeDiffPassword => 'khác mật khẩu';

  @override
  String get syncMergeDiffWebsite => 'khác trang web';

  @override
  String get syncMergeDiffUsername => 'khác tên người dùng';

  @override
  String get syncMergeSnapshot =>
      'Trước khi gộp, mỗi thiết bị sẽ lưu một ảnh chụp nhanh. Bạn có thể hoàn tác trong vòng 7 ngày.';

  @override
  String get syncMergeStart => 'Bắt đầu gộp';

  @override
  String get syncMergeLater => 'Để sau';

  @override
  String get syncClipToComputer => 'Gửi đến máy tính';

  @override
  String get syncClipToPhone => 'Gửi đến điện thoại';

  @override
  String get syncClipToDevices => 'Gửi đến thiết bị khác';

  @override
  String get syncClipToHint =>
      'Sau đó dán trên thiết bị kia. Tự động xóa sau 30 giây';

  @override
  String get syncClipToComputerHint =>
      'Sau đó dán trên máy tính. Tự động xóa sau 30 giây';

  @override
  String get syncClipAllDevices => 'Tất cả thiết bị trực tuyến';

  @override
  String get syncClipPick => 'Gửi đến';

  @override
  String get syncClipPasteSend => 'Dán và gửi';

  @override
  String get syncClipRecent => 'Gần đây';

  @override
  String get syncClipRecentNote => 'Bị xóa khi khóa';

  @override
  String get syncClipRecentEmpty => 'Chưa có gì ở đây';

  @override
  String get syncClipClear => 'Xóa lịch sử';

  @override
  String get syncClipThisPhone => 'Điện thoại này';

  @override
  String get syncClipCopied => 'Đã sao chép';

  @override
  String get syncClipLimit =>
      'Chỉ gửi và nhận được khi Keystow đang mở. Đây là giới hạn của hệ thống điện thoại.';

  @override
  String get syncClipSwitch => 'Đồng bộ bảng nhớ tạm';

  @override
  String get syncClipOffTitle => 'Chuyển văn bản giữa máy tính và điện thoại';

  @override
  String get syncClipOffBody =>
      'Văn bản bạn sao chép trên máy tính sẽ đến khi Keystow đang mở trên điện thoại. Chạm để sao chép. Trên điện thoại, chạm vào “Dán và gửi”, rồi dán trên máy tính.';

  @override
  String get syncClipOffPrivacy =>
      'Chỉ truyền giữa các thiết bị đã ghép đôi, có mã hóa và không qua máy chủ. Nội dung mà trình quản lý mật khẩu khác đánh dấu là ẩn sẽ không được tự động gửi.';

  @override
  String get syncClipChoose => 'Đồng bộ với';

  @override
  String get syncClipNoPeer =>
      'Hãy ghép đôi một thiết bị trước để gửi và nhận văn bản.';

  @override
  String get syncSendTitle => 'Gửi đến thiết bị khác';

  @override
  String get syncSendBody =>
      'Có thể dán ngay trên thiết bị kia. Tự động xóa sau 30 giây.';

  @override
  String get syncSendPassword => 'Mật khẩu';

  @override
  String get syncSendCode => 'Mã xác minh';

  @override
  String get syncSendUsername => 'Tên người dùng';

  @override
  String get syncSend => 'Gửi';

  @override
  String syncSendTo(String name) {
    return 'Gửi đến $name';
  }

  @override
  String syncSendDone(String name) {
    return 'Đã gửi đến $name. Tự xóa sau 30 giây';
  }

  @override
  String get syncSendNothing =>
      'Mục này không có mật khẩu, mã xác minh hoặc tên người dùng để gửi.';

  @override
  String get syncSendNoPeer => 'Chưa có thiết bị nào được ghép đôi.';

  @override
  String get syncClose => 'Đóng';

  @override
  String get syncTroubleComputer => 'Không thể kết nối với máy tính';

  @override
  String get syncTroublePhone => 'Không thể kết nối với điện thoại';

  @override
  String syncTroubleNotFound(String name) {
    return 'Không tìm thấy $name';
  }

  @override
  String get syncTroubleSteps => 'Kiểm tra theo thứ tự sau:';

  @override
  String get syncTroubleWifi => 'Dùng cùng mạng Wi-Fi';

  @override
  String get syncTroubleWifiBody =>
      'Mạng khách thường không cho các thiết bị kết nối với nhau';

  @override
  String get syncTroubleOpenComputer => 'Mở và mở khóa Keystow trên máy tính';

  @override
  String get syncTroubleOpenComputerBody =>
      'Không thể kết nối khi máy tính đang ngủ';

  @override
  String get syncTroubleOpenPhone =>
      'Mở và mở khóa Keystow trên điện thoại kia';

  @override
  String get syncTroubleOpenPhoneBody =>
      'Chuyển sang ứng dụng khác sẽ ngắt kết nối';

  @override
  String get syncTroublePermission => 'Cho phép truy cập mạng cục bộ';

  @override
  String get syncTroublePermissionBody =>
      'Trong cài đặt hệ thống, tìm Keystow và bật lên';

  @override
  String get syncTroubleRetry => 'Tìm lại';

  @override
  String get syncTroubleManualComputer => 'Nhập địa chỉ của máy tính';

  @override
  String get syncTroubleManualPhone => 'Nhập địa chỉ của điện thoại';

  @override
  String syncTroubleStillNot(String name) {
    return 'Vẫn không tìm thấy $name';
  }

  @override
  String syncTroubleFound(String name) {
    return 'Đã kết nối với $name';
  }

  @override
  String get syncAddressLabel => 'Địa chỉ';

  @override
  String get syncAddressHint => 'Ví dụ: 192.168.1.8';

  @override
  String get syncAddressBody =>
      'Xem địa chỉ trong cài đặt mạng của thiết bị đó.';

  @override
  String get syncAddressInvalid =>
      'Địa chỉ không hợp lệ. Hãy dùng dạng 192.168.1.8 hoặc 192.168.1.8:51234';

  @override
  String get syncAddressFailed =>
      'Không thể kết nối với địa chỉ này. Hãy kiểm tra và thử lại';

  @override
  String get syncDesktopAdd => 'Thêm';

  @override
  String get syncDesktopIntro =>
      'Đồng bộ trực tiếp qua mạng cục bộ, không qua máy chủ.';

  @override
  String get syncDesktopThisComputer => 'Máy tính này';

  @override
  String get syncDesktopPaired => 'Đã ghép đôi';

  @override
  String get syncDesktopNearby => 'Máy tính ở gần';

  @override
  String get syncDesktopNotPaired => 'Chưa ghép đôi';

  @override
  String syncDesktopItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n mục',
    );
    return '$_temp0';
  }

  @override
  String syncDesktopClipOn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Bật, với $n thiết bị',
    );
    return '$_temp0';
  }

  @override
  String get syncDesktopClipHintPhone =>
      'Văn bản sao chép ở đây sẽ đến điện thoại khi Keystow đang mở trên đó';

  @override
  String get syncDesktopClipHintComputer =>
      'Sao chép trên một máy tính, dán trên máy kia';

  @override
  String get syncDesktopClipNeedsMain =>
      'Chỉ có hiệu lực sau khi bạn bật “Đồng bộ bảng nhớ tạm” ở bên trái';

  @override
  String get syncDesktopSelfNameNote =>
      'Đây là tên mà các thiết bị khác của bạn nhìn thấy.';

  @override
  String get syncDesktopTroubleComputer =>
      'Mở và mở khóa Keystow trên máy tính kia';

  @override
  String get syncDesktopTroublePhone => 'Mở và mở khóa Keystow trên điện thoại';

  @override
  String get syncDesktopAddPhone => 'Thêm điện thoại';

  @override
  String get syncDesktopAddPhoneSub => 'Quét bằng Keystow trên điện thoại';

  @override
  String get syncDesktopStep1 => 'Mở Keystow trên điện thoại';

  @override
  String get syncDesktopStep2 => 'Vào “Cài đặt”, chọn “Thiết bị & đồng bộ”';

  @override
  String get syncDesktopStep3 =>
      'Chạm vào “Quét để ghép đôi thiết bị”, rồi hướng vào mã QR';

  @override
  String syncDesktopCodeLeft(String time) {
    return 'Mã QR hết hạn sau $time và chỉ dùng được một lần.';
  }

  @override
  String get syncDesktopCodeExpired => 'Mã QR đã hết hạn';

  @override
  String get syncDesktopNewCode => 'Mã mới';

  @override
  String syncDesktopPairWith(String name) {
    return 'Ghép đôi với $name';
  }

  @override
  String get syncDesktopPairWithSub =>
      'Chỉ tiếp tục nếu hai máy tính hiển thị cùng một dãy số';

  @override
  String syncDesktopPairCheck(String name, String different) {
    return 'Hãy nhìn màn hình của $name. Nếu các số khác nhau, có thiết bị khác đang mạo danh $name. Hãy bấm “$different”.';
  }

  @override
  String get syncDesktopSameTouch => 'Khớp, xác nhận bằng Touch ID';

  @override
  String get syncDesktopSamePassword => 'Khớp, nhập mật khẩu chính';

  @override
  String syncDesktopMergeSummary(
      int local, String name, int remote, int total) {
    return 'Máy tính này có $local mục và $name có $remote mục. Sau khi gộp, cả hai đều có $total mục.';
  }

  @override
  String get syncDesktopMergeGainSelf => 'Mới trên máy tính này';

  @override
  String get syncDesktopDoneBody =>
      'Từ giờ, hai thiết bị sẽ tự động đồng bộ khi cùng mạng Wi-Fi và Keystow đang mở và đã mở khóa trên cả hai. Bạn có thể hoàn tác lần gộp này trong “Thiết bị” trong vòng 7 ngày.';

  @override
  String get syncDesktopRetry => 'Thử lại';

  @override
  String get syncDesktopClipSub =>
      'Sao chép trên một thiết bị, dán trên thiết bị khác';

  @override
  String get syncDesktopClipMainHint =>
      'Tự động giữa các máy tính; trên điện thoại thì khi Keystow đang mở';

  @override
  String get syncDesktopClipSkip => 'Bỏ qua nội dung ẩn';

  @override
  String get syncDesktopClipSkipHint =>
      'Chỉ bỏ qua nội dung được đánh dấu là ẩn. Một số trình quản lý mật khẩu không đánh dấu, nên mật khẩu sao chép từ đó vẫn được gửi đi.';

  @override
  String get syncDesktopClipFooter =>
      'Chỉ đồng bộ văn bản. Lịch sử chỉ được giữ trong bộ nhớ, tối đa 20 mục.';

  @override
  String get syncDesktopClipBlocked =>
      'Hệ thống đang chặn Keystow đọc bảng nhớ tạm';

  @override
  String get syncDesktopClipBlockedBody =>
      'Trong Cài đặt hệ thống › Quyền riêng tư & Bảo mật › Dán từ các ứng dụng khác, hãy đặt Keystow thành “Cho phép”.';

  @override
  String syncDesktopClipNoDevice(String toggle) {
    return 'Chưa có thiết bị nào sử dụng. Hãy chọn một thiết bị đã ghép đôi và bật “$toggle”.';
  }

  @override
  String get syncDesktopOpenSettings => 'Mở Cài đặt hệ thống';

  @override
  String get syncDesktopConflictTitle => 'Cả hai đều đã sửa';

  @override
  String get syncDesktopConflictSub => 'Cả hai thiết bị đều đã sửa';

  @override
  String get syncDesktopConflictSubLong =>
      'Cả hai thiết bị đều đã sửa mục này trong lúc mất kết nối';

  @override
  String get syncDesktopConflictIntro =>
      'Hiện đang dùng bản có thời gian muộn hơn. Chỉ hiển thị những điểm khác nhau:';

  @override
  String syncDesktopConflictCurrent(String time) {
    return '$time, đang dùng';
  }

  @override
  String get syncDesktopConflictKeep => 'Tiếp tục dùng bản này';

  @override
  String get syncDesktopConflictUse => 'Dùng bản này';

  @override
  String get syncDesktopConflictBoth => 'Giữ cả hai';

  @override
  String get syncDesktopConflictNotePassword =>
      'Mật khẩu bạn không chọn sẽ được giữ trong lịch sử mật khẩu.';

  @override
  String syncDesktopConflictNoteOther(String both) {
    return 'Bản bạn không chọn sẽ bị loại bỏ. Nếu muốn có cả hai, hãy chọn “$both”.';
  }

  @override
  String get syncDesktopConflictEmpty => 'Trống';

  @override
  String get syncDesktopConflictDone => 'Đã xử lý xong';

  @override
  String get syncDesktopConflictDoneBody =>
      'Không có mục nào bị thay đổi trên cả hai thiết bị.';

  @override
  String get syncDesktopConflictOtherField => 'Nội dung khác';

  @override
  String get shellMenuAbout => 'Giới thiệu về Keystow';

  @override
  String get shellMenuSettings => 'Cài đặt…';

  @override
  String get shellMenuServices => 'Dịch vụ';

  @override
  String get shellMenuHide => 'Ẩn Keystow';

  @override
  String get shellMenuHideOthers => 'Ẩn các mục khác';

  @override
  String get shellMenuShowAll => 'Hiển thị tất cả';

  @override
  String get shellMenuQuit => 'Thoát Keystow';

  @override
  String get shellMenuFile => 'Tệp';

  @override
  String get shellMenuLock => 'Khóa kho mật khẩu';

  @override
  String get shellMenuCloseWindow => 'Đóng cửa sổ';

  @override
  String get shellMenuEdit => 'Sửa';

  @override
  String get shellMenuUndo => 'Hoàn tác';

  @override
  String get shellMenuRedo => 'Làm lại';

  @override
  String get shellMenuCut => 'Cắt';

  @override
  String get shellMenuCopy => 'Sao chép';

  @override
  String get shellMenuPaste => 'Dán';

  @override
  String get shellMenuSelectAll => 'Chọn tất cả';

  @override
  String get shellMenuFind => 'Tìm';

  @override
  String get shellMenuView => 'Xem';

  @override
  String get shellMenuFullScreen => 'Vào/thoát toàn màn hình';

  @override
  String get shellMenuWindow => 'Cửa sổ';

  @override
  String get shellMenuMinimize => 'Thu nhỏ';

  @override
  String get shellMenuZoom => 'Thu phóng';

  @override
  String get shellMenuBringAllToFront => 'Đưa tất cả lên phía trước';

  @override
  String get shellOpenMain => 'Mở cửa sổ chính';

  @override
  String shellHotkeyHint(String keys) {
    return '$keys để mở';
  }

  @override
  String get shellOpenItem => 'Mở';

  @override
  String get shellLocked => 'Kho mật khẩu đang khóa';

  @override
  String get shellUnlockTouchId => 'Mở khóa bằng Touch ID';

  @override
  String get shellPasswordOr => 'Hoặc nhập mật khẩu chính';

  @override
  String get shellSetup => 'Chưa có kho mật khẩu. Hãy tạo trong cửa sổ chính.';

  @override
  String get shellEmpty => 'Chưa có mục nào';

  @override
  String shellCopied(String label) {
    return 'Đã sao chép $label. Tự xóa sau 30 giây.';
  }

  @override
  String shellMissing(String label) {
    return 'Mục này không có $label';
  }

  @override
  String shellSynced(String name) {
    return 'Đã đồng bộ $name';
  }

  @override
  String get desktopSyncOk => 'Đã đồng bộ';

  @override
  String get desktopSyncBusy => 'Đang đồng bộ';

  @override
  String get desktopSyncAttention => 'Cần xử lý';

  @override
  String get desktopSyncOffline => 'Chưa kết nối';

  @override
  String get desktopSendButton => 'Gửi đến thiết bị';

  @override
  String get desktopTotpFromImage => 'Đọc từ ảnh';

  @override
  String get desktopTotpNoCode =>
      'Không tìm thấy mã QR của mã xác minh trong ảnh này';

  @override
  String get desktopClipboardA11y => 'Bảng nhớ tạm';

  @override
  String desktopClipboardOnlineA11y(String name) {
    return 'Bảng nhớ tạm, đã kết nối với $name';
  }

  @override
  String get syncDesktopConflictKeepShort => 'Giữ';

  @override
  String get syncDesktopConflictIconDiff => 'Khác với bản kia';

  @override
  String syncUndoUntil(String date) {
    return 'Có thể hoàn tác đến $date';
  }

  @override
  String get desktopEntryHint =>
      'Đã dùng trên điện thoại? Hãy đồng bộ trực tiếp từ đó.';

  @override
  String get desktopEntryFromDevice => 'Đồng bộ từ thiết bị khác';

  @override
  String get desktopEntryNew => 'Tạo kho mật khẩu mới';

  @override
  String get desktopSetupForSync =>
      'Trước tiên, hãy đặt mật khẩu chính cho máy tính này. Mật khẩu này có thể khác với trên điện thoại.';

  @override
  String get desktopUnlockTouchId => 'Mở khóa bằng Touch ID';

  @override
  String get desktopOrMasterPassword => 'Hoặc nhập mật khẩu chính';

  @override
  String get desktopLockSyncNote =>
      'Khi khóa, kho mật khẩu tạm dừng đồng bộ và tự động đồng bộ bù sau khi mở khóa.';

  @override
  String get desktopGenNewItem => 'Tạo mục mới';

  @override
  String desktopGenAnother(String key) {
    return 'Tạo mật khẩu khác ($key)';
  }

  @override
  String get desktopSectionBackup => 'Sao lưu';

  @override
  String get desktopOnlyHere =>
      'Chỉ ảnh hưởng đến máy tính này. Không được đồng bộ.';

  @override
  String get desktopWindow => 'Cửa sổ';

  @override
  String get desktopOpenAtLogin => 'Mở khi đăng nhập';

  @override
  String get desktopOpenAtLoginDetail =>
      'Chạy trên thanh menu mà không mở cửa sổ';

  @override
  String get desktopMenuBar => 'Hiển thị trên thanh menu';

  @override
  String get desktopMenuBarDetail =>
      'Khi tắt, đóng cửa sổ sẽ thoát ứng dụng và dừng đồng bộ bảng nhớ tạm lẫn kho mật khẩu';

  @override
  String get desktopHotkey => 'Phím tắt mở cửa sổ nhanh';

  @override
  String get desktopHotkeyDetail => 'Dùng được trong mọi ứng dụng';

  @override
  String get desktopHotkeyTaken =>
      'Ứng dụng khác đang dùng phím tắt này. Hãy chọn phím tắt khác.';

  @override
  String get desktopHotkeyNone => 'Chưa đặt';

  @override
  String get desktopHotkeyPress => 'Nhấn phím tắt mới. Phải có ⌘, ⌥ hoặc ⌃.';

  @override
  String get desktopHotkeyClear => 'Không dùng phím tắt';

  @override
  String get desktopCloseAfterCopy => 'Đóng cửa sổ nhanh sau khi sao chép';

  @override
  String get desktopAutoLockDetail =>
      'Khóa sau khoảng thời gian này nếu không có thao tác';

  @override
  String get desktopSleepLock => 'Khóa khi máy tính ngủ hoặc khóa màn hình';

  @override
  String get desktopSleepLockDetail => 'Luôn bật, không thể tắt';

  @override
  String get desktopTouchIdUnlock => 'Mở khóa bằng Touch ID';

  @override
  String get desktopChangePwdDetail =>
      'Các thiết bị khác vẫn giữ mật khẩu chính riêng';

  @override
  String get desktopScreenCaptureDetail =>
      'Khi tắt, cửa sổ Keystow không xuất hiện trong ảnh chụp hoặc bản ghi màn hình';

  @override
  String get desktopClipClear => 'Tự động xóa bảng nhớ tạm';

  @override
  String get desktopClipClearDetail =>
      'Sau khi sao chép mật khẩu hoặc mã xác minh';

  @override
  String get desktopBackupNote =>
      'Đồng bộ không thay thế được sao lưu. Mục đã xóa cũng biến mất khỏi các thiết bị khác; bản sao lưu có thể lấy lại chúng.';

  @override
  String get desktopBackupChange => 'Thay đổi';

  @override
  String desktopBackedUpAt(String time) {
    return 'Đã sao lưu: $time';
  }

  @override
  String get desktopCropHint =>
      'Kéo để di chuyển. Cuộn hoặc chụm hai ngón để thu phóng.';

  @override
  String desktopBackedUpAgo(String time) {
    return 'Đã sao lưu: $time';
  }

  @override
  String get syncDesktopScannedSub => 'Vừa quét mã QR';

  @override
  String syncDesktopScannedBody(String name) {
    return 'Chỉ tiếp tục nếu “$name” là thiết bị của bạn. Nếu bạn không quét mã, hãy bấm “Hủy”.';
  }

  @override
  String get syncDesktopPairAfter =>
      'Sau khi bạn xác nhận, kho mật khẩu của hai thiết bị sẽ được gộp lại. Mỗi thiết bị vẫn giữ mật khẩu chính riêng.';

  @override
  String get syncEmptyStep2 => 'Mở “Thiết bị”, bấm “Thêm”';

  @override
  String get syncUndoConfirmBody =>
      'Kho mật khẩu trên thiết bị này sẽ trở về trạng thái trước khi gộp, và các mục đến từ thiết bị kia sẽ bị gỡ bỏ. Các mục bạn đã thêm hoặc thay đổi tại đây sau khi gộp sẽ được giữ lại.\n\nSau khi hoàn tác, thiết bị này sẽ hủy ghép đôi với tất cả thiết bị. Thiết bị kia không bị ảnh hưởng; bạn cần hoàn tác riêng trên thiết bị đó.';

  @override
  String get syncPausedPushBody =>
      'Nội dung trên các thiết bị khác sẽ được thay bằng nội dung bạn vừa khôi phục. Nếu ở đó có thay đổi chưa đồng bộ, cả hai bản đều được giữ lại để bạn chọn.';

  @override
  String get navDevices => 'Thiết bị';

  @override
  String get shellTotpFromClipboard => 'Đọc ảnh từ bảng nhớ tạm';

  @override
  String get shellClipboardNoImage => 'Không có ảnh nào trong bảng nhớ tạm';

  @override
  String get desktopTotpHint => 'Quét hoặc nhập khóa';

  @override
  String get restoreNoVaultBody =>
      'Để khôi phục, cần có một kho mật khẩu để khôi phục vào. Hãy đặt mật khẩu chính trước, rồi chọn bản sao lưu của bạn.\n\nKhi khôi phục, bạn sẽ nhập mật khẩu chính đã dùng khi tạo bản sao lưu. Kho mật khẩu mới có thể dùng cùng mật khẩu chính hoặc một mật khẩu mới.';

  @override
  String settingsImportSuccessInTrash(int n) {
    return ' ($n trong thùng rác)';
  }

  @override
  String get syncErrKeyringTitle => 'Không dùng được chùm khóa hệ thống';

  @override
  String get syncErrKeyringBody =>
      'Keystow lưu khóa ghép đôi trong chùm khóa hệ thống (GNOME Keyring hoặc KWallet). Hãy mở khóa chùm khóa, hoặc cài đặt nếu hệ thống chưa có, rồi thử lại. Kho mật khẩu của bạn không bị thay đổi.';

  @override
  String get syncTroubleFirewall => 'Cho phép Keystow qua tường lửa';

  @override
  String get syncTroubleFirewallBody =>
      'Tường lửa của máy tính này có thể đang chặn kết nối';

  @override
  String get vaultErrorAlreadyExists =>
      'Thiết bị này đã có kho mật khẩu. Hãy nhập mật khẩu chính của kho đó';

  @override
  String get vaultErrorBiometricsChanged =>
      'Vân tay hoặc khuôn mặt đã đăng ký trên thiết bị này đã thay đổi nên tính năng mở khóa bằng sinh trắc học đã bị tắt. Hãy mở khóa bằng mật khẩu chính, rồi bật lại trong Cài đặt';

  @override
  String get syncDesktopClipWaylandHint =>
      'Văn bản sao chép trên máy tính này chỉ được gửi khi bạn quay lại Keystow. Văn bản nhận được sẽ tự động vào bảng nhớ tạm.';

  @override
  String get settingsImportUntitled => 'Chưa có tên';

  @override
  String get settingsBannerBackupDirLost =>
      '⚠ Không mở được thư mục sao lưu nên các thay đổi gần đây chưa được sao lưu. Nếu thư mục nằm trên ổ đĩa ngoài, hãy kết nối ổ đĩa. Nếu không, hãy chọn lại thư mục sao lưu.';

  @override
  String syncSendOffHere(String name, String toggle) {
    return 'Chưa gửi được. Trên thiết bị này, hãy chọn $name và bật “$toggle”. Thiết bị kia cũng phải bật.';
  }

  @override
  String syncSendOffThere(String name, String toggle) {
    return 'Chưa gửi được. “$toggle” đang tắt trên $name hoặc màn hình đang khóa. Trong Keystow trên $name, hãy chọn thiết bị này và bật “$toggle”.';
  }

  @override
  String syncSendPeerLocked(String name) {
    return 'Chưa gửi được. $name đang khóa. Hãy mở khóa rồi gửi lại.';
  }

  @override
  String syncSendPartly(String names, String toggle) {
    return 'Chưa gửi được đến: $names. Hãy kiểm tra xem thiết bị có trực tuyến và đã bật “$toggle” chưa.';
  }

  @override
  String get syncMergeDiffOther => 'khác nội dung khác';

  @override
  String get syncConflictChanged =>
      'Mục này vừa được sửa lần nữa. Hãy xem nội dung mới rồi chọn.';
}
