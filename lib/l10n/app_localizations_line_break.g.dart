// 由 tool/gen_line_break_l10n.py 生成，不要手改。
// ARB 增删键或改占位符后：先 fvm flutter gen-l10n，再跑这个脚本。
// ignore_for_file: type=lint

import 'generated/app_localizations.dart';
import 'line_break.dart';

/// 包住某个语言的 [AppLocalizations]，给每条文案插入断行控制字符。
class LineBreakAppLocalizations extends AppLocalizations {
  LineBreakAppLocalizations(this.base, this._f) : super(base.localeName);

  /// 未处理的原始文案
  final AppLocalizations base;
  final LineBreakFixer _f;

  static String _a(int i) => String.fromCharCode(lineBreakArgBase + i);

  @override
  String get commonSave => _f(base.commonSave);

  @override
  String get commonCancel => _f(base.commonCancel);

  @override
  String get commonConfirm => _f(base.commonConfirm);

  @override
  String get commonDelete => _f(base.commonDelete);

  @override
  String get commonDone => _f(base.commonDone);

  @override
  String get commonCopy => _f(base.commonCopy);

  @override
  String get commonEdit => _f(base.commonEdit);

  @override
  String get commonNotNow => _f(base.commonNotNow);

  @override
  String get navVault => _f(base.navVault);

  @override
  String get navGenerator => _f(base.navGenerator);

  @override
  String get navSettings => _f(base.navSettings);

  @override
  String get localeSystem => _f(base.localeSystem);

  @override
  String get localeChooseDialogTitle => _f(base.localeChooseDialogTitle);

  @override
  String get settingsTitle => _f(base.settingsTitle);

  @override
  String get settingsSectionGeneral => _f(base.settingsSectionGeneral);

  @override
  String get settingsSectionSecurity => _f(base.settingsSectionSecurity);

  @override
  String get settingsSectionData => _f(base.settingsSectionData);

  @override
  String get settingsSectionAbout => _f(base.settingsSectionAbout);

  @override
  String get settingsLanguageTitle => _f(base.settingsLanguageTitle);

  @override
  String get authSetupTitle => _f(base.authSetupTitle);

  @override
  String get authSetupHelp => _f(base.authSetupHelp);

  @override
  String get authSetupMasterPasswordLabel =>
      _f(base.authSetupMasterPasswordLabel);

  @override
  String get authSetupConfirmPasswordLabel =>
      _f(base.authSetupConfirmPasswordLabel);

  @override
  String get authSetupPasswordTooShort => _f(base.authSetupPasswordTooShort);

  @override
  String get authSetupPasswordRequired => _f(base.authSetupPasswordRequired);

  @override
  String get authSetupPasswordMismatch => _f(base.authSetupPasswordMismatch);

  @override
  String get authSetupStrengthLabel => _f(base.authSetupStrengthLabel);

  @override
  String get authSetupStrengthUnknown => _f(base.authSetupStrengthUnknown);

  @override
  String get authSetupStrengthWeak => _f(base.authSetupStrengthWeak);

  @override
  String get authSetupStrengthFair => _f(base.authSetupStrengthFair);

  @override
  String get authSetupStrengthStrong => _f(base.authSetupStrengthStrong);

  @override
  String get authSetupStrengthVeryStrong =>
      _f(base.authSetupStrengthVeryStrong);

  @override
  String get authSetupBiometricUnlock => _f(base.authSetupBiometricUnlock);

  @override
  String get authSetupBiometricReason => _f(base.authSetupBiometricReason);

  @override
  String get authSetupBiometricSkipped => _f(base.authSetupBiometricSkipped);

  @override
  String get authSetupCreateButton => _f(base.authSetupCreateButton);

  @override
  String get authLockSubtitle => _f(base.authLockSubtitle);

  @override
  String get authLockPasswordHint => _f(base.authLockPasswordHint);

  @override
  String get authLockWrongPassword => _f(base.authLockWrongPassword);

  @override
  String get authLockUnlockButton => _f(base.authLockUnlockButton);

  @override
  String get authLockFaceId => _f(base.authLockFaceId);

  @override
  String get authLockTouchId => _f(base.authLockTouchId);

  @override
  String get vaultListTitle => _f(base.vaultListTitle);

  @override
  String get vaultListSortGrouped => _f(base.vaultListSortGrouped);

  @override
  String get vaultListSortAlphabetical => _f(base.vaultListSortAlphabetical);

  @override
  String get vaultListSortRecentlyUsed => _f(base.vaultListSortRecentlyUsed);

  @override
  String get vaultListSortAddedTime => _f(base.vaultListSortAddedTime);

  @override
  String get vaultListSortSheetTitle => _f(base.vaultListSortSheetTitle);

  @override
  String get vaultListSortLabelGrouped => _f(base.vaultListSortLabelGrouped);

  @override
  String get vaultListSortLabelAlphabetical =>
      _f(base.vaultListSortLabelAlphabetical);

  @override
  String get vaultListSortLabelRecentlyUsed =>
      _f(base.vaultListSortLabelRecentlyUsed);

  @override
  String get vaultListSortLabelNewest => _f(base.vaultListSortLabelNewest);

  @override
  String get vaultListFilterAll => _f(base.vaultListFilterAll);

  @override
  String get vaultListOverflowCategories =>
      _f(base.vaultListOverflowCategories);

  @override
  String get vaultListOverflowTrash => _f(base.vaultListOverflowTrash);

  @override
  String get vaultListSearchHint => _f(base.vaultListSearchHint);

  @override
  String get vaultListSearchEmpty => _f(base.vaultListSearchEmpty);

  @override
  String get vaultListSearchNoResult => _f(base.vaultListSearchNoResult);

  @override
  String get vaultListSectionFavorites => _f(base.vaultListSectionFavorites);

  @override
  String get vaultListSectionOther => _f(base.vaultListSectionOther);

  @override
  String get vaultListTrashDialogTitle => _f(base.vaultListTrashDialogTitle);

  @override
  String get vaultListTrashConfirm => _f(base.vaultListTrashConfirm);

  @override
  String get vaultListQuickCopyNoData => _f(base.vaultListQuickCopyNoData);

  @override
  String get vaultListQuickCopyNoFields => _f(base.vaultListQuickCopyNoFields);

  @override
  String get vaultListQuickCopyCopyUsername =>
      _f(base.vaultListQuickCopyCopyUsername);

  @override
  String get vaultListQuickCopyCopyPassword =>
      _f(base.vaultListQuickCopyCopyPassword);

  @override
  String get vaultListQuickCopyCopyTotpSecret =>
      _f(base.vaultListQuickCopyCopyTotpSecret);

  @override
  String get vaultListQuickCopyCopyCardNumber =>
      _f(base.vaultListQuickCopyCopyCardNumber);

  @override
  String get vaultListQuickCopyCopyCvv => _f(base.vaultListQuickCopyCopyCvv);

  @override
  String get vaultListQuickCopyLabelUsername =>
      _f(base.vaultListQuickCopyLabelUsername);

  @override
  String get vaultListQuickCopyLabelPassword =>
      _f(base.vaultListQuickCopyLabelPassword);

  @override
  String get vaultListQuickCopyLabelTotpSecret =>
      _f(base.vaultListQuickCopyLabelTotpSecret);

  @override
  String get vaultListQuickCopyLabelCardNumber =>
      _f(base.vaultListQuickCopyLabelCardNumber);

  @override
  String get vaultListQuickCopyLabelCvv => _f(base.vaultListQuickCopyLabelCvv);

  @override
  String get vaultListEmptyTitle => _f(base.vaultListEmptyTitle);

  @override
  String get vaultListEmptySubtitle => _f(base.vaultListEmptySubtitle);

  @override
  String get vaultListDbIntegrityTitle => _f(base.vaultListDbIntegrityTitle);

  @override
  String get vaultListDbIntegrityContent =>
      _f(base.vaultListDbIntegrityContent);

  @override
  String get vaultListDbIntegrityIgnore => _f(base.vaultListDbIntegrityIgnore);

  @override
  String get vaultListDbIntegrityRestore =>
      _f(base.vaultListDbIntegrityRestore);

  @override
  String get vaultListIosBackupTitle => _f(base.vaultListIosBackupTitle);

  @override
  String get vaultListIosBackupContent => _f(base.vaultListIosBackupContent);

  @override
  String get vaultListIosBackupLater => _f(base.vaultListIosBackupLater);

  @override
  String get vaultListIosBackupIcloud => _f(base.vaultListIosBackupIcloud);

  @override
  String get vaultListIosBackupChooseDir =>
      _f(base.vaultListIosBackupChooseDir);

  @override
  String get vaultListIosIcloudUnavailable =>
      _f(base.vaultListIosIcloudUnavailable);

  @override
  String get vaultListIosIcloudSignIn => _f(base.vaultListIosIcloudSignIn);

  @override
  String get vaultListIosIcloudEnabled => _f(base.vaultListIosIcloudEnabled);

  @override
  String get vaultListIosNoDirSelected => _f(base.vaultListIosNoDirSelected);

  @override
  String get vaultEditNavCancel => _f(base.vaultEditNavCancel);

  @override
  String get vaultEditNavSave => _f(base.vaultEditNavSave);

  @override
  String get vaultEditNavTitleNew => _f(base.vaultEditNavTitleNew);

  @override
  String get vaultEditNavTitleEdit => _f(base.vaultEditNavTitleEdit);

  @override
  String get vaultEditDiscardTitle => _f(base.vaultEditDiscardTitle);

  @override
  String get vaultEditDiscardContent => _f(base.vaultEditDiscardContent);

  @override
  String get vaultEditDiscardKeepEditing =>
      _f(base.vaultEditDiscardKeepEditing);

  @override
  String get vaultEditDiscardConfirm => _f(base.vaultEditDiscardConfirm);

  @override
  String get vaultEditFieldTitle => _f(base.vaultEditFieldTitle);

  @override
  String get vaultEditFieldTitleHint => _f(base.vaultEditFieldTitleHint);

  @override
  String get vaultEditFieldTitleRequired =>
      _f(base.vaultEditFieldTitleRequired);

  @override
  String get vaultEditTypeLogin => _f(base.vaultEditTypeLogin);

  @override
  String get vaultEditTypeCard => _f(base.vaultEditTypeCard);

  @override
  String get vaultEditTypeIdentity => _f(base.vaultEditTypeIdentity);

  @override
  String get vaultEditTypeNote => _f(base.vaultEditTypeNote);

  @override
  String get vaultEditSectionCredentials =>
      _f(base.vaultEditSectionCredentials);

  @override
  String get vaultEditSectionNotes => _f(base.vaultEditSectionNotes);

  @override
  String get vaultEditSectionCard => _f(base.vaultEditSectionCard);

  @override
  String get vaultEditSectionIdentity => _f(base.vaultEditSectionIdentity);

  @override
  String get vaultEditSectionAddress => _f(base.vaultEditSectionAddress);

  @override
  String get vaultEditSectionNoteContent =>
      _f(base.vaultEditSectionNoteContent);

  @override
  String get vaultEditSectionOrganise => _f(base.vaultEditSectionOrganise);

  @override
  String get vaultEditFieldUsername => _f(base.vaultEditFieldUsername);

  @override
  String get vaultEditFieldPassword => _f(base.vaultEditFieldPassword);

  @override
  String get vaultEditFieldTotp => _f(base.vaultEditFieldTotp);

  @override
  String get vaultEditFieldNote => _f(base.vaultEditFieldNote);

  @override
  String get vaultEditFieldCardholder => _f(base.vaultEditFieldCardholder);

  @override
  String get vaultEditFieldCardNumber => _f(base.vaultEditFieldCardNumber);

  @override
  String get vaultEditFieldCardBrand => _f(base.vaultEditFieldCardBrand);

  @override
  String get vaultEditFieldExpMonth => _f(base.vaultEditFieldExpMonth);

  @override
  String get vaultEditFieldExpYear => _f(base.vaultEditFieldExpYear);

  @override
  String get vaultEditFieldCvv => _f(base.vaultEditFieldCvv);

  @override
  String get vaultEditFieldFirstName => _f(base.vaultEditFieldFirstName);

  @override
  String get vaultEditFieldLastName => _f(base.vaultEditFieldLastName);

  @override
  String get vaultEditFieldEmail => _f(base.vaultEditFieldEmail);

  @override
  String get vaultEditFieldPhone => _f(base.vaultEditFieldPhone);

  @override
  String get vaultEditFieldAddress => _f(base.vaultEditFieldAddress);

  @override
  String get vaultEditHintOptional => _f(base.vaultEditHintOptional);

  @override
  String get vaultEditHintCardholderName =>
      _f(base.vaultEditHintCardholderName);

  @override
  String get vaultEditHintCardNumber => _f(base.vaultEditHintCardNumber);

  @override
  String get vaultEditHintCardBrand => _f(base.vaultEditHintCardBrand);

  @override
  String get vaultEditHintExpMonth => _f(base.vaultEditHintExpMonth);

  @override
  String get vaultEditHintExpYear => _f(base.vaultEditHintExpYear);

  @override
  String get vaultEditHintCvv => _f(base.vaultEditHintCvv);

  @override
  String get vaultEditHintSecureNote => _f(base.vaultEditHintSecureNote);

  @override
  String get vaultEditNoteRequired => _f(base.vaultEditNoteRequired);

  @override
  String get vaultEditPasswordHintAutoGenerate =>
      _f(base.vaultEditPasswordHintAutoGenerate);

  @override
  String get vaultEditTotpHint => _f(base.vaultEditTotpHint);

  @override
  String get vaultEditNotesHint => _f(base.vaultEditNotesHint);

  @override
  String get vaultEditAddUrl => _f(base.vaultEditAddUrl);

  @override
  String get vaultEditFieldCategory => _f(base.vaultEditFieldCategory);

  @override
  String get vaultEditFieldFavorite => _f(base.vaultEditFieldFavorite);

  @override
  String get vaultEditCategoryNone => _f(base.vaultEditCategoryNone);

  @override
  String get vaultEditCategoryPickerTitle =>
      _f(base.vaultEditCategoryPickerTitle);

  @override
  String get vaultEditCategoryPickerNone =>
      _f(base.vaultEditCategoryPickerNone);

  @override
  String get vaultDetailNotFound => _f(base.vaultDetailNotFound);

  @override
  String get vaultDetailSectionCustom => _f(base.vaultDetailSectionCustom);

  @override
  String get vaultDetailSectionHistory => _f(base.vaultDetailSectionHistory);

  @override
  String get vaultDetailFieldWebsite => _f(base.vaultDetailFieldWebsite);

  @override
  String get vaultDetailFieldExpiry => _f(base.vaultDetailFieldExpiry);

  @override
  String get vaultDetailFieldName => _f(base.vaultDetailFieldName);

  @override
  String get vaultDetailFieldContent => _f(base.vaultDetailFieldContent);

  @override
  String get vaultDetailTotpInvalidKey => _f(base.vaultDetailTotpInvalidKey);

  @override
  String get vaultDetailHistoryLastUsed => _f(base.vaultDetailHistoryLastUsed);

  @override
  String get vaultDetailHistoryModified => _f(base.vaultDetailHistoryModified);

  @override
  String get vaultDetailHistoryCreated => _f(base.vaultDetailHistoryCreated);

  @override
  String get vaultDetailTimeJustNow => _f(base.vaultDetailTimeJustNow);

  @override
  String get vaultDetailMoreTooltip => _f(base.vaultDetailMoreTooltip);

  @override
  String get vaultTrashTitle => _f(base.vaultTrashTitle);

  @override
  String get vaultTrashEmpty => _f(base.vaultTrashEmpty);

  @override
  String get vaultTrashBannerText => _f(base.vaultTrashBannerText);

  @override
  String get vaultTrashEmptyTitle => _f(base.vaultTrashEmptyTitle);

  @override
  String get vaultTrashMenuRestore => _f(base.vaultTrashMenuRestore);

  @override
  String get vaultTrashMenuDelete => _f(base.vaultTrashMenuDelete);

  @override
  String get vaultTrashMenuTooltip => _f(base.vaultTrashMenuTooltip);

  @override
  String get vaultTrashConfirmEmptyTitle =>
      _f(base.vaultTrashConfirmEmptyTitle);

  @override
  String get vaultTrashConfirmEmptyContent =>
      _f(base.vaultTrashConfirmEmptyContent);

  @override
  String get vaultTrashConfirmEmptyAction =>
      _f(base.vaultTrashConfirmEmptyAction);

  @override
  String get vaultTrashConfirmDeleteTitle =>
      _f(base.vaultTrashConfirmDeleteTitle);

  @override
  String get vaultHealthTitle => _f(base.vaultHealthTitle);

  @override
  String get vaultHealthScanning => _f(base.vaultHealthScanning);

  @override
  String get vaultHealthHeadlineAllClear =>
      _f(base.vaultHealthHeadlineAllClear);

  @override
  String get vaultHealthHeadlineGood => _f(base.vaultHealthHeadlineGood);

  @override
  String get vaultHealthHeadlineNeedsAttention =>
      _f(base.vaultHealthHeadlineNeedsAttention);

  @override
  String get vaultHealthScoreOf100 => _f(base.vaultHealthScoreOf100);

  @override
  String get vaultHealthStatWeak => _f(base.vaultHealthStatWeak);

  @override
  String get vaultHealthStatReused => _f(base.vaultHealthStatReused);

  @override
  String get vaultHealthKindWeak => _f(base.vaultHealthKindWeak);

  @override
  String get vaultHealthKindReused => _f(base.vaultHealthKindReused);

  @override
  String get vaultHealthKindUnreadable => _f(base.vaultHealthKindUnreadable);

  @override
  String get vaultHealthAllClearTitle => _f(base.vaultHealthAllClearTitle);

  @override
  String get vaultHealthAllClearSubtitle =>
      _f(base.vaultHealthAllClearSubtitle);

  @override
  String get vaultTotpNavCancel => _f(base.vaultTotpNavCancel);

  @override
  String get vaultTotpTitle => _f(base.vaultTotpTitle);

  @override
  String get vaultTotpFrameHint => _f(base.vaultTotpFrameHint);

  @override
  String get vaultTotpEnterManually => _f(base.vaultTotpEnterManually);

  @override
  String get vaultIconTitle => _f(base.vaultIconTitle);

  @override
  String get vaultIconSearchHint => _f(base.vaultIconSearchHint);

  @override
  String get vaultIconTabBrands => _f(base.vaultIconTabBrands);

  @override
  String get vaultIconTabUpload => _f(base.vaultIconTabUpload);

  @override
  String get vaultIconCurrentLabel => _f(base.vaultIconCurrentLabel);

  @override
  String get vaultIconPickFromGallery => _f(base.vaultIconPickFromGallery);

  @override
  String get vaultIconAutoCrop => _f(base.vaultIconAutoCrop);

  @override
  String get vaultIconSelectButton => _f(base.vaultIconSelectButton);

  @override
  String get vaultIconResetToAuto => _f(base.vaultIconResetToAuto);

  @override
  String get vaultIconNoMatch => _f(base.vaultIconNoMatch);

  @override
  String get vaultIconCropTitle => _f(base.vaultIconCropTitle);

  @override
  String get catTitle => _f(base.catTitle);

  @override
  String get catEmptyTitle => _f(base.catEmptyTitle);

  @override
  String get catEmptyAddFirst => _f(base.catEmptyAddFirst);

  @override
  String get catDialogTitleNew => _f(base.catDialogTitleNew);

  @override
  String get catDialogTitleEdit => _f(base.catDialogTitleEdit);

  @override
  String get catFieldNameLabel => _f(base.catFieldNameLabel);

  @override
  String get catFieldNameHint => _f(base.catFieldNameHint);

  @override
  String get catSectionIcon => _f(base.catSectionIcon);

  @override
  String get catSectionColor => _f(base.catSectionColor);

  @override
  String get catDeleteTitle => _f(base.catDeleteTitle);

  @override
  String get genTitle => _f(base.genTitle);

  @override
  String get genCopiedSnack => _f(base.genCopiedSnack);

  @override
  String get genGeneratedLabel => _f(base.genGeneratedLabel);

  @override
  String get genStrengthLabel => _f(base.genStrengthLabel);

  @override
  String get genModeRandom => _f(base.genModeRandom);

  @override
  String get genModePassphrase => _f(base.genModePassphrase);

  @override
  String get genModePassword => _f(base.genModePassword);

  @override
  String get genModePin => _f(base.genModePin);

  @override
  String get genLength => _f(base.genLength);

  @override
  String get genWords => _f(base.genWords);

  @override
  String get genUppercase => _f(base.genUppercase);

  @override
  String get genLowercase => _f(base.genLowercase);

  @override
  String get genDigits => _f(base.genDigits);

  @override
  String get genSymbols => _f(base.genSymbols);

  @override
  String get genSeparatorLabel => _f(base.genSeparatorLabel);

  @override
  String get genSepHyphen => _f(base.genSepHyphen);

  @override
  String get genSepUnderscore => _f(base.genSepUnderscore);

  @override
  String get genSepDot => _f(base.genSepDot);

  @override
  String get genSepSpace => _f(base.genSepSpace);

  @override
  String get genClearHistory => _f(base.genClearHistory);

  @override
  String get genUsePassword => _f(base.genUsePassword);

  @override
  String get genUseTooltip => _f(base.genUseTooltip);

  @override
  String get genSheetTitle => _f(base.genSheetTitle);

  @override
  String get settingsAutoLockPickerTitle =>
      _f(base.settingsAutoLockPickerTitle);

  @override
  String get settingsTimeout30s => _f(base.settingsTimeout30s);

  @override
  String get settingsTimeout1m => _f(base.settingsTimeout1m);

  @override
  String get settingsTimeout5m => _f(base.settingsTimeout5m);

  @override
  String get settingsTimeout15m => _f(base.settingsTimeout15m);

  @override
  String get settingsTimeoutNever => _f(base.settingsTimeoutNever);

  @override
  String get settingsAutoLock => _f(base.settingsAutoLock);

  @override
  String get settingsHealthReport => _f(base.settingsHealthReport);

  @override
  String get settingsChangeMasterPassword =>
      _f(base.settingsChangeMasterPassword);

  @override
  String get settingsRebindBiometrics => _f(base.settingsRebindBiometrics);

  @override
  String get settingsChangePwdTitle => _f(base.settingsChangePwdTitle);

  @override
  String get settingsChangePwdCurrentLabel =>
      _f(base.settingsChangePwdCurrentLabel);

  @override
  String get settingsChangePwdCurrentRequired =>
      _f(base.settingsChangePwdCurrentRequired);

  @override
  String get settingsChangePwdNewLabel => _f(base.settingsChangePwdNewLabel);

  @override
  String get settingsChangePwdConfirmLabel =>
      _f(base.settingsChangePwdConfirmLabel);

  @override
  String get settingsChangePwdInputHint => _f(base.settingsChangePwdInputHint);

  @override
  String get settingsChangePwdSuccess => _f(base.settingsChangePwdSuccess);

  @override
  String get settingsBackupFolder => _f(base.settingsBackupFolder);

  @override
  String get settingsBackupNow => _f(base.settingsBackupNow);

  @override
  String get settingsResetToDefaultFolder =>
      _f(base.settingsResetToDefaultFolder);

  @override
  String get settingsCompleteIosSetup => _f(base.settingsCompleteIosSetup);

  @override
  String get settingsBackupNowUnlockFirst =>
      _f(base.settingsBackupNowUnlockFirst);

  @override
  String get settingsBackupSuccess => _f(base.settingsBackupSuccess);

  @override
  String get settingsBackupFailed => _f(base.settingsBackupFailed);

  @override
  String get settingsAutoBackupDirSet => _f(base.settingsAutoBackupDirSet);

  @override
  String get settingsAutoBackupDirSetGeneric =>
      _f(base.settingsAutoBackupDirSetGeneric);

  @override
  String get settingsPickFolderDialogTitle =>
      _f(base.settingsPickFolderDialogTitle);

  @override
  String get settingsBackupDirCleared => _f(base.settingsBackupDirCleared);

  @override
  String get settingsBackupDirClearedGeneric =>
      _f(base.settingsBackupDirClearedGeneric);

  @override
  String get settingsSandboxWarningTitle =>
      _f(base.settingsSandboxWarningTitle);

  @override
  String get settingsSandboxWarningContent =>
      _f(base.settingsSandboxWarningContent);

  @override
  String get settingsSandboxWarningUseAnyway =>
      _f(base.settingsSandboxWarningUseAnyway);

  @override
  String get settingsIosAutoBackupSetupTitle =>
      _f(base.settingsIosAutoBackupSetupTitle);

  @override
  String get settingsIosAutoBackupSetupContent =>
      _f(base.settingsIosAutoBackupSetupContent);

  @override
  String get settingsIosAutoBackupSetupEnableIcloud =>
      _f(base.settingsIosAutoBackupSetupEnableIcloud);

  @override
  String get settingsIosAutoBackupSetupChooseFolder =>
      _f(base.settingsIosAutoBackupSetupChooseFolder);

  @override
  String get iosBackupWirelessDataNote => _f(base.iosBackupWirelessDataNote);

  @override
  String get settingsBannerIosNotConfigured =>
      _f(base.settingsBannerIosNotConfigured);

  @override
  String get settingsBannerAndroidDefault =>
      _f(base.settingsBannerAndroidDefault);

  @override
  String get settingsBannerIosCloudOnly => _f(base.settingsBannerIosCloudOnly);

  @override
  String get settingsBannerDefault => _f(base.settingsBannerDefault);

  @override
  String get settingsBannerSandboxWarning =>
      _f(base.settingsBannerSandboxWarning);

  @override
  String get settingsBackupDirDetailNotConfigured =>
      _f(base.settingsBackupDirDetailNotConfigured);

  @override
  String get settingsBackupDirDetailNoLocalFolder =>
      _f(base.settingsBackupDirDetailNoLocalFolder);

  @override
  String get settingsBackupDirDetailDefault =>
      _f(base.settingsBackupDirDetailDefault);

  @override
  String get settingsBackupDirDetailLoading =>
      _f(base.settingsBackupDirDetailLoading);

  @override
  String get settingsICloudUploaded => _f(base.settingsICloudUploaded);

  @override
  String get settingsICloudUploading => _f(base.settingsICloudUploading);

  @override
  String get settingsICloudQuotaExceeded =>
      _f(base.settingsICloudQuotaExceeded);

  @override
  String get settingsICloudUploadFailed => _f(base.settingsICloudUploadFailed);

  @override
  String get settingsICloudBackupMissing =>
      _f(base.settingsICloudBackupMissing);

  @override
  String get settingsICloudBackup => _f(base.settingsICloudBackup);

  @override
  String get settingsICloudUnavailableHint =>
      _f(base.settingsICloudUnavailableHint);

  @override
  String get settingsICloudUnavailable => _f(base.settingsICloudUnavailable);

  @override
  String get settingsICloudEnabled => _f(base.settingsICloudEnabled);

  @override
  String get settingsICloudDisabledIosWarning =>
      _f(base.settingsICloudDisabledIosWarning);

  @override
  String get settingsICloudDisabled => _f(base.settingsICloudDisabled);

  @override
  String get settingsGDriveSignInCanceled =>
      _f(base.settingsGDriveSignInCanceled);

  @override
  String get settingsGDrivePermissionNeeded =>
      _f(base.settingsGDrivePermissionNeeded);

  @override
  String get settingsGDrivePermissionMissing =>
      _f(base.settingsGDrivePermissionMissing);

  @override
  String get settingsGDriveQuotaExceeded =>
      _f(base.settingsGDriveQuotaExceeded);

  @override
  String get settingsGDriveOffline => _f(base.settingsGDriveOffline);

  @override
  String get settingsGDriveUploadFailed => _f(base.settingsGDriveUploadFailed);

  @override
  String get settingsGDriveDisabledIosWarning =>
      _f(base.settingsGDriveDisabledIosWarning);

  @override
  String get settingsGDriveBackup => _f(base.settingsGDriveBackup);

  @override
  String get settingsGDriveConnected => _f(base.settingsGDriveConnected);

  @override
  String get settingsGDriveSignInRequired =>
      _f(base.settingsGDriveSignInRequired);

  @override
  String get settingsGDriveSignInFailed => _f(base.settingsGDriveSignInFailed);

  @override
  String get settingsGDriveEnabled => _f(base.settingsGDriveEnabled);

  @override
  String get settingsGDriveDisabled => _f(base.settingsGDriveDisabled);

  @override
  String get settingsExportEncryptedBackup =>
      _f(base.settingsExportEncryptedBackup);

  @override
  String get settingsImportBackup => _f(base.settingsImportBackup);

  @override
  String get settingsExportBackupHint => _f(base.settingsExportBackupHint);

  @override
  String get settingsImportBackupHint => _f(base.settingsImportBackupHint);

  @override
  String get settingsImportBitwarden => _f(base.settingsImportBitwarden);

  @override
  String get settingsExportCsv => _f(base.settingsExportCsv);

  @override
  String get settingsExportCsvTitle => _f(base.settingsExportCsvTitle);

  @override
  String get settingsExportCsvContent => _f(base.settingsExportCsvContent);

  @override
  String get settingsExportCsvConfirm => _f(base.settingsExportCsvConfirm);

  @override
  String get settingsExportSubject => base.settingsExportSubject;

  @override
  String get settingsExportJson => _f(base.settingsExportJson);

  @override
  String get settingsExportJsonSubtitle => _f(base.settingsExportJsonSubtitle);

  @override
  String get settingsExportJsonContent => _f(base.settingsExportJsonContent);

  @override
  String get settingsExportJsonNotIncluded =>
      _f(base.settingsExportJsonNotIncluded);

  @override
  String get settingsExportJsonSubject => base.settingsExportJsonSubject;

  @override
  String get settingsImportModeTitle => _f(base.settingsImportModeTitle);

  @override
  String get settingsImportModeContent => _f(base.settingsImportModeContent);

  @override
  String get settingsImportModeAppend => _f(base.settingsImportModeAppend);

  @override
  String get settingsImportModeOverwrite =>
      _f(base.settingsImportModeOverwrite);

  @override
  String get settingsImportPasswordTitle =>
      _f(base.settingsImportPasswordTitle);

  @override
  String get settingsImportPasswordLabel =>
      _f(base.settingsImportPasswordLabel);

  @override
  String get settingsImportOk => _f(base.settingsImportOk);

  @override
  String get settingsImportReadFileFailed =>
      _f(base.settingsImportReadFileFailed);

  @override
  String get settingsImportUnlockFirst => _f(base.settingsImportUnlockFirst);

  @override
  String get settingsImportProgress => _f(base.settingsImportProgress);

  @override
  String get settingsImportAnalyzing => _f(base.settingsImportAnalyzing);

  @override
  String get settingsVersionTitle => _f(base.settingsVersionTitle);

  @override
  String get routerItemNotFound => _f(base.routerItemNotFound);

  @override
  String get brandCatPopular => _f(base.brandCatPopular);

  @override
  String get brandCatCnSocial => _f(base.brandCatCnSocial);

  @override
  String get brandCatCnShopping => _f(base.brandCatCnShopping);

  @override
  String get brandCatCnFinance => _f(base.brandCatCnFinance);

  @override
  String get brandCatGlobalTech => _f(base.brandCatGlobalTech);

  @override
  String get brandCatGlobalSocial => _f(base.brandCatGlobalSocial);

  @override
  String get brandCatGlobalFinance => _f(base.brandCatGlobalFinance);

  @override
  String get brandCatGlobalShopping => _f(base.brandCatGlobalShopping);

  @override
  String get brandCatGlobalMedia => _f(base.brandCatGlobalMedia);

  @override
  String get brandCatTravel => _f(base.brandCatTravel);

  @override
  String get brandCatFood => _f(base.brandCatFood);

  @override
  String get brandCatCloud => _f(base.brandCatCloud);

  @override
  String get brandCatEmail => _f(base.brandCatEmail);

  @override
  String get brandCatGaming => _f(base.brandCatGaming);

  @override
  String get brandCatSecurity => _f(base.brandCatSecurity);

  @override
  String get vaultErrorSetupFailed => _f(base.vaultErrorSetupFailed);

  @override
  String get vaultErrorUnlockUnknown => _f(base.vaultErrorUnlockUnknown);

  @override
  String get vaultErrorBiometricFailed => _f(base.vaultErrorBiometricFailed);

  @override
  String get vaultEditDraftRestored => _f(base.vaultEditDraftRestored);

  @override
  String get vaultErrorBiometricNeedsPassword =>
      _f(base.vaultErrorBiometricNeedsPassword);

  @override
  String get vaultErrorOldPasswordWrong => _f(base.vaultErrorOldPasswordWrong);

  @override
  String get vaultErrorSaveNewMasterFailed =>
      _f(base.vaultErrorSaveNewMasterFailed);

  @override
  String get vaultErrorChangeMasterRollbackFailed =>
      _f(base.vaultErrorChangeMasterRollbackFailed);

  @override
  String get vaultErrorChangeMasterRolledBack =>
      _f(base.vaultErrorChangeMasterRolledBack);

  @override
  String get vaultErrorBackupCorrupted => _f(base.vaultErrorBackupCorrupted);

  @override
  String get authLockBiometricReason => _f(base.authLockBiometricReason);

  @override
  String get settingsExportShareSubject => base.settingsExportShareSubject;

  @override
  String get vaultDetailOpenUrlFailed => _f(base.vaultDetailOpenUrlFailed);

  @override
  String get vaultEditLabelUrl => _f(base.vaultEditLabelUrl);

  @override
  String get vaultEditLabelTotp => _f(base.vaultEditLabelTotp);

  @override
  String get vaultEditLabelCvv => _f(base.vaultEditLabelCvv);

  @override
  String get vaultTotpUnsupportedCode => _f(base.vaultTotpUnsupportedCode);

  @override
  String get catNameRequired => _f(base.catNameRequired);

  @override
  String get catNameDuplicate => _f(base.catNameDuplicate);

  @override
  String get settingsExportCsvNotIncluded =>
      _f(base.settingsExportCsvNotIncluded);

  @override
  String get settingsBackupDirInsideApp => _f(base.settingsBackupDirInsideApp);

  @override
  String get settingsImportBackupInterrupted =>
      _f(base.settingsImportBackupInterrupted);

  @override
  String get vaultEditAddCustomField => _f(base.vaultEditAddCustomField);

  @override
  String get vaultEditCustomFieldNameHint =>
      _f(base.vaultEditCustomFieldNameHint);

  @override
  String get vaultEditCustomFieldValueHint =>
      _f(base.vaultEditCustomFieldValueHint);

  @override
  String get vaultEditExpMonthInvalid => _f(base.vaultEditExpMonthInvalid);

  @override
  String get vaultEditExpYearInvalid => _f(base.vaultEditExpYearInvalid);

  @override
  String get vaultEditKeyboardNext => _f(base.vaultEditKeyboardNext);

  @override
  String get vaultEditKeyboardDone => _f(base.vaultEditKeyboardDone);

  @override
  String get settingsRebindBiometricsDone =>
      _f(base.settingsRebindBiometricsDone);

  @override
  String get bioPromptTitle => _f(base.bioPromptTitle);

  @override
  String get bioPromptHint => _f(base.bioPromptHint);

  @override
  String get bioNotRecognized => _f(base.bioNotRecognized);

  @override
  String get bioSuccess => _f(base.bioSuccess);

  @override
  String get bioRequiredTitle => _f(base.bioRequiredTitle);

  @override
  String get bioScreenLockRequiredTitle => _f(base.bioScreenLockRequiredTitle);

  @override
  String get bioScreenLockSetupDescription =>
      _f(base.bioScreenLockSetupDescription);

  @override
  String get bioGoToSettings => _f(base.bioGoToSettings);

  @override
  String get bioGoToSettingsDescription => _f(base.bioGoToSettingsDescription);

  @override
  String get bioLockedOut => _f(base.bioLockedOut);

  @override
  String get commonErrorGeneric => _f(base.commonErrorGeneric);

  @override
  String get vaultErrorBackupWrongPassword =>
      _f(base.vaultErrorBackupWrongPassword);

  @override
  String get vaultErrorBackupNewerVersion =>
      _f(base.vaultErrorBackupNewerVersion);

  @override
  String get lockForgotPasswordLink => _f(base.lockForgotPasswordLink);

  @override
  String get lockForgotTitle => _f(base.lockForgotTitle);

  @override
  String get lockForgotNoRecoveryTitle => _f(base.lockForgotNoRecoveryTitle);

  @override
  String get lockForgotNoRecoveryBody => _f(base.lockForgotNoRecoveryBody);

  @override
  String get lockForgotRestoreTitle => _f(base.lockForgotRestoreTitle);

  @override
  String get lockForgotRestoreBody => _f(base.lockForgotRestoreBody);

  @override
  String get lockForgotBackupTitle => _f(base.lockForgotBackupTitle);

  @override
  String get lockForgotBackupBody => _f(base.lockForgotBackupBody);

  @override
  String get lockForgotBack => _f(base.lockForgotBack);

  @override
  String get lockShowPassword => _f(base.lockShowPassword);

  @override
  String get lockHidePassword => _f(base.lockHidePassword);

  @override
  String get setupNoRecoveryTitle => _f(base.setupNoRecoveryTitle);

  @override
  String get setupNoRecoveryBody => _f(base.setupNoRecoveryBody);

  @override
  String get setupWeakTitle => _f(base.setupWeakTitle);

  @override
  String get setupWeakBody => _f(base.setupWeakBody);

  @override
  String get setupWeakUseAnyway => _f(base.setupWeakUseAnyway);

  @override
  String get setupWeakChange => _f(base.setupWeakChange);

  @override
  String get setupHaveBackup => _f(base.setupHaveBackup);

  @override
  String get appErrorTitle => _f(base.appErrorTitle);

  @override
  String get appErrorBody => _f(base.appErrorBody);

  @override
  String get settingsLastBackupLocal => _f(base.settingsLastBackupLocal);

  @override
  String get settingsLastBackupICloud => _f(base.settingsLastBackupICloud);

  @override
  String get settingsLastBackupGDrive => _f(base.settingsLastBackupGDrive);

  @override
  String get settingsLastBackupNever => _f(base.settingsLastBackupNever);

  @override
  String get settingsBackupLocalFailed => _f(base.settingsBackupLocalFailed);

  @override
  String get settingsBackupICloudFailed => _f(base.settingsBackupICloudFailed);

  @override
  String get settingsBackupGDriveFailed => _f(base.settingsBackupGDriveFailed);

  @override
  String get settingsBackupTargetLocal => _f(base.settingsBackupTargetLocal);

  @override
  String get settingsBackupTargetSeparator =>
      _f(base.settingsBackupTargetSeparator);

  @override
  String get settingsBackupUpToDate => _f(base.settingsBackupUpToDate);

  @override
  String get settingsBackupInProgress => _f(base.settingsBackupInProgress);

  @override
  String get settingsGDriveSessionExpired =>
      _f(base.settingsGDriveSessionExpired);

  @override
  String get settingsGDriveChecking => _f(base.settingsGDriveChecking);

  @override
  String get restoreBackupTimeUnknown => _f(base.restoreBackupTimeUnknown);

  @override
  String get restoreWrongPasswordRetry => _f(base.restoreWrongPasswordRetry);

  @override
  String get restoreTitle => _f(base.restoreTitle);

  @override
  String get restoreIntro => _f(base.restoreIntro);

  @override
  String get restoreNoVaultTitle => _f(base.restoreNoVaultTitle);

  @override
  String get restoreNoVaultBody => _f(base.restoreNoVaultBody);

  @override
  String get restoreNoVaultAction => _f(base.restoreNoVaultAction);

  @override
  String get restoreSectionLocal => _f(base.restoreSectionLocal);

  @override
  String get restoreSectionICloud => _f(base.restoreSectionICloud);

  @override
  String get restoreEmpty => _f(base.restoreEmpty);

  @override
  String get restoreEmptyReinstallHint => _f(base.restoreEmptyReinstallHint);

  @override
  String get restoreLoadFailed => _f(base.restoreLoadFailed);

  @override
  String get restoreSignInRequired => _f(base.restoreSignInRequired);

  @override
  String get restoreGoogleSignIn => _f(base.restoreGoogleSignIn);

  @override
  String get restoreTapToSignIn => _f(base.restoreTapToSignIn);

  @override
  String get restoreTapToRetry => _f(base.restoreTapToRetry);

  @override
  String get restoreICloudEmptyHint => _f(base.restoreICloudEmptyHint);

  @override
  String get restoreThisVault => _f(base.restoreThisVault);

  @override
  String get restoreOtherVault => _f(base.restoreOtherVault);

  @override
  String get restorePickFile => _f(base.restorePickFile);

  @override
  String get restoreReadFailed => _f(base.restoreReadFailed);

  @override
  String get settingsRestoreFromBackup => _f(base.settingsRestoreFromBackup);

  @override
  String get settingsTimeoutImmediate => _f(base.settingsTimeoutImmediate);

  @override
  String get settingsBiometricUnlock => _f(base.settingsBiometricUnlock);

  @override
  String get settingsBiometricEnabled => _f(base.settingsBiometricEnabled);

  @override
  String get settingsBiometricDisabled => _f(base.settingsBiometricDisabled);

  @override
  String get settingsAllowScreenshots => _f(base.settingsAllowScreenshots);

  @override
  String get settingsAllowScreenshotsDetail =>
      _f(base.settingsAllowScreenshotsDetail);

  @override
  String get settingsAutofill => _f(base.settingsAutofill);

  @override
  String get settingsAutofillOn => _f(base.settingsAutofillOn);

  @override
  String get settingsAutofillOff => _f(base.settingsAutofillOff);

  @override
  String get settingsAutofillCopyCode => _f(base.settingsAutofillCopyCode);

  @override
  String get settingsAutofillCopyCodeDetail =>
      _f(base.settingsAutofillCopyCodeDetail);

  @override
  String get settingsAutofillDialogTitle =>
      _f(base.settingsAutofillDialogTitle);

  @override
  String get settingsAutofillStatusOn => _f(base.settingsAutofillStatusOn);

  @override
  String get settingsAutofillStatusOff => _f(base.settingsAutofillStatusOff);

  @override
  String get settingsAutofillRequirements =>
      _f(base.settingsAutofillRequirements);

  @override
  String get settingsAutofillStatusOnIos =>
      _f(base.settingsAutofillStatusOnIos);

  @override
  String get settingsAutofillStatusOffIos =>
      _f(base.settingsAutofillStatusOffIos);

  @override
  String get settingsAutofillRequirementsIos =>
      _f(base.settingsAutofillRequirementsIos);

  @override
  String get settingsAutofillOpenSettings =>
      _f(base.settingsAutofillOpenSettings);

  @override
  String get settingsExportBackupNote => _f(base.settingsExportBackupNote);

  @override
  String get settingsExportBackupContinue =>
      _f(base.settingsExportBackupContinue);

  @override
  String get settingsChangePwdSuccessOldBackups =>
      _f(base.settingsChangePwdSuccessOldBackups);

  @override
  String get settingsImportCsv => _f(base.settingsImportCsv);

  @override
  String get settingsImportCsvSources => _f(base.settingsImportCsvSources);

  @override
  String get settingsImportCsvUnrecognized =>
      _f(base.settingsImportCsvUnrecognized);

  @override
  String get settingsImportEncryptedFile =>
      _f(base.settingsImportEncryptedFile);

  @override
  String get settingsImportFilePasswordBitwarden =>
      _f(base.settingsImportFilePasswordBitwarden);

  @override
  String get settingsImportFilePasswordKeePass =>
      _f(base.settingsImportFilePasswordKeePass);

  @override
  String get settingsImportFilePasswordLabel =>
      _f(base.settingsImportFilePasswordLabel);

  @override
  String get settingsImportFileWrongPassword =>
      _f(base.settingsImportFileWrongPassword);

  @override
  String get settingsImportKeePassWrongPassword =>
      _f(base.settingsImportKeePassWrongPassword);

  @override
  String get settingsImportKeyFile => _f(base.settingsImportKeyFile);

  @override
  String get settingsImportKeyFileNone => _f(base.settingsImportKeyFileNone);

  @override
  String get settingsImportKeyFileChoose =>
      _f(base.settingsImportKeyFileChoose);

  @override
  String get settingsImportKeyFileRemove =>
      _f(base.settingsImportKeyFileRemove);

  @override
  String get settingsBackupDirNotWritable =>
      _f(base.settingsBackupDirNotWritable);

  @override
  String get settingsIosStopLocalBackup => _f(base.settingsIosStopLocalBackup);

  @override
  String get settingsIosStopLocalBackupTitle =>
      _f(base.settingsIosStopLocalBackupTitle);

  @override
  String get settingsIosStopLocalBackupContent =>
      _f(base.settingsIosStopLocalBackupContent);

  @override
  String get settingsIosStopLocalBackupNoCloud =>
      _f(base.settingsIosStopLocalBackupNoCloud);

  @override
  String get settingsIosStopLocalBackupConfirm =>
      _f(base.settingsIosStopLocalBackupConfirm);

  @override
  String get settingsLicenses => _f(base.settingsLicenses);

  @override
  String get settingsFeedback => _f(base.settingsFeedback);

  @override
  String get settingsPrivacyPolicy => _f(base.settingsPrivacyPolicy);

  @override
  String get settingsComingSoon => _f(base.settingsComingSoon);

  @override
  String get settingsOpenLinkFailed => _f(base.settingsOpenLinkFailed);

  @override
  String get vaultDetailSectionPasswordHistory =>
      _f(base.vaultDetailSectionPasswordHistory);

  @override
  String get vaultDetailPasswordHistoryHide =>
      _f(base.vaultDetailPasswordHistoryHide);

  @override
  String get vaultListQuickCopyCopyTotpCode =>
      _f(base.vaultListQuickCopyCopyTotpCode);

  @override
  String get vaultListQuickCopyLabelTotpCode =>
      _f(base.vaultListQuickCopyLabelTotpCode);

  @override
  String get vaultListEmptyRestoreHint => _f(base.vaultListEmptyRestoreHint);

  @override
  String get vaultTotpPermissionDeniedTitle =>
      _f(base.vaultTotpPermissionDeniedTitle);

  @override
  String get vaultTotpPermissionDeniedBody =>
      _f(base.vaultTotpPermissionDeniedBody);

  @override
  String get vaultTotpCameraErrorTitle => _f(base.vaultTotpCameraErrorTitle);

  @override
  String get vaultTotpCameraErrorBody => _f(base.vaultTotpCameraErrorBody);

  @override
  String get vaultTotpOpenSettings => _f(base.vaultTotpOpenSettings);

  @override
  String get vaultTotpOpenSettingsFailed =>
      _f(base.vaultTotpOpenSettingsFailed);

  @override
  String get vaultA11yShow => _f(base.vaultA11yShow);

  @override
  String get vaultA11yHide => _f(base.vaultA11yHide);

  @override
  String get vaultA11yOpenUrl => _f(base.vaultA11yOpenUrl);

  @override
  String get vaultA11yFavorite => _f(base.vaultA11yFavorite);

  @override
  String get vaultA11yUnfavorite => _f(base.vaultA11yUnfavorite);

  @override
  String get vaultA11ySearch => _f(base.vaultA11ySearch);

  @override
  String get vaultA11yLock => _f(base.vaultA11yLock);

  @override
  String get vaultA11yBack => _f(base.vaultA11yBack);

  @override
  String get vaultA11yGeneratePassword => _f(base.vaultA11yGeneratePassword);

  @override
  String get vaultA11yNewItem => _f(base.vaultA11yNewItem);

  @override
  String get vaultA11yScanQr => _f(base.vaultA11yScanQr);

  @override
  String get vaultA11yRemove => _f(base.vaultA11yRemove);

  @override
  String get catA11yReorder => _f(base.catA11yReorder);

  @override
  String get vaultListFilterFavorites => _f(base.vaultListFilterFavorites);

  @override
  String get vaultListRecentlyUsed => _f(base.vaultListRecentlyUsed);

  @override
  String get vaultA11ySort => _f(base.vaultA11ySort);

  @override
  String get vaultA11yRefresh => _f(base.vaultA11yRefresh);

  @override
  String get vaultDetailTotpCode => _f(base.vaultDetailTotpCode);

  @override
  String get settingsSectionVault => _f(base.settingsSectionVault);

  @override
  String get settingsSectionBackupSync => _f(base.settingsSectionBackupSync);

  @override
  String get settingsBackupLocalGroup => _f(base.settingsBackupLocalGroup);

  @override
  String get settingsBackupCloudGroup => _f(base.settingsBackupCloudGroup);

  @override
  String get settingsDataTransfer => _f(base.settingsDataTransfer);

  @override
  String get genA11yHistory => _f(base.genA11yHistory);

  @override
  String get settingsAppearance => _f(base.settingsAppearance);

  @override
  String get appearanceTitle => _f(base.appearanceTitle);

  @override
  String get themeModeSystem => _f(base.themeModeSystem);

  @override
  String get themeModeLight => _f(base.themeModeLight);

  @override
  String get themeModeDark => _f(base.themeModeDark);

  @override
  String get navDevices => _f(base.navDevices);

  @override
  String snackCopyFailed(String error) =>
      _f.withArgs(base.snackCopyFailed(_a(0)), [error]);

  @override
  String authLockWrongPasswordCount(int count) =>
      _f(base.authLockWrongPasswordCount(count));

  @override
  String authLockThrottled(String wait) =>
      _f.withArgs(base.authLockThrottled(_a(0)), [wait]);

  @override
  String authLockWaitSeconds(int count) => _f(base.authLockWaitSeconds(count));

  @override
  String authLockWaitMinutes(int count) => _f(base.authLockWaitMinutes(count));

  @override
  String vaultListItemCount(int count) => _f(base.vaultListItemCount(count));

  @override
  String vaultListSearchError(String error) =>
      _f.withArgs(base.vaultListSearchError(_a(0)), [error]);

  @override
  String vaultListErrorLoading(String error) =>
      _f.withArgs(base.vaultListErrorLoading(_a(0)), [error]);

  @override
  String vaultListTrashDialogContent(String title) =>
      _f.withArgs(base.vaultListTrashDialogContent(_a(0)), [title]);

  @override
  String vaultListQuickCopyCopied(String label) =>
      _f.withArgs(base.vaultListQuickCopyCopied(_a(0)), [label]);

  @override
  String vaultListQuickCopyLoadError(String error) =>
      _f.withArgs(base.vaultListQuickCopyLoadError(_a(0)), [error]);

  @override
  String vaultListIosDirEnabled(String dir) =>
      _f.withArgs(base.vaultListIosDirEnabled(_a(0)), [dir]);

  @override
  String vaultEditSaveFailed(String error) =>
      _f.withArgs(base.vaultEditSaveFailed(_a(0)), [error]);

  @override
  String vaultDetailLoadError(String error) =>
      _f.withArgs(base.vaultDetailLoadError(_a(0)), [error]);

  @override
  String vaultDetailCopiedAutoClear(String label) =>
      _f.withArgs(base.vaultDetailCopiedAutoClear(_a(0)), [label]);

  @override
  String vaultTrashDaysLeft(int days) => _f(base.vaultTrashDaysLeft(days));

  @override
  String vaultTrashConfirmDeleteContent(String title) =>
      _f.withArgs(base.vaultTrashConfirmDeleteContent(_a(0)), [title]);

  @override
  String vaultTrashRestoredSnack(String title) =>
      _f.withArgs(base.vaultTrashRestoredSnack(_a(0)), [title]);

  @override
  String vaultTrashDeletedSnack(String title) =>
      _f.withArgs(base.vaultTrashDeletedSnack(_a(0)), [title]);

  @override
  String vaultTrashLoadError(String error) =>
      _f.withArgs(base.vaultTrashLoadError(_a(0)), [error]);

  @override
  String vaultHealthScanError(String error) =>
      _f.withArgs(base.vaultHealthScanError(_a(0)), [error]);

  @override
  String vaultHealthIssuesCount(int count) =>
      _f(base.vaultHealthIssuesCount(count));

  @override
  String vaultHealthNeedsAttentionDetail(int issues, int total) =>
      _f(base.vaultHealthNeedsAttentionDetail(issues, total));

  @override
  String vaultIconUploadError(String error) =>
      _f.withArgs(base.vaultIconUploadError(_a(0)), [error]);

  @override
  String catCountLabel(int count) => _f(base.catCountLabel(count));

  @override
  String catItemCount(int count) => _f(base.catItemCount(count));

  @override
  String catDeleteContent(String name) =>
      _f.withArgs(base.catDeleteContent(_a(0)), [name]);

  @override
  String genWordCount(int count) => _f(base.genWordCount(count));

  @override
  String genEntropyHint(int chars, int bits) =>
      _f(base.genEntropyHint(chars, bits));

  @override
  String genHistoryTitle(int count) => _f(base.genHistoryTitle(count));

  @override
  String settingsExportFailed(String error) =>
      _f.withArgs(base.settingsExportFailed(_a(0)), [error]);

  @override
  String settingsImportProgressCount(int current, int total) =>
      _f(base.settingsImportProgressCount(current, total));

  @override
  String settingsImportBitwardenFailed(String error) =>
      _f.withArgs(base.settingsImportBitwardenFailed(_a(0)), [error]);

  @override
  String settingsImportSuccess(
          int added, String replaced, String skipped, String errors) =>
      _f.withArgs(base.settingsImportSuccess(added, _a(0), _a(1), _a(2)),
          [replaced, skipped, errors]);

  @override
  String settingsImportSuccessReplaced(int n) =>
      _f(base.settingsImportSuccessReplaced(n));

  @override
  String settingsImportSuccessSkipped(int n) =>
      _f(base.settingsImportSuccessSkipped(n));

  @override
  String settingsImportSuccessErrors(int n) =>
      _f(base.settingsImportSuccessErrors(n));

  @override
  String settingsImportBitwardenSuccess(
          int imported, String skipped, String errors) =>
      _f.withArgs(base.settingsImportBitwardenSuccess(imported, _a(0), _a(1)),
          [skipped, errors]);

  @override
  String vaultDetailTimeMinutesAgo(int count) =>
      _f(base.vaultDetailTimeMinutesAgo(count));

  @override
  String vaultDetailTimeHoursAgo(int count) =>
      _f(base.vaultDetailTimeHoursAgo(count));

  @override
  String routerLoadFailed(String error) =>
      _f.withArgs(base.routerLoadFailed(_a(0)), [error]);

  @override
  String routerPageNotFound(String error) =>
      _f.withArgs(base.routerPageNotFound(_a(0)), [error]);

  @override
  String catDeleteFailed(String error) =>
      _f.withArgs(base.catDeleteFailed(_a(0)), [error]);

  @override
  String settingsBannerLastBackupFailed(String targets) =>
      _f.withArgs(base.settingsBannerLastBackupFailed(_a(0)), [targets]);

  @override
  String settingsImportInterrupted(int imported, int total) =>
      _f(base.settingsImportInterrupted(imported, total));

  @override
  String settingsBackupAfterSetup(String setting, String result) => _f
      .withArgs(base.settingsBackupAfterSetup(_a(0), _a(1)), [setting, result]);

  @override
  String restoreBackupInfo(String time, int count) =>
      _f.withArgs(base.restoreBackupInfo(_a(0), count), [time]);

  @override
  String restoreBackupInfoTrash(int n) => _f(base.restoreBackupInfoTrash(n));

  @override
  String restoreFailedTitlesTitle(int n) =>
      _f(base.restoreFailedTitlesTitle(n));

  @override
  String restoreFailedTitlesMore(int n) => _f(base.restoreFailedTitlesMore(n));

  @override
  String settingsImportUnsupportedFile(String detail) =>
      _f.withArgs(base.settingsImportUnsupportedFile(_a(0)), [detail]);

  @override
  String vaultDetailPasswordHistoryShow(int count) =>
      _f(base.vaultDetailPasswordHistoryShow(count));

  @override
  String vaultDetailPasswordHistoryEntry(String date) =>
      _f.withArgs(base.vaultDetailPasswordHistoryEntry(_a(0)), [date]);

  @override
  String vaultHealthReusedGroup(int count) =>
      _f(base.vaultHealthReusedGroup(count));

  @override
  String vaultListBackupFailingBanner(int count) =>
      _f(base.vaultListBackupFailingBanner(count));

  @override
  String vaultListSearchCount(int count) =>
      _f(base.vaultListSearchCount(count));

  @override
  String vaultListHealthWeak(int count) => _f(base.vaultListHealthWeak(count));

  @override
  String vaultListHealthReused(int count) =>
      _f(base.vaultListHealthReused(count));

  @override
  String vaultA11yCopyPasswordOf(String title) =>
      _f.withArgs(base.vaultA11yCopyPasswordOf(_a(0)), [title]);
}
