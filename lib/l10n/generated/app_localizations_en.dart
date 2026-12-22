// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonDone => 'Done';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonNotNow => 'Not now';

  @override
  String snackCopyFailed(String error) {
    return 'Copy failed: $error';
  }

  @override
  String get navVault => 'Vault';

  @override
  String get navGenerator => 'Gen';

  @override
  String get navSettings => 'Settings';

  @override
  String get localeSystem => 'System default';

  @override
  String get localeZh => '简体中文';

  @override
  String get localeEn => 'English';

  @override
  String get localeChooseDialogTitle => 'Choose language';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionGeneral => 'General';

  @override
  String get settingsSectionSecurity => 'Security';

  @override
  String get settingsSectionData => 'Data';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String get settingsLanguageTitle => 'Language';

  @override
  String get authSetupTitle => 'Set master password';

  @override
  String get authSetupHelp =>
      'This password unlocks your entire vault. It cannot be recovered.';

  @override
  String get authSetupMasterPasswordLabel => 'Master password';

  @override
  String get authSetupConfirmPasswordLabel => 'Confirm password';

  @override
  String get authSetupPasswordTooShort =>
      'Password must be at least 8 characters';

  @override
  String get authSetupPasswordRequired => 'Please enter a password';

  @override
  String get authSetupPasswordMismatch => 'Passwords do not match';

  @override
  String get authSetupStrengthLabel => 'Strength';

  @override
  String get authSetupStrengthUnknown => 'Not entered';

  @override
  String get authSetupStrengthWeak => 'Weak';

  @override
  String get authSetupStrengthFair => 'Fair';

  @override
  String get authSetupStrengthStrong => 'Strong';

  @override
  String get authSetupStrengthVeryStrong => 'Very strong';

  @override
  String get authSetupBiometricUnlock => 'Biometric unlock';

  @override
  String get authSetupBiometricReason =>
      'Verify your identity to enable biometric unlock';

  @override
  String get authSetupBiometricSkipped =>
      'Biometric verification cancelled; biometric unlock not enabled.';

  @override
  String get authSetupCreateButton => 'Create vault';

  @override
  String get authLockSubtitle => 'Enter master password';

  @override
  String get authLockPasswordHint => 'Master password';

  @override
  String get authLockWrongPassword => 'Wrong password, please try again';

  @override
  String authLockWrongPasswordCount(int count) {
    return 'Wrong password ($count failed attempts)';
  }

  @override
  String authLockThrottled(String wait) {
    return 'Too many wrong attempts. Try again in $wait';
  }

  @override
  String authLockWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String authLockWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get authLockUnlockButton => 'Unlock';

  @override
  String get authLockFaceId => 'Face ID';

  @override
  String get authLockTouchId => 'Touch ID';

  @override
  String get vaultListTitle => 'Vault';

  @override
  String vaultListItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: '0 items',
    );
    return '$_temp0';
  }

  @override
  String get vaultListSortGrouped => 'Grouped';

  @override
  String get vaultListSortAlphabetical => 'A → Z';

  @override
  String get vaultListSortRecentlyUsed => 'Recent';

  @override
  String get vaultListSortAddedTime => 'Newest';

  @override
  String get vaultListSortSheetTitle => 'SORT';

  @override
  String get vaultListSortLabelGrouped => 'Grouped';

  @override
  String get vaultListSortLabelAlphabetical => 'Alphabetical';

  @override
  String get vaultListSortLabelRecentlyUsed => 'Recently used';

  @override
  String get vaultListSortLabelNewest => 'Newest first';

  @override
  String get vaultListFilterAll => 'All';

  @override
  String get vaultListOverflowCategories => 'Categories';

  @override
  String get vaultListOverflowTrash => 'Trash';

  @override
  String get vaultListSearchHint => 'Search title, username, URL or notes…';

  @override
  String get vaultListSearchEmpty => 'Type to start searching';

  @override
  String get vaultListSearchNoResult => 'No matching items found';

  @override
  String vaultListSearchError(String error) {
    return 'Search failed: $error';
  }

  @override
  String get vaultListSectionFavorites => 'Favorites';

  @override
  String get vaultListSectionOther => 'Other';

  @override
  String vaultListErrorLoading(String error) {
    return 'Error: $error';
  }

  @override
  String get vaultListTrashDialogTitle => 'Move to Trash';

  @override
  String vaultListTrashDialogContent(String title) {
    return '\"$title\" will be moved to the Trash. You can restore or permanently delete it there.';
  }

  @override
  String get vaultListTrashConfirm => 'Move to Trash';

  @override
  String vaultListQuickCopyCopied(String label) {
    return 'Copied $label (auto-clears in 30 s)';
  }

  @override
  String vaultListQuickCopyLoadError(String error) {
    return 'Load failed: $error';
  }

  @override
  String get vaultListQuickCopyNoData => 'Unable to load data';

  @override
  String get vaultListQuickCopyNoFields =>
      'No quick-copy fields for this item type';

  @override
  String get vaultListQuickCopyCopyUsername => 'Copy username';

  @override
  String get vaultListQuickCopyCopyPassword => 'Copy password';

  @override
  String get vaultListQuickCopyCopyTotpSecret => 'Copy TOTP secret';

  @override
  String get vaultListQuickCopyCopyCardNumber => 'Copy card number';

  @override
  String get vaultListQuickCopyCopyCvv => 'Copy CVV';

  @override
  String get vaultListQuickCopyLabelUsername => 'username';

  @override
  String get vaultListQuickCopyLabelPassword => 'password';

  @override
  String get vaultListQuickCopyLabelTotpSecret => 'TOTP secret';

  @override
  String get vaultListQuickCopyLabelCardNumber => 'card number';

  @override
  String get vaultListQuickCopyLabelCvv => 'CVV';

  @override
  String get vaultListEmptyTitle => 'No items yet';

  @override
  String get vaultListEmptySubtitle => 'Tap + to add your first item';

  @override
  String get vaultListDbIntegrityTitle => 'Database Integrity Check Failed';

  @override
  String get vaultListDbIntegrityContent =>
      'The database may be corrupted.\n\nIt is recommended to restore from a backup immediately, or contact the developer for help.';

  @override
  String get vaultListDbIntegrityIgnore => 'Ignore';

  @override
  String get vaultListDbIntegrityRestore => 'Restore backup';

  @override
  String get vaultListIosBackupTitle => 'Configure Auto Backup';

  @override
  String get vaultListIosBackupContent =>
      'To prevent data loss if the app crashes or is deleted, it is strongly recommended to enable auto backup now: choose a folder in the Files app (a folder in iCloud Drive or a third-party cloud service is recommended), and encrypted backups will be written there automatically.\n\nYou can change this later in Settings.';

  @override
  String get vaultListIosBackupLater => 'Later';

  @override
  String get vaultListIosBackupIcloud => 'Enable iCloud';

  @override
  String get vaultListIosBackupChooseDir => 'Choose folder';

  @override
  String get vaultListIosIcloudUnavailable =>
      'iCloud is not available on this device. Please choose an external folder instead.';

  @override
  String get vaultListIosIcloudSignIn =>
      'iCloud is unavailable. Make sure you are signed in to iCloud with iCloud Drive turned on. If it still fails, this build has no iCloud access; choose a folder instead.';

  @override
  String get vaultListIosIcloudEnabled => 'iCloud Drive backup enabled';

  @override
  String get vaultListIosNoDirSelected =>
      'No folder selected. You will be reminded on next launch.';

  @override
  String vaultListIosDirEnabled(String dir) {
    return 'Auto backup enabled: $dir';
  }

  @override
  String get vaultEditNavCancel => 'Cancel';

  @override
  String get vaultEditNavSave => 'Save';

  @override
  String get vaultEditNavTitleNew => 'New item';

  @override
  String get vaultEditNavTitleEdit => 'Edit';

  @override
  String get vaultEditDiscardTitle => 'Discard changes?';

  @override
  String get vaultEditDiscardSubtitle => 'DISCARD UNSAVED CHANGES?';

  @override
  String get vaultEditDiscardContent =>
      'You have unsaved changes.\nDiscarding cannot be undone.';

  @override
  String get vaultEditDiscardKeepEditing => 'Keep editing';

  @override
  String get vaultEditDiscardConfirm => 'Discard';

  @override
  String vaultEditSaveFailed(String error) {
    return 'Save failed: $error';
  }

  @override
  String get vaultEditFieldTitle => 'Title';

  @override
  String get vaultEditFieldTitleHint => 'e.g. GitHub';

  @override
  String get vaultEditFieldTitleRequired => 'Please enter a title';

  @override
  String get vaultEditTypeLogin => 'Login';

  @override
  String get vaultEditTypeCard => 'Card';

  @override
  String get vaultEditTypeIdentity => 'Identity';

  @override
  String get vaultEditTypeNote => 'Note';

  @override
  String get vaultEditSectionCredentials => 'Credentials';

  @override
  String get vaultEditSectionNotes => 'Notes';

  @override
  String get vaultEditSectionCard => 'Card';

  @override
  String get vaultEditSectionIdentity => 'Identity';

  @override
  String get vaultEditSectionAddress => 'Address';

  @override
  String get vaultEditSectionNoteContent => 'Note';

  @override
  String get vaultEditSectionOrganise => 'Organise';

  @override
  String get vaultEditFieldUsername => 'Username';

  @override
  String get vaultEditFieldPassword => 'Password';

  @override
  String get vaultEditFieldTotp => 'TOTP';

  @override
  String get vaultEditFieldNote => 'Note';

  @override
  String get vaultEditFieldCardholder => 'Cardholder';

  @override
  String get vaultEditFieldCardNumber => 'Number';

  @override
  String get vaultEditFieldCardBrand => 'Brand';

  @override
  String get vaultEditFieldExpMonth => 'Exp month';

  @override
  String get vaultEditFieldExpYear => 'Exp year';

  @override
  String get vaultEditFieldCvv => 'CVV';

  @override
  String get vaultEditFieldFirstName => 'First name';

  @override
  String get vaultEditFieldLastName => 'Last name';

  @override
  String get vaultEditFieldEmail => 'Email';

  @override
  String get vaultEditFieldPhone => 'Phone';

  @override
  String get vaultEditFieldAddress => 'Address';

  @override
  String get vaultEditHintOptional => 'Optional';

  @override
  String get vaultEditHintCardholderName => 'Name on card';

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
  String get vaultEditHintSecureNote => 'Enter encrypted note here…';

  @override
  String get vaultEditNoteRequired => 'Please enter content';

  @override
  String get vaultEditPasswordHintAutoGenerate => 'Tap the button to generate';

  @override
  String get vaultEditTotpHint => 'Scan QR or enter manually';

  @override
  String get vaultEditNotesHint => 'Add notes…';

  @override
  String get vaultEditAddUrl => 'Add URL';

  @override
  String get vaultEditFieldCategory => 'Category';

  @override
  String get vaultEditFieldFavorite => 'Favorite';

  @override
  String get vaultEditCategoryNone => 'None';

  @override
  String get vaultEditCategoryPickerTitle => 'Choose category';

  @override
  String get vaultEditCategoryPickerNone => 'None';

  @override
  String vaultDetailLoadError(String error) {
    return 'Load failed: $error';
  }

  @override
  String get vaultDetailNotFound => 'Item not found';

  @override
  String get vaultDetailSectionCredentials => 'Login credentials';

  @override
  String get vaultDetailSectionCustom => 'Custom';

  @override
  String get vaultDetailSectionHistory => 'History';

  @override
  String get vaultDetailFieldWebsite => 'Website';

  @override
  String get vaultDetailFieldExpiry => 'Expiry';

  @override
  String get vaultDetailFieldName => 'Name';

  @override
  String get vaultDetailFieldContent => 'Content';

  @override
  String get vaultDetailTotpInvalidKey => 'Invalid key';

  @override
  String vaultDetailCopiedAutoClear(String label) {
    return 'Copied $label (auto-clears in 30 s)';
  }

  @override
  String get vaultDetailHistoryLastUsed => 'Last used';

  @override
  String get vaultDetailHistoryModified => 'Modified';

  @override
  String get vaultDetailHistoryCreated => 'Created';

  @override
  String get vaultDetailTimeJustNow => 'just now';

  @override
  String get vaultDetailMoreTooltip => 'More';

  @override
  String get vaultTrashTitle => 'Trash';

  @override
  String get vaultTrashNavBack => 'Vault';

  @override
  String get vaultTrashEmpty => 'Empty';

  @override
  String get vaultTrashBannerText => 'Items auto-delete after 30 days.';

  @override
  String get vaultTrashEmptyTitle => 'Trash is empty';

  @override
  String vaultTrashDaysLeft(int days) {
    return '${days}d left';
  }

  @override
  String get vaultTrashMenuRestore => 'Restore';

  @override
  String get vaultTrashMenuDelete => 'Delete permanently';

  @override
  String get vaultTrashMenuTooltip => 'Actions';

  @override
  String get vaultTrashConfirmEmptyTitle => 'Empty Trash';

  @override
  String get vaultTrashConfirmEmptyContent =>
      'All items in the Trash will be permanently deleted and cannot be recovered.';

  @override
  String get vaultTrashConfirmEmptyAction => 'Empty';

  @override
  String get vaultTrashConfirmDeleteTitle => 'Delete permanently';

  @override
  String vaultTrashConfirmDeleteContent(String title) {
    return '\"$title\" will be permanently deleted and cannot be recovered.';
  }

  @override
  String vaultTrashRestoredSnack(String title) {
    return '\"$title\" restored';
  }

  @override
  String vaultTrashDeletedSnack(String title) {
    return '\"$title\" permanently deleted';
  }

  @override
  String vaultTrashLoadError(String error) {
    return 'Load failed: $error';
  }

  @override
  String get vaultHealthTitle => 'Password Health';

  @override
  String vaultHealthScanError(String error) {
    return 'Scan failed: $error';
  }

  @override
  String get vaultHealthScanning => 'Scanning vault…';

  @override
  String get vaultHealthHeadlineAllClear => 'All clear';

  @override
  String get vaultHealthHeadlineGood => 'Good, but…';

  @override
  String get vaultHealthHeadlineNeedsAttention => 'Needs attention';

  @override
  String get vaultHealthScoreOf100 => 'OF 100';

  @override
  String get vaultHealthIssuesSectionLabel => 'ISSUES';

  @override
  String vaultHealthIssuesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String vaultHealthNeedsAttentionDetail(int issues, int total) {
    return '$issues of $total items need attention.';
  }

  @override
  String get vaultHealthStatWeak => 'Weak';

  @override
  String get vaultHealthStatReused => 'Reused';

  @override
  String get vaultHealthKindWeak => 'Weak';

  @override
  String get vaultHealthKindReused => 'Reused';

  @override
  String get vaultHealthKindUnreadable => 'Unreadable';

  @override
  String get vaultHealthAllClearTitle => 'All clear';

  @override
  String get vaultHealthAllClearSubtitle => 'No weak or reused passwords found';

  @override
  String get vaultTotpNavCancel => 'Cancel';

  @override
  String get vaultTotpTitle => 'Scan QR';

  @override
  String get vaultTotpFrameHint => 'Position the code within the frame';

  @override
  String get vaultTotpEnterManually => 'Enter key manually';

  @override
  String get vaultIconTitle => 'Choose icon';

  @override
  String get vaultIconSearchHint => 'Search';

  @override
  String get vaultIconTabBrands => 'Brands';

  @override
  String get vaultIconTabUpload => 'Upload';

  @override
  String get vaultIconCurrentLabel => 'Current';

  @override
  String get vaultIconPickFromGallery => 'Choose from gallery';

  @override
  String get vaultIconAutoCrop => 'Auto-cropped to square';

  @override
  String get vaultIconSelectButton => 'Select photo';

  @override
  String vaultIconUploadError(String error) {
    return 'Image processing failed: $error';
  }

  @override
  String get vaultIconResetToAuto => 'Reset to auto';

  @override
  String get vaultIconNoMatch => 'No matching brands found';

  @override
  String get vaultIconCropTitle => 'Crop icon';

  @override
  String get catTitle => 'Categories';

  @override
  String catCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '1 category',
      zero: '0 categories',
    );
    return '$_temp0';
  }

  @override
  String catItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: '0 items',
    );
    return '$_temp0';
  }

  @override
  String get catEmptyTitle => 'No categories yet';

  @override
  String get catEmptyAddFirst => 'Add first category';

  @override
  String get catDialogTitleNew => 'New category';

  @override
  String get catDialogTitleEdit => 'Edit category';

  @override
  String get catFieldNameLabel => 'Category name';

  @override
  String get catFieldNameHint => 'e.g. Work';

  @override
  String get catSectionIcon => 'Icon';

  @override
  String get catSectionColor => 'Color';

  @override
  String get catDeleteTitle => 'Delete category';

  @override
  String catDeleteContent(String name) {
    return 'Delete category \"$name\"? Items in this category will become uncategorized.';
  }

  @override
  String get genTitle => 'Generator';

  @override
  String get genCopiedSnack => 'Copied · auto-clears in 30 s';

  @override
  String get genGeneratedLabel => 'Generated';

  @override
  String genWordCount(int count) {
    return '$count words';
  }

  @override
  String genCharCount(int count) {
    return '$count chars';
  }

  @override
  String genEntropyHint(int chars, int bits) {
    return '$chars chars · entropy $bits bits';
  }

  @override
  String get genStrengthLabel => 'Strength';

  @override
  String get genModeRandom => 'Random';

  @override
  String get genModePassphrase => 'Passphrase';

  @override
  String get genModePassword => 'Password';

  @override
  String get genModePin => 'PIN';

  @override
  String get genLength => 'Length';

  @override
  String get genWords => 'Words';

  @override
  String get genUppercase => 'Uppercase';

  @override
  String get genLowercase => 'Lowercase';

  @override
  String get genDigits => 'Digits';

  @override
  String get genSymbols => 'Symbols';

  @override
  String get genSeparatorLabel => 'Separator';

  @override
  String get genSepHyphen => 'Hyphen';

  @override
  String get genSepUnderscore => 'Underscore';

  @override
  String get genSepDot => 'Dot';

  @override
  String get genSepSpace => 'Space';

  @override
  String genHistoryTitle(int count) {
    return 'Recent · $count';
  }

  @override
  String get genClearHistory => 'Clear history';

  @override
  String get genUsePassword => 'Use';

  @override
  String get genUseTooltip => 'Use this password';

  @override
  String get genSheetTitle => 'Generate password';

  @override
  String get settingsAutoLockPickerTitle => 'AUTO-LOCK';

  @override
  String get settingsTimeout30s => '30 seconds';

  @override
  String get settingsTimeout1m => '1 minute';

  @override
  String get settingsTimeout5m => '5 minutes';

  @override
  String get settingsTimeout15m => '15 minutes';

  @override
  String get settingsTimeoutNever => 'Never';

  @override
  String get settingsAutoLock => 'Auto-lock';

  @override
  String get settingsHealthReport => 'Health report';

  @override
  String get settingsChangeMasterPassword => 'Change master password';

  @override
  String get settingsRebindBiometrics => 'Rebind biometrics';

  @override
  String get settingsChangePwdTitle => 'Change master password';

  @override
  String get settingsChangePwdSubtitle => 'CHANGE MASTER PASSWORD';

  @override
  String get settingsChangePwdCurrentLabel => 'Current password';

  @override
  String get settingsChangePwdCurrentRequired =>
      'Please enter current password';

  @override
  String get settingsChangePwdNewLabel => 'New password';

  @override
  String get settingsChangePwdConfirmLabel => 'Confirm new password';

  @override
  String get settingsChangePwdInputHint => 'Enter password';

  @override
  String get settingsChangePwdSuccess => 'Master password updated';

  @override
  String get settingsBackupFolder => 'Backup folder';

  @override
  String get settingsBackupNow => 'Back up now';

  @override
  String get settingsResetToDefaultFolder => 'Reset to default folder';

  @override
  String get settingsCompleteIosSetup => 'Complete iOS setup';

  @override
  String get settingsBackupNowUnlockFirst => 'Please unlock the vault first';

  @override
  String get settingsBackupSuccess => 'Backup completed';

  @override
  String get settingsBackupFailed =>
      'Backup failed. Check folder permissions or cloud connection';

  @override
  String get settingsAutoBackupDirSet =>
      'Backup folder set. iOS auto-backup enabled';

  @override
  String get settingsAutoBackupDirSetGeneric => 'Backup folder set';

  @override
  String get settingsPickFolderDialogTitle => 'Select backup folder';

  @override
  String get settingsBackupDirCleared =>
      'Restored default folder. iOS auto-backup requires reconfiguration';

  @override
  String get settingsBackupDirClearedGeneric =>
      'Restored default backup folder';

  @override
  String get settingsSandboxWarningTitle =>
      'Warning: folder is inside the app sandbox';

  @override
  String get settingsSandboxWarningContent =>
      'The folder you selected is inside the current app sandbox. Uninstalling or reinstalling the app will delete all backup files permanently.\n\nPlease choose a folder outside the app, for example:\n• macOS: ~/Documents, external drive, iCloud Drive\n• Android: Downloads, Documents, or a public folder on an SD card\n• iOS: Use the Files app to pick a folder in iCloud Drive or outside the app\n\nUse this folder anyway?';

  @override
  String get settingsSandboxWarningUseAnyway => 'Use anyway';

  @override
  String get settingsIosAutoBackupSetupTitle => 'Enable iOS auto-backup';

  @override
  String get settingsIosAutoBackupSetupContent =>
      'To prevent the default Documents folder from being cleared by the system when the app is uninstalled or reinstalled, iOS auto-backup requires a one-time setup.\n\nChoose one of the following:\n1. Select a folder outside the app sandbox (iCloud Drive recommended)\n2. Enable iCloud Drive cloud backup';

  @override
  String get settingsIosAutoBackupSetupEnableIcloud => 'Enable iCloud';

  @override
  String get settingsIosAutoBackupSetupChooseFolder => 'Choose folder';

  @override
  String get iosBackupWirelessDataNote =>
      'After you choose a folder, iOS may ask whether to allow wireless data. The system shows this when the folder is accessed; the backup is only written to the folder you chose, and this step doesn\'t need a network connection.';

  @override
  String get settingsBannerIosNotConfigured =>
      'iOS auto-backup is not enabled. You must first select a folder outside the app sandbox or enable cloud backup.';

  @override
  String get settingsBannerAndroidDefault =>
      'When no folder is configured, auto-backup writes to \"PasswordVault Backups\" in the system Downloads folder, which is preserved after uninstalling. It is lost if the phone is lost or factory reset, so copy the backup files to a computer or cloud drive from time to time.';

  @override
  String get settingsBannerIosCloudOnly =>
      'On iOS, local auto-backup requires selecting an external folder via the Files app. Currently only cloud backup is enabled; consider also selecting an external folder as a second layer.';

  @override
  String get settingsBannerDefault =>
      'When no folder is configured, backup writes to the default location. It is recommended to also enable cloud backup or choose a folder outside the app.';

  @override
  String get settingsBannerSandboxWarning =>
      '⚠ The current backup folder is inside the app sandbox. Uninstalling or reinstalling the app will delete all backups. Please switch to a folder outside the sandbox or enable cloud backup.';

  @override
  String get settingsBackupDirDetailNotConfigured => 'Not configured';

  @override
  String get settingsBackupDirDetailNoLocalFolder => 'No local folder selected';

  @override
  String get settingsBackupDirDetailDefault => 'Default';

  @override
  String get settingsBackupDirDetailLoading => 'Loading…';

  @override
  String get settingsICloudUploaded => 'Latest backup is in iCloud';

  @override
  String get settingsICloudUploading =>
      'Saved on this device, waiting to upload';

  @override
  String get settingsICloudQuotaExceeded =>
      'iCloud is full. Latest backup not uploaded';

  @override
  String get settingsICloudUploadFailed =>
      'Latest backup could not be uploaded';

  @override
  String get settingsICloudBackupMissing =>
      'Latest backup is missing. Back up now';

  @override
  String get settingsICloudBackup => 'iCloud Drive backup';

  @override
  String get settingsICloudUnavailableHint =>
      'Not available. Turn on iCloud Drive in iOS Settings, then come back';

  @override
  String get settingsICloudUnavailable =>
      'iCloud is unavailable. Make sure you are signed in to iCloud with iCloud Drive turned on. If it still fails, this build has no iCloud access; use a backup folder instead.';

  @override
  String get settingsICloudEnabled => 'iCloud Drive backup enabled';

  @override
  String get settingsICloudDisabledIosWarning =>
      'iCloud Drive backup disabled. iOS auto-backup is now paused';

  @override
  String get settingsICloudDisabled => 'iCloud Drive backup disabled';

  @override
  String get settingsGDriveSignInCanceled => 'Google sign-in was not completed';

  @override
  String get settingsGDrivePermissionNeeded =>
      'Drive access was not granted. Try again and tick the Google Drive box on Google\'s page';

  @override
  String get settingsGDrivePermissionMissing =>
      'No Drive access. Tap to allow it again';

  @override
  String get settingsGDriveQuotaExceeded =>
      'Google Drive is full. Latest backup not uploaded';

  @override
  String get settingsGDriveOffline => 'Can\'t reach Google. Check your network';

  @override
  String get settingsGDriveUploadFailed =>
      'Last Google Drive request failed. Tap Back up now to retry';

  @override
  String get settingsGDriveDisabledIosWarning =>
      'Google Drive backup disabled. iOS auto-backup is now paused';

  @override
  String get settingsGDriveBackup => 'Google Drive backup';

  @override
  String get settingsGDriveConnected => 'Connected';

  @override
  String get settingsGDriveSignInRequired => 'Sign in to Google required';

  @override
  String get settingsGDriveSignInFailed =>
      'Google sign-in failed. Please try again';

  @override
  String get settingsGDriveEnabled => 'Google Drive backup enabled';

  @override
  String get settingsGDriveDisabled => 'Google Drive backup disabled';

  @override
  String get settingsExportEncryptedBackup => 'Export encrypted backup';

  @override
  String get settingsImportBackup => 'Import from .pvbak file';

  @override
  String get settingsImportBitwarden => 'Import from Bitwarden CSV';

  @override
  String get settingsExportCsv => 'Export as CSV';

  @override
  String get settingsExportCsvTitle => 'Export plaintext CSV';

  @override
  String get settingsExportCsvContent =>
      'The CSV file will contain all plaintext passwords (including username, password, and TOTP secret).\n\nOnly do this in a secure environment. Delete the file promptly after export and do not transmit it over insecure channels.';

  @override
  String get settingsExportCsvConfirm => 'Export';

  @override
  String get settingsExportSubject => 'Keystow CSV Export';

  @override
  String get settingsExportJson => 'Export as JSON';

  @override
  String get settingsExportJsonSubtitle =>
      'Includes cards and identities; can be imported back';

  @override
  String get settingsExportJsonContent =>
      'The JSON file will contain every item in plaintext: usernames, passwords, TOTP secrets, card numbers and security codes, identities and notes.\n\nOnly do this in a secure environment. Delete the file promptly after export and do not transmit it over insecure channels.';

  @override
  String get settingsExportJsonNotIncluded =>
      'Items in the trash and custom icons are not included. To move everything to a new device, use an encrypted backup.';

  @override
  String get settingsExportJsonSubject => 'Keystow JSON Export';

  @override
  String settingsExportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get settingsImportModeTitle => 'Choose import mode';

  @override
  String get settingsImportModeContent =>
      'Overwrite restore: items from the backup overwrite existing data; items only in the current vault are kept.\n\nAppend merge: only items not already in the vault are imported; existing items are skipped.';

  @override
  String get settingsImportModeAppend => 'Append merge';

  @override
  String get settingsImportModeOverwrite => 'Overwrite restore';

  @override
  String get settingsImportPasswordTitle => 'Enter backup master password';

  @override
  String get settingsImportPasswordLabel => 'Master password';

  @override
  String get settingsImportOk => 'OK';

  @override
  String get settingsImportReadFileFailed => 'Cannot read file';

  @override
  String get settingsImportUnlockFirst => 'Please unlock the vault first';

  @override
  String get settingsImportProgress => 'Importing…';

  @override
  String settingsImportProgressCount(int current, int total) {
    return '$current / $total items';
  }

  @override
  String get settingsImportAnalyzing => 'Analyzing file…';

  @override
  String settingsImportBitwardenFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String settingsImportSuccess(
      int added, String replaced, String skipped, String errors) {
    return 'Backup restored: $added added$replaced$skipped$errors';
  }

  @override
  String settingsImportSuccessReplaced(int n) {
    return ', $n overwritten';
  }

  @override
  String settingsImportSuccessSkipped(int n) {
    return ', $n skipped';
  }

  @override
  String settingsImportSuccessErrors(int n) {
    return ', $n failed';
  }

  @override
  String settingsImportBitwardenSuccess(
      int imported, String skipped, String errors) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: 'Imported $imported items$skipped$errors',
      one: 'Imported 1 item$skipped$errors',
    );
    return '$_temp0';
  }

  @override
  String get settingsVersionTitle => 'Version';

  @override
  String vaultDetailTimeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}m ago',
      one: '1m ago',
    );
    return '$_temp0';
  }

  @override
  String vaultDetailTimeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}h ago',
      one: '1h ago',
    );
    return '$_temp0';
  }

  @override
  String routerLoadFailed(String error) {
    return 'Failed to load: $error';
  }

  @override
  String get routerItemNotFound => 'Item does not exist or has been deleted';

  @override
  String routerPageNotFound(String error) {
    return 'Page not found: $error';
  }

  @override
  String get brandCatPopular => 'Popular';

  @override
  String get brandCatCnSocial => 'Social & Messaging (CN)';

  @override
  String get brandCatCnShopping => 'Shopping & Lifestyle (CN)';

  @override
  String get brandCatCnFinance => 'Finance (CN)';

  @override
  String get brandCatGlobalTech => 'Global Tech';

  @override
  String get brandCatGlobalSocial => 'Global Messaging';

  @override
  String get brandCatGlobalFinance => 'Global Finance';

  @override
  String get brandCatCloud => 'Cloud';

  @override
  String get brandCatEmail => 'Email';

  @override
  String get brandCatGaming => 'Gaming';

  @override
  String get brandCatSecurity => 'Security & Tools';

  @override
  String get vaultErrorSetupFailed =>
      'Failed to initialize vault, please try again';

  @override
  String get vaultErrorUnlockUnknown => 'Vault error, please try again later';

  @override
  String get vaultErrorBiometricFailed =>
      'Biometric unlock failed, please use master password';

  @override
  String get vaultEditDraftRestored =>
      'Restored the edits you hadn\'t saved before the vault locked';

  @override
  String get vaultErrorBiometricNeedsPassword =>
      'This update needs one unlock with your master password. Biometric unlock will work again afterwards.';

  @override
  String get vaultErrorOldPasswordWrong => 'Current password is incorrect';

  @override
  String get vaultErrorSaveNewMasterFailed =>
      'Failed to save new master password';

  @override
  String get vaultErrorChangeMasterRollbackFailed =>
      'Failed to change master password and rollback incomplete, please check data immediately';

  @override
  String get vaultErrorChangeMasterRolledBack =>
      'Failed to change master password, data has been rolled back';

  @override
  String get vaultErrorBackupCorrupted =>
      'The backup file is corrupted or not a supported backup';

  @override
  String get authLockBiometricReason =>
      'Verify your identity to unlock the vault';

  @override
  String get settingsExportShareSubject => 'Keystow Backup';

  @override
  String get vaultDetailOpenUrlFailed => 'Couldn\'t open this link';

  @override
  String get vaultEditLabelUrl => 'URL';

  @override
  String get vaultEditLabelTotp => 'TOTP';

  @override
  String get vaultEditLabelCvv => 'CVV';

  @override
  String get vaultTotpUnsupportedCode =>
      'This QR code isn\'t supported. Scan a TOTP two-factor code.';

  @override
  String get catNameRequired => 'Enter a category name';

  @override
  String get catNameDuplicate => 'A category with this name already exists';

  @override
  String catDeleteFailed(String error) {
    return 'Delete failed: $error';
  }

  @override
  String settingsBannerLastBackupFailed(String targets) {
    return '⚠ The last backup failed ($targets), so recent changes may not be backed up. Check the backup folder permission or cloud connection, then tap \"Back up now\" to retry.';
  }

  @override
  String get settingsExportCsvNotIncluded =>
      'Cards, identities and items in the trash are not included, because the Bitwarden CSV format does not support them.';

  @override
  String get settingsBackupDirInsideApp =>
      'You can\'t use the app\'s own folder: backups there are deleted when the app is uninstalled. Choose iCloud Drive or another folder under On My iPhone.';

  @override
  String settingsImportInterrupted(int imported, int total) {
    return 'Import was interrupted by auto-lock: $imported imported out of $total rows. Import the same file again to finish; items already imported are skipped.';
  }

  @override
  String get settingsImportBackupInterrupted =>
      'Restore was interrupted by auto-lock and did not finish. Please import again.';

  @override
  String get vaultEditAddCustomField => 'Add custom field';

  @override
  String get vaultEditCustomFieldNameHint => 'Field name';

  @override
  String get vaultEditCustomFieldValueHint => 'Value';

  @override
  String get vaultEditExpMonthInvalid =>
      'Expiry month must be between 1 and 12';

  @override
  String get vaultEditExpYearInvalid => 'Expiry year must be 2 or 4 digits';

  @override
  String get vaultEditKeyboardNext => 'Next';

  @override
  String get vaultEditKeyboardDone => 'Done';

  @override
  String get settingsRebindBiometricsDone =>
      'Biometric unlock has been set up again';

  @override
  String get bioPromptTitle => 'Verify your identity';

  @override
  String get bioPromptHint => 'Verify your biometrics';

  @override
  String get bioNotRecognized => 'Not recognized. Try again.';

  @override
  String get bioSuccess => 'Verified';

  @override
  String get bioRequiredTitle => 'Biometrics required';

  @override
  String get bioScreenLockRequiredTitle => 'Screen lock required';

  @override
  String get bioScreenLockSetupDescription =>
      'Set up a screen lock in system settings first.';

  @override
  String get bioGoToSettings => 'Go to settings';

  @override
  String get bioGoToSettingsDescription =>
      'No biometrics are enrolled on this device. Add them in system settings.';

  @override
  String get commonErrorGeneric => 'Something went wrong. Please try again.';

  @override
  String get vaultErrorBackupWrongPassword => 'Wrong backup password';

  @override
  String get vaultErrorBackupNewerVersion =>
      'This backup was made by a newer version of the app. Update the app first.';

  @override
  String get lockForgotPasswordLink => 'Forgot master password?';

  @override
  String get lockForgotTitle => 'Forgot your master password';

  @override
  String get lockForgotNoRecoveryTitle =>
      'Your master password can\'t be recovered';

  @override
  String get lockForgotNoRecoveryBody =>
      'Only you know your master password. The app doesn\'t store or upload it, and the developer can\'t see or reset it. Without it, the vault on this device can\'t be opened.';

  @override
  String get lockForgotRestoreTitle =>
      'You can erase the data and restore from a backup';

  @override
  String get lockForgotRestoreBody =>
      'If you made a backup, erase the data on this device (uninstall and reinstall the app; on Android you can also clear the app\'s data in system settings), create a new vault, then restore from the backup. Anything on this device that wasn\'t backed up will be lost.';

  @override
  String get lockForgotBackupTitle =>
      'Restoring a backup needs the master password it was made with';

  @override
  String get lockForgotBackupBody =>
      'A backup is encrypted with the master password in use when it was made, and you need that password to restore it. If the backup was made with the password you forgot, it can\'t be restored either.';

  @override
  String get lockForgotBack => 'Back to unlock';

  @override
  String get lockShowPassword => 'Show password';

  @override
  String get lockHidePassword => 'Hide password';

  @override
  String get setupNoRecoveryTitle => 'Remember your master password';

  @override
  String get setupNoRecoveryBody =>
      'Your master password can\'t be recovered or reset. If you forget it, neither your vault nor the backups encrypted with it can be opened. Write it down and keep it somewhere safe.';

  @override
  String get setupWeakTitle => 'This master password is weak';

  @override
  String get setupWeakBody =>
      'This master password is easy to guess: anyone who gets your device or a backup file can try passwords offline as many times as they like. Use 12 or more characters mixing upper- and lowercase letters, numbers and symbols, or a few random words.';

  @override
  String get setupWeakUseAnyway => 'Use anyway';

  @override
  String get setupWeakChange => 'Change it';

  @override
  String get setupHaveBackup => 'Have a backup? Restore it';

  @override
  String get appErrorTitle => 'Something went wrong here';

  @override
  String get appErrorBody =>
      'This part of the screen couldn\'t be shown. Go back and try again; if it keeps happening, restart the app.';

  @override
  String get settingsLastBackupLocal => 'Last local backup';

  @override
  String get settingsLastBackupICloud => 'Last iCloud backup';

  @override
  String get settingsLastBackupGDrive => 'Last Google Drive backup';

  @override
  String get settingsLastBackupNever => 'Never';

  @override
  String get settingsBackupLocalFailed =>
      'Local backup failed. Check the backup folder\'s permissions.';

  @override
  String get settingsBackupICloudFailed =>
      'iCloud backup failed. Check your iCloud sign-in and storage.';

  @override
  String get settingsBackupGDriveFailed =>
      'Google Drive backup failed. See the Google Drive row in Settings for the reason.';

  @override
  String get settingsBackupTargetLocal => 'local';

  @override
  String get settingsBackupTargetSeparator => ', ';

  @override
  String get settingsBackupUpToDate =>
      'Nothing has changed since the last backup. It\'s up to date.';

  @override
  String get settingsBackupInProgress => 'Backing up…';

  @override
  String get settingsGDriveSessionExpired => 'Signed out. Tap to sign in again';

  @override
  String get settingsGDriveChecking => 'Checking…';

  @override
  String settingsBackupAfterSetup(String setting, String result) {
    return '$setting $result';
  }

  @override
  String restoreBackupInfo(String time, int count) {
    return 'Backup from $time\n$count items';
  }

  @override
  String restoreBackupInfoTrash(int n) {
    return ' ($n in trash)';
  }

  @override
  String get restoreBackupTimeUnknown => 'unknown time';

  @override
  String get restoreWrongPasswordRetry =>
      'Wrong password. Enter the master password used when this backup was made.';

  @override
  String restoreFailedTitlesTitle(int n) {
    return '$n items couldn\'t be restored';
  }

  @override
  String restoreFailedTitlesMore(int n) {
    return '…and $n more';
  }

  @override
  String get restoreTitle => 'Restore from backup';

  @override
  String get restoreBack => 'Back';

  @override
  String get restoreIntro =>
      'Pick a backup to restore. You\'ll need the master password that was in use when the backup was made.';

  @override
  String get restoreNoVaultTitle => 'Create a vault first';

  @override
  String get restoreNoVaultBody =>
      'Restoring needs a vault to restore into. Set a master password first, then go to Settings › Restore from backup and pick your backup.\n\nWhen restoring you\'ll enter the master password that was in use when the backup was made. The new vault can use the same master password or a new one.';

  @override
  String get restoreNoVaultAction => 'Set master password';

  @override
  String get restoreSectionLocal => 'Backup folder';

  @override
  String get restoreEmpty => 'No backups found';

  @override
  String get restoreEmptyReinstallHint =>
      'If you reinstalled the app, your earlier backups are still on this phone — Android just doesn\'t let the app list them. Tap \"Choose another backup file…\" below and pick the newest file in Downloads › PasswordVault Backups.';

  @override
  String get restoreLoadFailed => 'Couldn\'t load backups';

  @override
  String get restoreSignInRequired =>
      'Sign in to Google Drive again to see backups';

  @override
  String get restoreGoogleSignIn => 'Sign in to Google to see backups in Drive';

  @override
  String get restoreTapToSignIn => 'Tap to sign in';

  @override
  String get restoreTapToRetry => 'Tap to try again';

  @override
  String get restoreICloudEmptyHint =>
      'On a new or reset phone, iCloud may take a while to show them. Tap to check again';

  @override
  String get restoreThisVault => 'This vault';

  @override
  String get restoreOtherVault => 'Another vault';

  @override
  String get restorePickFile => 'Choose another backup file…';

  @override
  String get restoreReadFailed => 'Couldn\'t read this backup';

  @override
  String get settingsRestoreFromBackup => 'Restore from backup';

  @override
  String get settingsTimeoutImmediate => 'Immediately';

  @override
  String get settingsBiometricUnlock => 'Biometric unlock';

  @override
  String get settingsBiometricEnabled => 'Biometric unlock turned on';

  @override
  String get settingsBiometricDisabled => 'Biometric unlock turned off';

  @override
  String get settingsAllowScreenshots => 'Allow screenshots';

  @override
  String get settingsAllowScreenshotsDetail =>
      'When off, the app can\'t be captured in screenshots or screen recordings';

  @override
  String get settingsAutofill => 'Autofill';

  @override
  String get settingsAutofillOn => 'On';

  @override
  String get settingsAutofillOff => 'Off';

  @override
  String get settingsAutofillCopyCode => 'Copy verification code';

  @override
  String get settingsAutofillCopyCodeDetail =>
      'Copies the login\'s current code when autofill fills its password';

  @override
  String get settingsAutofillDialogTitle => 'Autofill passwords';

  @override
  String get settingsAutofillStatusOn => 'This app is your autofill service.';

  @override
  String get settingsAutofillStatusOff =>
      'This app isn\'t your autofill service yet. Choose it in system settings.';

  @override
  String get settingsAutofillRequirements =>
      'Before it works:\n1. Turn on biometric unlock here in Settings — you\'ll confirm with it before anything is filled.\n2. For an app (not a website), add its address to the item as androidapp://package name, for example androidapp://com.example.app.\n3. In Chrome, open Settings › Autofill services and choose “Autofill using another service”.\n\nWhen a page marks its verification code field, Keystow can fill the code too.';

  @override
  String get settingsAutofillStatusOnIos =>
      'Keystow is turned on in AutoFill & Passwords.';

  @override
  String get settingsAutofillStatusOffIos =>
      'Not turned on yet. Go to Settings › General › AutoFill & Passwords and turn on Keystow.';

  @override
  String get settingsAutofillRequirementsIos =>
      'How to use it: in a sign-in form in Safari or another app, tap the suggestion above the keyboard, or tap Passwords and choose Keystow, then unlock with Face ID or your master password.\nAdd the website address to a login so it shows up as a suggestion for that site.\nOn iOS 18 or later, Keystow can also fill verification codes for logins that have one.';

  @override
  String get settingsAutofillOpenSettings => 'Open system settings';

  @override
  String get settingsExportBackupNote =>
      'This backup is protected with your current master password. You\'ll need that password to restore it — even if you change your master password later.';

  @override
  String get settingsExportBackupContinue => 'Export';

  @override
  String get settingsChangePwdSuccessOldBackups =>
      'Master password updated. Backups made before now still need the old password to restore.';

  @override
  String get settingsImportCsv => 'Import from another password manager';

  @override
  String get settingsImportCsvSources =>
      'Exports from Bitwarden, 1Password, KeePass, LastPass, Enpass, Chrome, Safari and more';

  @override
  String get settingsImportCsvUnrecognized =>
      'This file isn\'t recognized. Supported: Bitwarden (CSV or JSON, including password-protected JSON); 1Password (.1pux or CSV); KeePass / KeePassXC (.kdbx, XML or CSV); Enpass (JSON); Dashlane (the exported zip or its CSV files); and CSV exports from LastPass, Proton Pass, NordPass, RoboForm, Chrome, Edge, Firefox and Safari.';

  @override
  String get settingsImportEncryptedFile =>
      'This Bitwarden export is encrypted with your account key and can only be opened by that Bitwarden account. Export again from Bitwarden as .json, or as encrypted .json with a file password.';

  @override
  String get settingsImportFilePasswordBitwarden =>
      'Enter the export file password';

  @override
  String get settingsImportFilePasswordKeePass =>
      'Enter the KeePass master password';

  @override
  String get settingsImportFilePasswordLabel => 'File password';

  @override
  String get settingsImportFileWrongPassword =>
      'Wrong password. Please try again.';

  @override
  String get settingsImportKeePassWrongPassword =>
      'Wrong master password or key file. Please try again.';

  @override
  String get settingsImportKeyFile => 'Key file';

  @override
  String get settingsImportKeyFileNone => 'None (optional)';

  @override
  String get settingsImportKeyFileChoose => 'Choose';

  @override
  String get settingsImportKeyFileRemove => 'Don\'t use a key file';

  @override
  String settingsImportUnsupportedFile(String detail) {
    return 'This file uses a version or encryption method that isn\'t supported yet ($detail). Export it as XML or CSV from the original app and import that instead.';
  }

  @override
  String get settingsBackupDirNotWritable =>
      'Can\'t write to this folder. Choose a different one.';

  @override
  String get settingsIosStopLocalBackup => 'Stop backing up to this folder';

  @override
  String get settingsIosStopLocalBackupTitle => 'Stop local backup?';

  @override
  String get settingsIosStopLocalBackupContent =>
      'Automatic backups will no longer be written to this folder. Backup files already there are kept.';

  @override
  String get settingsIosStopLocalBackupNoCloud =>
      'iCloud backup is off, so automatic backups will stop until you set them up again.';

  @override
  String get settingsIosStopLocalBackupConfirm => 'Stop';

  @override
  String get settingsLicenses => 'Open-source licenses';

  @override
  String get settingsFeedback => 'Feedback';

  @override
  String get settingsPrivacyPolicy => 'Privacy policy';

  @override
  String get settingsComingSoon => 'Coming soon';

  @override
  String get settingsOpenLinkFailed => 'Couldn\'t open the link';

  @override
  String get vaultDetailSectionPasswordHistory => 'Password history';

  @override
  String vaultDetailPasswordHistoryShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count previous passwords',
      one: 'Show 1 previous password',
    );
    return '$_temp0';
  }

  @override
  String get vaultDetailPasswordHistoryHide => 'Hide previous passwords';

  @override
  String vaultDetailPasswordHistoryEntry(String date) {
    return 'Replaced $date';
  }

  @override
  String get vaultListQuickCopyCopyTotpCode => 'Copy verification code';

  @override
  String get vaultListQuickCopyLabelTotpCode => 'Verification code';

  @override
  String get vaultListEmptyRestoreHint => 'Have a backup? Restore it';

  @override
  String vaultHealthReusedGroup(int count) {
    return '$count items share this password';
  }

  @override
  String get vaultTotpPermissionDeniedTitle => 'Camera access is off';

  @override
  String get vaultTotpPermissionDeniedBody =>
      'Scanning needs the camera. Allow camera access for this app in system settings, or enter the key manually.';

  @override
  String get vaultTotpCameraErrorTitle => 'Camera unavailable';

  @override
  String get vaultTotpCameraErrorBody =>
      'The camera couldn\'t start. You can enter the key manually.';

  @override
  String get vaultTotpOpenSettings => 'Open Settings';

  @override
  String get vaultTotpOpenSettingsFailed =>
      'Couldn\'t open system settings. Turn on camera access for this app in system settings.';

  @override
  String get vaultA11yShow => 'Show';

  @override
  String get vaultA11yHide => 'Hide';

  @override
  String get vaultA11yOpenUrl => 'Open website';

  @override
  String get vaultA11yFavorite => 'Add to favorites';

  @override
  String get vaultA11yUnfavorite => 'Remove from favorites';

  @override
  String get vaultA11ySearch => 'Search';

  @override
  String get vaultA11yLock => 'Lock vault';

  @override
  String get vaultA11yBack => 'Back';

  @override
  String get vaultA11yGeneratePassword => 'Generate password';

  @override
  String get vaultA11yNewItem => 'New item';

  @override
  String get vaultA11yScanQr => 'Scan QR code';

  @override
  String get vaultA11yRemove => 'Remove';

  @override
  String get catA11yReorder => 'Drag to reorder';

  @override
  String vaultListBackupFailingBanner(int count) {
    return 'Backup has failed $count times in a row. Tap to check.';
  }

  @override
  String vaultListSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Search $count items',
      one: 'Search 1 item',
      zero: 'Search',
    );
    return '$_temp0';
  }

  @override
  String get vaultListFilterFavorites => 'Favorites';

  @override
  String vaultListHealthWeak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weak passwords',
      one: '1 weak password',
    );
    return '$_temp0';
  }

  @override
  String vaultListHealthReused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count groups of reused passwords',
      one: '1 group of reused passwords',
    );
    return '$_temp0';
  }

  @override
  String get vaultListRecentlyUsed => 'Recently used';

  @override
  String get vaultA11ySort => 'Sort';

  @override
  String get vaultA11yRefresh => 'Refresh';

  @override
  String get vaultDetailTotpCode => 'Verification code';

  @override
  String get settingsSectionVault => 'Vault';

  @override
  String get settingsSectionBackupSync => 'Backup & sync';

  @override
  String get settingsBackupLocalGroup => 'On this device';

  @override
  String get settingsBackupCloudGroup => 'Cloud';

  @override
  String get settingsDataTransfer => 'Import & export';

  @override
  String get genA11yHistory => 'Generation history';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get appearanceSkinSection => 'Skin';

  @override
  String get appearanceModeSection => 'Light & dark';

  @override
  String get skinAurora => 'Aurora glass';

  @override
  String get skinPaper => 'Warm paper';

  @override
  String get skinVaultNight => 'Vault night';

  @override
  String get themeModeSystem => 'System';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get appearanceDarkOnlyHint => 'Vault night only comes in dark.';

  @override
  String get appearanceSelected => 'Selected';
}
