// 由 tool/gen_pseudo_l10n.py 生成，不要手改。
// ignore_for_file: type=lint
import 'package:flutter/widgets.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';
import 'package:password_vault/l10n/generated/app_localizations_en.dart';

/// 拉长 40%：重复原文里的词，保留空格，能正常折行。
///
/// [pseudoOn] 关着时原样返回，测试在同一个界面上来回切换。
bool pseudoOn = false;

/// 拉长过的文案，用来区分界面文案和用户自己的内容。
final Set<String> pseudoTexts = {};

String _long(String s, String original) {
  if (!pseudoOn) return original;
  final r = _stretch(s);
  if (r.isNotEmpty) pseudoTexts.add(r);
  return r;
}

String _stretch(String s) {
  final words = s.split(' ').where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return s;
  final target = (s.length * 1.4).ceil();
  final b = StringBuffer(s);
  // 单个词也变长：德语这类语言的长词中间不能折行
  if (words.length == 1) return s + 'e' * (target - s.length);
  for (var i = 0; b.length < target; i++) {
    b.write(' ${words[i % words.length]}');
  }
  return b.toString();
}

class PseudoLocalizations extends AppLocalizationsEn {
  final AppLocalizations original;
  PseudoLocalizations(this.original);
  @override
  String get commonSave => _long(super.commonSave, original.commonSave);
  @override
  String get commonCancel => _long(super.commonCancel, original.commonCancel);
  @override
  String get commonConfirm =>
      _long(super.commonConfirm, original.commonConfirm);
  @override
  String get commonDelete => _long(super.commonDelete, original.commonDelete);
  @override
  String get commonDone => _long(super.commonDone, original.commonDone);
  @override
  String get commonCopy => _long(super.commonCopy, original.commonCopy);
  @override
  String get commonEdit => _long(super.commonEdit, original.commonEdit);
  @override
  String get commonNotNow => _long(super.commonNotNow, original.commonNotNow);
  @override
  String get navVault => _long(super.navVault, original.navVault);
  @override
  String get navGenerator => _long(super.navGenerator, original.navGenerator);
  @override
  String get navSettings => _long(super.navSettings, original.navSettings);
  @override
  String get localeSystem => _long(super.localeSystem, original.localeSystem);
  @override
  String get localeChooseDialogTitle =>
      _long(super.localeChooseDialogTitle, original.localeChooseDialogTitle);
  @override
  String get settingsTitle =>
      _long(super.settingsTitle, original.settingsTitle);
  @override
  String get settingsSectionGeneral =>
      _long(super.settingsSectionGeneral, original.settingsSectionGeneral);
  @override
  String get settingsSectionSecurity =>
      _long(super.settingsSectionSecurity, original.settingsSectionSecurity);
  @override
  String get settingsSectionData =>
      _long(super.settingsSectionData, original.settingsSectionData);
  @override
  String get settingsSectionAbout =>
      _long(super.settingsSectionAbout, original.settingsSectionAbout);
  @override
  String get settingsLanguageTitle =>
      _long(super.settingsLanguageTitle, original.settingsLanguageTitle);
  @override
  String get authSetupTitle =>
      _long(super.authSetupTitle, original.authSetupTitle);
  @override
  String get authSetupHelp =>
      _long(super.authSetupHelp, original.authSetupHelp);
  @override
  String get authSetupMasterPasswordLabel => _long(
      super.authSetupMasterPasswordLabel,
      original.authSetupMasterPasswordLabel);
  @override
  String get authSetupConfirmPasswordLabel => _long(
      super.authSetupConfirmPasswordLabel,
      original.authSetupConfirmPasswordLabel);
  @override
  String get authSetupPasswordTooShort => _long(
      super.authSetupPasswordTooShort, original.authSetupPasswordTooShort);
  @override
  String get authSetupPasswordRequired => _long(
      super.authSetupPasswordRequired, original.authSetupPasswordRequired);
  @override
  String get authSetupPasswordMismatch => _long(
      super.authSetupPasswordMismatch, original.authSetupPasswordMismatch);
  @override
  String get authSetupStrengthLabel =>
      _long(super.authSetupStrengthLabel, original.authSetupStrengthLabel);
  @override
  String get authSetupStrengthUnknown =>
      _long(super.authSetupStrengthUnknown, original.authSetupStrengthUnknown);
  @override
  String get authSetupStrengthWeak =>
      _long(super.authSetupStrengthWeak, original.authSetupStrengthWeak);
  @override
  String get authSetupStrengthFair =>
      _long(super.authSetupStrengthFair, original.authSetupStrengthFair);
  @override
  String get authSetupStrengthStrong =>
      _long(super.authSetupStrengthStrong, original.authSetupStrengthStrong);
  @override
  String get authSetupStrengthVeryStrong => _long(
      super.authSetupStrengthVeryStrong, original.authSetupStrengthVeryStrong);
  @override
  String get authSetupBiometricUnlock =>
      _long(super.authSetupBiometricUnlock, original.authSetupBiometricUnlock);
  @override
  String get authSetupBiometricReason =>
      _long(super.authSetupBiometricReason, original.authSetupBiometricReason);
  @override
  String get authSetupBiometricSkipped => _long(
      super.authSetupBiometricSkipped, original.authSetupBiometricSkipped);
  @override
  String get authSetupCreateButton =>
      _long(super.authSetupCreateButton, original.authSetupCreateButton);
  @override
  String get authLockSubtitle =>
      _long(super.authLockSubtitle, original.authLockSubtitle);
  @override
  String get authLockPasswordHint =>
      _long(super.authLockPasswordHint, original.authLockPasswordHint);
  @override
  String get authLockWrongPassword =>
      _long(super.authLockWrongPassword, original.authLockWrongPassword);
  @override
  String get authLockUnlockButton =>
      _long(super.authLockUnlockButton, original.authLockUnlockButton);
  @override
  String get authLockFaceId =>
      _long(super.authLockFaceId, original.authLockFaceId);
  @override
  String get authLockTouchId =>
      _long(super.authLockTouchId, original.authLockTouchId);
  @override
  String get vaultListTitle =>
      _long(super.vaultListTitle, original.vaultListTitle);
  @override
  String get vaultListSortGrouped =>
      _long(super.vaultListSortGrouped, original.vaultListSortGrouped);
  @override
  String get vaultListSortAlphabetical => _long(
      super.vaultListSortAlphabetical, original.vaultListSortAlphabetical);
  @override
  String get vaultListSortRecentlyUsed => _long(
      super.vaultListSortRecentlyUsed, original.vaultListSortRecentlyUsed);
  @override
  String get vaultListSortAddedTime =>
      _long(super.vaultListSortAddedTime, original.vaultListSortAddedTime);
  @override
  String get vaultListSortSheetTitle =>
      _long(super.vaultListSortSheetTitle, original.vaultListSortSheetTitle);
  @override
  String get vaultListSortLabelGrouped => _long(
      super.vaultListSortLabelGrouped, original.vaultListSortLabelGrouped);
  @override
  String get vaultListSortLabelAlphabetical => _long(
      super.vaultListSortLabelAlphabetical,
      original.vaultListSortLabelAlphabetical);
  @override
  String get vaultListSortLabelRecentlyUsed => _long(
      super.vaultListSortLabelRecentlyUsed,
      original.vaultListSortLabelRecentlyUsed);
  @override
  String get vaultListSortLabelNewest =>
      _long(super.vaultListSortLabelNewest, original.vaultListSortLabelNewest);
  @override
  String get vaultListFilterAll =>
      _long(super.vaultListFilterAll, original.vaultListFilterAll);
  @override
  String get vaultListOverflowCategories => _long(
      super.vaultListOverflowCategories, original.vaultListOverflowCategories);
  @override
  String get vaultListOverflowTrash =>
      _long(super.vaultListOverflowTrash, original.vaultListOverflowTrash);
  @override
  String get vaultListSearchHint =>
      _long(super.vaultListSearchHint, original.vaultListSearchHint);
  @override
  String get vaultListSearchEmpty =>
      _long(super.vaultListSearchEmpty, original.vaultListSearchEmpty);
  @override
  String get vaultListSearchNoResult =>
      _long(super.vaultListSearchNoResult, original.vaultListSearchNoResult);
  @override
  String get vaultListSectionFavorites => _long(
      super.vaultListSectionFavorites, original.vaultListSectionFavorites);
  @override
  String get vaultListSectionOther =>
      _long(super.vaultListSectionOther, original.vaultListSectionOther);
  @override
  String get vaultListTrashDialogTitle => _long(
      super.vaultListTrashDialogTitle, original.vaultListTrashDialogTitle);
  @override
  String get vaultListTrashConfirm =>
      _long(super.vaultListTrashConfirm, original.vaultListTrashConfirm);
  @override
  String get vaultListQuickCopyNoData =>
      _long(super.vaultListQuickCopyNoData, original.vaultListQuickCopyNoData);
  @override
  String get vaultListQuickCopyNoFields => _long(
      super.vaultListQuickCopyNoFields, original.vaultListQuickCopyNoFields);
  @override
  String get vaultListQuickCopyCopyUsername => _long(
      super.vaultListQuickCopyCopyUsername,
      original.vaultListQuickCopyCopyUsername);
  @override
  String get vaultListQuickCopyCopyPassword => _long(
      super.vaultListQuickCopyCopyPassword,
      original.vaultListQuickCopyCopyPassword);
  @override
  String get vaultListQuickCopyCopyTotpSecret => _long(
      super.vaultListQuickCopyCopyTotpSecret,
      original.vaultListQuickCopyCopyTotpSecret);
  @override
  String get vaultListQuickCopyCopyCardNumber => _long(
      super.vaultListQuickCopyCopyCardNumber,
      original.vaultListQuickCopyCopyCardNumber);
  @override
  String get vaultListQuickCopyCopyCvv => _long(
      super.vaultListQuickCopyCopyCvv, original.vaultListQuickCopyCopyCvv);
  @override
  String get vaultListQuickCopyLabelUsername => _long(
      super.vaultListQuickCopyLabelUsername,
      original.vaultListQuickCopyLabelUsername);
  @override
  String get vaultListQuickCopyLabelPassword => _long(
      super.vaultListQuickCopyLabelPassword,
      original.vaultListQuickCopyLabelPassword);
  @override
  String get vaultListQuickCopyLabelTotpSecret => _long(
      super.vaultListQuickCopyLabelTotpSecret,
      original.vaultListQuickCopyLabelTotpSecret);
  @override
  String get vaultListQuickCopyLabelCardNumber => _long(
      super.vaultListQuickCopyLabelCardNumber,
      original.vaultListQuickCopyLabelCardNumber);
  @override
  String get vaultListQuickCopyLabelCvv => _long(
      super.vaultListQuickCopyLabelCvv, original.vaultListQuickCopyLabelCvv);
  @override
  String get vaultListEmptyTitle =>
      _long(super.vaultListEmptyTitle, original.vaultListEmptyTitle);
  @override
  String get vaultListEmptySubtitle =>
      _long(super.vaultListEmptySubtitle, original.vaultListEmptySubtitle);
  @override
  String get vaultListDbIntegrityTitle => _long(
      super.vaultListDbIntegrityTitle, original.vaultListDbIntegrityTitle);
  @override
  String get vaultListDbIntegrityContent => _long(
      super.vaultListDbIntegrityContent, original.vaultListDbIntegrityContent);
  @override
  String get vaultListDbIntegrityIgnore => _long(
      super.vaultListDbIntegrityIgnore, original.vaultListDbIntegrityIgnore);
  @override
  String get vaultListDbIntegrityRestore => _long(
      super.vaultListDbIntegrityRestore, original.vaultListDbIntegrityRestore);
  @override
  String get vaultListIosBackupTitle =>
      _long(super.vaultListIosBackupTitle, original.vaultListIosBackupTitle);
  @override
  String get vaultListIosBackupContent => _long(
      super.vaultListIosBackupContent, original.vaultListIosBackupContent);
  @override
  String get vaultListIosBackupLater =>
      _long(super.vaultListIosBackupLater, original.vaultListIosBackupLater);
  @override
  String get vaultListIosBackupIcloud =>
      _long(super.vaultListIosBackupIcloud, original.vaultListIosBackupIcloud);
  @override
  String get vaultListIosBackupChooseDir => _long(
      super.vaultListIosBackupChooseDir, original.vaultListIosBackupChooseDir);
  @override
  String get vaultListIosIcloudUnavailable => _long(
      super.vaultListIosIcloudUnavailable,
      original.vaultListIosIcloudUnavailable);
  @override
  String get vaultListIosIcloudSignIn =>
      _long(super.vaultListIosIcloudSignIn, original.vaultListIosIcloudSignIn);
  @override
  String get vaultListIosIcloudEnabled => _long(
      super.vaultListIosIcloudEnabled, original.vaultListIosIcloudEnabled);
  @override
  String get vaultListIosNoDirSelected => _long(
      super.vaultListIosNoDirSelected, original.vaultListIosNoDirSelected);
  @override
  String get vaultEditNavCancel =>
      _long(super.vaultEditNavCancel, original.vaultEditNavCancel);
  @override
  String get vaultEditNavSave =>
      _long(super.vaultEditNavSave, original.vaultEditNavSave);
  @override
  String get vaultEditNavTitleNew =>
      _long(super.vaultEditNavTitleNew, original.vaultEditNavTitleNew);
  @override
  String get vaultEditNavTitleEdit =>
      _long(super.vaultEditNavTitleEdit, original.vaultEditNavTitleEdit);
  @override
  String get vaultEditDiscardTitle =>
      _long(super.vaultEditDiscardTitle, original.vaultEditDiscardTitle);
  @override
  String get vaultEditDiscardSubtitle =>
      _long(super.vaultEditDiscardSubtitle, original.vaultEditDiscardSubtitle);
  @override
  String get vaultEditDiscardContent =>
      _long(super.vaultEditDiscardContent, original.vaultEditDiscardContent);
  @override
  String get vaultEditDiscardKeepEditing => _long(
      super.vaultEditDiscardKeepEditing, original.vaultEditDiscardKeepEditing);
  @override
  String get vaultEditDiscardConfirm =>
      _long(super.vaultEditDiscardConfirm, original.vaultEditDiscardConfirm);
  @override
  String get vaultEditFieldTitle =>
      _long(super.vaultEditFieldTitle, original.vaultEditFieldTitle);
  @override
  String get vaultEditFieldTitleHint =>
      _long(super.vaultEditFieldTitleHint, original.vaultEditFieldTitleHint);
  @override
  String get vaultEditFieldTitleRequired => _long(
      super.vaultEditFieldTitleRequired, original.vaultEditFieldTitleRequired);
  @override
  String get vaultEditTypeLogin =>
      _long(super.vaultEditTypeLogin, original.vaultEditTypeLogin);
  @override
  String get vaultEditTypeCard =>
      _long(super.vaultEditTypeCard, original.vaultEditTypeCard);
  @override
  String get vaultEditTypeIdentity =>
      _long(super.vaultEditTypeIdentity, original.vaultEditTypeIdentity);
  @override
  String get vaultEditTypeNote =>
      _long(super.vaultEditTypeNote, original.vaultEditTypeNote);
  @override
  String get vaultEditSectionCredentials => _long(
      super.vaultEditSectionCredentials, original.vaultEditSectionCredentials);
  @override
  String get vaultEditSectionNotes =>
      _long(super.vaultEditSectionNotes, original.vaultEditSectionNotes);
  @override
  String get vaultEditSectionCard =>
      _long(super.vaultEditSectionCard, original.vaultEditSectionCard);
  @override
  String get vaultEditSectionIdentity =>
      _long(super.vaultEditSectionIdentity, original.vaultEditSectionIdentity);
  @override
  String get vaultEditSectionAddress =>
      _long(super.vaultEditSectionAddress, original.vaultEditSectionAddress);
  @override
  String get vaultEditSectionNoteContent => _long(
      super.vaultEditSectionNoteContent, original.vaultEditSectionNoteContent);
  @override
  String get vaultEditSectionOrganise =>
      _long(super.vaultEditSectionOrganise, original.vaultEditSectionOrganise);
  @override
  String get vaultEditFieldUsername =>
      _long(super.vaultEditFieldUsername, original.vaultEditFieldUsername);
  @override
  String get vaultEditFieldPassword =>
      _long(super.vaultEditFieldPassword, original.vaultEditFieldPassword);
  @override
  String get vaultEditFieldTotp =>
      _long(super.vaultEditFieldTotp, original.vaultEditFieldTotp);
  @override
  String get vaultEditFieldNote =>
      _long(super.vaultEditFieldNote, original.vaultEditFieldNote);
  @override
  String get vaultEditFieldCardholder =>
      _long(super.vaultEditFieldCardholder, original.vaultEditFieldCardholder);
  @override
  String get vaultEditFieldCardNumber =>
      _long(super.vaultEditFieldCardNumber, original.vaultEditFieldCardNumber);
  @override
  String get vaultEditFieldCardBrand =>
      _long(super.vaultEditFieldCardBrand, original.vaultEditFieldCardBrand);
  @override
  String get vaultEditFieldExpMonth =>
      _long(super.vaultEditFieldExpMonth, original.vaultEditFieldExpMonth);
  @override
  String get vaultEditFieldExpYear =>
      _long(super.vaultEditFieldExpYear, original.vaultEditFieldExpYear);
  @override
  String get vaultEditFieldCvv =>
      _long(super.vaultEditFieldCvv, original.vaultEditFieldCvv);
  @override
  String get vaultEditFieldFirstName =>
      _long(super.vaultEditFieldFirstName, original.vaultEditFieldFirstName);
  @override
  String get vaultEditFieldLastName =>
      _long(super.vaultEditFieldLastName, original.vaultEditFieldLastName);
  @override
  String get vaultEditFieldEmail =>
      _long(super.vaultEditFieldEmail, original.vaultEditFieldEmail);
  @override
  String get vaultEditFieldPhone =>
      _long(super.vaultEditFieldPhone, original.vaultEditFieldPhone);
  @override
  String get vaultEditFieldAddress =>
      _long(super.vaultEditFieldAddress, original.vaultEditFieldAddress);
  @override
  String get vaultEditHintOptional =>
      _long(super.vaultEditHintOptional, original.vaultEditHintOptional);
  @override
  String get vaultEditHintCardholderName => _long(
      super.vaultEditHintCardholderName, original.vaultEditHintCardholderName);
  @override
  String get vaultEditHintCardNumber =>
      _long(super.vaultEditHintCardNumber, original.vaultEditHintCardNumber);
  @override
  String get vaultEditHintCardBrand =>
      _long(super.vaultEditHintCardBrand, original.vaultEditHintCardBrand);
  @override
  String get vaultEditHintExpMonth =>
      _long(super.vaultEditHintExpMonth, original.vaultEditHintExpMonth);
  @override
  String get vaultEditHintExpYear =>
      _long(super.vaultEditHintExpYear, original.vaultEditHintExpYear);
  @override
  String get vaultEditHintCvv =>
      _long(super.vaultEditHintCvv, original.vaultEditHintCvv);
  @override
  String get vaultEditHintSecureNote =>
      _long(super.vaultEditHintSecureNote, original.vaultEditHintSecureNote);
  @override
  String get vaultEditNoteRequired =>
      _long(super.vaultEditNoteRequired, original.vaultEditNoteRequired);
  @override
  String get vaultEditPasswordHintAutoGenerate => _long(
      super.vaultEditPasswordHintAutoGenerate,
      original.vaultEditPasswordHintAutoGenerate);
  @override
  String get vaultEditTotpHint =>
      _long(super.vaultEditTotpHint, original.vaultEditTotpHint);
  @override
  String get vaultEditNotesHint =>
      _long(super.vaultEditNotesHint, original.vaultEditNotesHint);
  @override
  String get vaultEditAddUrl =>
      _long(super.vaultEditAddUrl, original.vaultEditAddUrl);
  @override
  String get vaultEditFieldCategory =>
      _long(super.vaultEditFieldCategory, original.vaultEditFieldCategory);
  @override
  String get vaultEditFieldFavorite =>
      _long(super.vaultEditFieldFavorite, original.vaultEditFieldFavorite);
  @override
  String get vaultEditCategoryNone =>
      _long(super.vaultEditCategoryNone, original.vaultEditCategoryNone);
  @override
  String get vaultEditCategoryPickerTitle => _long(
      super.vaultEditCategoryPickerTitle,
      original.vaultEditCategoryPickerTitle);
  @override
  String get vaultEditCategoryPickerNone => _long(
      super.vaultEditCategoryPickerNone, original.vaultEditCategoryPickerNone);
  @override
  String get vaultDetailNotFound =>
      _long(super.vaultDetailNotFound, original.vaultDetailNotFound);
  @override
  String get vaultDetailSectionCustom =>
      _long(super.vaultDetailSectionCustom, original.vaultDetailSectionCustom);
  @override
  String get vaultDetailSectionHistory => _long(
      super.vaultDetailSectionHistory, original.vaultDetailSectionHistory);
  @override
  String get vaultDetailFieldWebsite =>
      _long(super.vaultDetailFieldWebsite, original.vaultDetailFieldWebsite);
  @override
  String get vaultDetailFieldExpiry =>
      _long(super.vaultDetailFieldExpiry, original.vaultDetailFieldExpiry);
  @override
  String get vaultDetailFieldName =>
      _long(super.vaultDetailFieldName, original.vaultDetailFieldName);
  @override
  String get vaultDetailFieldContent =>
      _long(super.vaultDetailFieldContent, original.vaultDetailFieldContent);
  @override
  String get vaultDetailTotpInvalidKey => _long(
      super.vaultDetailTotpInvalidKey, original.vaultDetailTotpInvalidKey);
  @override
  String get vaultDetailHistoryLastUsed => _long(
      super.vaultDetailHistoryLastUsed, original.vaultDetailHistoryLastUsed);
  @override
  String get vaultDetailHistoryModified => _long(
      super.vaultDetailHistoryModified, original.vaultDetailHistoryModified);
  @override
  String get vaultDetailHistoryCreated => _long(
      super.vaultDetailHistoryCreated, original.vaultDetailHistoryCreated);
  @override
  String get vaultDetailTimeJustNow =>
      _long(super.vaultDetailTimeJustNow, original.vaultDetailTimeJustNow);
  @override
  String get vaultDetailMoreTooltip =>
      _long(super.vaultDetailMoreTooltip, original.vaultDetailMoreTooltip);
  @override
  String get vaultTrashTitle =>
      _long(super.vaultTrashTitle, original.vaultTrashTitle);
  @override
  String get vaultTrashEmpty =>
      _long(super.vaultTrashEmpty, original.vaultTrashEmpty);
  @override
  String get vaultTrashBannerText =>
      _long(super.vaultTrashBannerText, original.vaultTrashBannerText);
  @override
  String get vaultTrashEmptyTitle =>
      _long(super.vaultTrashEmptyTitle, original.vaultTrashEmptyTitle);
  @override
  String get vaultTrashMenuRestore =>
      _long(super.vaultTrashMenuRestore, original.vaultTrashMenuRestore);
  @override
  String get vaultTrashMenuDelete =>
      _long(super.vaultTrashMenuDelete, original.vaultTrashMenuDelete);
  @override
  String get vaultTrashMenuTooltip =>
      _long(super.vaultTrashMenuTooltip, original.vaultTrashMenuTooltip);
  @override
  String get vaultTrashConfirmEmptyTitle => _long(
      super.vaultTrashConfirmEmptyTitle, original.vaultTrashConfirmEmptyTitle);
  @override
  String get vaultTrashConfirmEmptyContent => _long(
      super.vaultTrashConfirmEmptyContent,
      original.vaultTrashConfirmEmptyContent);
  @override
  String get vaultTrashConfirmEmptyAction => _long(
      super.vaultTrashConfirmEmptyAction,
      original.vaultTrashConfirmEmptyAction);
  @override
  String get vaultTrashConfirmDeleteTitle => _long(
      super.vaultTrashConfirmDeleteTitle,
      original.vaultTrashConfirmDeleteTitle);
  @override
  String get vaultHealthTitle =>
      _long(super.vaultHealthTitle, original.vaultHealthTitle);
  @override
  String get vaultHealthScanning =>
      _long(super.vaultHealthScanning, original.vaultHealthScanning);
  @override
  String get vaultHealthHeadlineAllClear => _long(
      super.vaultHealthHeadlineAllClear, original.vaultHealthHeadlineAllClear);
  @override
  String get vaultHealthHeadlineGood =>
      _long(super.vaultHealthHeadlineGood, original.vaultHealthHeadlineGood);
  @override
  String get vaultHealthHeadlineNeedsAttention => _long(
      super.vaultHealthHeadlineNeedsAttention,
      original.vaultHealthHeadlineNeedsAttention);
  @override
  String get vaultHealthScoreOf100 =>
      _long(super.vaultHealthScoreOf100, original.vaultHealthScoreOf100);
  @override
  String get vaultHealthStatWeak =>
      _long(super.vaultHealthStatWeak, original.vaultHealthStatWeak);
  @override
  String get vaultHealthStatReused =>
      _long(super.vaultHealthStatReused, original.vaultHealthStatReused);
  @override
  String get vaultHealthKindWeak =>
      _long(super.vaultHealthKindWeak, original.vaultHealthKindWeak);
  @override
  String get vaultHealthKindReused =>
      _long(super.vaultHealthKindReused, original.vaultHealthKindReused);
  @override
  String get vaultHealthKindUnreadable => _long(
      super.vaultHealthKindUnreadable, original.vaultHealthKindUnreadable);
  @override
  String get vaultHealthAllClearTitle =>
      _long(super.vaultHealthAllClearTitle, original.vaultHealthAllClearTitle);
  @override
  String get vaultHealthAllClearSubtitle => _long(
      super.vaultHealthAllClearSubtitle, original.vaultHealthAllClearSubtitle);
  @override
  String get vaultTotpNavCancel =>
      _long(super.vaultTotpNavCancel, original.vaultTotpNavCancel);
  @override
  String get vaultTotpTitle =>
      _long(super.vaultTotpTitle, original.vaultTotpTitle);
  @override
  String get vaultTotpFrameHint =>
      _long(super.vaultTotpFrameHint, original.vaultTotpFrameHint);
  @override
  String get vaultTotpEnterManually =>
      _long(super.vaultTotpEnterManually, original.vaultTotpEnterManually);
  @override
  String get vaultIconTitle =>
      _long(super.vaultIconTitle, original.vaultIconTitle);
  @override
  String get vaultIconSearchHint =>
      _long(super.vaultIconSearchHint, original.vaultIconSearchHint);
  @override
  String get vaultIconTabBrands =>
      _long(super.vaultIconTabBrands, original.vaultIconTabBrands);
  @override
  String get vaultIconTabUpload =>
      _long(super.vaultIconTabUpload, original.vaultIconTabUpload);
  @override
  String get vaultIconCurrentLabel =>
      _long(super.vaultIconCurrentLabel, original.vaultIconCurrentLabel);
  @override
  String get vaultIconPickFromGallery =>
      _long(super.vaultIconPickFromGallery, original.vaultIconPickFromGallery);
  @override
  String get vaultIconAutoCrop =>
      _long(super.vaultIconAutoCrop, original.vaultIconAutoCrop);
  @override
  String get vaultIconSelectButton =>
      _long(super.vaultIconSelectButton, original.vaultIconSelectButton);
  @override
  String get vaultIconResetToAuto =>
      _long(super.vaultIconResetToAuto, original.vaultIconResetToAuto);
  @override
  String get vaultIconNoMatch =>
      _long(super.vaultIconNoMatch, original.vaultIconNoMatch);
  @override
  String get vaultIconCropTitle =>
      _long(super.vaultIconCropTitle, original.vaultIconCropTitle);
  @override
  String get catTitle => _long(super.catTitle, original.catTitle);
  @override
  String get catEmptyTitle =>
      _long(super.catEmptyTitle, original.catEmptyTitle);
  @override
  String get catEmptyAddFirst =>
      _long(super.catEmptyAddFirst, original.catEmptyAddFirst);
  @override
  String get catDialogTitleNew =>
      _long(super.catDialogTitleNew, original.catDialogTitleNew);
  @override
  String get catDialogTitleEdit =>
      _long(super.catDialogTitleEdit, original.catDialogTitleEdit);
  @override
  String get catFieldNameLabel =>
      _long(super.catFieldNameLabel, original.catFieldNameLabel);
  @override
  String get catFieldNameHint =>
      _long(super.catFieldNameHint, original.catFieldNameHint);
  @override
  String get catSectionIcon =>
      _long(super.catSectionIcon, original.catSectionIcon);
  @override
  String get catSectionColor =>
      _long(super.catSectionColor, original.catSectionColor);
  @override
  String get catDeleteTitle =>
      _long(super.catDeleteTitle, original.catDeleteTitle);
  @override
  String get genTitle => _long(super.genTitle, original.genTitle);
  @override
  String get genCopiedSnack =>
      _long(super.genCopiedSnack, original.genCopiedSnack);
  @override
  String get genGeneratedLabel =>
      _long(super.genGeneratedLabel, original.genGeneratedLabel);
  @override
  String get genStrengthLabel =>
      _long(super.genStrengthLabel, original.genStrengthLabel);
  @override
  String get genModeRandom =>
      _long(super.genModeRandom, original.genModeRandom);
  @override
  String get genModePassphrase =>
      _long(super.genModePassphrase, original.genModePassphrase);
  @override
  String get genModePassword =>
      _long(super.genModePassword, original.genModePassword);
  @override
  String get genModePin => _long(super.genModePin, original.genModePin);
  @override
  String get genLength => _long(super.genLength, original.genLength);
  @override
  String get genWords => _long(super.genWords, original.genWords);
  @override
  String get genUppercase => _long(super.genUppercase, original.genUppercase);
  @override
  String get genLowercase => _long(super.genLowercase, original.genLowercase);
  @override
  String get genDigits => _long(super.genDigits, original.genDigits);
  @override
  String get genSymbols => _long(super.genSymbols, original.genSymbols);
  @override
  String get genSeparatorLabel =>
      _long(super.genSeparatorLabel, original.genSeparatorLabel);
  @override
  String get genSepHyphen => _long(super.genSepHyphen, original.genSepHyphen);
  @override
  String get genSepUnderscore =>
      _long(super.genSepUnderscore, original.genSepUnderscore);
  @override
  String get genSepDot => _long(super.genSepDot, original.genSepDot);
  @override
  String get genSepSpace => _long(super.genSepSpace, original.genSepSpace);
  @override
  String get genClearHistory =>
      _long(super.genClearHistory, original.genClearHistory);
  @override
  String get genUsePassword =>
      _long(super.genUsePassword, original.genUsePassword);
  @override
  String get genUseTooltip =>
      _long(super.genUseTooltip, original.genUseTooltip);
  @override
  String get genSheetTitle =>
      _long(super.genSheetTitle, original.genSheetTitle);
  @override
  String get settingsAutoLockPickerTitle => _long(
      super.settingsAutoLockPickerTitle, original.settingsAutoLockPickerTitle);
  @override
  String get settingsTimeout30s =>
      _long(super.settingsTimeout30s, original.settingsTimeout30s);
  @override
  String get settingsTimeout1m =>
      _long(super.settingsTimeout1m, original.settingsTimeout1m);
  @override
  String get settingsTimeout5m =>
      _long(super.settingsTimeout5m, original.settingsTimeout5m);
  @override
  String get settingsTimeout15m =>
      _long(super.settingsTimeout15m, original.settingsTimeout15m);
  @override
  String get settingsTimeoutNever =>
      _long(super.settingsTimeoutNever, original.settingsTimeoutNever);
  @override
  String get settingsAutoLock =>
      _long(super.settingsAutoLock, original.settingsAutoLock);
  @override
  String get settingsHealthReport =>
      _long(super.settingsHealthReport, original.settingsHealthReport);
  @override
  String get settingsChangeMasterPassword => _long(
      super.settingsChangeMasterPassword,
      original.settingsChangeMasterPassword);
  @override
  String get settingsRebindBiometrics =>
      _long(super.settingsRebindBiometrics, original.settingsRebindBiometrics);
  @override
  String get settingsChangePwdTitle =>
      _long(super.settingsChangePwdTitle, original.settingsChangePwdTitle);
  @override
  String get settingsChangePwdCurrentLabel => _long(
      super.settingsChangePwdCurrentLabel,
      original.settingsChangePwdCurrentLabel);
  @override
  String get settingsChangePwdCurrentRequired => _long(
      super.settingsChangePwdCurrentRequired,
      original.settingsChangePwdCurrentRequired);
  @override
  String get settingsChangePwdNewLabel => _long(
      super.settingsChangePwdNewLabel, original.settingsChangePwdNewLabel);
  @override
  String get settingsChangePwdConfirmLabel => _long(
      super.settingsChangePwdConfirmLabel,
      original.settingsChangePwdConfirmLabel);
  @override
  String get settingsChangePwdInputHint => _long(
      super.settingsChangePwdInputHint, original.settingsChangePwdInputHint);
  @override
  String get settingsChangePwdSuccess =>
      _long(super.settingsChangePwdSuccess, original.settingsChangePwdSuccess);
  @override
  String get settingsBackupFolder =>
      _long(super.settingsBackupFolder, original.settingsBackupFolder);
  @override
  String get settingsBackupNow =>
      _long(super.settingsBackupNow, original.settingsBackupNow);
  @override
  String get settingsResetToDefaultFolder => _long(
      super.settingsResetToDefaultFolder,
      original.settingsResetToDefaultFolder);
  @override
  String get settingsCompleteIosSetup =>
      _long(super.settingsCompleteIosSetup, original.settingsCompleteIosSetup);
  @override
  String get settingsBackupNowUnlockFirst => _long(
      super.settingsBackupNowUnlockFirst,
      original.settingsBackupNowUnlockFirst);
  @override
  String get settingsBackupSuccess =>
      _long(super.settingsBackupSuccess, original.settingsBackupSuccess);
  @override
  String get settingsBackupFailed =>
      _long(super.settingsBackupFailed, original.settingsBackupFailed);
  @override
  String get settingsAutoBackupDirSet =>
      _long(super.settingsAutoBackupDirSet, original.settingsAutoBackupDirSet);
  @override
  String get settingsAutoBackupDirSetGeneric => _long(
      super.settingsAutoBackupDirSetGeneric,
      original.settingsAutoBackupDirSetGeneric);
  @override
  String get settingsPickFolderDialogTitle => _long(
      super.settingsPickFolderDialogTitle,
      original.settingsPickFolderDialogTitle);
  @override
  String get settingsBackupDirCleared =>
      _long(super.settingsBackupDirCleared, original.settingsBackupDirCleared);
  @override
  String get settingsBackupDirClearedGeneric => _long(
      super.settingsBackupDirClearedGeneric,
      original.settingsBackupDirClearedGeneric);
  @override
  String get settingsSandboxWarningTitle => _long(
      super.settingsSandboxWarningTitle, original.settingsSandboxWarningTitle);
  @override
  String get settingsSandboxWarningContent => _long(
      super.settingsSandboxWarningContent,
      original.settingsSandboxWarningContent);
  @override
  String get settingsSandboxWarningUseAnyway => _long(
      super.settingsSandboxWarningUseAnyway,
      original.settingsSandboxWarningUseAnyway);
  @override
  String get settingsIosAutoBackupSetupTitle => _long(
      super.settingsIosAutoBackupSetupTitle,
      original.settingsIosAutoBackupSetupTitle);
  @override
  String get settingsIosAutoBackupSetupContent => _long(
      super.settingsIosAutoBackupSetupContent,
      original.settingsIosAutoBackupSetupContent);
  @override
  String get settingsIosAutoBackupSetupEnableIcloud => _long(
      super.settingsIosAutoBackupSetupEnableIcloud,
      original.settingsIosAutoBackupSetupEnableIcloud);
  @override
  String get settingsIosAutoBackupSetupChooseFolder => _long(
      super.settingsIosAutoBackupSetupChooseFolder,
      original.settingsIosAutoBackupSetupChooseFolder);
  @override
  String get iosBackupWirelessDataNote => _long(
      super.iosBackupWirelessDataNote, original.iosBackupWirelessDataNote);
  @override
  String get settingsBannerIosNotConfigured => _long(
      super.settingsBannerIosNotConfigured,
      original.settingsBannerIosNotConfigured);
  @override
  String get settingsBannerAndroidDefault => _long(
      super.settingsBannerAndroidDefault,
      original.settingsBannerAndroidDefault);
  @override
  String get settingsBannerIosCloudOnly => _long(
      super.settingsBannerIosCloudOnly, original.settingsBannerIosCloudOnly);
  @override
  String get settingsBannerDefault =>
      _long(super.settingsBannerDefault, original.settingsBannerDefault);
  @override
  String get settingsBannerSandboxWarning => _long(
      super.settingsBannerSandboxWarning,
      original.settingsBannerSandboxWarning);
  @override
  String get settingsBackupDirDetailNotConfigured => _long(
      super.settingsBackupDirDetailNotConfigured,
      original.settingsBackupDirDetailNotConfigured);
  @override
  String get settingsBackupDirDetailNoLocalFolder => _long(
      super.settingsBackupDirDetailNoLocalFolder,
      original.settingsBackupDirDetailNoLocalFolder);
  @override
  String get settingsBackupDirDetailDefault => _long(
      super.settingsBackupDirDetailDefault,
      original.settingsBackupDirDetailDefault);
  @override
  String get settingsBackupDirDetailLoading => _long(
      super.settingsBackupDirDetailLoading,
      original.settingsBackupDirDetailLoading);
  @override
  String get settingsICloudUploaded =>
      _long(super.settingsICloudUploaded, original.settingsICloudUploaded);
  @override
  String get settingsICloudUploading =>
      _long(super.settingsICloudUploading, original.settingsICloudUploading);
  @override
  String get settingsICloudQuotaExceeded => _long(
      super.settingsICloudQuotaExceeded, original.settingsICloudQuotaExceeded);
  @override
  String get settingsICloudUploadFailed => _long(
      super.settingsICloudUploadFailed, original.settingsICloudUploadFailed);
  @override
  String get settingsICloudBackupMissing => _long(
      super.settingsICloudBackupMissing, original.settingsICloudBackupMissing);
  @override
  String get settingsICloudBackup =>
      _long(super.settingsICloudBackup, original.settingsICloudBackup);
  @override
  String get settingsICloudUnavailableHint => _long(
      super.settingsICloudUnavailableHint,
      original.settingsICloudUnavailableHint);
  @override
  String get settingsICloudUnavailable => _long(
      super.settingsICloudUnavailable, original.settingsICloudUnavailable);
  @override
  String get settingsICloudEnabled =>
      _long(super.settingsICloudEnabled, original.settingsICloudEnabled);
  @override
  String get settingsICloudDisabledIosWarning => _long(
      super.settingsICloudDisabledIosWarning,
      original.settingsICloudDisabledIosWarning);
  @override
  String get settingsICloudDisabled =>
      _long(super.settingsICloudDisabled, original.settingsICloudDisabled);
  @override
  String get settingsGDriveSignInCanceled => _long(
      super.settingsGDriveSignInCanceled,
      original.settingsGDriveSignInCanceled);
  @override
  String get settingsGDrivePermissionNeeded => _long(
      super.settingsGDrivePermissionNeeded,
      original.settingsGDrivePermissionNeeded);
  @override
  String get settingsGDrivePermissionMissing => _long(
      super.settingsGDrivePermissionMissing,
      original.settingsGDrivePermissionMissing);
  @override
  String get settingsGDriveQuotaExceeded => _long(
      super.settingsGDriveQuotaExceeded, original.settingsGDriveQuotaExceeded);
  @override
  String get settingsGDriveOffline =>
      _long(super.settingsGDriveOffline, original.settingsGDriveOffline);
  @override
  String get settingsGDriveUploadFailed => _long(
      super.settingsGDriveUploadFailed, original.settingsGDriveUploadFailed);
  @override
  String get settingsGDriveDisabledIosWarning => _long(
      super.settingsGDriveDisabledIosWarning,
      original.settingsGDriveDisabledIosWarning);
  @override
  String get settingsGDriveBackup =>
      _long(super.settingsGDriveBackup, original.settingsGDriveBackup);
  @override
  String get settingsGDriveConnected =>
      _long(super.settingsGDriveConnected, original.settingsGDriveConnected);
  @override
  String get settingsGDriveSignInRequired => _long(
      super.settingsGDriveSignInRequired,
      original.settingsGDriveSignInRequired);
  @override
  String get settingsGDriveSignInFailed => _long(
      super.settingsGDriveSignInFailed, original.settingsGDriveSignInFailed);
  @override
  String get settingsGDriveEnabled =>
      _long(super.settingsGDriveEnabled, original.settingsGDriveEnabled);
  @override
  String get settingsGDriveDisabled =>
      _long(super.settingsGDriveDisabled, original.settingsGDriveDisabled);
  @override
  String get settingsExportEncryptedBackup => _long(
      super.settingsExportEncryptedBackup,
      original.settingsExportEncryptedBackup);
  @override
  String get settingsImportBackup =>
      _long(super.settingsImportBackup, original.settingsImportBackup);
  @override
  String get settingsExportBackupHint =>
      _long(super.settingsExportBackupHint, original.settingsExportBackupHint);
  @override
  String get settingsImportBackupHint =>
      _long(super.settingsImportBackupHint, original.settingsImportBackupHint);
  @override
  String get settingsImportBitwarden =>
      _long(super.settingsImportBitwarden, original.settingsImportBitwarden);
  @override
  String get settingsExportCsv =>
      _long(super.settingsExportCsv, original.settingsExportCsv);
  @override
  String get settingsExportCsvTitle =>
      _long(super.settingsExportCsvTitle, original.settingsExportCsvTitle);
  @override
  String get settingsExportCsvContent =>
      _long(super.settingsExportCsvContent, original.settingsExportCsvContent);
  @override
  String get settingsExportCsvConfirm =>
      _long(super.settingsExportCsvConfirm, original.settingsExportCsvConfirm);
  @override
  String get settingsExportSubject =>
      _long(super.settingsExportSubject, original.settingsExportSubject);
  @override
  String get settingsExportJson =>
      _long(super.settingsExportJson, original.settingsExportJson);
  @override
  String get settingsExportJsonSubtitle => _long(
      super.settingsExportJsonSubtitle, original.settingsExportJsonSubtitle);
  @override
  String get settingsExportJsonContent => _long(
      super.settingsExportJsonContent, original.settingsExportJsonContent);
  @override
  String get settingsExportJsonNotIncluded => _long(
      super.settingsExportJsonNotIncluded,
      original.settingsExportJsonNotIncluded);
  @override
  String get settingsExportJsonSubject => _long(
      super.settingsExportJsonSubject, original.settingsExportJsonSubject);
  @override
  String get settingsImportModeTitle =>
      _long(super.settingsImportModeTitle, original.settingsImportModeTitle);
  @override
  String get settingsImportModeContent => _long(
      super.settingsImportModeContent, original.settingsImportModeContent);
  @override
  String get settingsImportModeAppend =>
      _long(super.settingsImportModeAppend, original.settingsImportModeAppend);
  @override
  String get settingsImportModeOverwrite => _long(
      super.settingsImportModeOverwrite, original.settingsImportModeOverwrite);
  @override
  String get settingsImportPasswordTitle => _long(
      super.settingsImportPasswordTitle, original.settingsImportPasswordTitle);
  @override
  String get settingsImportPasswordLabel => _long(
      super.settingsImportPasswordLabel, original.settingsImportPasswordLabel);
  @override
  String get settingsImportOk =>
      _long(super.settingsImportOk, original.settingsImportOk);
  @override
  String get settingsImportReadFileFailed => _long(
      super.settingsImportReadFileFailed,
      original.settingsImportReadFileFailed);
  @override
  String get settingsImportUnlockFirst => _long(
      super.settingsImportUnlockFirst, original.settingsImportUnlockFirst);
  @override
  String get settingsImportProgress =>
      _long(super.settingsImportProgress, original.settingsImportProgress);
  @override
  String get settingsImportAnalyzing =>
      _long(super.settingsImportAnalyzing, original.settingsImportAnalyzing);
  @override
  String get settingsVersionTitle =>
      _long(super.settingsVersionTitle, original.settingsVersionTitle);
  @override
  String get routerItemNotFound =>
      _long(super.routerItemNotFound, original.routerItemNotFound);
  @override
  String get brandCatPopular =>
      _long(super.brandCatPopular, original.brandCatPopular);
  @override
  String get brandCatCnSocial =>
      _long(super.brandCatCnSocial, original.brandCatCnSocial);
  @override
  String get brandCatCnShopping =>
      _long(super.brandCatCnShopping, original.brandCatCnShopping);
  @override
  String get brandCatCnFinance =>
      _long(super.brandCatCnFinance, original.brandCatCnFinance);
  @override
  String get brandCatGlobalTech =>
      _long(super.brandCatGlobalTech, original.brandCatGlobalTech);
  @override
  String get brandCatGlobalSocial =>
      _long(super.brandCatGlobalSocial, original.brandCatGlobalSocial);
  @override
  String get brandCatGlobalFinance =>
      _long(super.brandCatGlobalFinance, original.brandCatGlobalFinance);
  @override
  String get brandCatGlobalShopping =>
      _long(super.brandCatGlobalShopping, original.brandCatGlobalShopping);
  @override
  String get brandCatGlobalMedia =>
      _long(super.brandCatGlobalMedia, original.brandCatGlobalMedia);
  @override
  String get brandCatTravel =>
      _long(super.brandCatTravel, original.brandCatTravel);
  @override
  String get brandCatFood => _long(super.brandCatFood, original.brandCatFood);
  @override
  String get brandCatCloud =>
      _long(super.brandCatCloud, original.brandCatCloud);
  @override
  String get brandCatEmail =>
      _long(super.brandCatEmail, original.brandCatEmail);
  @override
  String get brandCatGaming =>
      _long(super.brandCatGaming, original.brandCatGaming);
  @override
  String get brandCatSecurity =>
      _long(super.brandCatSecurity, original.brandCatSecurity);
  @override
  String get vaultErrorSetupFailed =>
      _long(super.vaultErrorSetupFailed, original.vaultErrorSetupFailed);
  @override
  String get vaultErrorUnlockUnknown =>
      _long(super.vaultErrorUnlockUnknown, original.vaultErrorUnlockUnknown);
  @override
  String get vaultErrorBiometricFailed => _long(
      super.vaultErrorBiometricFailed, original.vaultErrorBiometricFailed);
  @override
  String get vaultEditDraftRestored =>
      _long(super.vaultEditDraftRestored, original.vaultEditDraftRestored);
  @override
  String get vaultErrorBiometricNeedsPassword => _long(
      super.vaultErrorBiometricNeedsPassword,
      original.vaultErrorBiometricNeedsPassword);
  @override
  String get vaultErrorOldPasswordWrong => _long(
      super.vaultErrorOldPasswordWrong, original.vaultErrorOldPasswordWrong);
  @override
  String get vaultErrorSaveNewMasterFailed => _long(
      super.vaultErrorSaveNewMasterFailed,
      original.vaultErrorSaveNewMasterFailed);
  @override
  String get vaultErrorChangeMasterRollbackFailed => _long(
      super.vaultErrorChangeMasterRollbackFailed,
      original.vaultErrorChangeMasterRollbackFailed);
  @override
  String get vaultErrorChangeMasterRolledBack => _long(
      super.vaultErrorChangeMasterRolledBack,
      original.vaultErrorChangeMasterRolledBack);
  @override
  String get vaultErrorBackupCorrupted => _long(
      super.vaultErrorBackupCorrupted, original.vaultErrorBackupCorrupted);
  @override
  String get authLockBiometricReason =>
      _long(super.authLockBiometricReason, original.authLockBiometricReason);
  @override
  String get settingsExportShareSubject => _long(
      super.settingsExportShareSubject, original.settingsExportShareSubject);
  @override
  String get vaultDetailOpenUrlFailed =>
      _long(super.vaultDetailOpenUrlFailed, original.vaultDetailOpenUrlFailed);
  @override
  String get vaultEditLabelUrl =>
      _long(super.vaultEditLabelUrl, original.vaultEditLabelUrl);
  @override
  String get vaultEditLabelTotp =>
      _long(super.vaultEditLabelTotp, original.vaultEditLabelTotp);
  @override
  String get vaultEditLabelCvv =>
      _long(super.vaultEditLabelCvv, original.vaultEditLabelCvv);
  @override
  String get vaultTotpUnsupportedCode =>
      _long(super.vaultTotpUnsupportedCode, original.vaultTotpUnsupportedCode);
  @override
  String get catNameRequired =>
      _long(super.catNameRequired, original.catNameRequired);
  @override
  String get catNameDuplicate =>
      _long(super.catNameDuplicate, original.catNameDuplicate);
  @override
  String get settingsExportCsvNotIncluded => _long(
      super.settingsExportCsvNotIncluded,
      original.settingsExportCsvNotIncluded);
  @override
  String get settingsBackupDirInsideApp => _long(
      super.settingsBackupDirInsideApp, original.settingsBackupDirInsideApp);
  @override
  String get settingsImportBackupInterrupted => _long(
      super.settingsImportBackupInterrupted,
      original.settingsImportBackupInterrupted);
  @override
  String get vaultEditAddCustomField =>
      _long(super.vaultEditAddCustomField, original.vaultEditAddCustomField);
  @override
  String get vaultEditCustomFieldNameHint => _long(
      super.vaultEditCustomFieldNameHint,
      original.vaultEditCustomFieldNameHint);
  @override
  String get vaultEditCustomFieldValueHint => _long(
      super.vaultEditCustomFieldValueHint,
      original.vaultEditCustomFieldValueHint);
  @override
  String get vaultEditExpMonthInvalid =>
      _long(super.vaultEditExpMonthInvalid, original.vaultEditExpMonthInvalid);
  @override
  String get vaultEditExpYearInvalid =>
      _long(super.vaultEditExpYearInvalid, original.vaultEditExpYearInvalid);
  @override
  String get vaultEditKeyboardNext =>
      _long(super.vaultEditKeyboardNext, original.vaultEditKeyboardNext);
  @override
  String get vaultEditKeyboardDone =>
      _long(super.vaultEditKeyboardDone, original.vaultEditKeyboardDone);
  @override
  String get settingsRebindBiometricsDone => _long(
      super.settingsRebindBiometricsDone,
      original.settingsRebindBiometricsDone);
  @override
  String get bioPromptTitle =>
      _long(super.bioPromptTitle, original.bioPromptTitle);
  @override
  String get bioPromptHint =>
      _long(super.bioPromptHint, original.bioPromptHint);
  @override
  String get bioNotRecognized =>
      _long(super.bioNotRecognized, original.bioNotRecognized);
  @override
  String get bioSuccess => _long(super.bioSuccess, original.bioSuccess);
  @override
  String get bioRequiredTitle =>
      _long(super.bioRequiredTitle, original.bioRequiredTitle);
  @override
  String get bioScreenLockRequiredTitle => _long(
      super.bioScreenLockRequiredTitle, original.bioScreenLockRequiredTitle);
  @override
  String get bioScreenLockSetupDescription => _long(
      super.bioScreenLockSetupDescription,
      original.bioScreenLockSetupDescription);
  @override
  String get bioGoToSettings =>
      _long(super.bioGoToSettings, original.bioGoToSettings);
  @override
  String get bioGoToSettingsDescription => _long(
      super.bioGoToSettingsDescription, original.bioGoToSettingsDescription);
  @override
  String get commonErrorGeneric =>
      _long(super.commonErrorGeneric, original.commonErrorGeneric);
  @override
  String get vaultErrorBackupWrongPassword => _long(
      super.vaultErrorBackupWrongPassword,
      original.vaultErrorBackupWrongPassword);
  @override
  String get vaultErrorBackupNewerVersion => _long(
      super.vaultErrorBackupNewerVersion,
      original.vaultErrorBackupNewerVersion);
  @override
  String get lockForgotPasswordLink =>
      _long(super.lockForgotPasswordLink, original.lockForgotPasswordLink);
  @override
  String get lockForgotTitle =>
      _long(super.lockForgotTitle, original.lockForgotTitle);
  @override
  String get lockForgotNoRecoveryTitle => _long(
      super.lockForgotNoRecoveryTitle, original.lockForgotNoRecoveryTitle);
  @override
  String get lockForgotNoRecoveryBody =>
      _long(super.lockForgotNoRecoveryBody, original.lockForgotNoRecoveryBody);
  @override
  String get lockForgotRestoreTitle =>
      _long(super.lockForgotRestoreTitle, original.lockForgotRestoreTitle);
  @override
  String get lockForgotRestoreBody =>
      _long(super.lockForgotRestoreBody, original.lockForgotRestoreBody);
  @override
  String get lockForgotBackupTitle =>
      _long(super.lockForgotBackupTitle, original.lockForgotBackupTitle);
  @override
  String get lockForgotBackupBody =>
      _long(super.lockForgotBackupBody, original.lockForgotBackupBody);
  @override
  String get lockForgotBack =>
      _long(super.lockForgotBack, original.lockForgotBack);
  @override
  String get lockShowPassword =>
      _long(super.lockShowPassword, original.lockShowPassword);
  @override
  String get lockHidePassword =>
      _long(super.lockHidePassword, original.lockHidePassword);
  @override
  String get setupNoRecoveryTitle =>
      _long(super.setupNoRecoveryTitle, original.setupNoRecoveryTitle);
  @override
  String get setupNoRecoveryBody =>
      _long(super.setupNoRecoveryBody, original.setupNoRecoveryBody);
  @override
  String get setupWeakTitle =>
      _long(super.setupWeakTitle, original.setupWeakTitle);
  @override
  String get setupWeakBody =>
      _long(super.setupWeakBody, original.setupWeakBody);
  @override
  String get setupWeakUseAnyway =>
      _long(super.setupWeakUseAnyway, original.setupWeakUseAnyway);
  @override
  String get setupWeakChange =>
      _long(super.setupWeakChange, original.setupWeakChange);
  @override
  String get setupHaveBackup =>
      _long(super.setupHaveBackup, original.setupHaveBackup);
  @override
  String get appErrorTitle =>
      _long(super.appErrorTitle, original.appErrorTitle);
  @override
  String get appErrorBody => _long(super.appErrorBody, original.appErrorBody);
  @override
  String get settingsLastBackupLocal =>
      _long(super.settingsLastBackupLocal, original.settingsLastBackupLocal);
  @override
  String get settingsLastBackupICloud =>
      _long(super.settingsLastBackupICloud, original.settingsLastBackupICloud);
  @override
  String get settingsLastBackupGDrive =>
      _long(super.settingsLastBackupGDrive, original.settingsLastBackupGDrive);
  @override
  String get settingsLastBackupNever =>
      _long(super.settingsLastBackupNever, original.settingsLastBackupNever);
  @override
  String get settingsBackupLocalFailed => _long(
      super.settingsBackupLocalFailed, original.settingsBackupLocalFailed);
  @override
  String get settingsBackupICloudFailed => _long(
      super.settingsBackupICloudFailed, original.settingsBackupICloudFailed);
  @override
  String get settingsBackupGDriveFailed => _long(
      super.settingsBackupGDriveFailed, original.settingsBackupGDriveFailed);
  @override
  String get settingsBackupTargetLocal => _long(
      super.settingsBackupTargetLocal, original.settingsBackupTargetLocal);
  @override
  String get settingsBackupTargetSeparator => _long(
      super.settingsBackupTargetSeparator,
      original.settingsBackupTargetSeparator);
  @override
  String get settingsBackupUpToDate =>
      _long(super.settingsBackupUpToDate, original.settingsBackupUpToDate);
  @override
  String get settingsBackupInProgress =>
      _long(super.settingsBackupInProgress, original.settingsBackupInProgress);
  @override
  String get settingsGDriveSessionExpired => _long(
      super.settingsGDriveSessionExpired,
      original.settingsGDriveSessionExpired);
  @override
  String get settingsGDriveChecking =>
      _long(super.settingsGDriveChecking, original.settingsGDriveChecking);
  @override
  String get restoreBackupTimeUnknown =>
      _long(super.restoreBackupTimeUnknown, original.restoreBackupTimeUnknown);
  @override
  String get restoreWrongPasswordRetry => _long(
      super.restoreWrongPasswordRetry, original.restoreWrongPasswordRetry);
  @override
  String get restoreTitle => _long(super.restoreTitle, original.restoreTitle);
  @override
  String get restoreIntro => _long(super.restoreIntro, original.restoreIntro);
  @override
  String get restoreNoVaultTitle =>
      _long(super.restoreNoVaultTitle, original.restoreNoVaultTitle);
  @override
  String get restoreNoVaultBody =>
      _long(super.restoreNoVaultBody, original.restoreNoVaultBody);
  @override
  String get restoreNoVaultAction =>
      _long(super.restoreNoVaultAction, original.restoreNoVaultAction);
  @override
  String get restoreSectionLocal =>
      _long(super.restoreSectionLocal, original.restoreSectionLocal);
  @override
  String get restoreEmpty => _long(super.restoreEmpty, original.restoreEmpty);
  @override
  String get restoreEmptyReinstallHint => _long(
      super.restoreEmptyReinstallHint, original.restoreEmptyReinstallHint);
  @override
  String get restoreLoadFailed =>
      _long(super.restoreLoadFailed, original.restoreLoadFailed);
  @override
  String get restoreSignInRequired =>
      _long(super.restoreSignInRequired, original.restoreSignInRequired);
  @override
  String get restoreGoogleSignIn =>
      _long(super.restoreGoogleSignIn, original.restoreGoogleSignIn);
  @override
  String get restoreTapToSignIn =>
      _long(super.restoreTapToSignIn, original.restoreTapToSignIn);
  @override
  String get restoreTapToRetry =>
      _long(super.restoreTapToRetry, original.restoreTapToRetry);
  @override
  String get restoreICloudEmptyHint =>
      _long(super.restoreICloudEmptyHint, original.restoreICloudEmptyHint);
  @override
  String get restoreThisVault =>
      _long(super.restoreThisVault, original.restoreThisVault);
  @override
  String get restoreOtherVault =>
      _long(super.restoreOtherVault, original.restoreOtherVault);
  @override
  String get restorePickFile =>
      _long(super.restorePickFile, original.restorePickFile);
  @override
  String get restoreReadFailed =>
      _long(super.restoreReadFailed, original.restoreReadFailed);
  @override
  String get settingsRestoreFromBackup => _long(
      super.settingsRestoreFromBackup, original.settingsRestoreFromBackup);
  @override
  String get settingsTimeoutImmediate =>
      _long(super.settingsTimeoutImmediate, original.settingsTimeoutImmediate);
  @override
  String get settingsBiometricUnlock =>
      _long(super.settingsBiometricUnlock, original.settingsBiometricUnlock);
  @override
  String get settingsBiometricEnabled =>
      _long(super.settingsBiometricEnabled, original.settingsBiometricEnabled);
  @override
  String get settingsBiometricDisabled => _long(
      super.settingsBiometricDisabled, original.settingsBiometricDisabled);
  @override
  String get settingsAllowScreenshots =>
      _long(super.settingsAllowScreenshots, original.settingsAllowScreenshots);
  @override
  String get settingsAllowScreenshotsDetail => _long(
      super.settingsAllowScreenshotsDetail,
      original.settingsAllowScreenshotsDetail);
  @override
  String get settingsAutofill =>
      _long(super.settingsAutofill, original.settingsAutofill);
  @override
  String get settingsAutofillOn =>
      _long(super.settingsAutofillOn, original.settingsAutofillOn);
  @override
  String get settingsAutofillOff =>
      _long(super.settingsAutofillOff, original.settingsAutofillOff);
  @override
  String get settingsAutofillCopyCode =>
      _long(super.settingsAutofillCopyCode, original.settingsAutofillCopyCode);
  @override
  String get settingsAutofillCopyCodeDetail => _long(
      super.settingsAutofillCopyCodeDetail,
      original.settingsAutofillCopyCodeDetail);
  @override
  String get settingsAutofillDialogTitle => _long(
      super.settingsAutofillDialogTitle, original.settingsAutofillDialogTitle);
  @override
  String get settingsAutofillStatusOn =>
      _long(super.settingsAutofillStatusOn, original.settingsAutofillStatusOn);
  @override
  String get settingsAutofillStatusOff => _long(
      super.settingsAutofillStatusOff, original.settingsAutofillStatusOff);
  @override
  String get settingsAutofillRequirements => _long(
      super.settingsAutofillRequirements,
      original.settingsAutofillRequirements);
  @override
  String get settingsAutofillStatusOnIos => _long(
      super.settingsAutofillStatusOnIos, original.settingsAutofillStatusOnIos);
  @override
  String get settingsAutofillStatusOffIos => _long(
      super.settingsAutofillStatusOffIos,
      original.settingsAutofillStatusOffIos);
  @override
  String get settingsAutofillRequirementsIos => _long(
      super.settingsAutofillRequirementsIos,
      original.settingsAutofillRequirementsIos);
  @override
  String get settingsAutofillOpenSettings => _long(
      super.settingsAutofillOpenSettings,
      original.settingsAutofillOpenSettings);
  @override
  String get settingsExportBackupNote =>
      _long(super.settingsExportBackupNote, original.settingsExportBackupNote);
  @override
  String get settingsExportBackupContinue => _long(
      super.settingsExportBackupContinue,
      original.settingsExportBackupContinue);
  @override
  String get settingsChangePwdSuccessOldBackups => _long(
      super.settingsChangePwdSuccessOldBackups,
      original.settingsChangePwdSuccessOldBackups);
  @override
  String get settingsImportCsv =>
      _long(super.settingsImportCsv, original.settingsImportCsv);
  @override
  String get settingsImportCsvSources =>
      _long(super.settingsImportCsvSources, original.settingsImportCsvSources);
  @override
  String get settingsImportCsvUnrecognized => _long(
      super.settingsImportCsvUnrecognized,
      original.settingsImportCsvUnrecognized);
  @override
  String get settingsImportEncryptedFile => _long(
      super.settingsImportEncryptedFile, original.settingsImportEncryptedFile);
  @override
  String get settingsImportFilePasswordBitwarden => _long(
      super.settingsImportFilePasswordBitwarden,
      original.settingsImportFilePasswordBitwarden);
  @override
  String get settingsImportFilePasswordKeePass => _long(
      super.settingsImportFilePasswordKeePass,
      original.settingsImportFilePasswordKeePass);
  @override
  String get settingsImportFilePasswordLabel => _long(
      super.settingsImportFilePasswordLabel,
      original.settingsImportFilePasswordLabel);
  @override
  String get settingsImportFileWrongPassword => _long(
      super.settingsImportFileWrongPassword,
      original.settingsImportFileWrongPassword);
  @override
  String get settingsImportKeePassWrongPassword => _long(
      super.settingsImportKeePassWrongPassword,
      original.settingsImportKeePassWrongPassword);
  @override
  String get settingsImportKeyFile =>
      _long(super.settingsImportKeyFile, original.settingsImportKeyFile);
  @override
  String get settingsImportKeyFileNone => _long(
      super.settingsImportKeyFileNone, original.settingsImportKeyFileNone);
  @override
  String get settingsImportKeyFileChoose => _long(
      super.settingsImportKeyFileChoose, original.settingsImportKeyFileChoose);
  @override
  String get settingsImportKeyFileRemove => _long(
      super.settingsImportKeyFileRemove, original.settingsImportKeyFileRemove);
  @override
  String get settingsBackupDirNotWritable => _long(
      super.settingsBackupDirNotWritable,
      original.settingsBackupDirNotWritable);
  @override
  String get settingsIosStopLocalBackup => _long(
      super.settingsIosStopLocalBackup, original.settingsIosStopLocalBackup);
  @override
  String get settingsIosStopLocalBackupTitle => _long(
      super.settingsIosStopLocalBackupTitle,
      original.settingsIosStopLocalBackupTitle);
  @override
  String get settingsIosStopLocalBackupContent => _long(
      super.settingsIosStopLocalBackupContent,
      original.settingsIosStopLocalBackupContent);
  @override
  String get settingsIosStopLocalBackupNoCloud => _long(
      super.settingsIosStopLocalBackupNoCloud,
      original.settingsIosStopLocalBackupNoCloud);
  @override
  String get settingsIosStopLocalBackupConfirm => _long(
      super.settingsIosStopLocalBackupConfirm,
      original.settingsIosStopLocalBackupConfirm);
  @override
  String get settingsLicenses =>
      _long(super.settingsLicenses, original.settingsLicenses);
  @override
  String get settingsFeedback =>
      _long(super.settingsFeedback, original.settingsFeedback);
  @override
  String get settingsPrivacyPolicy =>
      _long(super.settingsPrivacyPolicy, original.settingsPrivacyPolicy);
  @override
  String get settingsComingSoon =>
      _long(super.settingsComingSoon, original.settingsComingSoon);
  @override
  String get settingsOpenLinkFailed =>
      _long(super.settingsOpenLinkFailed, original.settingsOpenLinkFailed);
  @override
  String get vaultDetailSectionPasswordHistory => _long(
      super.vaultDetailSectionPasswordHistory,
      original.vaultDetailSectionPasswordHistory);
  @override
  String get vaultDetailPasswordHistoryHide => _long(
      super.vaultDetailPasswordHistoryHide,
      original.vaultDetailPasswordHistoryHide);
  @override
  String get vaultListQuickCopyCopyTotpCode => _long(
      super.vaultListQuickCopyCopyTotpCode,
      original.vaultListQuickCopyCopyTotpCode);
  @override
  String get vaultListQuickCopyLabelTotpCode => _long(
      super.vaultListQuickCopyLabelTotpCode,
      original.vaultListQuickCopyLabelTotpCode);
  @override
  String get vaultListEmptyRestoreHint => _long(
      super.vaultListEmptyRestoreHint, original.vaultListEmptyRestoreHint);
  @override
  String get vaultTotpPermissionDeniedTitle => _long(
      super.vaultTotpPermissionDeniedTitle,
      original.vaultTotpPermissionDeniedTitle);
  @override
  String get vaultTotpPermissionDeniedBody => _long(
      super.vaultTotpPermissionDeniedBody,
      original.vaultTotpPermissionDeniedBody);
  @override
  String get vaultTotpCameraErrorTitle => _long(
      super.vaultTotpCameraErrorTitle, original.vaultTotpCameraErrorTitle);
  @override
  String get vaultTotpCameraErrorBody =>
      _long(super.vaultTotpCameraErrorBody, original.vaultTotpCameraErrorBody);
  @override
  String get vaultTotpOpenSettings =>
      _long(super.vaultTotpOpenSettings, original.vaultTotpOpenSettings);
  @override
  String get vaultTotpOpenSettingsFailed => _long(
      super.vaultTotpOpenSettingsFailed, original.vaultTotpOpenSettingsFailed);
  @override
  String get vaultA11yShow =>
      _long(super.vaultA11yShow, original.vaultA11yShow);
  @override
  String get vaultA11yHide =>
      _long(super.vaultA11yHide, original.vaultA11yHide);
  @override
  String get vaultA11yOpenUrl =>
      _long(super.vaultA11yOpenUrl, original.vaultA11yOpenUrl);
  @override
  String get vaultA11yFavorite =>
      _long(super.vaultA11yFavorite, original.vaultA11yFavorite);
  @override
  String get vaultA11yUnfavorite =>
      _long(super.vaultA11yUnfavorite, original.vaultA11yUnfavorite);
  @override
  String get vaultA11ySearch =>
      _long(super.vaultA11ySearch, original.vaultA11ySearch);
  @override
  String get vaultA11yLock =>
      _long(super.vaultA11yLock, original.vaultA11yLock);
  @override
  String get vaultA11yBack =>
      _long(super.vaultA11yBack, original.vaultA11yBack);
  @override
  String get vaultA11yGeneratePassword => _long(
      super.vaultA11yGeneratePassword, original.vaultA11yGeneratePassword);
  @override
  String get vaultA11yNewItem =>
      _long(super.vaultA11yNewItem, original.vaultA11yNewItem);
  @override
  String get vaultA11yScanQr =>
      _long(super.vaultA11yScanQr, original.vaultA11yScanQr);
  @override
  String get vaultA11yRemove =>
      _long(super.vaultA11yRemove, original.vaultA11yRemove);
  @override
  String get catA11yReorder =>
      _long(super.catA11yReorder, original.catA11yReorder);
  @override
  String get vaultListFilterFavorites =>
      _long(super.vaultListFilterFavorites, original.vaultListFilterFavorites);
  @override
  String get vaultListRecentlyUsed =>
      _long(super.vaultListRecentlyUsed, original.vaultListRecentlyUsed);
  @override
  String get vaultA11ySort =>
      _long(super.vaultA11ySort, original.vaultA11ySort);
  @override
  String get vaultA11yRefresh =>
      _long(super.vaultA11yRefresh, original.vaultA11yRefresh);
  @override
  String get vaultDetailTotpCode =>
      _long(super.vaultDetailTotpCode, original.vaultDetailTotpCode);
  @override
  String get settingsSectionVault =>
      _long(super.settingsSectionVault, original.settingsSectionVault);
  @override
  String get settingsSectionBackupSync => _long(
      super.settingsSectionBackupSync, original.settingsSectionBackupSync);
  @override
  String get settingsBackupLocalGroup =>
      _long(super.settingsBackupLocalGroup, original.settingsBackupLocalGroup);
  @override
  String get settingsBackupCloudGroup =>
      _long(super.settingsBackupCloudGroup, original.settingsBackupCloudGroup);
  @override
  String get settingsDataTransfer =>
      _long(super.settingsDataTransfer, original.settingsDataTransfer);
  @override
  String get genA11yHistory =>
      _long(super.genA11yHistory, original.genA11yHistory);
  @override
  String get settingsAppearance =>
      _long(super.settingsAppearance, original.settingsAppearance);
  @override
  String get appearanceTitle =>
      _long(super.appearanceTitle, original.appearanceTitle);
  @override
  String get themeModeSystem =>
      _long(super.themeModeSystem, original.themeModeSystem);
  @override
  String get themeModeLight =>
      _long(super.themeModeLight, original.themeModeLight);
  @override
  String get themeModeDark =>
      _long(super.themeModeDark, original.themeModeDark);
  @override
  String snackCopyFailed(String error) =>
      _long(super.snackCopyFailed(error), original.snackCopyFailed(error));
  @override
  String authLockWrongPasswordCount(int count) => _long(
      super.authLockWrongPasswordCount(count),
      original.authLockWrongPasswordCount(count));
  @override
  String authLockThrottled(String wait) =>
      _long(super.authLockThrottled(wait), original.authLockThrottled(wait));
  @override
  String authLockWaitSeconds(int count) => _long(
      super.authLockWaitSeconds(count), original.authLockWaitSeconds(count));
  @override
  String authLockWaitMinutes(int count) => _long(
      super.authLockWaitMinutes(count), original.authLockWaitMinutes(count));
  @override
  String vaultListItemCount(int count) => _long(
      super.vaultListItemCount(count), original.vaultListItemCount(count));
  @override
  String vaultListSearchError(String error) => _long(
      super.vaultListSearchError(error), original.vaultListSearchError(error));
  @override
  String vaultListErrorLoading(String error) => _long(
      super.vaultListErrorLoading(error),
      original.vaultListErrorLoading(error));
  @override
  String vaultListTrashDialogContent(String title) => _long(
      super.vaultListTrashDialogContent(title),
      original.vaultListTrashDialogContent(title));
  @override
  String vaultListQuickCopyCopied(String label) => _long(
      super.vaultListQuickCopyCopied(label),
      original.vaultListQuickCopyCopied(label));
  @override
  String vaultListQuickCopyLoadError(String error) => _long(
      super.vaultListQuickCopyLoadError(error),
      original.vaultListQuickCopyLoadError(error));
  @override
  String vaultListIosDirEnabled(String dir) => _long(
      super.vaultListIosDirEnabled(dir), original.vaultListIosDirEnabled(dir));
  @override
  String vaultEditSaveFailed(String error) => _long(
      super.vaultEditSaveFailed(error), original.vaultEditSaveFailed(error));
  @override
  String vaultDetailLoadError(String error) => _long(
      super.vaultDetailLoadError(error), original.vaultDetailLoadError(error));
  @override
  String vaultDetailCopiedAutoClear(String label) => _long(
      super.vaultDetailCopiedAutoClear(label),
      original.vaultDetailCopiedAutoClear(label));
  @override
  String vaultTrashDaysLeft(int days) =>
      _long(super.vaultTrashDaysLeft(days), original.vaultTrashDaysLeft(days));
  @override
  String vaultTrashConfirmDeleteContent(String title) => _long(
      super.vaultTrashConfirmDeleteContent(title),
      original.vaultTrashConfirmDeleteContent(title));
  @override
  String vaultTrashRestoredSnack(String title) => _long(
      super.vaultTrashRestoredSnack(title),
      original.vaultTrashRestoredSnack(title));
  @override
  String vaultTrashDeletedSnack(String title) => _long(
      super.vaultTrashDeletedSnack(title),
      original.vaultTrashDeletedSnack(title));
  @override
  String vaultTrashLoadError(String error) => _long(
      super.vaultTrashLoadError(error), original.vaultTrashLoadError(error));
  @override
  String vaultHealthScanError(String error) => _long(
      super.vaultHealthScanError(error), original.vaultHealthScanError(error));
  @override
  String vaultHealthIssuesCount(int count) => _long(
      super.vaultHealthIssuesCount(count),
      original.vaultHealthIssuesCount(count));
  @override
  String vaultHealthNeedsAttentionDetail(int issues, int total) => _long(
      super.vaultHealthNeedsAttentionDetail(issues, total),
      original.vaultHealthNeedsAttentionDetail(issues, total));
  @override
  String vaultIconUploadError(String error) => _long(
      super.vaultIconUploadError(error), original.vaultIconUploadError(error));
  @override
  String catCountLabel(int count) =>
      _long(super.catCountLabel(count), original.catCountLabel(count));
  @override
  String catItemCount(int count) =>
      _long(super.catItemCount(count), original.catItemCount(count));
  @override
  String catDeleteContent(String name) =>
      _long(super.catDeleteContent(name), original.catDeleteContent(name));
  @override
  String genWordCount(int count) =>
      _long(super.genWordCount(count), original.genWordCount(count));
  @override
  String genEntropyHint(int chars, int bits) => _long(
      super.genEntropyHint(chars, bits), original.genEntropyHint(chars, bits));
  @override
  String genHistoryTitle(int count) =>
      _long(super.genHistoryTitle(count), original.genHistoryTitle(count));
  @override
  String settingsExportFailed(String error) => _long(
      super.settingsExportFailed(error), original.settingsExportFailed(error));
  @override
  String settingsImportProgressCount(int current, int total) => _long(
      super.settingsImportProgressCount(current, total),
      original.settingsImportProgressCount(current, total));
  @override
  String settingsImportBitwardenFailed(String error) => _long(
      super.settingsImportBitwardenFailed(error),
      original.settingsImportBitwardenFailed(error));
  @override
  String settingsImportSuccess(
          int added, String replaced, String skipped, String errors) =>
      _long(super.settingsImportSuccess(added, replaced, skipped, errors),
          original.settingsImportSuccess(added, replaced, skipped, errors));
  @override
  String settingsImportSuccessReplaced(int n) => _long(
      super.settingsImportSuccessReplaced(n),
      original.settingsImportSuccessReplaced(n));
  @override
  String settingsImportSuccessSkipped(int n) => _long(
      super.settingsImportSuccessSkipped(n),
      original.settingsImportSuccessSkipped(n));
  @override
  String settingsImportSuccessErrors(int n) => _long(
      super.settingsImportSuccessErrors(n),
      original.settingsImportSuccessErrors(n));
  @override
  String settingsImportBitwardenSuccess(
          int imported, String skipped, String errors) =>
      _long(super.settingsImportBitwardenSuccess(imported, skipped, errors),
          original.settingsImportBitwardenSuccess(imported, skipped, errors));
  @override
  String vaultDetailTimeMinutesAgo(int count) => _long(
      super.vaultDetailTimeMinutesAgo(count),
      original.vaultDetailTimeMinutesAgo(count));
  @override
  String vaultDetailTimeHoursAgo(int count) => _long(
      super.vaultDetailTimeHoursAgo(count),
      original.vaultDetailTimeHoursAgo(count));
  @override
  String routerLoadFailed(String error) =>
      _long(super.routerLoadFailed(error), original.routerLoadFailed(error));
  @override
  String routerPageNotFound(String error) => _long(
      super.routerPageNotFound(error), original.routerPageNotFound(error));
  @override
  String catDeleteFailed(String error) =>
      _long(super.catDeleteFailed(error), original.catDeleteFailed(error));
  @override
  String settingsBannerLastBackupFailed(String targets) => _long(
      super.settingsBannerLastBackupFailed(targets),
      original.settingsBannerLastBackupFailed(targets));
  @override
  String settingsImportInterrupted(int imported, int total) => _long(
      super.settingsImportInterrupted(imported, total),
      original.settingsImportInterrupted(imported, total));
  @override
  String settingsBackupAfterSetup(String setting, String result) => _long(
      super.settingsBackupAfterSetup(setting, result),
      original.settingsBackupAfterSetup(setting, result));
  @override
  String restoreBackupInfo(String time, int count) => _long(
      super.restoreBackupInfo(time, count),
      original.restoreBackupInfo(time, count));
  @override
  String restoreBackupInfoTrash(int n) => _long(
      super.restoreBackupInfoTrash(n), original.restoreBackupInfoTrash(n));
  @override
  String restoreFailedTitlesTitle(int n) => _long(
      super.restoreFailedTitlesTitle(n), original.restoreFailedTitlesTitle(n));
  @override
  String restoreFailedTitlesMore(int n) => _long(
      super.restoreFailedTitlesMore(n), original.restoreFailedTitlesMore(n));
  @override
  String settingsImportUnsupportedFile(String detail) => _long(
      super.settingsImportUnsupportedFile(detail),
      original.settingsImportUnsupportedFile(detail));
  @override
  String vaultDetailPasswordHistoryShow(int count) => _long(
      super.vaultDetailPasswordHistoryShow(count),
      original.vaultDetailPasswordHistoryShow(count));
  @override
  String vaultDetailPasswordHistoryEntry(String date) => _long(
      super.vaultDetailPasswordHistoryEntry(date),
      original.vaultDetailPasswordHistoryEntry(date));
  @override
  String vaultHealthReusedGroup(int count) => _long(
      super.vaultHealthReusedGroup(count),
      original.vaultHealthReusedGroup(count));
  @override
  String vaultListBackupFailingBanner(int count) => _long(
      super.vaultListBackupFailingBanner(count),
      original.vaultListBackupFailingBanner(count));
  @override
  String vaultListSearchCount(int count) => _long(
      super.vaultListSearchCount(count), original.vaultListSearchCount(count));
  @override
  String vaultListHealthWeak(int count) => _long(
      super.vaultListHealthWeak(count), original.vaultListHealthWeak(count));
  @override
  String vaultListHealthReused(int count) => _long(
      super.vaultListHealthReused(count),
      original.vaultListHealthReused(count));
  @override
  String vaultA11yCopyPasswordOf(String title) => _long(
      super.vaultA11yCopyPasswordOf(title),
      original.vaultA11yCopyPasswordOf(title));
}

class PseudoDelegate extends LocalizationsDelegate<AppLocalizations> {
  const PseudoDelegate();
  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.delegate.isSupported(locale);
  @override
  Future<AppLocalizations> load(Locale locale) => AppLocalizations.delegate
      .load(locale)
      .then((l) => PseudoLocalizations(l));
  @override
  bool shouldReload(PseudoDelegate old) => false;
}
