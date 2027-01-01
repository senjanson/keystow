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
  String get vaultDraftLossTitle => _f(base.vaultDraftLossTitle);

  @override
  String get vaultDraftLossContent => _f(base.vaultDraftLossContent);

  @override
  String get vaultDraftLossStay => _f(base.vaultDraftLossStay);

  @override
  String get vaultDraftLossQuit => _f(base.vaultDraftLossQuit);

  @override
  String get vaultEditLeftoverTitle => _f(base.vaultEditLeftoverTitle);

  @override
  String get vaultEditLeftoverBody => _f(base.vaultEditLeftoverBody);

  @override
  String get vaultEditLeftoverSave => _f(base.vaultEditLeftoverSave);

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
  String get vaultEditCustomFieldHide => _f(base.vaultEditCustomFieldHide);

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
  String get lockForgotRestoreIosBody => _f(base.lockForgotRestoreIosBody);

  @override
  String get lockForgotDesktopTitle => _f(base.lockForgotDesktopTitle);

  @override
  String get lockForgotDesktopBody => _f(base.lockForgotDesktopBody);

  @override
  String get lockForgotDesktopFolder => _f(base.lockForgotDesktopFolder);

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
  String get restoreICloudSignIn => _f(base.restoreICloudSignIn);

  @override
  String get restoreICloudSignInHint => _f(base.restoreICloudSignInHint);

  @override
  String get restoreSwitchAccountTitle => _f(base.restoreSwitchAccountTitle);

  @override
  String get restoreSwitchAccountKeep => _f(base.restoreSwitchAccountKeep);

  @override
  String get restoreSwitchAccountUse => _f(base.restoreSwitchAccountUse);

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
  String get settingsBiometricWeakFace => _f(base.settingsBiometricWeakFace);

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
  String get settingsBackupInAppFolderTitle =>
      _f(base.settingsBackupInAppFolderTitle);

  @override
  String get settingsBackupInAppFolderContent =>
      _f(base.settingsBackupInAppFolderContent);

  @override
  String get settingsBackupInAppFolderOk =>
      _f(base.settingsBackupInAppFolderOk);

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
  String get settingsIosLocalBackupStopped =>
      _f(base.settingsIosLocalBackupStopped);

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
  String get syncNameSeparator => _f(base.syncNameSeparator);

  @override
  String get syncedJustNow => _f(base.syncedJustNow);

  @override
  String get syncLinkOffline => _f(base.syncLinkOffline);

  @override
  String get syncLinkConnecting => _f(base.syncLinkConnecting);

  @override
  String get syncLinkConnected => _f(base.syncLinkConnected);

  @override
  String get syncLinkPeerLocked => _f(base.syncLinkPeerLocked);

  @override
  String get syncLinkPeerTooOld => _f(base.syncLinkPeerTooOld);

  @override
  String get syncLinkSelfTooOld => _f(base.syncLinkSelfTooOld);

  @override
  String get syncLinkSyncing => _f(base.syncLinkSyncing);

  @override
  String get syncHintSelfTooOld => _f(base.syncHintSelfTooOld);

  @override
  String get syncUnnamedDevice => _f(base.syncUnnamedDevice);

  @override
  String get syncErrBadCodeTitle => _f(base.syncErrBadCodeTitle);

  @override
  String get syncErrBadCodeBody => _f(base.syncErrBadCodeBody);

  @override
  String get syncErrExpiredTitle => _f(base.syncErrExpiredTitle);

  @override
  String get syncErrExpiredBody => _f(base.syncErrExpiredBody);

  @override
  String get syncErrUnreachableBody => _f(base.syncErrUnreachableBody);

  @override
  String get syncErrRejectedTitle => _f(base.syncErrRejectedTitle);

  @override
  String get syncErrNotMergedTitle => _f(base.syncErrNotMergedTitle);

  @override
  String get syncErrPeerTooOldTitle => _f(base.syncErrPeerTooOldTitle);

  @override
  String get syncErrSelfTooOldTitle => _f(base.syncErrSelfTooOldTitle);

  @override
  String get syncErrNoPermissionTitle => _f(base.syncErrNoPermissionTitle);

  @override
  String get syncErrNoPermissionBody => _f(base.syncErrNoPermissionBody);

  @override
  String get syncErrFailedTitle => _f(base.syncErrFailedTitle);

  @override
  String get syncErrFailedBody => _f(base.syncErrFailedBody);

  @override
  String get syncSendTooLong => _f(base.syncSendTooLong);

  @override
  String get syncSendEmpty => _f(base.syncSendEmpty);

  @override
  String get syncSendOffline => _f(base.syncSendOffline);

  @override
  String get syncTitle => _f(base.syncTitle);

  @override
  String get syncNow => _f(base.syncNow);

  @override
  String get syncNowFailed => _f(base.syncNowFailed);

  @override
  String get syncNowDone => _f(base.syncNowDone);

  @override
  String get syncOtherDevices => _f(base.syncOtherDevices);

  @override
  String get syncPairedDevices => _f(base.syncPairedDevices);

  @override
  String get syncClipboard => _f(base.syncClipboard);

  @override
  String get syncClipboardOnNone => _f(base.syncClipboardOnNone);

  @override
  String get syncClipboardOff => _f(base.syncClipboardOff);

  @override
  String get syncHowTitle => _f(base.syncHowTitle);

  @override
  String get syncHowBody => _f(base.syncHowBody);

  @override
  String get syncScanToPair => _f(base.syncScanToPair);

  @override
  String get syncShowMyCode => _f(base.syncShowMyCode);

  @override
  String get syncEmptyTitle => _f(base.syncEmptyTitle);

  @override
  String get syncEmptyBody => _f(base.syncEmptyBody);

  @override
  String get syncEmptyStep1 => _f(base.syncEmptyStep1);

  @override
  String get syncEmptyStep1Body => _f(base.syncEmptyStep1Body);

  @override
  String get syncEmptyStep2Body => _f(base.syncEmptyStep2Body);

  @override
  String get syncEmptyStep3 => _f(base.syncEmptyStep3);

  @override
  String get syncEmptyStep3Body => _f(base.syncEmptyStep3Body);

  @override
  String get syncUndoTitle => _f(base.syncUndoTitle);

  @override
  String get syncUndoConfirm => _f(base.syncUndoConfirm);

  @override
  String get syncUndoDone => _f(base.syncUndoDone);

  @override
  String get syncPausedTitle => _f(base.syncPausedTitle);

  @override
  String get syncPausedBody => _f(base.syncPausedBody);

  @override
  String get syncPausedPush => _f(base.syncPausedPush);

  @override
  String get syncPausedPushConfirm => _f(base.syncPausedPushConfirm);

  @override
  String get syncPausedOnlyHere => _f(base.syncPausedOnlyHere);

  @override
  String get syncPausedOnlyHereBody => _f(base.syncPausedOnlyHereBody);

  @override
  String get syncPausedOnlyHereConfirm => _f(base.syncPausedOnlyHereConfirm);

  @override
  String get syncProblemUnavailable => _f(base.syncProblemUnavailable);

  @override
  String get syncOpenSettings => _f(base.syncOpenSettings);

  @override
  String get syncOpenSettingsFailed => _f(base.syncOpenSettingsFailed);

  @override
  String get syncDeviceTitle => _f(base.syncDeviceTitle);

  @override
  String get syncConnect => _f(base.syncConnect);

  @override
  String get syncRename => _f(base.syncRename);

  @override
  String get syncRenameTitle => _f(base.syncRenameTitle);

  @override
  String get syncRenameNote => _f(base.syncRenameNote);

  @override
  String get syncVaultSwitch => _f(base.syncVaultSwitch);

  @override
  String get syncVaultSwitchBody => _f(base.syncVaultSwitchBody);

  @override
  String get syncClipboardSwitch => _f(base.syncClipboardSwitch);

  @override
  String get syncClipboardSwitchBody => _f(base.syncClipboardSwitchBody);

  @override
  String get syncLastSync => _f(base.syncLastSync);

  @override
  String get syncLastSyncNever => _f(base.syncLastSyncNever);

  @override
  String get syncPairedAt => _f(base.syncPairedAt);

  @override
  String get syncPairedAtBody => _f(base.syncPairedAtBody);

  @override
  String get syncRemoveNote => _f(base.syncRemoveNote);

  @override
  String get syncRemove => _f(base.syncRemove);

  @override
  String get syncRemoveConfirm => _f(base.syncRemoveConfirm);

  @override
  String get syncTroubleLink => _f(base.syncTroubleLink);

  @override
  String get syncScanTitle => _f(base.syncScanTitle);

  @override
  String get syncScanHint => _f(base.syncScanHint);

  @override
  String get syncScanCameraDenied => _f(base.syncScanCameraDenied);

  @override
  String get syncScanCameraError => _f(base.syncScanCameraError);

  @override
  String get syncTorch => _f(base.syncTorch);

  @override
  String get syncPairTitle => _f(base.syncPairTitle);

  @override
  String get syncPairConnecting => _f(base.syncPairConnecting);

  @override
  String get syncPairKeepOpen => _f(base.syncPairKeepOpen);

  @override
  String get syncPairTargetComputer => _f(base.syncPairTargetComputer);

  @override
  String get syncPairTargetPhone => _f(base.syncPairTargetPhone);

  @override
  String get syncPairAfter => _f(base.syncPairAfter);

  @override
  String get syncPairMergeTitle => _f(base.syncPairMergeTitle);

  @override
  String get syncPairMergeBody => _f(base.syncPairMergeBody);

  @override
  String get syncPairMasterTitle => _f(base.syncPairMasterTitle);

  @override
  String get syncPairMasterBody => _f(base.syncPairMasterBody);

  @override
  String get syncPairSecureTitle => _f(base.syncPairSecureTitle);

  @override
  String get syncPairSecureBody => _f(base.syncPairSecureBody);

  @override
  String get syncPairSameCode => _f(base.syncPairSameCode);

  @override
  String get syncPairConfirmFace => _f(base.syncPairConfirmFace);

  @override
  String get syncPairConfirmTouch => _f(base.syncPairConfirmTouch);

  @override
  String get syncPairConfirmBiometric => _f(base.syncPairConfirmBiometric);

  @override
  String get syncPairConfirmPassword => _f(base.syncPairConfirmPassword);

  @override
  String get syncPairNotVerified => _f(base.syncPairNotVerified);

  @override
  String get syncPairCodeTitle => _f(base.syncPairCodeTitle);

  @override
  String get syncPairCodeSame => _f(base.syncPairCodeSame);

  @override
  String get syncPairCodeDifferent => _f(base.syncPairCodeDifferent);

  @override
  String get syncPairWaitingBody => _f(base.syncPairWaitingBody);

  @override
  String get syncMerging => _f(base.syncMerging);

  @override
  String get syncDoneBody => _f(base.syncDoneBody);

  @override
  String get syncPairRescan => _f(base.syncPairRescan);

  @override
  String get syncPairNewCode => _f(base.syncPairNewCode);

  @override
  String get syncShowCodeTitle => _f(base.syncShowCodeTitle);

  @override
  String get syncShowCodeBody => _f(base.syncShowCodeBody);

  @override
  String get syncShowCodeA11y => _f(base.syncShowCodeA11y);

  @override
  String get syncMergeTitle => _f(base.syncMergeTitle);

  @override
  String get syncMergeGainPhone => _f(base.syncMergeGainPhone);

  @override
  String get syncMergeGainComputer => _f(base.syncMergeGainComputer);

  @override
  String get syncMergeGainPeer => _f(base.syncMergeGainPeer);

  @override
  String get syncMergeSame => _f(base.syncMergeSame);

  @override
  String get syncMergeSimilar => _f(base.syncMergeSimilar);

  @override
  String get syncMergeRemoved => _f(base.syncMergeRemoved);

  @override
  String get syncMergeRemovedBody => _f(base.syncMergeRemovedBody);

  @override
  String get syncMergeRemovedPhone => _f(base.syncMergeRemovedPhone);

  @override
  String get syncMergeRemovedComputer => _f(base.syncMergeRemovedComputer);

  @override
  String get syncMergeKeep => _f(base.syncMergeKeep);

  @override
  String get syncMergeDiffPassword => _f(base.syncMergeDiffPassword);

  @override
  String get syncMergeDiffWebsite => _f(base.syncMergeDiffWebsite);

  @override
  String get syncMergeDiffUsername => _f(base.syncMergeDiffUsername);

  @override
  String get syncMergeSnapshot => _f(base.syncMergeSnapshot);

  @override
  String get syncMergeStart => _f(base.syncMergeStart);

  @override
  String get syncMergeLater => _f(base.syncMergeLater);

  @override
  String get syncClipToComputer => _f(base.syncClipToComputer);

  @override
  String get syncClipToPhone => _f(base.syncClipToPhone);

  @override
  String get syncClipToDevices => _f(base.syncClipToDevices);

  @override
  String get syncClipToHint => _f(base.syncClipToHint);

  @override
  String get syncClipToComputerHint => _f(base.syncClipToComputerHint);

  @override
  String get syncClipAllDevices => _f(base.syncClipAllDevices);

  @override
  String get syncClipPick => _f(base.syncClipPick);

  @override
  String get syncClipPasteSend => _f(base.syncClipPasteSend);

  @override
  String get syncClipRecent => _f(base.syncClipRecent);

  @override
  String get syncClipRecentNote => _f(base.syncClipRecentNote);

  @override
  String get syncClipRecentEmpty => _f(base.syncClipRecentEmpty);

  @override
  String get syncClipClear => _f(base.syncClipClear);

  @override
  String get syncClipThisPhone => _f(base.syncClipThisPhone);

  @override
  String get syncClipCopied => _f(base.syncClipCopied);

  @override
  String get syncClipLimit => _f(base.syncClipLimit);

  @override
  String get syncClipSwitch => _f(base.syncClipSwitch);

  @override
  String get syncClipOffTitle => _f(base.syncClipOffTitle);

  @override
  String get syncClipOffBody => _f(base.syncClipOffBody);

  @override
  String get syncClipOffPrivacy => _f(base.syncClipOffPrivacy);

  @override
  String get syncClipChoose => _f(base.syncClipChoose);

  @override
  String get syncClipNoPeer => _f(base.syncClipNoPeer);

  @override
  String get syncSendTitle => _f(base.syncSendTitle);

  @override
  String get syncSendBody => _f(base.syncSendBody);

  @override
  String get syncSendPassword => _f(base.syncSendPassword);

  @override
  String get syncSendCode => _f(base.syncSendCode);

  @override
  String get syncSendUsername => _f(base.syncSendUsername);

  @override
  String get syncSend => _f(base.syncSend);

  @override
  String get syncSendNothing => _f(base.syncSendNothing);

  @override
  String get syncSendNoPeer => _f(base.syncSendNoPeer);

  @override
  String get syncClose => _f(base.syncClose);

  @override
  String get syncTroubleComputer => _f(base.syncTroubleComputer);

  @override
  String get syncTroublePhone => _f(base.syncTroublePhone);

  @override
  String get syncTroubleSteps => _f(base.syncTroubleSteps);

  @override
  String get syncTroubleWifi => _f(base.syncTroubleWifi);

  @override
  String get syncTroubleWifiBody => _f(base.syncTroubleWifiBody);

  @override
  String get syncTroubleOpenComputer => _f(base.syncTroubleOpenComputer);

  @override
  String get syncTroubleOpenComputerBody =>
      _f(base.syncTroubleOpenComputerBody);

  @override
  String get syncTroubleOpenPhone => _f(base.syncTroubleOpenPhone);

  @override
  String get syncTroubleOpenPhoneBody => _f(base.syncTroubleOpenPhoneBody);

  @override
  String get syncTroublePermission => _f(base.syncTroublePermission);

  @override
  String get syncTroublePermissionBody => _f(base.syncTroublePermissionBody);

  @override
  String get syncTroubleRetry => _f(base.syncTroubleRetry);

  @override
  String get syncTroubleManualComputer => _f(base.syncTroubleManualComputer);

  @override
  String get syncTroubleManualPhone => _f(base.syncTroubleManualPhone);

  @override
  String get syncAddressLabel => _f(base.syncAddressLabel);

  @override
  String get syncAddressHint => _f(base.syncAddressHint);

  @override
  String get syncAddressBody => _f(base.syncAddressBody);

  @override
  String get syncAddressInvalid => _f(base.syncAddressInvalid);

  @override
  String get syncAddressFailed => _f(base.syncAddressFailed);

  @override
  String get syncDesktopAdd => _f(base.syncDesktopAdd);

  @override
  String get syncDesktopIntro => _f(base.syncDesktopIntro);

  @override
  String get syncDesktopThisComputer => _f(base.syncDesktopThisComputer);

  @override
  String get syncDesktopPaired => _f(base.syncDesktopPaired);

  @override
  String get syncDesktopNearby => _f(base.syncDesktopNearby);

  @override
  String get syncDesktopNotPaired => _f(base.syncDesktopNotPaired);

  @override
  String get syncDesktopClipHintPhone => _f(base.syncDesktopClipHintPhone);

  @override
  String get syncDesktopClipHintComputer =>
      _f(base.syncDesktopClipHintComputer);

  @override
  String get syncDesktopClipNeedsMain => _f(base.syncDesktopClipNeedsMain);

  @override
  String get syncDesktopSelfNameNote => _f(base.syncDesktopSelfNameNote);

  @override
  String get syncDesktopTroubleComputer => _f(base.syncDesktopTroubleComputer);

  @override
  String get syncDesktopTroublePhone => _f(base.syncDesktopTroublePhone);

  @override
  String get syncDesktopAddPhone => _f(base.syncDesktopAddPhone);

  @override
  String get syncDesktopAddPhoneSub => _f(base.syncDesktopAddPhoneSub);

  @override
  String get syncDesktopStep1 => _f(base.syncDesktopStep1);

  @override
  String get syncDesktopStep2 => _f(base.syncDesktopStep2);

  @override
  String get syncDesktopStep3 => _f(base.syncDesktopStep3);

  @override
  String get syncDesktopCodeExpired => _f(base.syncDesktopCodeExpired);

  @override
  String get syncDesktopNewCode => _f(base.syncDesktopNewCode);

  @override
  String get syncDesktopPairWithSub => _f(base.syncDesktopPairWithSub);

  @override
  String get syncDesktopSameTouch => _f(base.syncDesktopSameTouch);

  @override
  String get syncDesktopSamePassword => _f(base.syncDesktopSamePassword);

  @override
  String get syncDesktopMergeGainSelf => _f(base.syncDesktopMergeGainSelf);

  @override
  String get syncDesktopDoneBody => _f(base.syncDesktopDoneBody);

  @override
  String get syncDesktopRetry => _f(base.syncDesktopRetry);

  @override
  String get syncDesktopClipSub => _f(base.syncDesktopClipSub);

  @override
  String get syncDesktopClipMainHint => _f(base.syncDesktopClipMainHint);

  @override
  String get syncDesktopClipSkip => _f(base.syncDesktopClipSkip);

  @override
  String get syncDesktopClipSkipHint => _f(base.syncDesktopClipSkipHint);

  @override
  String get syncDesktopClipFooter => _f(base.syncDesktopClipFooter);

  @override
  String get syncDesktopClipBlocked => _f(base.syncDesktopClipBlocked);

  @override
  String get syncDesktopClipBlockedBody => _f(base.syncDesktopClipBlockedBody);

  @override
  String get syncDesktopOpenSettings => _f(base.syncDesktopOpenSettings);

  @override
  String get syncDesktopConflictTitle => _f(base.syncDesktopConflictTitle);

  @override
  String get syncDesktopConflictSub => _f(base.syncDesktopConflictSub);

  @override
  String get syncDesktopConflictSubLong => _f(base.syncDesktopConflictSubLong);

  @override
  String get syncDesktopConflictIntro => _f(base.syncDesktopConflictIntro);

  @override
  String get syncDesktopConflictKeep => _f(base.syncDesktopConflictKeep);

  @override
  String get syncDesktopConflictUse => _f(base.syncDesktopConflictUse);

  @override
  String get syncDesktopConflictBoth => _f(base.syncDesktopConflictBoth);

  @override
  String get syncDesktopConflictNotePassword =>
      _f(base.syncDesktopConflictNotePassword);

  @override
  String get syncDesktopConflictEmpty => _f(base.syncDesktopConflictEmpty);

  @override
  String get syncDesktopConflictDone => _f(base.syncDesktopConflictDone);

  @override
  String get syncDesktopConflictDoneBody =>
      _f(base.syncDesktopConflictDoneBody);

  @override
  String get syncDesktopConflictOtherField =>
      _f(base.syncDesktopConflictOtherField);

  @override
  String get shellMenuAbout => _f(base.shellMenuAbout);

  @override
  String get shellMenuSettings => _f(base.shellMenuSettings);

  @override
  String get shellMenuServices => _f(base.shellMenuServices);

  @override
  String get shellMenuHide => _f(base.shellMenuHide);

  @override
  String get shellMenuHideOthers => _f(base.shellMenuHideOthers);

  @override
  String get shellMenuShowAll => _f(base.shellMenuShowAll);

  @override
  String get shellMenuQuit => _f(base.shellMenuQuit);

  @override
  String get shellMenuFile => _f(base.shellMenuFile);

  @override
  String get shellMenuLock => _f(base.shellMenuLock);

  @override
  String get shellMenuCloseWindow => _f(base.shellMenuCloseWindow);

  @override
  String get shellMenuEdit => _f(base.shellMenuEdit);

  @override
  String get shellMenuUndo => _f(base.shellMenuUndo);

  @override
  String get shellMenuRedo => _f(base.shellMenuRedo);

  @override
  String get shellMenuCut => _f(base.shellMenuCut);

  @override
  String get shellMenuCopy => _f(base.shellMenuCopy);

  @override
  String get shellMenuPaste => _f(base.shellMenuPaste);

  @override
  String get shellMenuSelectAll => _f(base.shellMenuSelectAll);

  @override
  String get shellMenuFind => _f(base.shellMenuFind);

  @override
  String get shellMenuView => _f(base.shellMenuView);

  @override
  String get shellMenuFullScreen => _f(base.shellMenuFullScreen);

  @override
  String get shellMenuWindow => _f(base.shellMenuWindow);

  @override
  String get shellMenuMinimize => _f(base.shellMenuMinimize);

  @override
  String get shellMenuZoom => _f(base.shellMenuZoom);

  @override
  String get shellMenuBringAllToFront => _f(base.shellMenuBringAllToFront);

  @override
  String get shellOpenMain => _f(base.shellOpenMain);

  @override
  String get shellOpenItem => _f(base.shellOpenItem);

  @override
  String get shellLocked => _f(base.shellLocked);

  @override
  String get shellUnlockTouchId => _f(base.shellUnlockTouchId);

  @override
  String get shellPasswordOr => _f(base.shellPasswordOr);

  @override
  String get shellSetup => _f(base.shellSetup);

  @override
  String get shellEmpty => _f(base.shellEmpty);

  @override
  String get desktopSyncOk => _f(base.desktopSyncOk);

  @override
  String get desktopSyncBusy => _f(base.desktopSyncBusy);

  @override
  String get desktopSyncAttention => _f(base.desktopSyncAttention);

  @override
  String get desktopSyncOffline => _f(base.desktopSyncOffline);

  @override
  String get desktopSendButton => _f(base.desktopSendButton);

  @override
  String get desktopTotpFromImage => _f(base.desktopTotpFromImage);

  @override
  String get desktopTotpNoCode => _f(base.desktopTotpNoCode);

  @override
  String get desktopClipboardA11y => _f(base.desktopClipboardA11y);

  @override
  String get syncDesktopConflictKeepShort =>
      _f(base.syncDesktopConflictKeepShort);

  @override
  String get syncDesktopConflictIconDiff =>
      _f(base.syncDesktopConflictIconDiff);

  @override
  String get desktopEntryHint => _f(base.desktopEntryHint);

  @override
  String get desktopEntryFromDevice => _f(base.desktopEntryFromDevice);

  @override
  String get desktopEntryNew => _f(base.desktopEntryNew);

  @override
  String get desktopSetupForSync => _f(base.desktopSetupForSync);

  @override
  String get desktopUnlockTouchId => _f(base.desktopUnlockTouchId);

  @override
  String get desktopOrMasterPassword => _f(base.desktopOrMasterPassword);

  @override
  String get desktopLockSyncNote => _f(base.desktopLockSyncNote);

  @override
  String get desktopGenNewItem => _f(base.desktopGenNewItem);

  @override
  String get desktopSectionBackup => _f(base.desktopSectionBackup);

  @override
  String get desktopOnlyHere => _f(base.desktopOnlyHere);

  @override
  String get desktopWindow => _f(base.desktopWindow);

  @override
  String get desktopOpenAtLogin => _f(base.desktopOpenAtLogin);

  @override
  String get desktopOpenAtLoginDetail => _f(base.desktopOpenAtLoginDetail);

  @override
  String get desktopMenuBar => _f(base.desktopMenuBar);

  @override
  String get desktopMenuBarDetail => _f(base.desktopMenuBarDetail);

  @override
  String get desktopHotkey => _f(base.desktopHotkey);

  @override
  String get desktopHotkeyDetail => _f(base.desktopHotkeyDetail);

  @override
  String get desktopHotkeyTaken => _f(base.desktopHotkeyTaken);

  @override
  String get desktopHotkeyNone => _f(base.desktopHotkeyNone);

  @override
  String get desktopHotkeyPress => _f(base.desktopHotkeyPress);

  @override
  String get desktopHotkeyClear => _f(base.desktopHotkeyClear);

  @override
  String get desktopCloseAfterCopy => _f(base.desktopCloseAfterCopy);

  @override
  String get desktopAutoLockDetail => _f(base.desktopAutoLockDetail);

  @override
  String get desktopSleepLock => _f(base.desktopSleepLock);

  @override
  String get desktopSleepLockDetail => _f(base.desktopSleepLockDetail);

  @override
  String get desktopTouchIdUnlock => _f(base.desktopTouchIdUnlock);

  @override
  String get desktopChangePwdDetail => _f(base.desktopChangePwdDetail);

  @override
  String get desktopScreenCaptureDetail => _f(base.desktopScreenCaptureDetail);

  @override
  String get desktopClipClear => _f(base.desktopClipClear);

  @override
  String get desktopClipClearDetail => _f(base.desktopClipClearDetail);

  @override
  String get desktopBackupNote => _f(base.desktopBackupNote);

  @override
  String get desktopBackupChange => _f(base.desktopBackupChange);

  @override
  String get desktopCropHint => _f(base.desktopCropHint);

  @override
  String get syncDesktopScannedSub => _f(base.syncDesktopScannedSub);

  @override
  String get syncDesktopPairAfter => _f(base.syncDesktopPairAfter);

  @override
  String get syncEmptyStep2 => _f(base.syncEmptyStep2);

  @override
  String get syncUndoConfirmBody => _f(base.syncUndoConfirmBody);

  @override
  String get syncPausedPushBody => _f(base.syncPausedPushBody);

  @override
  String get navDevices => _f(base.navDevices);

  @override
  String get shellTotpFromClipboard => _f(base.shellTotpFromClipboard);

  @override
  String get shellClipboardNoImage => _f(base.shellClipboardNoImage);

  @override
  String get desktopTotpHint => _f(base.desktopTotpHint);

  @override
  String get restoreNoVaultBody => _f(base.restoreNoVaultBody);

  @override
  String get syncErrKeyringTitle => _f(base.syncErrKeyringTitle);

  @override
  String get syncErrKeyringBody => _f(base.syncErrKeyringBody);

  @override
  String get syncTroubleFirewall => _f(base.syncTroubleFirewall);

  @override
  String get syncTroubleFirewallBody => _f(base.syncTroubleFirewallBody);

  @override
  String get vaultErrorAlreadyExists => _f(base.vaultErrorAlreadyExists);

  @override
  String get vaultErrorBiometricsChanged =>
      _f(base.vaultErrorBiometricsChanged);

  @override
  String get syncDesktopClipWaylandHint => _f(base.syncDesktopClipWaylandHint);

  @override
  String get settingsImportUntitled => _f(base.settingsImportUntitled);

  @override
  String get settingsBannerBackupDirLost =>
      _f(base.settingsBannerBackupDirLost);

  @override
  String get syncMergeDiffOther => _f(base.syncMergeDiffOther);

  @override
  String get syncConflictChanged => _f(base.syncConflictChanged);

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
  String settingsImportLostPasskeys(int n) =>
      _f(base.settingsImportLostPasskeys(n));

  @override
  String settingsImportLostAttachments(int n) =>
      _f(base.settingsImportLostAttachments(n));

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
  String lockForgotBiometricBody(String item) =>
      _f.withArgs(base.lockForgotBiometricBody(_a(0)), [item]);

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
  String restoreSwitchAccountContent(String email) =>
      _f.withArgs(base.restoreSwitchAccountContent(_a(0)), [email]);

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

  @override
  String syncJoin(String a, String b) =>
      _f.withArgs(base.syncJoin(_a(0), _a(1)), [a, b]);

  @override
  String syncTimeToday(String time) =>
      _f.withArgs(base.syncTimeToday(_a(0)), [time]);

  @override
  String syncTimeYesterday(String time) =>
      _f.withArgs(base.syncTimeYesterday(_a(0)), [time]);

  @override
  String syncHintPeerLocked(String name) =>
      _f.withArgs(base.syncHintPeerLocked(_a(0)), [name]);

  @override
  String syncHintPeerTooOld(String name) =>
      _f.withArgs(base.syncHintPeerTooOld(_a(0)), [name]);

  @override
  String syncHintOffline(String name) =>
      _f.withArgs(base.syncHintOffline(_a(0)), [name]);

  @override
  String syncErrUnreachableTitle(String name) =>
      _f.withArgs(base.syncErrUnreachableTitle(_a(0)), [name]);

  @override
  String syncErrRejectedBody(String name) =>
      _f.withArgs(base.syncErrRejectedBody(_a(0)), [name]);

  @override
  String syncErrNotMergedBody(String name) =>
      _f.withArgs(base.syncErrNotMergedBody(_a(0)), [name]);

  @override
  String syncClipboardOnWith(String names) =>
      _f.withArgs(base.syncClipboardOnWith(_a(0)), [names]);

  @override
  String syncConflictsBanner(int n) => _f(base.syncConflictsBanner(n));

  @override
  String syncLastSyncCounts(int received, int sent) =>
      _f(base.syncLastSyncCounts(received, sent));

  @override
  String syncPairedOn(String date) =>
      _f.withArgs(base.syncPairedOn(_a(0)), [date]);

  @override
  String syncNamePaired(String name, String date) =>
      _f.withArgs(base.syncNamePaired(_a(0), _a(1)), [name, date]);

  @override
  String syncRemoveTitle(String name) =>
      _f.withArgs(base.syncRemoveTitle(_a(0)), [name]);

  @override
  String syncedAt(String time) => _f.withArgs(base.syncedAt(_a(0)), [time]);

  @override
  String syncedAgo(String time) => _f.withArgs(base.syncedAgo(_a(0)), [time]);

  @override
  String syncPairConnectingTo(String name) =>
      _f.withArgs(base.syncPairConnectingTo(_a(0)), [name]);

  @override
  String syncPairReason(String name) =>
      _f.withArgs(base.syncPairReason(_a(0)), [name]);

  @override
  String syncPairCodeBody(String name) =>
      _f.withArgs(base.syncPairCodeBody(_a(0)), [name]);

  @override
  String syncPairWaiting(String name) =>
      _f.withArgs(base.syncPairWaiting(_a(0)), [name]);

  @override
  String syncMergingBody(String name) =>
      _f.withArgs(base.syncMergingBody(_a(0)), [name]);

  @override
  String syncDoneTitle(String name) =>
      _f.withArgs(base.syncDoneTitle(_a(0)), [name]);

  @override
  String syncShowCodeLeft(String time) =>
      _f.withArgs(base.syncShowCodeLeft(_a(0)), [time]);

  @override
  String syncMergeSummary(int local, String name, int remote, int total) =>
      _f.withArgs(base.syncMergeSummary(local, _a(0), remote, total), [name]);

  @override
  String syncMergeSimilarCount(int n) => _f(base.syncMergeSimilarCount(n));

  @override
  String syncMergeRemovedPeer(String name) =>
      _f.withArgs(base.syncMergeRemovedPeer(_a(0)), [name]);

  @override
  String syncSendTo(String name) => _f.withArgs(base.syncSendTo(_a(0)), [name]);

  @override
  String syncSendDone(String name) =>
      _f.withArgs(base.syncSendDone(_a(0)), [name]);

  @override
  String syncTroubleNotFound(String name) =>
      _f.withArgs(base.syncTroubleNotFound(_a(0)), [name]);

  @override
  String syncTroubleStillNot(String name) =>
      _f.withArgs(base.syncTroubleStillNot(_a(0)), [name]);

  @override
  String syncTroubleFound(String name) =>
      _f.withArgs(base.syncTroubleFound(_a(0)), [name]);

  @override
  String syncDesktopItems(int n) => _f(base.syncDesktopItems(n));

  @override
  String syncDesktopClipOn(int n) => _f(base.syncDesktopClipOn(n));

  @override
  String syncDesktopCodeLeft(String time) =>
      _f.withArgs(base.syncDesktopCodeLeft(_a(0)), [time]);

  @override
  String syncDesktopPairWith(String name) =>
      _f.withArgs(base.syncDesktopPairWith(_a(0)), [name]);

  @override
  String syncDesktopPairCheck(String name, String different) =>
      _f.withArgs(base.syncDesktopPairCheck(_a(0), _a(1)), [name, different]);

  @override
  String syncDesktopMergeSummary(
          int local, String name, int remote, int total) =>
      _f.withArgs(
          base.syncDesktopMergeSummary(local, _a(0), remote, total), [name]);

  @override
  String syncDesktopClipNoDevice(String toggle) =>
      _f.withArgs(base.syncDesktopClipNoDevice(_a(0)), [toggle]);

  @override
  String syncDesktopConflictCurrent(String time) =>
      _f.withArgs(base.syncDesktopConflictCurrent(_a(0)), [time]);

  @override
  String syncDesktopConflictNoteOther(String both) =>
      _f.withArgs(base.syncDesktopConflictNoteOther(_a(0)), [both]);

  @override
  String shellHotkeyHint(String keys) =>
      _f.withArgs(base.shellHotkeyHint(_a(0)), [keys]);

  @override
  String shellCopied(String label) =>
      _f.withArgs(base.shellCopied(_a(0)), [label]);

  @override
  String shellMissing(String label) =>
      _f.withArgs(base.shellMissing(_a(0)), [label]);

  @override
  String shellSynced(String name) =>
      _f.withArgs(base.shellSynced(_a(0)), [name]);

  @override
  String desktopClipboardOnlineA11y(String name) =>
      _f.withArgs(base.desktopClipboardOnlineA11y(_a(0)), [name]);

  @override
  String syncUndoUntil(String date) =>
      _f.withArgs(base.syncUndoUntil(_a(0)), [date]);

  @override
  String desktopGenAnother(String key) =>
      _f.withArgs(base.desktopGenAnother(_a(0)), [key]);

  @override
  String desktopBackedUpAt(String time) =>
      _f.withArgs(base.desktopBackedUpAt(_a(0)), [time]);

  @override
  String desktopBackedUpAgo(String time) =>
      _f.withArgs(base.desktopBackedUpAgo(_a(0)), [time]);

  @override
  String syncDesktopScannedBody(String name) =>
      _f.withArgs(base.syncDesktopScannedBody(_a(0)), [name]);

  @override
  String settingsImportSuccessInTrash(int n) =>
      _f(base.settingsImportSuccessInTrash(n));

  @override
  String syncSendOffHere(String name, String toggle) =>
      _f.withArgs(base.syncSendOffHere(_a(0), _a(1)), [name, toggle]);

  @override
  String syncSendOffThere(String name, String toggle) =>
      _f.withArgs(base.syncSendOffThere(_a(0), _a(1)), [name, toggle]);

  @override
  String syncSendPeerLocked(String name) =>
      _f.withArgs(base.syncSendPeerLocked(_a(0)), [name]);

  @override
  String syncSendPartly(String names, String toggle) =>
      _f.withArgs(base.syncSendPartly(_a(0), _a(1)), [names, toggle]);
}
