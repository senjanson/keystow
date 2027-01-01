// ignore_for_file: text_direction_code_point_in_literal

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
      'Biometric verification canceled; biometric unlock not enabled.';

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
  String get vaultListSortSheetTitle => 'Sort';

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
  String get vaultListSearchHint => 'Search title, username, URL…';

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
  String get vaultEditDiscardContent =>
      'You have unsaved changes.\nDiscarding cannot be undone.';

  @override
  String get vaultEditDiscardKeepEditing => 'Keep editing';

  @override
  String get vaultEditDiscardConfirm => 'Discard';

  @override
  String get vaultDraftLossTitle => 'You have unsaved changes';

  @override
  String get vaultDraftLossContent =>
      'You were editing an item when Keystow locked, and it wasn\'t saved.\nUnlock to keep editing. If you quit now, the changes are lost.';

  @override
  String get vaultDraftLossStay => 'Don\'t quit';

  @override
  String get vaultDraftLossQuit => 'Quit anyway';

  @override
  String get vaultEditLeftoverTitle => 'Some content won’t be saved';

  @override
  String get vaultEditLeftoverBody =>
      'After changing the type there’s no place for these, so they won’t be saved:';

  @override
  String get vaultEditLeftoverSave => 'Save anyway';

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
  String get vaultEditSectionOrganise => 'Organize';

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
      'Stopped backing up to this folder. Automatic backups are off until you set them up again';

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
  String get settingsExportBackupHint =>
      'Protected by your current master password';

  @override
  String get settingsImportBackupHint =>
      'Enter the master password used at the time';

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
  String settingsImportLostPasskeys(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'The passkeys of $n items were not imported. Keep your old vault, or you may not be able to sign in to those accounts.',
      one:
          'The passkey of 1 item was not imported. Keep your old vault, or you may not be able to sign in to that account.',
    );
    return '$_temp0';
  }

  @override
  String settingsImportLostAttachments(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n items have attachments, and their files were not imported. Keep the original files.',
      one:
          '1 item has attachments, and its files were not imported. Keep the original files.',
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
  String get brandCatGlobalShopping => 'Global Shopping';

  @override
  String get brandCatGlobalMedia => 'Streaming & News';

  @override
  String get brandCatTravel => 'Travel';

  @override
  String get brandCatFood => 'Food & Delivery';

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
  String get vaultEditCustomFieldHide => 'Hide on the details page';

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
  String get bioLockedOut =>
      'Biometrics are locked after too many failed attempts. Lock your device and unlock it with its passcode to use them again.';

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
  String lockForgotBiometricBody(String item) {
    return 'If your face or fingerprint still unlocks Keystow, unlock it first, then choose “$item” in Settings. You can import that file into a new vault. Don\'t use an encrypted backup: it needs the master password you forgot.';
  }

  @override
  String get lockForgotRestoreTitle =>
      'You can erase the data and restore from a backup';

  @override
  String get lockForgotRestoreBody =>
      'If you made a backup, erase the data on this device (uninstall and reinstall the app; on Android you can also clear the app\'s data in system settings), create a new vault, then restore from the backup. Anything on this device that wasn\'t backed up will be lost.';

  @override
  String get lockForgotRestoreIosBody =>
      'If your backup is in the Keystow folder in the Files app, move it somewhere else first. Uninstalling the app deletes that folder too.';

  @override
  String get lockForgotDesktopTitle =>
      'You can create a new vault and restore from a backup';

  @override
  String get lockForgotDesktopBody =>
      'On this computer, uninstalling the app doesn\'t remove your data. If you made a backup, quit Keystow completely, then rename the folder below and keep it. Don\'t delete it. Open Keystow again, create a new vault, then restore from the backup. Anything that wasn\'t backed up stays in the renamed folder, in case you remember the master password.';

  @override
  String get lockForgotDesktopFolder => 'Data folder';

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
    return '$setting. $result';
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
  String get restoreIntro =>
      'Pick a backup to restore. You\'ll need the master password that was in use when the backup was made.';

  @override
  String get restoreNoVaultTitle => 'Create a vault first';

  @override
  String get restoreNoVaultAction => 'Set master password';

  @override
  String get restoreSectionLocal => 'Backup folder';

  @override
  String get restoreSectionICloud => 'iCloud Drive';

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
  String get restoreICloudSignIn => 'Sign in to iCloud first';

  @override
  String get restoreICloudSignInHint =>
      'Sign in to iCloud and turn on iCloud Drive in iOS Settings, then come back';

  @override
  String get restoreSwitchAccountTitle =>
      'Back up to this account from now on?';

  @override
  String restoreSwitchAccountContent(String email) {
    return '$email is not the account your automatic backups use. If you choose “Only to restore”, it is signed out when you leave this page. Automatic backups stay with the previous account and continue only after you sign in to it again in Settings.';
  }

  @override
  String get restoreSwitchAccountKeep => 'Only to restore';

  @override
  String get restoreSwitchAccountUse => 'Back up to this account';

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
  String get settingsBiometricWeakFace =>
      'Face recognition on this phone has a low security level, so it can\'t be used for unlocking or autofill. Add a fingerprint in system settings.';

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
  String get settingsBackupInAppFolderTitle =>
      'Your backup is in the Keystow folder';

  @override
  String get settingsBackupInAppFolderContent =>
      'Uninstalling the app deletes this folder too. Move the backup somewhere else in the Files app.';

  @override
  String get settingsBackupInAppFolderOk => 'OK';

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
      'Cloud backup is off, so automatic backups will stop until you set them up again.';

  @override
  String get settingsIosStopLocalBackupConfirm => 'Stop';

  @override
  String get settingsIosLocalBackupStopped =>
      'Stopped backing up to this folder. Cloud backup continues';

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
  String vaultA11yCopyPasswordOf(String title) {
    return 'Copy password for $title';
  }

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
  String get themeModeSystem => 'System';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String syncJoin(String a, String b) {
    return '$a, $b';
  }

  @override
  String get syncNameSeparator => ', ';

  @override
  String syncTimeToday(String time) {
    return 'today $time';
  }

  @override
  String syncTimeYesterday(String time) {
    return 'yesterday $time';
  }

  @override
  String get syncedJustNow => 'synced just now';

  @override
  String get syncLinkOffline => 'Not on this network';

  @override
  String get syncLinkConnecting => 'Connecting';

  @override
  String get syncLinkConnected => 'Connected';

  @override
  String get syncLinkPeerLocked => 'Locked';

  @override
  String get syncLinkPeerTooOld => 'Needs a Keystow update';

  @override
  String get syncLinkSelfTooOld => 'Update Keystow on this device';

  @override
  String get syncLinkSyncing => 'Syncing';

  @override
  String syncHintPeerLocked(String name) {
    return '$name is locked. Sync resumes once it’s unlocked.';
  }

  @override
  String syncHintPeerTooOld(String name) {
    return 'Update Keystow on $name to the latest version.';
  }

  @override
  String get syncHintSelfTooOld =>
      'Update Keystow on this device to the latest version.';

  @override
  String syncHintOffline(String name) {
    return 'Can’t find $name. Both devices must be on the same Wi-Fi.';
  }

  @override
  String get syncUnnamedDevice => 'the other device';

  @override
  String get syncErrBadCodeTitle => 'Not a pairing code';

  @override
  String get syncErrBadCodeBody =>
      'Scan the QR code shown in Keystow on the other device.';

  @override
  String get syncErrExpiredTitle => 'This code has expired';

  @override
  String get syncErrExpiredBody =>
      'Codes last 2 minutes and work once. Get a new one on the other device, then scan again.';

  @override
  String syncErrUnreachableTitle(String name) {
    return 'Can’t reach $name';
  }

  @override
  String get syncErrUnreachableBody =>
      'Both devices must be on the same Wi-Fi. Guest networks often keep devices apart, so try another network.';

  @override
  String get syncErrRejectedTitle => 'Pairing was cancelled';

  @override
  String syncErrRejectedBody(String name) {
    return '$name didn’t confirm, or the identity check failed. No data was sent.';
  }

  @override
  String get syncErrNotMergedTitle => 'Not merged';

  @override
  String syncErrNotMergedBody(String name) {
    return '$name cancelled, or the connection dropped. Data sent for the preview wasn’t saved, and neither vault was changed.';
  }

  @override
  String get syncErrPeerTooOldTitle => 'The other device is out of date';

  @override
  String get syncErrSelfTooOldTitle => 'This device is out of date';

  @override
  String get syncErrNoPermissionTitle => 'No local network access';

  @override
  String get syncErrNoPermissionBody =>
      'Keystow uses it to find your other devices on the same Wi-Fi. Turn it on in system settings.';

  @override
  String get syncErrFailedTitle => 'Pairing didn’t finish';

  @override
  String get syncErrFailedBody =>
      'Something went wrong. Your vault wasn’t changed. Please try again.';

  @override
  String get syncSendTooLong => 'Too long. The limit is 100 KB';

  @override
  String get syncSendEmpty => 'No text on the clipboard';

  @override
  String get syncSendOffline => 'Not sent. The device is offline';

  @override
  String get syncTitle => 'Devices & sync';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncNowFailed => 'Sync didn’t finish. Try again';

  @override
  String get syncNowDone => 'Synced';

  @override
  String get syncOtherDevices => 'Other devices';

  @override
  String get syncPairedDevices => 'Paired devices';

  @override
  String get syncClipboard => 'Clipboard';

  @override
  String syncClipboardOnWith(String names) {
    return 'On, with $names';
  }

  @override
  String get syncClipboardOnNone => 'On, no device selected';

  @override
  String get syncClipboardOff => 'Off';

  @override
  String get syncHowTitle => 'How it works';

  @override
  String get syncHowBody =>
      'Put both devices on the same Wi-Fi and unlock Keystow on each. They sync on their own. Data is encrypted and sent directly, never through a server.';

  @override
  String get syncScanToPair => 'Scan to pair a device';

  @override
  String get syncShowMyCode => 'Show this phone’s code';

  @override
  String syncConflictsBanner(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items were changed on both devices',
      one: '1 item was changed on both devices',
    );
    return '$_temp0';
  }

  @override
  String get syncEmptyTitle => 'Sync with your computer';

  @override
  String get syncEmptyBody =>
      'Your vault and clipboard sync directly over the same Wi-Fi. Data is encrypted and never goes through a server.';

  @override
  String get syncEmptyStep1 => 'Install Keystow on your computer';

  @override
  String get syncEmptyStep1Body =>
      'The computer and phone must be on the same Wi-Fi';

  @override
  String get syncEmptyStep2Body => 'A QR code appears on the computer';

  @override
  String get syncEmptyStep3 => 'Scan it with this phone';

  @override
  String get syncEmptyStep3Body => 'This also works with another phone';

  @override
  String get syncUndoTitle => 'Undo the first merge';

  @override
  String get syncUndoConfirm => 'Undo merge';

  @override
  String get syncUndoDone => 'Undone. Your vault is back to before the merge';

  @override
  String get syncPausedTitle => 'Sync is paused';

  @override
  String get syncPausedBody =>
      'You just restored your vault from a backup. Choose whether your other devices should follow.';

  @override
  String get syncPausedPush => 'Update other devices too';

  @override
  String get syncPausedPushConfirm => 'Update';

  @override
  String get syncPausedOnlyHere => 'Restore this device only';

  @override
  String get syncPausedOnlyHereBody =>
      'All devices will be unpaired and stay as they are. To sync again, pair them again.';

  @override
  String get syncPausedOnlyHereConfirm => 'Unpair';

  @override
  String get syncProblemUnavailable =>
      'Sync isn’t available right now. Quit and reopen Keystow. If that doesn’t help, restart the device.';

  @override
  String get syncOpenSettings => 'Open settings';

  @override
  String get syncOpenSettingsFailed =>
      'Couldn’t open system settings. Open them yourself and find Keystow';

  @override
  String get syncDeviceTitle => 'Device';

  @override
  String get syncConnect => 'Connect';

  @override
  String get syncRename => 'Name';

  @override
  String get syncRenameTitle => 'Rename';

  @override
  String get syncRenameNote =>
      'This only changes the name you see on this device.';

  @override
  String get syncVaultSwitch => 'Sync vault';

  @override
  String get syncVaultSwitchBody => 'Items, categories, icons and trash';

  @override
  String get syncClipboardSwitch => 'Sync clipboard';

  @override
  String get syncClipboardSwitchBody =>
      'Send and receive text while Keystow is open';

  @override
  String get syncLastSync => 'Last sync';

  @override
  String get syncLastSyncNever => 'Not synced yet';

  @override
  String syncLastSyncCounts(int received, int sent) {
    return 'Received $received, sent $sent';
  }

  @override
  String get syncPairedAt => 'Paired on';

  @override
  String syncPairedOn(String date) {
    return 'Paired $date';
  }

  @override
  String syncNamePaired(String name, String date) {
    return '$name (paired $date)';
  }

  @override
  String get syncPairedAtBody =>
      'Encrypted. The device’s identity is checked every time';

  @override
  String get syncRemoveNote =>
      'Removing stops syncing. Data already on that device is not deleted.';

  @override
  String get syncRemove => 'Remove device';

  @override
  String syncRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get syncRemoveConfirm => 'Remove';

  @override
  String get syncTroubleLink => 'Can’t connect?';

  @override
  String syncedAt(String time) {
    return 'synced $time';
  }

  @override
  String syncedAgo(String time) {
    return 'synced $time';
  }

  @override
  String get syncScanTitle => 'Scan to pair';

  @override
  String get syncScanHint =>
      'Point at the code shown in Keystow on the other device';

  @override
  String get syncScanCameraDenied =>
      'Scanning needs the camera. Allow Keystow to use it in system settings.';

  @override
  String get syncScanCameraError =>
      'The camera didn’t start. You can show a code on this phone and scan it with another phone instead.';

  @override
  String get syncTorch => 'Flashlight';

  @override
  String get syncPairTitle => 'Pair';

  @override
  String get syncPairConnecting => 'Connecting';

  @override
  String syncPairConnectingTo(String name) {
    return 'Connecting to $name';
  }

  @override
  String get syncPairKeepOpen => 'Keep Keystow open on both devices.';

  @override
  String get syncPairTargetComputer => 'Computer to pair';

  @override
  String get syncPairTargetPhone => 'Phone to pair';

  @override
  String get syncPairAfter => 'After pairing';

  @override
  String get syncPairMergeTitle => 'Both vaults are merged';

  @override
  String get syncPairMergeBody =>
      'Later changes sync to all your paired devices';

  @override
  String get syncPairMasterTitle => 'Each keeps its own master password';

  @override
  String get syncPairMasterBody =>
      'Changing it on one device doesn’t affect the other';

  @override
  String get syncPairSecureTitle => 'Encrypted all the way';

  @override
  String get syncPairSecureBody =>
      'Others on the same Wi-Fi can’t see anything';

  @override
  String get syncPairSameCode => 'The other device must show the same number';

  @override
  String get syncPairConfirmFace => 'Confirm with Face ID';

  @override
  String get syncPairConfirmTouch => 'Confirm with Touch ID';

  @override
  String get syncPairConfirmBiometric => 'Verify and confirm';

  @override
  String get syncPairConfirmPassword => 'Confirm with master password';

  @override
  String syncPairReason(String name) {
    return 'Verify it’s you to sync your vault with $name';
  }

  @override
  String get syncPairNotVerified => 'Not verified, so nothing was paired';

  @override
  String get syncPairCodeTitle => 'Do the numbers match?';

  @override
  String syncPairCodeBody(String name) {
    return '$name shows 6 digits too. Continue only if they match.';
  }

  @override
  String get syncPairCodeSame => 'They match';

  @override
  String get syncPairCodeDifferent => 'They don’t match';

  @override
  String syncPairWaiting(String name) {
    return 'Waiting for $name';
  }

  @override
  String get syncPairWaitingBody => 'Confirm on that device.';

  @override
  String get syncMerging => 'Merging';

  @override
  String syncMergingBody(String name) {
    return 'Merging your vault with $name. This won’t take long. Keep Keystow open.';
  }

  @override
  String syncDoneTitle(String name) {
    return 'Paired with $name';
  }

  @override
  String get syncDoneBody =>
      'From now on they sync whenever both have Keystow open on the same Wi-Fi. You can undo this merge in Devices & sync for 7 days.';

  @override
  String get syncPairRescan => 'Scan again';

  @override
  String get syncPairNewCode => 'Get a new code';

  @override
  String get syncShowCodeTitle => 'Scan with your other phone';

  @override
  String get syncShowCodeBody =>
      'On the other phone, open Keystow, go to Devices & sync and tap Scan to pair a device.';

  @override
  String syncShowCodeLeft(String time) {
    return 'Expires in $time. Works once';
  }

  @override
  String get syncShowCodeA11y => 'Pairing QR code';

  @override
  String get syncMergeTitle => 'Merge vaults';

  @override
  String syncMergeSummary(int local, String name, int remote, int total) {
    return 'This phone has $local items and $name has $remote. After merging, both have $total.';
  }

  @override
  String get syncMergeGainPhone => 'New on phone';

  @override
  String get syncMergeGainComputer => 'New on computer';

  @override
  String get syncMergeGainPeer => 'New on the other';

  @override
  String get syncMergeSame => 'Same, merged';

  @override
  String get syncMergeSimilar => 'Possible duplicates';

  @override
  String syncMergeSimilarCount(int n) {
    return '$n, all kept';
  }

  @override
  String get syncMergeRemoved => 'Deleted on one device';

  @override
  String get syncMergeRemovedBody =>
      'Items you delete go to the trash on both devices. You can restore them for 30 days.';

  @override
  String get syncMergeRemovedPhone => 'Deleted on this phone';

  @override
  String get syncMergeRemovedComputer => 'Deleted on this computer';

  @override
  String syncMergeRemovedPeer(String name) {
    return 'Deleted on $name';
  }

  @override
  String get syncMergeKeep => 'Keep';

  @override
  String get syncMergeDiffPassword => 'different password';

  @override
  String get syncMergeDiffWebsite => 'different website';

  @override
  String get syncMergeDiffUsername => 'different username';

  @override
  String get syncMergeSnapshot =>
      'Both devices save a snapshot before merging. You can undo for 7 days.';

  @override
  String get syncMergeStart => 'Start merging';

  @override
  String get syncMergeLater => 'Not now';

  @override
  String get syncClipToComputer => 'Send to computer';

  @override
  String get syncClipToPhone => 'Send to phone';

  @override
  String get syncClipToDevices => 'Send to other devices';

  @override
  String get syncClipToHint =>
      'Then paste on that device within 30 seconds, before it clears';

  @override
  String get syncClipToComputerHint =>
      'Then paste on the computer within 30 seconds, before it clears';

  @override
  String get syncClipAllDevices => 'All online devices';

  @override
  String get syncClipPick => 'Send to';

  @override
  String get syncClipPasteSend => 'Paste and send';

  @override
  String get syncClipRecent => 'Recent';

  @override
  String get syncClipRecentNote => 'Cleared when locked';

  @override
  String get syncClipRecentEmpty => 'Nothing here yet';

  @override
  String get syncClipClear => 'Clear history';

  @override
  String get syncClipThisPhone => 'This phone';

  @override
  String get syncClipCopied => 'Copied';

  @override
  String get syncClipLimit =>
      'Works only while Keystow is open. This is a limit of phone systems.';

  @override
  String get syncClipSwitch => 'Clipboard sync';

  @override
  String get syncClipOffTitle => 'Move text between computer and phone';

  @override
  String get syncClipOffBody =>
      'Text you copy on the computer arrives when Keystow is open on the phone. Tap to copy it. On the phone, tap Paste and send, then paste on the computer.';

  @override
  String get syncClipOffPrivacy =>
      'Encrypted between paired devices only, never through a server. Text that other password managers mark as hidden isn’t sent automatically.';

  @override
  String get syncClipChoose => 'Sync with';

  @override
  String get syncClipNoPeer => 'Pair a device first.';

  @override
  String get syncSendTitle => 'Send to another device';

  @override
  String get syncSendBody =>
      'Paste it there right away. It clears after 30 seconds.';

  @override
  String get syncSendPassword => 'Password';

  @override
  String get syncSendCode => 'Code';

  @override
  String get syncSendUsername => 'Username';

  @override
  String get syncSend => 'Send';

  @override
  String syncSendTo(String name) {
    return 'Send to $name';
  }

  @override
  String syncSendDone(String name) {
    return 'Sent to $name. Clears in 30 seconds';
  }

  @override
  String get syncSendNothing =>
      'This item has no password, code or username to send.';

  @override
  String get syncSendNoPeer => 'No paired devices yet.';

  @override
  String get syncClose => 'Close';

  @override
  String get syncTroubleComputer => 'Can’t reach the computer';

  @override
  String get syncTroublePhone => 'Can’t reach the phone';

  @override
  String syncTroubleNotFound(String name) {
    return 'Can’t find $name';
  }

  @override
  String get syncTroubleSteps => 'Check these in order:';

  @override
  String get syncTroubleWifi => 'Use the same Wi-Fi';

  @override
  String get syncTroubleWifiBody => 'Guest networks often keep devices apart';

  @override
  String get syncTroubleOpenComputer =>
      'Open and unlock Keystow on the computer';

  @override
  String get syncTroubleOpenComputerBody => 'It can’t connect while asleep';

  @override
  String get syncTroubleOpenPhone =>
      'Open and unlock Keystow on the other phone';

  @override
  String get syncTroubleOpenPhoneBody => 'Switching apps disconnects it';

  @override
  String get syncTroublePermission => 'Allow local network access';

  @override
  String get syncTroublePermissionBody =>
      'In system settings, find Keystow and turn it on';

  @override
  String get syncTroubleRetry => 'Search again';

  @override
  String get syncTroubleManualComputer => 'Enter the computer’s address';

  @override
  String get syncTroubleManualPhone => 'Enter the phone’s address';

  @override
  String syncTroubleStillNot(String name) {
    return 'Still can’t find $name';
  }

  @override
  String syncTroubleFound(String name) {
    return 'Connected to $name';
  }

  @override
  String get syncAddressLabel => 'Address';

  @override
  String get syncAddressHint => 'For example 192.168.1.8';

  @override
  String get syncAddressBody => 'Find it in that device’s network settings.';

  @override
  String get syncAddressInvalid =>
      'That’s not a valid address. Use 192.168.1.8 or 192.168.1.8:51234';

  @override
  String get syncAddressFailed =>
      'Couldn’t connect to this address. Check it and try again';

  @override
  String get syncDesktopAdd => 'Add';

  @override
  String get syncDesktopIntro =>
      'Syncs directly over your local network, with no server in between.';

  @override
  String get syncDesktopThisComputer => 'This computer';

  @override
  String get syncDesktopPaired => 'Paired';

  @override
  String get syncDesktopNearby => 'Nearby computers';

  @override
  String get syncDesktopNotPaired => 'Not paired yet';

  @override
  String syncDesktopItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String syncDesktopClipOn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'On, with $n devices',
      one: 'On, with 1 device',
    );
    return '$_temp0';
  }

  @override
  String get syncDesktopClipHintPhone =>
      'Text copied here reaches the phone while Keystow is open on it';

  @override
  String get syncDesktopClipHintComputer =>
      'Copy on one computer, paste on the other';

  @override
  String get syncDesktopClipNeedsMain =>
      'Takes effect after you turn on Clipboard sync on the left';

  @override
  String get syncDesktopSelfNameNote =>
      'This is the name your other devices see.';

  @override
  String get syncDesktopTroubleComputer =>
      'Open and unlock Keystow on the other computer';

  @override
  String get syncDesktopTroublePhone => 'Open and unlock Keystow on the phone';

  @override
  String get syncDesktopAddPhone => 'Add a phone';

  @override
  String get syncDesktopAddPhoneSub => 'Scan with Keystow on your phone';

  @override
  String get syncDesktopStep1 => 'Open Keystow on your phone';

  @override
  String get syncDesktopStep2 => 'Go to Settings, then Devices & sync';

  @override
  String get syncDesktopStep3 =>
      'Tap Scan to pair a device, then point at the code';

  @override
  String syncDesktopCodeLeft(String time) {
    return 'Expires in $time. Works only once.';
  }

  @override
  String get syncDesktopCodeExpired => 'This code has expired';

  @override
  String get syncDesktopNewCode => 'New code';

  @override
  String syncDesktopPairWith(String name) {
    return 'Pair with $name';
  }

  @override
  String get syncDesktopPairWithSub =>
      'Continue only if both computers show the same number';

  @override
  String syncDesktopPairCheck(String name, String different) {
    return 'Look at the screen of $name. If the numbers differ, another device is posing as it. Click “$different”.';
  }

  @override
  String get syncDesktopSameTouch => 'They match, confirm with Touch ID';

  @override
  String get syncDesktopSamePassword => 'They match, enter master password';

  @override
  String syncDesktopMergeSummary(
      int local, String name, int remote, int total) {
    return 'This computer has $local items and $name has $remote. After merging, both have $total.';
  }

  @override
  String get syncDesktopMergeGainSelf => 'New on this computer';

  @override
  String get syncDesktopDoneBody =>
      'From now on they sync whenever both are on the same Wi-Fi with Keystow open and unlocked. You can undo this merge in Devices within 7 days.';

  @override
  String get syncDesktopRetry => 'Try again';

  @override
  String get syncDesktopClipSub => 'Copy on one device, paste on another';

  @override
  String get syncDesktopClipMainHint =>
      'Automatic between computers; on phones while Keystow is open';

  @override
  String get syncDesktopClipSkip => 'Skip hidden content';

  @override
  String get syncDesktopClipSkipHint =>
      'Only skips content marked as hidden. Some password managers don’t mark it, so passwords copied from them are still sent.';

  @override
  String get syncDesktopClipFooter =>
      'Text only. Up to 20 entries, kept in memory.';

  @override
  String get syncDesktopClipBlocked =>
      'The system is blocking clipboard access';

  @override
  String get syncDesktopClipBlockedBody =>
      'In System Settings → Privacy & Security → Paste from Other Apps, set Keystow to Allow.';

  @override
  String syncDesktopClipNoDevice(String toggle) {
    return 'No device is using it yet. Pick a paired device and turn on “$toggle”.';
  }

  @override
  String get syncDesktopOpenSettings => 'Open System Settings';

  @override
  String get syncDesktopConflictTitle => 'Changed on both';

  @override
  String get syncDesktopConflictSub => 'Changed on both devices';

  @override
  String get syncDesktopConflictSubLong =>
      'Both devices changed this item while disconnected';

  @override
  String get syncDesktopConflictIntro =>
      'The later version is in use for now. Only the differences are shown:';

  @override
  String syncDesktopConflictCurrent(String time) {
    return '$time, in use';
  }

  @override
  String get syncDesktopConflictKeep => 'Keep this one';

  @override
  String get syncDesktopConflictUse => 'Use this one';

  @override
  String get syncDesktopConflictBoth => 'Keep both';

  @override
  String get syncDesktopConflictNotePassword =>
      'The password you don’t pick is kept in password history.';

  @override
  String syncDesktopConflictNoteOther(String both) {
    return 'The version you don’t pick is discarded. To have both, choose “$both”.';
  }

  @override
  String get syncDesktopConflictEmpty => 'Empty';

  @override
  String get syncDesktopConflictDone => 'All done';

  @override
  String get syncDesktopConflictDoneBody =>
      'No items were changed on both devices.';

  @override
  String get syncDesktopConflictOtherField => 'Other content';

  @override
  String get shellMenuAbout => 'About Keystow';

  @override
  String get shellMenuSettings => 'Settings…';

  @override
  String get shellMenuServices => 'Services';

  @override
  String get shellMenuHide => 'Hide Keystow';

  @override
  String get shellMenuHideOthers => 'Hide Others';

  @override
  String get shellMenuShowAll => 'Show All';

  @override
  String get shellMenuQuit => 'Quit Keystow';

  @override
  String get shellMenuFile => 'File';

  @override
  String get shellMenuLock => 'Lock Vault';

  @override
  String get shellMenuCloseWindow => 'Close Window';

  @override
  String get shellMenuEdit => 'Edit';

  @override
  String get shellMenuUndo => 'Undo';

  @override
  String get shellMenuRedo => 'Redo';

  @override
  String get shellMenuCut => 'Cut';

  @override
  String get shellMenuCopy => 'Copy';

  @override
  String get shellMenuPaste => 'Paste';

  @override
  String get shellMenuSelectAll => 'Select All';

  @override
  String get shellMenuFind => 'Find';

  @override
  String get shellMenuView => 'View';

  @override
  String get shellMenuFullScreen => 'Toggle Full Screen';

  @override
  String get shellMenuWindow => 'Window';

  @override
  String get shellMenuMinimize => 'Minimize';

  @override
  String get shellMenuZoom => 'Zoom';

  @override
  String get shellMenuBringAllToFront => 'Bring All to Front';

  @override
  String get shellOpenMain => 'Open main window';

  @override
  String shellHotkeyHint(String keys) {
    return '$keys to open';
  }

  @override
  String get shellOpenItem => 'Open';

  @override
  String get shellLocked => 'Vault is locked';

  @override
  String get shellUnlockTouchId => 'Unlock with Touch ID';

  @override
  String get shellPasswordOr => 'Or enter master password';

  @override
  String get shellSetup => 'No vault yet. Create one in the main window.';

  @override
  String get shellEmpty => 'No items yet';

  @override
  String shellCopied(String label) {
    return '$label copied. Clears in 30 seconds.';
  }

  @override
  String shellMissing(String label) {
    return 'This item has no $label';
  }

  @override
  String shellSynced(String name) {
    return '$name synced';
  }

  @override
  String get desktopSyncOk => 'Synced';

  @override
  String get desktopSyncBusy => 'Syncing';

  @override
  String get desktopSyncAttention => 'Needs you';

  @override
  String get desktopSyncOffline => 'Offline';

  @override
  String get desktopSendButton => 'Send to device';

  @override
  String get desktopTotpFromImage => 'Read from image';

  @override
  String get desktopTotpNoCode => 'No verification code QR found in this image';

  @override
  String get desktopClipboardA11y => 'Clipboard';

  @override
  String desktopClipboardOnlineA11y(String name) {
    return 'Clipboard, connected to $name';
  }

  @override
  String get syncDesktopConflictKeepShort => 'Keep';

  @override
  String get syncDesktopConflictIconDiff => 'Different from the other one';

  @override
  String syncUndoUntil(String date) {
    return 'Available until $date';
  }

  @override
  String get desktopEntryHint =>
      'Already using it on your phone? Sync straight from there.';

  @override
  String get desktopEntryFromDevice => 'Sync from another device';

  @override
  String get desktopEntryNew => 'Create a new vault';

  @override
  String get desktopSetupForSync =>
      'First set a master password for this computer. It can differ from the one on your phone.';

  @override
  String get desktopUnlockTouchId => 'Unlock with Touch ID';

  @override
  String get desktopOrMasterPassword => 'Or enter master password';

  @override
  String get desktopLockSyncNote =>
      'Vault sync pauses while locked and catches up after you unlock.';

  @override
  String get desktopGenNewItem => 'New item with it';

  @override
  String desktopGenAnother(String key) {
    return 'Generate another ($key)';
  }

  @override
  String get desktopSectionBackup => 'Backup';

  @override
  String get desktopOnlyHere => 'Only affects this computer. Not synced.';

  @override
  String get desktopWindow => 'Window';

  @override
  String get desktopOpenAtLogin => 'Open at login';

  @override
  String get desktopOpenAtLoginDetail =>
      'Runs in the menu bar without opening a window';

  @override
  String get desktopMenuBar => 'Show in menu bar';

  @override
  String get desktopMenuBarDetail =>
      'When off, closing the window quits the app and stops clipboard and vault sync';

  @override
  String get desktopHotkey => 'Quick panel shortcut';

  @override
  String get desktopHotkeyDetail => 'Works in any app';

  @override
  String get desktopHotkeyTaken =>
      'Another app is using this shortcut. Choose a different one.';

  @override
  String get desktopHotkeyNone => 'Not set';

  @override
  String get desktopHotkeyPress => 'Press the new shortcut. Include ⌘, ⌥ or ⌃.';

  @override
  String get desktopHotkeyClear => 'No shortcut';

  @override
  String get desktopCloseAfterCopy => 'Close quick panel after copying';

  @override
  String get desktopAutoLockDetail => 'Locks after this long without activity';

  @override
  String get desktopSleepLock => 'Lock when the computer sleeps or locks';

  @override
  String get desktopSleepLockDetail => 'Always on';

  @override
  String get desktopTouchIdUnlock => 'Touch ID unlock';

  @override
  String get desktopChangePwdDetail =>
      'Other devices keep their own master password';

  @override
  String get desktopScreenCaptureDetail =>
      'When off, Keystow windows don\'t appear in screenshots or recordings';

  @override
  String get desktopClipClear => 'Clear clipboard automatically';

  @override
  String get desktopClipClearDetail => 'After copying a password or code';

  @override
  String get desktopBackupNote =>
      'Sync is not a backup. Deleted items disappear from your other devices too; a backup can bring them back.';

  @override
  String get desktopBackupChange => 'Change';

  @override
  String desktopBackedUpAt(String time) {
    return 'Backed up $time';
  }

  @override
  String get desktopCropHint => 'Drag to move. Scroll or pinch to zoom.';

  @override
  String desktopBackedUpAgo(String time) {
    return 'Backed up $time';
  }

  @override
  String get syncDesktopScannedSub => 'Just scanned the code';

  @override
  String syncDesktopScannedBody(String name) {
    return 'Continue only if “$name” is your device. If you didn’t scan the code, click Cancel.';
  }

  @override
  String get syncDesktopPairAfter =>
      'After you confirm, both vaults are merged. Each device keeps its own master password.';

  @override
  String get syncEmptyStep2 => 'Open Devices and choose Add';

  @override
  String get syncUndoConfirmBody =>
      'The vault on this device goes back to how it was before the merge, and items from the other device are removed. Items you added or changed here since then are kept.\n\nAll devices are unpaired from this one. The other device isn’t affected. Undo it there separately.';

  @override
  String get syncPausedPushBody =>
      'Your other devices get what you restored. If they have changes that weren’t synced yet, both versions are kept for you to choose from.';

  @override
  String get navDevices => 'Devices';

  @override
  String get shellTotpFromClipboard => 'Read image from clipboard';

  @override
  String get shellClipboardNoImage => 'There is no image on the clipboard';

  @override
  String get desktopTotpHint => 'Scan or enter key';

  @override
  String get restoreNoVaultBody =>
      'Restoring needs a vault to restore into. Set a master password first, then pick your backup.\n\nWhen restoring you\'ll enter the master password that was in use when the backup was made. The new vault can use the same master password or a new one.';

  @override
  String settingsImportSuccessInTrash(int n) {
    return ' ($n in Trash)';
  }

  @override
  String get syncErrKeyringTitle => 'Can’t use the system keyring';

  @override
  String get syncErrKeyringBody =>
      'Keystow keeps its pairing key in the system keyring (GNOME Keyring or KWallet). Unlock the keyring, or install one if your system doesn’t have it, then try again. Your vault wasn’t changed.';

  @override
  String get syncTroubleFirewall => 'Allow Keystow through the firewall';

  @override
  String get syncTroubleFirewallBody =>
      'This computer’s firewall may be blocking connections';

  @override
  String get vaultErrorAlreadyExists =>
      'There’s already a vault on this device. Enter its master password';

  @override
  String get vaultErrorBiometricsChanged =>
      'The fingerprints or faces enrolled on this device have changed, so biometric unlock was turned off. Unlock with your master password, then turn it back on in Settings';

  @override
  String get syncDesktopClipWaylandHint =>
      'Text copied on this computer is sent only after you switch back to Keystow. Received text goes to the clipboard automatically.';

  @override
  String get settingsImportUntitled => 'Untitled';

  @override
  String get settingsBannerBackupDirLost =>
      '⚠ Can\'t open the backup folder, so recent changes aren\'t being backed up. If it\'s on an external drive, connect the drive. Otherwise, choose the backup folder again.';

  @override
  String syncSendOffHere(String name, String toggle) {
    return 'Not sent. Select $name on this device and turn on “$toggle”. It must be on there too.';
  }

  @override
  String syncSendOffThere(String name, String toggle) {
    return 'Not sent. “$toggle” is off on $name, or its screen is locked. In Keystow on $name, select this device and turn on “$toggle”.';
  }

  @override
  String syncSendPeerLocked(String name) {
    return 'Not sent. $name is locked. Unlock it and send again.';
  }

  @override
  String syncSendPartly(String names, String toggle) {
    return 'Not sent to $names. Check that they’re online and “$toggle” is on.';
  }

  @override
  String get syncMergeDiffOther => 'other details differ';

  @override
  String get syncConflictChanged =>
      'This item just changed again. Check the new content, then choose.';
}
