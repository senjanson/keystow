// 由 tool/gen_pseudo_l10n.py 生成，不要手改。
// ignore_for_file: type=lint
import 'package:flutter/widgets.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';
import 'package:password_vault/l10n/generated/app_localizations_en.dart';
import 'package:password_vault/l10n/line_break.dart';

/// 拉长 40%：重复原文里的词，保留空格，能正常折行。
///
/// [pseudoOn] 关着时原样返回，测试在同一个界面上来回切换。
bool pseudoOn = false;

/// 拉长过的文案，用来区分界面文案和用户自己的内容。
final Set<String> pseudoTexts = {};

/// 设了就改用这种真实语言的文案（[pseudoOn] 关着时才生效），检查真实译文排不排得下。
Locale? realLocale;

/// 和 App 一样给韩文、日文加上断行处理
final Map<Locale, AppLocalizations> _realCache = {};

String _real(String original, String Function(AppLocalizations) pick) {
  final locale = realLocale;
  if (locale == null) return original;
  final r = pick(_realCache.putIfAbsent(
      locale, () => wrapLineBreak(lookupAppLocalizations(locale))));
  if (r.isNotEmpty) pseudoTexts.add(r);
  return r;
}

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
  String get commonSave =>
      _real(_long(super.commonSave, original.commonSave), (l) => l.commonSave);
  @override
  String get commonCancel =>
      _real(_long(super.commonCancel, original.commonCancel), (l) => l.commonCancel);
  @override
  String get commonConfirm =>
      _real(_long(super.commonConfirm, original.commonConfirm), (l) => l.commonConfirm);
  @override
  String get commonDelete =>
      _real(_long(super.commonDelete, original.commonDelete), (l) => l.commonDelete);
  @override
  String get commonDone =>
      _real(_long(super.commonDone, original.commonDone), (l) => l.commonDone);
  @override
  String get commonCopy =>
      _real(_long(super.commonCopy, original.commonCopy), (l) => l.commonCopy);
  @override
  String get commonEdit =>
      _real(_long(super.commonEdit, original.commonEdit), (l) => l.commonEdit);
  @override
  String get commonNotNow =>
      _real(_long(super.commonNotNow, original.commonNotNow), (l) => l.commonNotNow);
  @override
  String get navVault =>
      _real(_long(super.navVault, original.navVault), (l) => l.navVault);
  @override
  String get navGenerator =>
      _real(_long(super.navGenerator, original.navGenerator), (l) => l.navGenerator);
  @override
  String get navSettings =>
      _real(_long(super.navSettings, original.navSettings), (l) => l.navSettings);
  @override
  String get localeSystem =>
      _real(_long(super.localeSystem, original.localeSystem), (l) => l.localeSystem);
  @override
  String get localeChooseDialogTitle =>
      _real(_long(super.localeChooseDialogTitle, original.localeChooseDialogTitle), (l) => l.localeChooseDialogTitle);
  @override
  String get settingsTitle =>
      _real(_long(super.settingsTitle, original.settingsTitle), (l) => l.settingsTitle);
  @override
  String get settingsSectionGeneral =>
      _real(_long(super.settingsSectionGeneral, original.settingsSectionGeneral), (l) => l.settingsSectionGeneral);
  @override
  String get settingsSectionSecurity =>
      _real(_long(super.settingsSectionSecurity, original.settingsSectionSecurity), (l) => l.settingsSectionSecurity);
  @override
  String get settingsSectionData =>
      _real(_long(super.settingsSectionData, original.settingsSectionData), (l) => l.settingsSectionData);
  @override
  String get settingsSectionAbout =>
      _real(_long(super.settingsSectionAbout, original.settingsSectionAbout), (l) => l.settingsSectionAbout);
  @override
  String get settingsLanguageTitle =>
      _real(_long(super.settingsLanguageTitle, original.settingsLanguageTitle), (l) => l.settingsLanguageTitle);
  @override
  String get authSetupTitle =>
      _real(_long(super.authSetupTitle, original.authSetupTitle), (l) => l.authSetupTitle);
  @override
  String get authSetupHelp =>
      _real(_long(super.authSetupHelp, original.authSetupHelp), (l) => l.authSetupHelp);
  @override
  String get authSetupMasterPasswordLabel =>
      _real(_long(super.authSetupMasterPasswordLabel, original.authSetupMasterPasswordLabel), (l) => l.authSetupMasterPasswordLabel);
  @override
  String get authSetupConfirmPasswordLabel =>
      _real(_long(super.authSetupConfirmPasswordLabel, original.authSetupConfirmPasswordLabel), (l) => l.authSetupConfirmPasswordLabel);
  @override
  String get authSetupPasswordTooShort =>
      _real(_long(super.authSetupPasswordTooShort, original.authSetupPasswordTooShort), (l) => l.authSetupPasswordTooShort);
  @override
  String get authSetupPasswordRequired =>
      _real(_long(super.authSetupPasswordRequired, original.authSetupPasswordRequired), (l) => l.authSetupPasswordRequired);
  @override
  String get authSetupPasswordMismatch =>
      _real(_long(super.authSetupPasswordMismatch, original.authSetupPasswordMismatch), (l) => l.authSetupPasswordMismatch);
  @override
  String get authSetupStrengthLabel =>
      _real(_long(super.authSetupStrengthLabel, original.authSetupStrengthLabel), (l) => l.authSetupStrengthLabel);
  @override
  String get authSetupStrengthUnknown =>
      _real(_long(super.authSetupStrengthUnknown, original.authSetupStrengthUnknown), (l) => l.authSetupStrengthUnknown);
  @override
  String get authSetupStrengthWeak =>
      _real(_long(super.authSetupStrengthWeak, original.authSetupStrengthWeak), (l) => l.authSetupStrengthWeak);
  @override
  String get authSetupStrengthFair =>
      _real(_long(super.authSetupStrengthFair, original.authSetupStrengthFair), (l) => l.authSetupStrengthFair);
  @override
  String get authSetupStrengthStrong =>
      _real(_long(super.authSetupStrengthStrong, original.authSetupStrengthStrong), (l) => l.authSetupStrengthStrong);
  @override
  String get authSetupStrengthVeryStrong =>
      _real(_long(super.authSetupStrengthVeryStrong, original.authSetupStrengthVeryStrong), (l) => l.authSetupStrengthVeryStrong);
  @override
  String get authSetupBiometricUnlock =>
      _real(_long(super.authSetupBiometricUnlock, original.authSetupBiometricUnlock), (l) => l.authSetupBiometricUnlock);
  @override
  String get authSetupBiometricReason =>
      _real(_long(super.authSetupBiometricReason, original.authSetupBiometricReason), (l) => l.authSetupBiometricReason);
  @override
  String get authSetupBiometricSkipped =>
      _real(_long(super.authSetupBiometricSkipped, original.authSetupBiometricSkipped), (l) => l.authSetupBiometricSkipped);
  @override
  String get authSetupCreateButton =>
      _real(_long(super.authSetupCreateButton, original.authSetupCreateButton), (l) => l.authSetupCreateButton);
  @override
  String get authLockSubtitle =>
      _real(_long(super.authLockSubtitle, original.authLockSubtitle), (l) => l.authLockSubtitle);
  @override
  String get authLockPasswordHint =>
      _real(_long(super.authLockPasswordHint, original.authLockPasswordHint), (l) => l.authLockPasswordHint);
  @override
  String get authLockWrongPassword =>
      _real(_long(super.authLockWrongPassword, original.authLockWrongPassword), (l) => l.authLockWrongPassword);
  @override
  String get authLockUnlockButton =>
      _real(_long(super.authLockUnlockButton, original.authLockUnlockButton), (l) => l.authLockUnlockButton);
  @override
  String get authLockFaceId =>
      _real(_long(super.authLockFaceId, original.authLockFaceId), (l) => l.authLockFaceId);
  @override
  String get authLockTouchId =>
      _real(_long(super.authLockTouchId, original.authLockTouchId), (l) => l.authLockTouchId);
  @override
  String get vaultListTitle =>
      _real(_long(super.vaultListTitle, original.vaultListTitle), (l) => l.vaultListTitle);
  @override
  String get vaultListSortGrouped =>
      _real(_long(super.vaultListSortGrouped, original.vaultListSortGrouped), (l) => l.vaultListSortGrouped);
  @override
  String get vaultListSortAlphabetical =>
      _real(_long(super.vaultListSortAlphabetical, original.vaultListSortAlphabetical), (l) => l.vaultListSortAlphabetical);
  @override
  String get vaultListSortRecentlyUsed =>
      _real(_long(super.vaultListSortRecentlyUsed, original.vaultListSortRecentlyUsed), (l) => l.vaultListSortRecentlyUsed);
  @override
  String get vaultListSortAddedTime =>
      _real(_long(super.vaultListSortAddedTime, original.vaultListSortAddedTime), (l) => l.vaultListSortAddedTime);
  @override
  String get vaultListSortSheetTitle =>
      _real(_long(super.vaultListSortSheetTitle, original.vaultListSortSheetTitle), (l) => l.vaultListSortSheetTitle);
  @override
  String get vaultListSortLabelGrouped =>
      _real(_long(super.vaultListSortLabelGrouped, original.vaultListSortLabelGrouped), (l) => l.vaultListSortLabelGrouped);
  @override
  String get vaultListSortLabelAlphabetical =>
      _real(_long(super.vaultListSortLabelAlphabetical, original.vaultListSortLabelAlphabetical), (l) => l.vaultListSortLabelAlphabetical);
  @override
  String get vaultListSortLabelRecentlyUsed =>
      _real(_long(super.vaultListSortLabelRecentlyUsed, original.vaultListSortLabelRecentlyUsed), (l) => l.vaultListSortLabelRecentlyUsed);
  @override
  String get vaultListSortLabelNewest =>
      _real(_long(super.vaultListSortLabelNewest, original.vaultListSortLabelNewest), (l) => l.vaultListSortLabelNewest);
  @override
  String get vaultListFilterAll =>
      _real(_long(super.vaultListFilterAll, original.vaultListFilterAll), (l) => l.vaultListFilterAll);
  @override
  String get vaultListOverflowCategories =>
      _real(_long(super.vaultListOverflowCategories, original.vaultListOverflowCategories), (l) => l.vaultListOverflowCategories);
  @override
  String get vaultListOverflowTrash =>
      _real(_long(super.vaultListOverflowTrash, original.vaultListOverflowTrash), (l) => l.vaultListOverflowTrash);
  @override
  String get vaultListSearchHint =>
      _real(_long(super.vaultListSearchHint, original.vaultListSearchHint), (l) => l.vaultListSearchHint);
  @override
  String get vaultListSearchEmpty =>
      _real(_long(super.vaultListSearchEmpty, original.vaultListSearchEmpty), (l) => l.vaultListSearchEmpty);
  @override
  String get vaultListSearchNoResult =>
      _real(_long(super.vaultListSearchNoResult, original.vaultListSearchNoResult), (l) => l.vaultListSearchNoResult);
  @override
  String get vaultListSectionFavorites =>
      _real(_long(super.vaultListSectionFavorites, original.vaultListSectionFavorites), (l) => l.vaultListSectionFavorites);
  @override
  String get vaultListSectionOther =>
      _real(_long(super.vaultListSectionOther, original.vaultListSectionOther), (l) => l.vaultListSectionOther);
  @override
  String get vaultListTrashDialogTitle =>
      _real(_long(super.vaultListTrashDialogTitle, original.vaultListTrashDialogTitle), (l) => l.vaultListTrashDialogTitle);
  @override
  String get vaultListTrashConfirm =>
      _real(_long(super.vaultListTrashConfirm, original.vaultListTrashConfirm), (l) => l.vaultListTrashConfirm);
  @override
  String get vaultListQuickCopyNoData =>
      _real(_long(super.vaultListQuickCopyNoData, original.vaultListQuickCopyNoData), (l) => l.vaultListQuickCopyNoData);
  @override
  String get vaultListQuickCopyNoFields =>
      _real(_long(super.vaultListQuickCopyNoFields, original.vaultListQuickCopyNoFields), (l) => l.vaultListQuickCopyNoFields);
  @override
  String get vaultListQuickCopyCopyUsername =>
      _real(_long(super.vaultListQuickCopyCopyUsername, original.vaultListQuickCopyCopyUsername), (l) => l.vaultListQuickCopyCopyUsername);
  @override
  String get vaultListQuickCopyCopyPassword =>
      _real(_long(super.vaultListQuickCopyCopyPassword, original.vaultListQuickCopyCopyPassword), (l) => l.vaultListQuickCopyCopyPassword);
  @override
  String get vaultListQuickCopyCopyTotpSecret =>
      _real(_long(super.vaultListQuickCopyCopyTotpSecret, original.vaultListQuickCopyCopyTotpSecret), (l) => l.vaultListQuickCopyCopyTotpSecret);
  @override
  String get vaultListQuickCopyCopyCardNumber =>
      _real(_long(super.vaultListQuickCopyCopyCardNumber, original.vaultListQuickCopyCopyCardNumber), (l) => l.vaultListQuickCopyCopyCardNumber);
  @override
  String get vaultListQuickCopyCopyCvv =>
      _real(_long(super.vaultListQuickCopyCopyCvv, original.vaultListQuickCopyCopyCvv), (l) => l.vaultListQuickCopyCopyCvv);
  @override
  String get vaultListQuickCopyLabelUsername =>
      _real(_long(super.vaultListQuickCopyLabelUsername, original.vaultListQuickCopyLabelUsername), (l) => l.vaultListQuickCopyLabelUsername);
  @override
  String get vaultListQuickCopyLabelPassword =>
      _real(_long(super.vaultListQuickCopyLabelPassword, original.vaultListQuickCopyLabelPassword), (l) => l.vaultListQuickCopyLabelPassword);
  @override
  String get vaultListQuickCopyLabelTotpSecret =>
      _real(_long(super.vaultListQuickCopyLabelTotpSecret, original.vaultListQuickCopyLabelTotpSecret), (l) => l.vaultListQuickCopyLabelTotpSecret);
  @override
  String get vaultListQuickCopyLabelCardNumber =>
      _real(_long(super.vaultListQuickCopyLabelCardNumber, original.vaultListQuickCopyLabelCardNumber), (l) => l.vaultListQuickCopyLabelCardNumber);
  @override
  String get vaultListQuickCopyLabelCvv =>
      _real(_long(super.vaultListQuickCopyLabelCvv, original.vaultListQuickCopyLabelCvv), (l) => l.vaultListQuickCopyLabelCvv);
  @override
  String get vaultListEmptyTitle =>
      _real(_long(super.vaultListEmptyTitle, original.vaultListEmptyTitle), (l) => l.vaultListEmptyTitle);
  @override
  String get vaultListEmptySubtitle =>
      _real(_long(super.vaultListEmptySubtitle, original.vaultListEmptySubtitle), (l) => l.vaultListEmptySubtitle);
  @override
  String get vaultListDbIntegrityTitle =>
      _real(_long(super.vaultListDbIntegrityTitle, original.vaultListDbIntegrityTitle), (l) => l.vaultListDbIntegrityTitle);
  @override
  String get vaultListDbIntegrityContent =>
      _real(_long(super.vaultListDbIntegrityContent, original.vaultListDbIntegrityContent), (l) => l.vaultListDbIntegrityContent);
  @override
  String get vaultListDbIntegrityIgnore =>
      _real(_long(super.vaultListDbIntegrityIgnore, original.vaultListDbIntegrityIgnore), (l) => l.vaultListDbIntegrityIgnore);
  @override
  String get vaultListDbIntegrityRestore =>
      _real(_long(super.vaultListDbIntegrityRestore, original.vaultListDbIntegrityRestore), (l) => l.vaultListDbIntegrityRestore);
  @override
  String get vaultListIosBackupTitle =>
      _real(_long(super.vaultListIosBackupTitle, original.vaultListIosBackupTitle), (l) => l.vaultListIosBackupTitle);
  @override
  String get vaultListIosBackupContent =>
      _real(_long(super.vaultListIosBackupContent, original.vaultListIosBackupContent), (l) => l.vaultListIosBackupContent);
  @override
  String get vaultListIosBackupLater =>
      _real(_long(super.vaultListIosBackupLater, original.vaultListIosBackupLater), (l) => l.vaultListIosBackupLater);
  @override
  String get vaultListIosBackupIcloud =>
      _real(_long(super.vaultListIosBackupIcloud, original.vaultListIosBackupIcloud), (l) => l.vaultListIosBackupIcloud);
  @override
  String get vaultListIosBackupChooseDir =>
      _real(_long(super.vaultListIosBackupChooseDir, original.vaultListIosBackupChooseDir), (l) => l.vaultListIosBackupChooseDir);
  @override
  String get vaultListIosIcloudUnavailable =>
      _real(_long(super.vaultListIosIcloudUnavailable, original.vaultListIosIcloudUnavailable), (l) => l.vaultListIosIcloudUnavailable);
  @override
  String get vaultListIosIcloudSignIn =>
      _real(_long(super.vaultListIosIcloudSignIn, original.vaultListIosIcloudSignIn), (l) => l.vaultListIosIcloudSignIn);
  @override
  String get vaultListIosIcloudEnabled =>
      _real(_long(super.vaultListIosIcloudEnabled, original.vaultListIosIcloudEnabled), (l) => l.vaultListIosIcloudEnabled);
  @override
  String get vaultListIosNoDirSelected =>
      _real(_long(super.vaultListIosNoDirSelected, original.vaultListIosNoDirSelected), (l) => l.vaultListIosNoDirSelected);
  @override
  String get vaultEditNavCancel =>
      _real(_long(super.vaultEditNavCancel, original.vaultEditNavCancel), (l) => l.vaultEditNavCancel);
  @override
  String get vaultEditNavSave =>
      _real(_long(super.vaultEditNavSave, original.vaultEditNavSave), (l) => l.vaultEditNavSave);
  @override
  String get vaultEditNavTitleNew =>
      _real(_long(super.vaultEditNavTitleNew, original.vaultEditNavTitleNew), (l) => l.vaultEditNavTitleNew);
  @override
  String get vaultEditNavTitleEdit =>
      _real(_long(super.vaultEditNavTitleEdit, original.vaultEditNavTitleEdit), (l) => l.vaultEditNavTitleEdit);
  @override
  String get vaultEditDiscardTitle =>
      _real(_long(super.vaultEditDiscardTitle, original.vaultEditDiscardTitle), (l) => l.vaultEditDiscardTitle);
  @override
  String get vaultEditDiscardContent =>
      _real(_long(super.vaultEditDiscardContent, original.vaultEditDiscardContent), (l) => l.vaultEditDiscardContent);
  @override
  String get vaultEditDiscardKeepEditing =>
      _real(_long(super.vaultEditDiscardKeepEditing, original.vaultEditDiscardKeepEditing), (l) => l.vaultEditDiscardKeepEditing);
  @override
  String get vaultEditDiscardConfirm =>
      _real(_long(super.vaultEditDiscardConfirm, original.vaultEditDiscardConfirm), (l) => l.vaultEditDiscardConfirm);
  @override
  String get vaultDraftLossTitle =>
      _real(_long(super.vaultDraftLossTitle, original.vaultDraftLossTitle), (l) => l.vaultDraftLossTitle);
  @override
  String get vaultDraftLossContent =>
      _real(_long(super.vaultDraftLossContent, original.vaultDraftLossContent), (l) => l.vaultDraftLossContent);
  @override
  String get vaultDraftLossStay =>
      _real(_long(super.vaultDraftLossStay, original.vaultDraftLossStay), (l) => l.vaultDraftLossStay);
  @override
  String get vaultDraftLossQuit =>
      _real(_long(super.vaultDraftLossQuit, original.vaultDraftLossQuit), (l) => l.vaultDraftLossQuit);
  @override
  String get vaultEditLeftoverTitle =>
      _real(_long(super.vaultEditLeftoverTitle, original.vaultEditLeftoverTitle), (l) => l.vaultEditLeftoverTitle);
  @override
  String get vaultEditLeftoverBody =>
      _real(_long(super.vaultEditLeftoverBody, original.vaultEditLeftoverBody), (l) => l.vaultEditLeftoverBody);
  @override
  String get vaultEditLeftoverSave =>
      _real(_long(super.vaultEditLeftoverSave, original.vaultEditLeftoverSave), (l) => l.vaultEditLeftoverSave);
  @override
  String get vaultEditFieldTitle =>
      _real(_long(super.vaultEditFieldTitle, original.vaultEditFieldTitle), (l) => l.vaultEditFieldTitle);
  @override
  String get vaultEditFieldTitleHint =>
      _real(_long(super.vaultEditFieldTitleHint, original.vaultEditFieldTitleHint), (l) => l.vaultEditFieldTitleHint);
  @override
  String get vaultEditFieldTitleRequired =>
      _real(_long(super.vaultEditFieldTitleRequired, original.vaultEditFieldTitleRequired), (l) => l.vaultEditFieldTitleRequired);
  @override
  String get vaultEditTypeLogin =>
      _real(_long(super.vaultEditTypeLogin, original.vaultEditTypeLogin), (l) => l.vaultEditTypeLogin);
  @override
  String get vaultEditTypeCard =>
      _real(_long(super.vaultEditTypeCard, original.vaultEditTypeCard), (l) => l.vaultEditTypeCard);
  @override
  String get vaultEditTypeIdentity =>
      _real(_long(super.vaultEditTypeIdentity, original.vaultEditTypeIdentity), (l) => l.vaultEditTypeIdentity);
  @override
  String get vaultEditTypeNote =>
      _real(_long(super.vaultEditTypeNote, original.vaultEditTypeNote), (l) => l.vaultEditTypeNote);
  @override
  String get vaultEditSectionCredentials =>
      _real(_long(super.vaultEditSectionCredentials, original.vaultEditSectionCredentials), (l) => l.vaultEditSectionCredentials);
  @override
  String get vaultEditSectionNotes =>
      _real(_long(super.vaultEditSectionNotes, original.vaultEditSectionNotes), (l) => l.vaultEditSectionNotes);
  @override
  String get vaultEditSectionCard =>
      _real(_long(super.vaultEditSectionCard, original.vaultEditSectionCard), (l) => l.vaultEditSectionCard);
  @override
  String get vaultEditSectionIdentity =>
      _real(_long(super.vaultEditSectionIdentity, original.vaultEditSectionIdentity), (l) => l.vaultEditSectionIdentity);
  @override
  String get vaultEditSectionAddress =>
      _real(_long(super.vaultEditSectionAddress, original.vaultEditSectionAddress), (l) => l.vaultEditSectionAddress);
  @override
  String get vaultEditSectionNoteContent =>
      _real(_long(super.vaultEditSectionNoteContent, original.vaultEditSectionNoteContent), (l) => l.vaultEditSectionNoteContent);
  @override
  String get vaultEditSectionOrganise =>
      _real(_long(super.vaultEditSectionOrganise, original.vaultEditSectionOrganise), (l) => l.vaultEditSectionOrganise);
  @override
  String get vaultEditFieldUsername =>
      _real(_long(super.vaultEditFieldUsername, original.vaultEditFieldUsername), (l) => l.vaultEditFieldUsername);
  @override
  String get vaultEditFieldPassword =>
      _real(_long(super.vaultEditFieldPassword, original.vaultEditFieldPassword), (l) => l.vaultEditFieldPassword);
  @override
  String get vaultEditFieldTotp =>
      _real(_long(super.vaultEditFieldTotp, original.vaultEditFieldTotp), (l) => l.vaultEditFieldTotp);
  @override
  String get vaultEditFieldNote =>
      _real(_long(super.vaultEditFieldNote, original.vaultEditFieldNote), (l) => l.vaultEditFieldNote);
  @override
  String get vaultEditFieldCardholder =>
      _real(_long(super.vaultEditFieldCardholder, original.vaultEditFieldCardholder), (l) => l.vaultEditFieldCardholder);
  @override
  String get vaultEditFieldCardNumber =>
      _real(_long(super.vaultEditFieldCardNumber, original.vaultEditFieldCardNumber), (l) => l.vaultEditFieldCardNumber);
  @override
  String get vaultEditFieldCardBrand =>
      _real(_long(super.vaultEditFieldCardBrand, original.vaultEditFieldCardBrand), (l) => l.vaultEditFieldCardBrand);
  @override
  String get vaultEditFieldExpMonth =>
      _real(_long(super.vaultEditFieldExpMonth, original.vaultEditFieldExpMonth), (l) => l.vaultEditFieldExpMonth);
  @override
  String get vaultEditFieldExpYear =>
      _real(_long(super.vaultEditFieldExpYear, original.vaultEditFieldExpYear), (l) => l.vaultEditFieldExpYear);
  @override
  String get vaultEditFieldCvv =>
      _real(_long(super.vaultEditFieldCvv, original.vaultEditFieldCvv), (l) => l.vaultEditFieldCvv);
  @override
  String get vaultEditFieldFirstName =>
      _real(_long(super.vaultEditFieldFirstName, original.vaultEditFieldFirstName), (l) => l.vaultEditFieldFirstName);
  @override
  String get vaultEditFieldLastName =>
      _real(_long(super.vaultEditFieldLastName, original.vaultEditFieldLastName), (l) => l.vaultEditFieldLastName);
  @override
  String get vaultEditFieldEmail =>
      _real(_long(super.vaultEditFieldEmail, original.vaultEditFieldEmail), (l) => l.vaultEditFieldEmail);
  @override
  String get vaultEditFieldPhone =>
      _real(_long(super.vaultEditFieldPhone, original.vaultEditFieldPhone), (l) => l.vaultEditFieldPhone);
  @override
  String get vaultEditFieldAddress =>
      _real(_long(super.vaultEditFieldAddress, original.vaultEditFieldAddress), (l) => l.vaultEditFieldAddress);
  @override
  String get vaultEditHintOptional =>
      _real(_long(super.vaultEditHintOptional, original.vaultEditHintOptional), (l) => l.vaultEditHintOptional);
  @override
  String get vaultEditHintCardholderName =>
      _real(_long(super.vaultEditHintCardholderName, original.vaultEditHintCardholderName), (l) => l.vaultEditHintCardholderName);
  @override
  String get vaultEditHintCardNumber =>
      _real(_long(super.vaultEditHintCardNumber, original.vaultEditHintCardNumber), (l) => l.vaultEditHintCardNumber);
  @override
  String get vaultEditHintCardBrand =>
      _real(_long(super.vaultEditHintCardBrand, original.vaultEditHintCardBrand), (l) => l.vaultEditHintCardBrand);
  @override
  String get vaultEditHintExpMonth =>
      _real(_long(super.vaultEditHintExpMonth, original.vaultEditHintExpMonth), (l) => l.vaultEditHintExpMonth);
  @override
  String get vaultEditHintExpYear =>
      _real(_long(super.vaultEditHintExpYear, original.vaultEditHintExpYear), (l) => l.vaultEditHintExpYear);
  @override
  String get vaultEditHintCvv =>
      _real(_long(super.vaultEditHintCvv, original.vaultEditHintCvv), (l) => l.vaultEditHintCvv);
  @override
  String get vaultEditHintSecureNote =>
      _real(_long(super.vaultEditHintSecureNote, original.vaultEditHintSecureNote), (l) => l.vaultEditHintSecureNote);
  @override
  String get vaultEditNoteRequired =>
      _real(_long(super.vaultEditNoteRequired, original.vaultEditNoteRequired), (l) => l.vaultEditNoteRequired);
  @override
  String get vaultEditPasswordHintAutoGenerate =>
      _real(_long(super.vaultEditPasswordHintAutoGenerate, original.vaultEditPasswordHintAutoGenerate), (l) => l.vaultEditPasswordHintAutoGenerate);
  @override
  String get vaultEditTotpHint =>
      _real(_long(super.vaultEditTotpHint, original.vaultEditTotpHint), (l) => l.vaultEditTotpHint);
  @override
  String get vaultEditNotesHint =>
      _real(_long(super.vaultEditNotesHint, original.vaultEditNotesHint), (l) => l.vaultEditNotesHint);
  @override
  String get vaultEditAddUrl =>
      _real(_long(super.vaultEditAddUrl, original.vaultEditAddUrl), (l) => l.vaultEditAddUrl);
  @override
  String get vaultEditFieldCategory =>
      _real(_long(super.vaultEditFieldCategory, original.vaultEditFieldCategory), (l) => l.vaultEditFieldCategory);
  @override
  String get vaultEditFieldFavorite =>
      _real(_long(super.vaultEditFieldFavorite, original.vaultEditFieldFavorite), (l) => l.vaultEditFieldFavorite);
  @override
  String get vaultEditCategoryNone =>
      _real(_long(super.vaultEditCategoryNone, original.vaultEditCategoryNone), (l) => l.vaultEditCategoryNone);
  @override
  String get vaultEditCategoryPickerTitle =>
      _real(_long(super.vaultEditCategoryPickerTitle, original.vaultEditCategoryPickerTitle), (l) => l.vaultEditCategoryPickerTitle);
  @override
  String get vaultEditCategoryPickerNone =>
      _real(_long(super.vaultEditCategoryPickerNone, original.vaultEditCategoryPickerNone), (l) => l.vaultEditCategoryPickerNone);
  @override
  String get vaultDetailNotFound =>
      _real(_long(super.vaultDetailNotFound, original.vaultDetailNotFound), (l) => l.vaultDetailNotFound);
  @override
  String get vaultDetailSectionCustom =>
      _real(_long(super.vaultDetailSectionCustom, original.vaultDetailSectionCustom), (l) => l.vaultDetailSectionCustom);
  @override
  String get vaultDetailSectionHistory =>
      _real(_long(super.vaultDetailSectionHistory, original.vaultDetailSectionHistory), (l) => l.vaultDetailSectionHistory);
  @override
  String get vaultDetailFieldWebsite =>
      _real(_long(super.vaultDetailFieldWebsite, original.vaultDetailFieldWebsite), (l) => l.vaultDetailFieldWebsite);
  @override
  String get vaultDetailFieldExpiry =>
      _real(_long(super.vaultDetailFieldExpiry, original.vaultDetailFieldExpiry), (l) => l.vaultDetailFieldExpiry);
  @override
  String get vaultDetailFieldName =>
      _real(_long(super.vaultDetailFieldName, original.vaultDetailFieldName), (l) => l.vaultDetailFieldName);
  @override
  String get vaultDetailFieldContent =>
      _real(_long(super.vaultDetailFieldContent, original.vaultDetailFieldContent), (l) => l.vaultDetailFieldContent);
  @override
  String get vaultDetailTotpInvalidKey =>
      _real(_long(super.vaultDetailTotpInvalidKey, original.vaultDetailTotpInvalidKey), (l) => l.vaultDetailTotpInvalidKey);
  @override
  String get vaultDetailHistoryLastUsed =>
      _real(_long(super.vaultDetailHistoryLastUsed, original.vaultDetailHistoryLastUsed), (l) => l.vaultDetailHistoryLastUsed);
  @override
  String get vaultDetailHistoryModified =>
      _real(_long(super.vaultDetailHistoryModified, original.vaultDetailHistoryModified), (l) => l.vaultDetailHistoryModified);
  @override
  String get vaultDetailHistoryCreated =>
      _real(_long(super.vaultDetailHistoryCreated, original.vaultDetailHistoryCreated), (l) => l.vaultDetailHistoryCreated);
  @override
  String get vaultDetailTimeJustNow =>
      _real(_long(super.vaultDetailTimeJustNow, original.vaultDetailTimeJustNow), (l) => l.vaultDetailTimeJustNow);
  @override
  String get vaultDetailMoreTooltip =>
      _real(_long(super.vaultDetailMoreTooltip, original.vaultDetailMoreTooltip), (l) => l.vaultDetailMoreTooltip);
  @override
  String get vaultTrashTitle =>
      _real(_long(super.vaultTrashTitle, original.vaultTrashTitle), (l) => l.vaultTrashTitle);
  @override
  String get vaultTrashEmpty =>
      _real(_long(super.vaultTrashEmpty, original.vaultTrashEmpty), (l) => l.vaultTrashEmpty);
  @override
  String get vaultTrashBannerText =>
      _real(_long(super.vaultTrashBannerText, original.vaultTrashBannerText), (l) => l.vaultTrashBannerText);
  @override
  String get vaultTrashEmptyTitle =>
      _real(_long(super.vaultTrashEmptyTitle, original.vaultTrashEmptyTitle), (l) => l.vaultTrashEmptyTitle);
  @override
  String get vaultTrashMenuRestore =>
      _real(_long(super.vaultTrashMenuRestore, original.vaultTrashMenuRestore), (l) => l.vaultTrashMenuRestore);
  @override
  String get vaultTrashMenuDelete =>
      _real(_long(super.vaultTrashMenuDelete, original.vaultTrashMenuDelete), (l) => l.vaultTrashMenuDelete);
  @override
  String get vaultTrashMenuTooltip =>
      _real(_long(super.vaultTrashMenuTooltip, original.vaultTrashMenuTooltip), (l) => l.vaultTrashMenuTooltip);
  @override
  String get vaultTrashConfirmEmptyTitle =>
      _real(_long(super.vaultTrashConfirmEmptyTitle, original.vaultTrashConfirmEmptyTitle), (l) => l.vaultTrashConfirmEmptyTitle);
  @override
  String get vaultTrashConfirmEmptyContent =>
      _real(_long(super.vaultTrashConfirmEmptyContent, original.vaultTrashConfirmEmptyContent), (l) => l.vaultTrashConfirmEmptyContent);
  @override
  String get vaultTrashConfirmEmptyAction =>
      _real(_long(super.vaultTrashConfirmEmptyAction, original.vaultTrashConfirmEmptyAction), (l) => l.vaultTrashConfirmEmptyAction);
  @override
  String get vaultTrashConfirmDeleteTitle =>
      _real(_long(super.vaultTrashConfirmDeleteTitle, original.vaultTrashConfirmDeleteTitle), (l) => l.vaultTrashConfirmDeleteTitle);
  @override
  String get vaultHealthTitle =>
      _real(_long(super.vaultHealthTitle, original.vaultHealthTitle), (l) => l.vaultHealthTitle);
  @override
  String get vaultHealthScanning =>
      _real(_long(super.vaultHealthScanning, original.vaultHealthScanning), (l) => l.vaultHealthScanning);
  @override
  String get vaultHealthHeadlineAllClear =>
      _real(_long(super.vaultHealthHeadlineAllClear, original.vaultHealthHeadlineAllClear), (l) => l.vaultHealthHeadlineAllClear);
  @override
  String get vaultHealthHeadlineGood =>
      _real(_long(super.vaultHealthHeadlineGood, original.vaultHealthHeadlineGood), (l) => l.vaultHealthHeadlineGood);
  @override
  String get vaultHealthHeadlineNeedsAttention =>
      _real(_long(super.vaultHealthHeadlineNeedsAttention, original.vaultHealthHeadlineNeedsAttention), (l) => l.vaultHealthHeadlineNeedsAttention);
  @override
  String get vaultHealthScoreOf100 =>
      _real(_long(super.vaultHealthScoreOf100, original.vaultHealthScoreOf100), (l) => l.vaultHealthScoreOf100);
  @override
  String get vaultHealthStatWeak =>
      _real(_long(super.vaultHealthStatWeak, original.vaultHealthStatWeak), (l) => l.vaultHealthStatWeak);
  @override
  String get vaultHealthStatReused =>
      _real(_long(super.vaultHealthStatReused, original.vaultHealthStatReused), (l) => l.vaultHealthStatReused);
  @override
  String get vaultHealthKindWeak =>
      _real(_long(super.vaultHealthKindWeak, original.vaultHealthKindWeak), (l) => l.vaultHealthKindWeak);
  @override
  String get vaultHealthKindReused =>
      _real(_long(super.vaultHealthKindReused, original.vaultHealthKindReused), (l) => l.vaultHealthKindReused);
  @override
  String get vaultHealthKindUnreadable =>
      _real(_long(super.vaultHealthKindUnreadable, original.vaultHealthKindUnreadable), (l) => l.vaultHealthKindUnreadable);
  @override
  String get vaultHealthAllClearTitle =>
      _real(_long(super.vaultHealthAllClearTitle, original.vaultHealthAllClearTitle), (l) => l.vaultHealthAllClearTitle);
  @override
  String get vaultHealthAllClearSubtitle =>
      _real(_long(super.vaultHealthAllClearSubtitle, original.vaultHealthAllClearSubtitle), (l) => l.vaultHealthAllClearSubtitle);
  @override
  String get vaultTotpNavCancel =>
      _real(_long(super.vaultTotpNavCancel, original.vaultTotpNavCancel), (l) => l.vaultTotpNavCancel);
  @override
  String get vaultTotpTitle =>
      _real(_long(super.vaultTotpTitle, original.vaultTotpTitle), (l) => l.vaultTotpTitle);
  @override
  String get vaultTotpFrameHint =>
      _real(_long(super.vaultTotpFrameHint, original.vaultTotpFrameHint), (l) => l.vaultTotpFrameHint);
  @override
  String get vaultTotpEnterManually =>
      _real(_long(super.vaultTotpEnterManually, original.vaultTotpEnterManually), (l) => l.vaultTotpEnterManually);
  @override
  String get vaultIconTitle =>
      _real(_long(super.vaultIconTitle, original.vaultIconTitle), (l) => l.vaultIconTitle);
  @override
  String get vaultIconSearchHint =>
      _real(_long(super.vaultIconSearchHint, original.vaultIconSearchHint), (l) => l.vaultIconSearchHint);
  @override
  String get vaultIconTabBrands =>
      _real(_long(super.vaultIconTabBrands, original.vaultIconTabBrands), (l) => l.vaultIconTabBrands);
  @override
  String get vaultIconTabUpload =>
      _real(_long(super.vaultIconTabUpload, original.vaultIconTabUpload), (l) => l.vaultIconTabUpload);
  @override
  String get vaultIconCurrentLabel =>
      _real(_long(super.vaultIconCurrentLabel, original.vaultIconCurrentLabel), (l) => l.vaultIconCurrentLabel);
  @override
  String get vaultIconPickFromGallery =>
      _real(_long(super.vaultIconPickFromGallery, original.vaultIconPickFromGallery), (l) => l.vaultIconPickFromGallery);
  @override
  String get vaultIconAutoCrop =>
      _real(_long(super.vaultIconAutoCrop, original.vaultIconAutoCrop), (l) => l.vaultIconAutoCrop);
  @override
  String get vaultIconSelectButton =>
      _real(_long(super.vaultIconSelectButton, original.vaultIconSelectButton), (l) => l.vaultIconSelectButton);
  @override
  String get vaultIconResetToAuto =>
      _real(_long(super.vaultIconResetToAuto, original.vaultIconResetToAuto), (l) => l.vaultIconResetToAuto);
  @override
  String get vaultIconNoMatch =>
      _real(_long(super.vaultIconNoMatch, original.vaultIconNoMatch), (l) => l.vaultIconNoMatch);
  @override
  String get vaultIconCropTitle =>
      _real(_long(super.vaultIconCropTitle, original.vaultIconCropTitle), (l) => l.vaultIconCropTitle);
  @override
  String get catTitle =>
      _real(_long(super.catTitle, original.catTitle), (l) => l.catTitle);
  @override
  String get catEmptyTitle =>
      _real(_long(super.catEmptyTitle, original.catEmptyTitle), (l) => l.catEmptyTitle);
  @override
  String get catEmptyAddFirst =>
      _real(_long(super.catEmptyAddFirst, original.catEmptyAddFirst), (l) => l.catEmptyAddFirst);
  @override
  String get catDialogTitleNew =>
      _real(_long(super.catDialogTitleNew, original.catDialogTitleNew), (l) => l.catDialogTitleNew);
  @override
  String get catDialogTitleEdit =>
      _real(_long(super.catDialogTitleEdit, original.catDialogTitleEdit), (l) => l.catDialogTitleEdit);
  @override
  String get catFieldNameLabel =>
      _real(_long(super.catFieldNameLabel, original.catFieldNameLabel), (l) => l.catFieldNameLabel);
  @override
  String get catFieldNameHint =>
      _real(_long(super.catFieldNameHint, original.catFieldNameHint), (l) => l.catFieldNameHint);
  @override
  String get catSectionIcon =>
      _real(_long(super.catSectionIcon, original.catSectionIcon), (l) => l.catSectionIcon);
  @override
  String get catSectionColor =>
      _real(_long(super.catSectionColor, original.catSectionColor), (l) => l.catSectionColor);
  @override
  String get catDeleteTitle =>
      _real(_long(super.catDeleteTitle, original.catDeleteTitle), (l) => l.catDeleteTitle);
  @override
  String get genTitle =>
      _real(_long(super.genTitle, original.genTitle), (l) => l.genTitle);
  @override
  String get genCopiedSnack =>
      _real(_long(super.genCopiedSnack, original.genCopiedSnack), (l) => l.genCopiedSnack);
  @override
  String get genGeneratedLabel =>
      _real(_long(super.genGeneratedLabel, original.genGeneratedLabel), (l) => l.genGeneratedLabel);
  @override
  String get genStrengthLabel =>
      _real(_long(super.genStrengthLabel, original.genStrengthLabel), (l) => l.genStrengthLabel);
  @override
  String get genModeRandom =>
      _real(_long(super.genModeRandom, original.genModeRandom), (l) => l.genModeRandom);
  @override
  String get genModePassphrase =>
      _real(_long(super.genModePassphrase, original.genModePassphrase), (l) => l.genModePassphrase);
  @override
  String get genModePassword =>
      _real(_long(super.genModePassword, original.genModePassword), (l) => l.genModePassword);
  @override
  String get genModePin =>
      _real(_long(super.genModePin, original.genModePin), (l) => l.genModePin);
  @override
  String get genLength =>
      _real(_long(super.genLength, original.genLength), (l) => l.genLength);
  @override
  String get genWords =>
      _real(_long(super.genWords, original.genWords), (l) => l.genWords);
  @override
  String get genUppercase =>
      _real(_long(super.genUppercase, original.genUppercase), (l) => l.genUppercase);
  @override
  String get genLowercase =>
      _real(_long(super.genLowercase, original.genLowercase), (l) => l.genLowercase);
  @override
  String get genDigits =>
      _real(_long(super.genDigits, original.genDigits), (l) => l.genDigits);
  @override
  String get genSymbols =>
      _real(_long(super.genSymbols, original.genSymbols), (l) => l.genSymbols);
  @override
  String get genSeparatorLabel =>
      _real(_long(super.genSeparatorLabel, original.genSeparatorLabel), (l) => l.genSeparatorLabel);
  @override
  String get genSepHyphen =>
      _real(_long(super.genSepHyphen, original.genSepHyphen), (l) => l.genSepHyphen);
  @override
  String get genSepUnderscore =>
      _real(_long(super.genSepUnderscore, original.genSepUnderscore), (l) => l.genSepUnderscore);
  @override
  String get genSepDot =>
      _real(_long(super.genSepDot, original.genSepDot), (l) => l.genSepDot);
  @override
  String get genSepSpace =>
      _real(_long(super.genSepSpace, original.genSepSpace), (l) => l.genSepSpace);
  @override
  String get genClearHistory =>
      _real(_long(super.genClearHistory, original.genClearHistory), (l) => l.genClearHistory);
  @override
  String get genUsePassword =>
      _real(_long(super.genUsePassword, original.genUsePassword), (l) => l.genUsePassword);
  @override
  String get genUseTooltip =>
      _real(_long(super.genUseTooltip, original.genUseTooltip), (l) => l.genUseTooltip);
  @override
  String get genSheetTitle =>
      _real(_long(super.genSheetTitle, original.genSheetTitle), (l) => l.genSheetTitle);
  @override
  String get settingsAutoLockPickerTitle =>
      _real(_long(super.settingsAutoLockPickerTitle, original.settingsAutoLockPickerTitle), (l) => l.settingsAutoLockPickerTitle);
  @override
  String get settingsTimeout30s =>
      _real(_long(super.settingsTimeout30s, original.settingsTimeout30s), (l) => l.settingsTimeout30s);
  @override
  String get settingsTimeout1m =>
      _real(_long(super.settingsTimeout1m, original.settingsTimeout1m), (l) => l.settingsTimeout1m);
  @override
  String get settingsTimeout5m =>
      _real(_long(super.settingsTimeout5m, original.settingsTimeout5m), (l) => l.settingsTimeout5m);
  @override
  String get settingsTimeout15m =>
      _real(_long(super.settingsTimeout15m, original.settingsTimeout15m), (l) => l.settingsTimeout15m);
  @override
  String get settingsTimeoutNever =>
      _real(_long(super.settingsTimeoutNever, original.settingsTimeoutNever), (l) => l.settingsTimeoutNever);
  @override
  String get settingsAutoLock =>
      _real(_long(super.settingsAutoLock, original.settingsAutoLock), (l) => l.settingsAutoLock);
  @override
  String get settingsHealthReport =>
      _real(_long(super.settingsHealthReport, original.settingsHealthReport), (l) => l.settingsHealthReport);
  @override
  String get settingsChangeMasterPassword =>
      _real(_long(super.settingsChangeMasterPassword, original.settingsChangeMasterPassword), (l) => l.settingsChangeMasterPassword);
  @override
  String get settingsRebindBiometrics =>
      _real(_long(super.settingsRebindBiometrics, original.settingsRebindBiometrics), (l) => l.settingsRebindBiometrics);
  @override
  String get settingsChangePwdTitle =>
      _real(_long(super.settingsChangePwdTitle, original.settingsChangePwdTitle), (l) => l.settingsChangePwdTitle);
  @override
  String get settingsChangePwdCurrentLabel =>
      _real(_long(super.settingsChangePwdCurrentLabel, original.settingsChangePwdCurrentLabel), (l) => l.settingsChangePwdCurrentLabel);
  @override
  String get settingsChangePwdCurrentRequired =>
      _real(_long(super.settingsChangePwdCurrentRequired, original.settingsChangePwdCurrentRequired), (l) => l.settingsChangePwdCurrentRequired);
  @override
  String get settingsChangePwdNewLabel =>
      _real(_long(super.settingsChangePwdNewLabel, original.settingsChangePwdNewLabel), (l) => l.settingsChangePwdNewLabel);
  @override
  String get settingsChangePwdConfirmLabel =>
      _real(_long(super.settingsChangePwdConfirmLabel, original.settingsChangePwdConfirmLabel), (l) => l.settingsChangePwdConfirmLabel);
  @override
  String get settingsChangePwdInputHint =>
      _real(_long(super.settingsChangePwdInputHint, original.settingsChangePwdInputHint), (l) => l.settingsChangePwdInputHint);
  @override
  String get settingsChangePwdSuccess =>
      _real(_long(super.settingsChangePwdSuccess, original.settingsChangePwdSuccess), (l) => l.settingsChangePwdSuccess);
  @override
  String get settingsBackupFolder =>
      _real(_long(super.settingsBackupFolder, original.settingsBackupFolder), (l) => l.settingsBackupFolder);
  @override
  String get settingsBackupNow =>
      _real(_long(super.settingsBackupNow, original.settingsBackupNow), (l) => l.settingsBackupNow);
  @override
  String get settingsResetToDefaultFolder =>
      _real(_long(super.settingsResetToDefaultFolder, original.settingsResetToDefaultFolder), (l) => l.settingsResetToDefaultFolder);
  @override
  String get settingsCompleteIosSetup =>
      _real(_long(super.settingsCompleteIosSetup, original.settingsCompleteIosSetup), (l) => l.settingsCompleteIosSetup);
  @override
  String get settingsBackupNowUnlockFirst =>
      _real(_long(super.settingsBackupNowUnlockFirst, original.settingsBackupNowUnlockFirst), (l) => l.settingsBackupNowUnlockFirst);
  @override
  String get settingsBackupSuccess =>
      _real(_long(super.settingsBackupSuccess, original.settingsBackupSuccess), (l) => l.settingsBackupSuccess);
  @override
  String get settingsBackupFailed =>
      _real(_long(super.settingsBackupFailed, original.settingsBackupFailed), (l) => l.settingsBackupFailed);
  @override
  String get settingsAutoBackupDirSet =>
      _real(_long(super.settingsAutoBackupDirSet, original.settingsAutoBackupDirSet), (l) => l.settingsAutoBackupDirSet);
  @override
  String get settingsAutoBackupDirSetGeneric =>
      _real(_long(super.settingsAutoBackupDirSetGeneric, original.settingsAutoBackupDirSetGeneric), (l) => l.settingsAutoBackupDirSetGeneric);
  @override
  String get settingsPickFolderDialogTitle =>
      _real(_long(super.settingsPickFolderDialogTitle, original.settingsPickFolderDialogTitle), (l) => l.settingsPickFolderDialogTitle);
  @override
  String get settingsBackupDirCleared =>
      _real(_long(super.settingsBackupDirCleared, original.settingsBackupDirCleared), (l) => l.settingsBackupDirCleared);
  @override
  String get settingsBackupDirClearedGeneric =>
      _real(_long(super.settingsBackupDirClearedGeneric, original.settingsBackupDirClearedGeneric), (l) => l.settingsBackupDirClearedGeneric);
  @override
  String get settingsSandboxWarningTitle =>
      _real(_long(super.settingsSandboxWarningTitle, original.settingsSandboxWarningTitle), (l) => l.settingsSandboxWarningTitle);
  @override
  String get settingsSandboxWarningContent =>
      _real(_long(super.settingsSandboxWarningContent, original.settingsSandboxWarningContent), (l) => l.settingsSandboxWarningContent);
  @override
  String get settingsSandboxWarningUseAnyway =>
      _real(_long(super.settingsSandboxWarningUseAnyway, original.settingsSandboxWarningUseAnyway), (l) => l.settingsSandboxWarningUseAnyway);
  @override
  String get settingsIosAutoBackupSetupTitle =>
      _real(_long(super.settingsIosAutoBackupSetupTitle, original.settingsIosAutoBackupSetupTitle), (l) => l.settingsIosAutoBackupSetupTitle);
  @override
  String get settingsIosAutoBackupSetupContent =>
      _real(_long(super.settingsIosAutoBackupSetupContent, original.settingsIosAutoBackupSetupContent), (l) => l.settingsIosAutoBackupSetupContent);
  @override
  String get settingsIosAutoBackupSetupEnableIcloud =>
      _real(_long(super.settingsIosAutoBackupSetupEnableIcloud, original.settingsIosAutoBackupSetupEnableIcloud), (l) => l.settingsIosAutoBackupSetupEnableIcloud);
  @override
  String get settingsIosAutoBackupSetupChooseFolder =>
      _real(_long(super.settingsIosAutoBackupSetupChooseFolder, original.settingsIosAutoBackupSetupChooseFolder), (l) => l.settingsIosAutoBackupSetupChooseFolder);
  @override
  String get iosBackupWirelessDataNote =>
      _real(_long(super.iosBackupWirelessDataNote, original.iosBackupWirelessDataNote), (l) => l.iosBackupWirelessDataNote);
  @override
  String get settingsBannerIosNotConfigured =>
      _real(_long(super.settingsBannerIosNotConfigured, original.settingsBannerIosNotConfigured), (l) => l.settingsBannerIosNotConfigured);
  @override
  String get settingsBannerAndroidDefault =>
      _real(_long(super.settingsBannerAndroidDefault, original.settingsBannerAndroidDefault), (l) => l.settingsBannerAndroidDefault);
  @override
  String get settingsBannerIosCloudOnly =>
      _real(_long(super.settingsBannerIosCloudOnly, original.settingsBannerIosCloudOnly), (l) => l.settingsBannerIosCloudOnly);
  @override
  String get settingsBannerDefault =>
      _real(_long(super.settingsBannerDefault, original.settingsBannerDefault), (l) => l.settingsBannerDefault);
  @override
  String get settingsBannerSandboxWarning =>
      _real(_long(super.settingsBannerSandboxWarning, original.settingsBannerSandboxWarning), (l) => l.settingsBannerSandboxWarning);
  @override
  String get settingsBackupDirDetailNotConfigured =>
      _real(_long(super.settingsBackupDirDetailNotConfigured, original.settingsBackupDirDetailNotConfigured), (l) => l.settingsBackupDirDetailNotConfigured);
  @override
  String get settingsBackupDirDetailNoLocalFolder =>
      _real(_long(super.settingsBackupDirDetailNoLocalFolder, original.settingsBackupDirDetailNoLocalFolder), (l) => l.settingsBackupDirDetailNoLocalFolder);
  @override
  String get settingsBackupDirDetailDefault =>
      _real(_long(super.settingsBackupDirDetailDefault, original.settingsBackupDirDetailDefault), (l) => l.settingsBackupDirDetailDefault);
  @override
  String get settingsBackupDirDetailLoading =>
      _real(_long(super.settingsBackupDirDetailLoading, original.settingsBackupDirDetailLoading), (l) => l.settingsBackupDirDetailLoading);
  @override
  String get settingsICloudUploaded =>
      _real(_long(super.settingsICloudUploaded, original.settingsICloudUploaded), (l) => l.settingsICloudUploaded);
  @override
  String get settingsICloudUploading =>
      _real(_long(super.settingsICloudUploading, original.settingsICloudUploading), (l) => l.settingsICloudUploading);
  @override
  String get settingsICloudQuotaExceeded =>
      _real(_long(super.settingsICloudQuotaExceeded, original.settingsICloudQuotaExceeded), (l) => l.settingsICloudQuotaExceeded);
  @override
  String get settingsICloudUploadFailed =>
      _real(_long(super.settingsICloudUploadFailed, original.settingsICloudUploadFailed), (l) => l.settingsICloudUploadFailed);
  @override
  String get settingsICloudBackupMissing =>
      _real(_long(super.settingsICloudBackupMissing, original.settingsICloudBackupMissing), (l) => l.settingsICloudBackupMissing);
  @override
  String get settingsICloudBackup =>
      _real(_long(super.settingsICloudBackup, original.settingsICloudBackup), (l) => l.settingsICloudBackup);
  @override
  String get settingsICloudUnavailableHint =>
      _real(_long(super.settingsICloudUnavailableHint, original.settingsICloudUnavailableHint), (l) => l.settingsICloudUnavailableHint);
  @override
  String get settingsICloudUnavailable =>
      _real(_long(super.settingsICloudUnavailable, original.settingsICloudUnavailable), (l) => l.settingsICloudUnavailable);
  @override
  String get settingsICloudEnabled =>
      _real(_long(super.settingsICloudEnabled, original.settingsICloudEnabled), (l) => l.settingsICloudEnabled);
  @override
  String get settingsICloudDisabledIosWarning =>
      _real(_long(super.settingsICloudDisabledIosWarning, original.settingsICloudDisabledIosWarning), (l) => l.settingsICloudDisabledIosWarning);
  @override
  String get settingsICloudDisabled =>
      _real(_long(super.settingsICloudDisabled, original.settingsICloudDisabled), (l) => l.settingsICloudDisabled);
  @override
  String get settingsGDriveSignInCanceled =>
      _real(_long(super.settingsGDriveSignInCanceled, original.settingsGDriveSignInCanceled), (l) => l.settingsGDriveSignInCanceled);
  @override
  String get settingsGDrivePermissionNeeded =>
      _real(_long(super.settingsGDrivePermissionNeeded, original.settingsGDrivePermissionNeeded), (l) => l.settingsGDrivePermissionNeeded);
  @override
  String get settingsGDrivePermissionMissing =>
      _real(_long(super.settingsGDrivePermissionMissing, original.settingsGDrivePermissionMissing), (l) => l.settingsGDrivePermissionMissing);
  @override
  String get settingsGDriveQuotaExceeded =>
      _real(_long(super.settingsGDriveQuotaExceeded, original.settingsGDriveQuotaExceeded), (l) => l.settingsGDriveQuotaExceeded);
  @override
  String get settingsGDriveOffline =>
      _real(_long(super.settingsGDriveOffline, original.settingsGDriveOffline), (l) => l.settingsGDriveOffline);
  @override
  String get settingsGDriveUploadFailed =>
      _real(_long(super.settingsGDriveUploadFailed, original.settingsGDriveUploadFailed), (l) => l.settingsGDriveUploadFailed);
  @override
  String get settingsGDriveDisabledIosWarning =>
      _real(_long(super.settingsGDriveDisabledIosWarning, original.settingsGDriveDisabledIosWarning), (l) => l.settingsGDriveDisabledIosWarning);
  @override
  String get settingsGDriveBackup =>
      _real(_long(super.settingsGDriveBackup, original.settingsGDriveBackup), (l) => l.settingsGDriveBackup);
  @override
  String get settingsGDriveConnected =>
      _real(_long(super.settingsGDriveConnected, original.settingsGDriveConnected), (l) => l.settingsGDriveConnected);
  @override
  String get settingsGDriveSignInRequired =>
      _real(_long(super.settingsGDriveSignInRequired, original.settingsGDriveSignInRequired), (l) => l.settingsGDriveSignInRequired);
  @override
  String get settingsGDriveSignInFailed =>
      _real(_long(super.settingsGDriveSignInFailed, original.settingsGDriveSignInFailed), (l) => l.settingsGDriveSignInFailed);
  @override
  String get settingsGDriveEnabled =>
      _real(_long(super.settingsGDriveEnabled, original.settingsGDriveEnabled), (l) => l.settingsGDriveEnabled);
  @override
  String get settingsGDriveDisabled =>
      _real(_long(super.settingsGDriveDisabled, original.settingsGDriveDisabled), (l) => l.settingsGDriveDisabled);
  @override
  String get settingsExportEncryptedBackup =>
      _real(_long(super.settingsExportEncryptedBackup, original.settingsExportEncryptedBackup), (l) => l.settingsExportEncryptedBackup);
  @override
  String get settingsImportBackup =>
      _real(_long(super.settingsImportBackup, original.settingsImportBackup), (l) => l.settingsImportBackup);
  @override
  String get settingsExportBackupHint =>
      _real(_long(super.settingsExportBackupHint, original.settingsExportBackupHint), (l) => l.settingsExportBackupHint);
  @override
  String get settingsImportBackupHint =>
      _real(_long(super.settingsImportBackupHint, original.settingsImportBackupHint), (l) => l.settingsImportBackupHint);
  @override
  String get settingsImportBitwarden =>
      _real(_long(super.settingsImportBitwarden, original.settingsImportBitwarden), (l) => l.settingsImportBitwarden);
  @override
  String get settingsExportCsv =>
      _real(_long(super.settingsExportCsv, original.settingsExportCsv), (l) => l.settingsExportCsv);
  @override
  String get settingsExportCsvTitle =>
      _real(_long(super.settingsExportCsvTitle, original.settingsExportCsvTitle), (l) => l.settingsExportCsvTitle);
  @override
  String get settingsExportCsvContent =>
      _real(_long(super.settingsExportCsvContent, original.settingsExportCsvContent), (l) => l.settingsExportCsvContent);
  @override
  String get settingsExportCsvConfirm =>
      _real(_long(super.settingsExportCsvConfirm, original.settingsExportCsvConfirm), (l) => l.settingsExportCsvConfirm);
  @override
  String get settingsExportSubject =>
      _real(_long(super.settingsExportSubject, original.settingsExportSubject), (l) => l.settingsExportSubject);
  @override
  String get settingsExportJson =>
      _real(_long(super.settingsExportJson, original.settingsExportJson), (l) => l.settingsExportJson);
  @override
  String get settingsExportJsonSubtitle =>
      _real(_long(super.settingsExportJsonSubtitle, original.settingsExportJsonSubtitle), (l) => l.settingsExportJsonSubtitle);
  @override
  String get settingsExportJsonContent =>
      _real(_long(super.settingsExportJsonContent, original.settingsExportJsonContent), (l) => l.settingsExportJsonContent);
  @override
  String get settingsExportJsonNotIncluded =>
      _real(_long(super.settingsExportJsonNotIncluded, original.settingsExportJsonNotIncluded), (l) => l.settingsExportJsonNotIncluded);
  @override
  String get settingsExportJsonSubject =>
      _real(_long(super.settingsExportJsonSubject, original.settingsExportJsonSubject), (l) => l.settingsExportJsonSubject);
  @override
  String get settingsImportModeTitle =>
      _real(_long(super.settingsImportModeTitle, original.settingsImportModeTitle), (l) => l.settingsImportModeTitle);
  @override
  String get settingsImportModeContent =>
      _real(_long(super.settingsImportModeContent, original.settingsImportModeContent), (l) => l.settingsImportModeContent);
  @override
  String get settingsImportModeAppend =>
      _real(_long(super.settingsImportModeAppend, original.settingsImportModeAppend), (l) => l.settingsImportModeAppend);
  @override
  String get settingsImportModeOverwrite =>
      _real(_long(super.settingsImportModeOverwrite, original.settingsImportModeOverwrite), (l) => l.settingsImportModeOverwrite);
  @override
  String get settingsImportPasswordTitle =>
      _real(_long(super.settingsImportPasswordTitle, original.settingsImportPasswordTitle), (l) => l.settingsImportPasswordTitle);
  @override
  String get settingsImportPasswordLabel =>
      _real(_long(super.settingsImportPasswordLabel, original.settingsImportPasswordLabel), (l) => l.settingsImportPasswordLabel);
  @override
  String get settingsImportOk =>
      _real(_long(super.settingsImportOk, original.settingsImportOk), (l) => l.settingsImportOk);
  @override
  String get settingsImportReadFileFailed =>
      _real(_long(super.settingsImportReadFileFailed, original.settingsImportReadFileFailed), (l) => l.settingsImportReadFileFailed);
  @override
  String get settingsImportUnlockFirst =>
      _real(_long(super.settingsImportUnlockFirst, original.settingsImportUnlockFirst), (l) => l.settingsImportUnlockFirst);
  @override
  String get settingsImportProgress =>
      _real(_long(super.settingsImportProgress, original.settingsImportProgress), (l) => l.settingsImportProgress);
  @override
  String get settingsImportAnalyzing =>
      _real(_long(super.settingsImportAnalyzing, original.settingsImportAnalyzing), (l) => l.settingsImportAnalyzing);
  @override
  String get settingsVersionTitle =>
      _real(_long(super.settingsVersionTitle, original.settingsVersionTitle), (l) => l.settingsVersionTitle);
  @override
  String get routerItemNotFound =>
      _real(_long(super.routerItemNotFound, original.routerItemNotFound), (l) => l.routerItemNotFound);
  @override
  String get brandCatPopular =>
      _real(_long(super.brandCatPopular, original.brandCatPopular), (l) => l.brandCatPopular);
  @override
  String get brandCatCnSocial =>
      _real(_long(super.brandCatCnSocial, original.brandCatCnSocial), (l) => l.brandCatCnSocial);
  @override
  String get brandCatCnShopping =>
      _real(_long(super.brandCatCnShopping, original.brandCatCnShopping), (l) => l.brandCatCnShopping);
  @override
  String get brandCatCnFinance =>
      _real(_long(super.brandCatCnFinance, original.brandCatCnFinance), (l) => l.brandCatCnFinance);
  @override
  String get brandCatGlobalTech =>
      _real(_long(super.brandCatGlobalTech, original.brandCatGlobalTech), (l) => l.brandCatGlobalTech);
  @override
  String get brandCatGlobalSocial =>
      _real(_long(super.brandCatGlobalSocial, original.brandCatGlobalSocial), (l) => l.brandCatGlobalSocial);
  @override
  String get brandCatGlobalFinance =>
      _real(_long(super.brandCatGlobalFinance, original.brandCatGlobalFinance), (l) => l.brandCatGlobalFinance);
  @override
  String get brandCatGlobalShopping =>
      _real(_long(super.brandCatGlobalShopping, original.brandCatGlobalShopping), (l) => l.brandCatGlobalShopping);
  @override
  String get brandCatGlobalMedia =>
      _real(_long(super.brandCatGlobalMedia, original.brandCatGlobalMedia), (l) => l.brandCatGlobalMedia);
  @override
  String get brandCatTravel =>
      _real(_long(super.brandCatTravel, original.brandCatTravel), (l) => l.brandCatTravel);
  @override
  String get brandCatFood =>
      _real(_long(super.brandCatFood, original.brandCatFood), (l) => l.brandCatFood);
  @override
  String get brandCatCloud =>
      _real(_long(super.brandCatCloud, original.brandCatCloud), (l) => l.brandCatCloud);
  @override
  String get brandCatEmail =>
      _real(_long(super.brandCatEmail, original.brandCatEmail), (l) => l.brandCatEmail);
  @override
  String get brandCatGaming =>
      _real(_long(super.brandCatGaming, original.brandCatGaming), (l) => l.brandCatGaming);
  @override
  String get brandCatSecurity =>
      _real(_long(super.brandCatSecurity, original.brandCatSecurity), (l) => l.brandCatSecurity);
  @override
  String get vaultErrorSetupFailed =>
      _real(_long(super.vaultErrorSetupFailed, original.vaultErrorSetupFailed), (l) => l.vaultErrorSetupFailed);
  @override
  String get vaultErrorUnlockUnknown =>
      _real(_long(super.vaultErrorUnlockUnknown, original.vaultErrorUnlockUnknown), (l) => l.vaultErrorUnlockUnknown);
  @override
  String get vaultErrorBiometricFailed =>
      _real(_long(super.vaultErrorBiometricFailed, original.vaultErrorBiometricFailed), (l) => l.vaultErrorBiometricFailed);
  @override
  String get vaultEditDraftRestored =>
      _real(_long(super.vaultEditDraftRestored, original.vaultEditDraftRestored), (l) => l.vaultEditDraftRestored);
  @override
  String get vaultErrorBiometricNeedsPassword =>
      _real(_long(super.vaultErrorBiometricNeedsPassword, original.vaultErrorBiometricNeedsPassword), (l) => l.vaultErrorBiometricNeedsPassword);
  @override
  String get vaultErrorOldPasswordWrong =>
      _real(_long(super.vaultErrorOldPasswordWrong, original.vaultErrorOldPasswordWrong), (l) => l.vaultErrorOldPasswordWrong);
  @override
  String get vaultErrorSaveNewMasterFailed =>
      _real(_long(super.vaultErrorSaveNewMasterFailed, original.vaultErrorSaveNewMasterFailed), (l) => l.vaultErrorSaveNewMasterFailed);
  @override
  String get vaultErrorChangeMasterRollbackFailed =>
      _real(_long(super.vaultErrorChangeMasterRollbackFailed, original.vaultErrorChangeMasterRollbackFailed), (l) => l.vaultErrorChangeMasterRollbackFailed);
  @override
  String get vaultErrorChangeMasterRolledBack =>
      _real(_long(super.vaultErrorChangeMasterRolledBack, original.vaultErrorChangeMasterRolledBack), (l) => l.vaultErrorChangeMasterRolledBack);
  @override
  String get vaultErrorBackupCorrupted =>
      _real(_long(super.vaultErrorBackupCorrupted, original.vaultErrorBackupCorrupted), (l) => l.vaultErrorBackupCorrupted);
  @override
  String get authLockBiometricReason =>
      _real(_long(super.authLockBiometricReason, original.authLockBiometricReason), (l) => l.authLockBiometricReason);
  @override
  String get settingsExportShareSubject =>
      _real(_long(super.settingsExportShareSubject, original.settingsExportShareSubject), (l) => l.settingsExportShareSubject);
  @override
  String get vaultDetailOpenUrlFailed =>
      _real(_long(super.vaultDetailOpenUrlFailed, original.vaultDetailOpenUrlFailed), (l) => l.vaultDetailOpenUrlFailed);
  @override
  String get vaultEditLabelUrl =>
      _real(_long(super.vaultEditLabelUrl, original.vaultEditLabelUrl), (l) => l.vaultEditLabelUrl);
  @override
  String get vaultEditLabelTotp =>
      _real(_long(super.vaultEditLabelTotp, original.vaultEditLabelTotp), (l) => l.vaultEditLabelTotp);
  @override
  String get vaultEditLabelCvv =>
      _real(_long(super.vaultEditLabelCvv, original.vaultEditLabelCvv), (l) => l.vaultEditLabelCvv);
  @override
  String get vaultTotpUnsupportedCode =>
      _real(_long(super.vaultTotpUnsupportedCode, original.vaultTotpUnsupportedCode), (l) => l.vaultTotpUnsupportedCode);
  @override
  String get catNameRequired =>
      _real(_long(super.catNameRequired, original.catNameRequired), (l) => l.catNameRequired);
  @override
  String get catNameDuplicate =>
      _real(_long(super.catNameDuplicate, original.catNameDuplicate), (l) => l.catNameDuplicate);
  @override
  String get settingsExportCsvNotIncluded =>
      _real(_long(super.settingsExportCsvNotIncluded, original.settingsExportCsvNotIncluded), (l) => l.settingsExportCsvNotIncluded);
  @override
  String get settingsBackupDirInsideApp =>
      _real(_long(super.settingsBackupDirInsideApp, original.settingsBackupDirInsideApp), (l) => l.settingsBackupDirInsideApp);
  @override
  String get settingsImportBackupInterrupted =>
      _real(_long(super.settingsImportBackupInterrupted, original.settingsImportBackupInterrupted), (l) => l.settingsImportBackupInterrupted);
  @override
  String get vaultEditAddCustomField =>
      _real(_long(super.vaultEditAddCustomField, original.vaultEditAddCustomField), (l) => l.vaultEditAddCustomField);
  @override
  String get vaultEditCustomFieldNameHint =>
      _real(_long(super.vaultEditCustomFieldNameHint, original.vaultEditCustomFieldNameHint), (l) => l.vaultEditCustomFieldNameHint);
  @override
  String get vaultEditCustomFieldValueHint =>
      _real(_long(super.vaultEditCustomFieldValueHint, original.vaultEditCustomFieldValueHint), (l) => l.vaultEditCustomFieldValueHint);
  @override
  String get vaultEditCustomFieldHide =>
      _real(_long(super.vaultEditCustomFieldHide, original.vaultEditCustomFieldHide), (l) => l.vaultEditCustomFieldHide);
  @override
  String get vaultEditExpMonthInvalid =>
      _real(_long(super.vaultEditExpMonthInvalid, original.vaultEditExpMonthInvalid), (l) => l.vaultEditExpMonthInvalid);
  @override
  String get vaultEditExpYearInvalid =>
      _real(_long(super.vaultEditExpYearInvalid, original.vaultEditExpYearInvalid), (l) => l.vaultEditExpYearInvalid);
  @override
  String get vaultEditKeyboardNext =>
      _real(_long(super.vaultEditKeyboardNext, original.vaultEditKeyboardNext), (l) => l.vaultEditKeyboardNext);
  @override
  String get vaultEditKeyboardDone =>
      _real(_long(super.vaultEditKeyboardDone, original.vaultEditKeyboardDone), (l) => l.vaultEditKeyboardDone);
  @override
  String get settingsRebindBiometricsDone =>
      _real(_long(super.settingsRebindBiometricsDone, original.settingsRebindBiometricsDone), (l) => l.settingsRebindBiometricsDone);
  @override
  String get bioPromptTitle =>
      _real(_long(super.bioPromptTitle, original.bioPromptTitle), (l) => l.bioPromptTitle);
  @override
  String get bioPromptHint =>
      _real(_long(super.bioPromptHint, original.bioPromptHint), (l) => l.bioPromptHint);
  @override
  String get bioNotRecognized =>
      _real(_long(super.bioNotRecognized, original.bioNotRecognized), (l) => l.bioNotRecognized);
  @override
  String get bioSuccess =>
      _real(_long(super.bioSuccess, original.bioSuccess), (l) => l.bioSuccess);
  @override
  String get bioRequiredTitle =>
      _real(_long(super.bioRequiredTitle, original.bioRequiredTitle), (l) => l.bioRequiredTitle);
  @override
  String get bioScreenLockRequiredTitle =>
      _real(_long(super.bioScreenLockRequiredTitle, original.bioScreenLockRequiredTitle), (l) => l.bioScreenLockRequiredTitle);
  @override
  String get bioScreenLockSetupDescription =>
      _real(_long(super.bioScreenLockSetupDescription, original.bioScreenLockSetupDescription), (l) => l.bioScreenLockSetupDescription);
  @override
  String get bioGoToSettings =>
      _real(_long(super.bioGoToSettings, original.bioGoToSettings), (l) => l.bioGoToSettings);
  @override
  String get bioGoToSettingsDescription =>
      _real(_long(super.bioGoToSettingsDescription, original.bioGoToSettingsDescription), (l) => l.bioGoToSettingsDescription);
  @override
  String get bioLockedOut =>
      _real(_long(super.bioLockedOut, original.bioLockedOut), (l) => l.bioLockedOut);
  @override
  String get commonErrorGeneric =>
      _real(_long(super.commonErrorGeneric, original.commonErrorGeneric), (l) => l.commonErrorGeneric);
  @override
  String get vaultErrorBackupWrongPassword =>
      _real(_long(super.vaultErrorBackupWrongPassword, original.vaultErrorBackupWrongPassword), (l) => l.vaultErrorBackupWrongPassword);
  @override
  String get vaultErrorBackupNewerVersion =>
      _real(_long(super.vaultErrorBackupNewerVersion, original.vaultErrorBackupNewerVersion), (l) => l.vaultErrorBackupNewerVersion);
  @override
  String get lockForgotPasswordLink =>
      _real(_long(super.lockForgotPasswordLink, original.lockForgotPasswordLink), (l) => l.lockForgotPasswordLink);
  @override
  String get lockForgotTitle =>
      _real(_long(super.lockForgotTitle, original.lockForgotTitle), (l) => l.lockForgotTitle);
  @override
  String get lockForgotNoRecoveryTitle =>
      _real(_long(super.lockForgotNoRecoveryTitle, original.lockForgotNoRecoveryTitle), (l) => l.lockForgotNoRecoveryTitle);
  @override
  String get lockForgotNoRecoveryBody =>
      _real(_long(super.lockForgotNoRecoveryBody, original.lockForgotNoRecoveryBody), (l) => l.lockForgotNoRecoveryBody);
  @override
  String get lockForgotRestoreTitle =>
      _real(_long(super.lockForgotRestoreTitle, original.lockForgotRestoreTitle), (l) => l.lockForgotRestoreTitle);
  @override
  String get lockForgotRestoreBody =>
      _real(_long(super.lockForgotRestoreBody, original.lockForgotRestoreBody), (l) => l.lockForgotRestoreBody);
  @override
  String get lockForgotRestoreIosBody =>
      _real(_long(super.lockForgotRestoreIosBody, original.lockForgotRestoreIosBody), (l) => l.lockForgotRestoreIosBody);
  @override
  String get lockForgotDesktopTitle =>
      _real(_long(super.lockForgotDesktopTitle, original.lockForgotDesktopTitle), (l) => l.lockForgotDesktopTitle);
  @override
  String get lockForgotDesktopBody =>
      _real(_long(super.lockForgotDesktopBody, original.lockForgotDesktopBody), (l) => l.lockForgotDesktopBody);
  @override
  String get lockForgotDesktopFolder =>
      _real(_long(super.lockForgotDesktopFolder, original.lockForgotDesktopFolder), (l) => l.lockForgotDesktopFolder);
  @override
  String get lockForgotBackupTitle =>
      _real(_long(super.lockForgotBackupTitle, original.lockForgotBackupTitle), (l) => l.lockForgotBackupTitle);
  @override
  String get lockForgotBackupBody =>
      _real(_long(super.lockForgotBackupBody, original.lockForgotBackupBody), (l) => l.lockForgotBackupBody);
  @override
  String get lockForgotBack =>
      _real(_long(super.lockForgotBack, original.lockForgotBack), (l) => l.lockForgotBack);
  @override
  String get lockShowPassword =>
      _real(_long(super.lockShowPassword, original.lockShowPassword), (l) => l.lockShowPassword);
  @override
  String get lockHidePassword =>
      _real(_long(super.lockHidePassword, original.lockHidePassword), (l) => l.lockHidePassword);
  @override
  String get setupNoRecoveryTitle =>
      _real(_long(super.setupNoRecoveryTitle, original.setupNoRecoveryTitle), (l) => l.setupNoRecoveryTitle);
  @override
  String get setupNoRecoveryBody =>
      _real(_long(super.setupNoRecoveryBody, original.setupNoRecoveryBody), (l) => l.setupNoRecoveryBody);
  @override
  String get setupWeakTitle =>
      _real(_long(super.setupWeakTitle, original.setupWeakTitle), (l) => l.setupWeakTitle);
  @override
  String get setupWeakBody =>
      _real(_long(super.setupWeakBody, original.setupWeakBody), (l) => l.setupWeakBody);
  @override
  String get setupWeakUseAnyway =>
      _real(_long(super.setupWeakUseAnyway, original.setupWeakUseAnyway), (l) => l.setupWeakUseAnyway);
  @override
  String get setupWeakChange =>
      _real(_long(super.setupWeakChange, original.setupWeakChange), (l) => l.setupWeakChange);
  @override
  String get setupHaveBackup =>
      _real(_long(super.setupHaveBackup, original.setupHaveBackup), (l) => l.setupHaveBackup);
  @override
  String get appErrorTitle =>
      _real(_long(super.appErrorTitle, original.appErrorTitle), (l) => l.appErrorTitle);
  @override
  String get appErrorBody =>
      _real(_long(super.appErrorBody, original.appErrorBody), (l) => l.appErrorBody);
  @override
  String get settingsLastBackupLocal =>
      _real(_long(super.settingsLastBackupLocal, original.settingsLastBackupLocal), (l) => l.settingsLastBackupLocal);
  @override
  String get settingsLastBackupICloud =>
      _real(_long(super.settingsLastBackupICloud, original.settingsLastBackupICloud), (l) => l.settingsLastBackupICloud);
  @override
  String get settingsLastBackupGDrive =>
      _real(_long(super.settingsLastBackupGDrive, original.settingsLastBackupGDrive), (l) => l.settingsLastBackupGDrive);
  @override
  String get settingsLastBackupNever =>
      _real(_long(super.settingsLastBackupNever, original.settingsLastBackupNever), (l) => l.settingsLastBackupNever);
  @override
  String get settingsBackupLocalFailed =>
      _real(_long(super.settingsBackupLocalFailed, original.settingsBackupLocalFailed), (l) => l.settingsBackupLocalFailed);
  @override
  String get settingsBackupICloudFailed =>
      _real(_long(super.settingsBackupICloudFailed, original.settingsBackupICloudFailed), (l) => l.settingsBackupICloudFailed);
  @override
  String get settingsBackupGDriveFailed =>
      _real(_long(super.settingsBackupGDriveFailed, original.settingsBackupGDriveFailed), (l) => l.settingsBackupGDriveFailed);
  @override
  String get settingsBackupTargetLocal =>
      _real(_long(super.settingsBackupTargetLocal, original.settingsBackupTargetLocal), (l) => l.settingsBackupTargetLocal);
  @override
  String get settingsBackupTargetSeparator =>
      _real(_long(super.settingsBackupTargetSeparator, original.settingsBackupTargetSeparator), (l) => l.settingsBackupTargetSeparator);
  @override
  String get settingsBackupUpToDate =>
      _real(_long(super.settingsBackupUpToDate, original.settingsBackupUpToDate), (l) => l.settingsBackupUpToDate);
  @override
  String get settingsBackupInProgress =>
      _real(_long(super.settingsBackupInProgress, original.settingsBackupInProgress), (l) => l.settingsBackupInProgress);
  @override
  String get settingsGDriveSessionExpired =>
      _real(_long(super.settingsGDriveSessionExpired, original.settingsGDriveSessionExpired), (l) => l.settingsGDriveSessionExpired);
  @override
  String get settingsGDriveChecking =>
      _real(_long(super.settingsGDriveChecking, original.settingsGDriveChecking), (l) => l.settingsGDriveChecking);
  @override
  String get restoreBackupTimeUnknown =>
      _real(_long(super.restoreBackupTimeUnknown, original.restoreBackupTimeUnknown), (l) => l.restoreBackupTimeUnknown);
  @override
  String get restoreWrongPasswordRetry =>
      _real(_long(super.restoreWrongPasswordRetry, original.restoreWrongPasswordRetry), (l) => l.restoreWrongPasswordRetry);
  @override
  String get restoreTitle =>
      _real(_long(super.restoreTitle, original.restoreTitle), (l) => l.restoreTitle);
  @override
  String get restoreIntro =>
      _real(_long(super.restoreIntro, original.restoreIntro), (l) => l.restoreIntro);
  @override
  String get restoreNoVaultTitle =>
      _real(_long(super.restoreNoVaultTitle, original.restoreNoVaultTitle), (l) => l.restoreNoVaultTitle);
  @override
  String get restoreNoVaultAction =>
      _real(_long(super.restoreNoVaultAction, original.restoreNoVaultAction), (l) => l.restoreNoVaultAction);
  @override
  String get restoreSectionLocal =>
      _real(_long(super.restoreSectionLocal, original.restoreSectionLocal), (l) => l.restoreSectionLocal);
  @override
  String get restoreSectionICloud =>
      _real(_long(super.restoreSectionICloud, original.restoreSectionICloud), (l) => l.restoreSectionICloud);
  @override
  String get restoreEmpty =>
      _real(_long(super.restoreEmpty, original.restoreEmpty), (l) => l.restoreEmpty);
  @override
  String get restoreEmptyReinstallHint =>
      _real(_long(super.restoreEmptyReinstallHint, original.restoreEmptyReinstallHint), (l) => l.restoreEmptyReinstallHint);
  @override
  String get restoreLoadFailed =>
      _real(_long(super.restoreLoadFailed, original.restoreLoadFailed), (l) => l.restoreLoadFailed);
  @override
  String get restoreSignInRequired =>
      _real(_long(super.restoreSignInRequired, original.restoreSignInRequired), (l) => l.restoreSignInRequired);
  @override
  String get restoreGoogleSignIn =>
      _real(_long(super.restoreGoogleSignIn, original.restoreGoogleSignIn), (l) => l.restoreGoogleSignIn);
  @override
  String get restoreTapToSignIn =>
      _real(_long(super.restoreTapToSignIn, original.restoreTapToSignIn), (l) => l.restoreTapToSignIn);
  @override
  String get restoreTapToRetry =>
      _real(_long(super.restoreTapToRetry, original.restoreTapToRetry), (l) => l.restoreTapToRetry);
  @override
  String get restoreICloudEmptyHint =>
      _real(_long(super.restoreICloudEmptyHint, original.restoreICloudEmptyHint), (l) => l.restoreICloudEmptyHint);
  @override
  String get restoreICloudSignIn =>
      _real(_long(super.restoreICloudSignIn, original.restoreICloudSignIn), (l) => l.restoreICloudSignIn);
  @override
  String get restoreICloudSignInHint =>
      _real(_long(super.restoreICloudSignInHint, original.restoreICloudSignInHint), (l) => l.restoreICloudSignInHint);
  @override
  String get restoreSwitchAccountTitle =>
      _real(_long(super.restoreSwitchAccountTitle, original.restoreSwitchAccountTitle), (l) => l.restoreSwitchAccountTitle);
  @override
  String get restoreSwitchAccountKeep =>
      _real(_long(super.restoreSwitchAccountKeep, original.restoreSwitchAccountKeep), (l) => l.restoreSwitchAccountKeep);
  @override
  String get restoreSwitchAccountUse =>
      _real(_long(super.restoreSwitchAccountUse, original.restoreSwitchAccountUse), (l) => l.restoreSwitchAccountUse);
  @override
  String get restoreThisVault =>
      _real(_long(super.restoreThisVault, original.restoreThisVault), (l) => l.restoreThisVault);
  @override
  String get restoreOtherVault =>
      _real(_long(super.restoreOtherVault, original.restoreOtherVault), (l) => l.restoreOtherVault);
  @override
  String get restorePickFile =>
      _real(_long(super.restorePickFile, original.restorePickFile), (l) => l.restorePickFile);
  @override
  String get restoreReadFailed =>
      _real(_long(super.restoreReadFailed, original.restoreReadFailed), (l) => l.restoreReadFailed);
  @override
  String get settingsRestoreFromBackup =>
      _real(_long(super.settingsRestoreFromBackup, original.settingsRestoreFromBackup), (l) => l.settingsRestoreFromBackup);
  @override
  String get settingsTimeoutImmediate =>
      _real(_long(super.settingsTimeoutImmediate, original.settingsTimeoutImmediate), (l) => l.settingsTimeoutImmediate);
  @override
  String get settingsBiometricUnlock =>
      _real(_long(super.settingsBiometricUnlock, original.settingsBiometricUnlock), (l) => l.settingsBiometricUnlock);
  @override
  String get settingsBiometricEnabled =>
      _real(_long(super.settingsBiometricEnabled, original.settingsBiometricEnabled), (l) => l.settingsBiometricEnabled);
  @override
  String get settingsBiometricDisabled =>
      _real(_long(super.settingsBiometricDisabled, original.settingsBiometricDisabled), (l) => l.settingsBiometricDisabled);
  @override
  String get settingsBiometricWeakFace =>
      _real(_long(super.settingsBiometricWeakFace, original.settingsBiometricWeakFace), (l) => l.settingsBiometricWeakFace);
  @override
  String get settingsAllowScreenshots =>
      _real(_long(super.settingsAllowScreenshots, original.settingsAllowScreenshots), (l) => l.settingsAllowScreenshots);
  @override
  String get settingsAllowScreenshotsDetail =>
      _real(_long(super.settingsAllowScreenshotsDetail, original.settingsAllowScreenshotsDetail), (l) => l.settingsAllowScreenshotsDetail);
  @override
  String get settingsAutofill =>
      _real(_long(super.settingsAutofill, original.settingsAutofill), (l) => l.settingsAutofill);
  @override
  String get settingsAutofillOn =>
      _real(_long(super.settingsAutofillOn, original.settingsAutofillOn), (l) => l.settingsAutofillOn);
  @override
  String get settingsAutofillOff =>
      _real(_long(super.settingsAutofillOff, original.settingsAutofillOff), (l) => l.settingsAutofillOff);
  @override
  String get settingsAutofillCopyCode =>
      _real(_long(super.settingsAutofillCopyCode, original.settingsAutofillCopyCode), (l) => l.settingsAutofillCopyCode);
  @override
  String get settingsAutofillCopyCodeDetail =>
      _real(_long(super.settingsAutofillCopyCodeDetail, original.settingsAutofillCopyCodeDetail), (l) => l.settingsAutofillCopyCodeDetail);
  @override
  String get settingsAutofillDialogTitle =>
      _real(_long(super.settingsAutofillDialogTitle, original.settingsAutofillDialogTitle), (l) => l.settingsAutofillDialogTitle);
  @override
  String get settingsAutofillStatusOn =>
      _real(_long(super.settingsAutofillStatusOn, original.settingsAutofillStatusOn), (l) => l.settingsAutofillStatusOn);
  @override
  String get settingsAutofillStatusOff =>
      _real(_long(super.settingsAutofillStatusOff, original.settingsAutofillStatusOff), (l) => l.settingsAutofillStatusOff);
  @override
  String get settingsAutofillRequirements =>
      _real(_long(super.settingsAutofillRequirements, original.settingsAutofillRequirements), (l) => l.settingsAutofillRequirements);
  @override
  String get settingsAutofillStatusOnIos =>
      _real(_long(super.settingsAutofillStatusOnIos, original.settingsAutofillStatusOnIos), (l) => l.settingsAutofillStatusOnIos);
  @override
  String get settingsAutofillStatusOffIos =>
      _real(_long(super.settingsAutofillStatusOffIos, original.settingsAutofillStatusOffIos), (l) => l.settingsAutofillStatusOffIos);
  @override
  String get settingsAutofillRequirementsIos =>
      _real(_long(super.settingsAutofillRequirementsIos, original.settingsAutofillRequirementsIos), (l) => l.settingsAutofillRequirementsIos);
  @override
  String get settingsAutofillOpenSettings =>
      _real(_long(super.settingsAutofillOpenSettings, original.settingsAutofillOpenSettings), (l) => l.settingsAutofillOpenSettings);
  @override
  String get settingsExportBackupNote =>
      _real(_long(super.settingsExportBackupNote, original.settingsExportBackupNote), (l) => l.settingsExportBackupNote);
  @override
  String get settingsExportBackupContinue =>
      _real(_long(super.settingsExportBackupContinue, original.settingsExportBackupContinue), (l) => l.settingsExportBackupContinue);
  @override
  String get settingsBackupInAppFolderTitle =>
      _real(_long(super.settingsBackupInAppFolderTitle, original.settingsBackupInAppFolderTitle), (l) => l.settingsBackupInAppFolderTitle);
  @override
  String get settingsBackupInAppFolderContent =>
      _real(_long(super.settingsBackupInAppFolderContent, original.settingsBackupInAppFolderContent), (l) => l.settingsBackupInAppFolderContent);
  @override
  String get settingsBackupInAppFolderOk =>
      _real(_long(super.settingsBackupInAppFolderOk, original.settingsBackupInAppFolderOk), (l) => l.settingsBackupInAppFolderOk);
  @override
  String get settingsChangePwdSuccessOldBackups =>
      _real(_long(super.settingsChangePwdSuccessOldBackups, original.settingsChangePwdSuccessOldBackups), (l) => l.settingsChangePwdSuccessOldBackups);
  @override
  String get settingsImportCsv =>
      _real(_long(super.settingsImportCsv, original.settingsImportCsv), (l) => l.settingsImportCsv);
  @override
  String get settingsImportCsvSources =>
      _real(_long(super.settingsImportCsvSources, original.settingsImportCsvSources), (l) => l.settingsImportCsvSources);
  @override
  String get settingsImportCsvUnrecognized =>
      _real(_long(super.settingsImportCsvUnrecognized, original.settingsImportCsvUnrecognized), (l) => l.settingsImportCsvUnrecognized);
  @override
  String get settingsImportEncryptedFile =>
      _real(_long(super.settingsImportEncryptedFile, original.settingsImportEncryptedFile), (l) => l.settingsImportEncryptedFile);
  @override
  String get settingsImportFilePasswordBitwarden =>
      _real(_long(super.settingsImportFilePasswordBitwarden, original.settingsImportFilePasswordBitwarden), (l) => l.settingsImportFilePasswordBitwarden);
  @override
  String get settingsImportFilePasswordKeePass =>
      _real(_long(super.settingsImportFilePasswordKeePass, original.settingsImportFilePasswordKeePass), (l) => l.settingsImportFilePasswordKeePass);
  @override
  String get settingsImportFilePasswordLabel =>
      _real(_long(super.settingsImportFilePasswordLabel, original.settingsImportFilePasswordLabel), (l) => l.settingsImportFilePasswordLabel);
  @override
  String get settingsImportFileWrongPassword =>
      _real(_long(super.settingsImportFileWrongPassword, original.settingsImportFileWrongPassword), (l) => l.settingsImportFileWrongPassword);
  @override
  String get settingsImportKeePassWrongPassword =>
      _real(_long(super.settingsImportKeePassWrongPassword, original.settingsImportKeePassWrongPassword), (l) => l.settingsImportKeePassWrongPassword);
  @override
  String get settingsImportKeyFile =>
      _real(_long(super.settingsImportKeyFile, original.settingsImportKeyFile), (l) => l.settingsImportKeyFile);
  @override
  String get settingsImportKeyFileNone =>
      _real(_long(super.settingsImportKeyFileNone, original.settingsImportKeyFileNone), (l) => l.settingsImportKeyFileNone);
  @override
  String get settingsImportKeyFileChoose =>
      _real(_long(super.settingsImportKeyFileChoose, original.settingsImportKeyFileChoose), (l) => l.settingsImportKeyFileChoose);
  @override
  String get settingsImportKeyFileRemove =>
      _real(_long(super.settingsImportKeyFileRemove, original.settingsImportKeyFileRemove), (l) => l.settingsImportKeyFileRemove);
  @override
  String get settingsBackupDirNotWritable =>
      _real(_long(super.settingsBackupDirNotWritable, original.settingsBackupDirNotWritable), (l) => l.settingsBackupDirNotWritable);
  @override
  String get settingsIosStopLocalBackup =>
      _real(_long(super.settingsIosStopLocalBackup, original.settingsIosStopLocalBackup), (l) => l.settingsIosStopLocalBackup);
  @override
  String get settingsIosStopLocalBackupTitle =>
      _real(_long(super.settingsIosStopLocalBackupTitle, original.settingsIosStopLocalBackupTitle), (l) => l.settingsIosStopLocalBackupTitle);
  @override
  String get settingsIosStopLocalBackupContent =>
      _real(_long(super.settingsIosStopLocalBackupContent, original.settingsIosStopLocalBackupContent), (l) => l.settingsIosStopLocalBackupContent);
  @override
  String get settingsIosStopLocalBackupNoCloud =>
      _real(_long(super.settingsIosStopLocalBackupNoCloud, original.settingsIosStopLocalBackupNoCloud), (l) => l.settingsIosStopLocalBackupNoCloud);
  @override
  String get settingsIosStopLocalBackupConfirm =>
      _real(_long(super.settingsIosStopLocalBackupConfirm, original.settingsIosStopLocalBackupConfirm), (l) => l.settingsIosStopLocalBackupConfirm);
  @override
  String get settingsIosLocalBackupStopped =>
      _real(_long(super.settingsIosLocalBackupStopped, original.settingsIosLocalBackupStopped), (l) => l.settingsIosLocalBackupStopped);
  @override
  String get settingsLicenses =>
      _real(_long(super.settingsLicenses, original.settingsLicenses), (l) => l.settingsLicenses);
  @override
  String get settingsFeedback =>
      _real(_long(super.settingsFeedback, original.settingsFeedback), (l) => l.settingsFeedback);
  @override
  String get settingsPrivacyPolicy =>
      _real(_long(super.settingsPrivacyPolicy, original.settingsPrivacyPolicy), (l) => l.settingsPrivacyPolicy);
  @override
  String get settingsComingSoon =>
      _real(_long(super.settingsComingSoon, original.settingsComingSoon), (l) => l.settingsComingSoon);
  @override
  String get settingsOpenLinkFailed =>
      _real(_long(super.settingsOpenLinkFailed, original.settingsOpenLinkFailed), (l) => l.settingsOpenLinkFailed);
  @override
  String get vaultDetailSectionPasswordHistory =>
      _real(_long(super.vaultDetailSectionPasswordHistory, original.vaultDetailSectionPasswordHistory), (l) => l.vaultDetailSectionPasswordHistory);
  @override
  String get vaultDetailPasswordHistoryHide =>
      _real(_long(super.vaultDetailPasswordHistoryHide, original.vaultDetailPasswordHistoryHide), (l) => l.vaultDetailPasswordHistoryHide);
  @override
  String get vaultListQuickCopyCopyTotpCode =>
      _real(_long(super.vaultListQuickCopyCopyTotpCode, original.vaultListQuickCopyCopyTotpCode), (l) => l.vaultListQuickCopyCopyTotpCode);
  @override
  String get vaultListQuickCopyLabelTotpCode =>
      _real(_long(super.vaultListQuickCopyLabelTotpCode, original.vaultListQuickCopyLabelTotpCode), (l) => l.vaultListQuickCopyLabelTotpCode);
  @override
  String get vaultListEmptyRestoreHint =>
      _real(_long(super.vaultListEmptyRestoreHint, original.vaultListEmptyRestoreHint), (l) => l.vaultListEmptyRestoreHint);
  @override
  String get vaultTotpPermissionDeniedTitle =>
      _real(_long(super.vaultTotpPermissionDeniedTitle, original.vaultTotpPermissionDeniedTitle), (l) => l.vaultTotpPermissionDeniedTitle);
  @override
  String get vaultTotpPermissionDeniedBody =>
      _real(_long(super.vaultTotpPermissionDeniedBody, original.vaultTotpPermissionDeniedBody), (l) => l.vaultTotpPermissionDeniedBody);
  @override
  String get vaultTotpCameraErrorTitle =>
      _real(_long(super.vaultTotpCameraErrorTitle, original.vaultTotpCameraErrorTitle), (l) => l.vaultTotpCameraErrorTitle);
  @override
  String get vaultTotpCameraErrorBody =>
      _real(_long(super.vaultTotpCameraErrorBody, original.vaultTotpCameraErrorBody), (l) => l.vaultTotpCameraErrorBody);
  @override
  String get vaultTotpOpenSettings =>
      _real(_long(super.vaultTotpOpenSettings, original.vaultTotpOpenSettings), (l) => l.vaultTotpOpenSettings);
  @override
  String get vaultTotpOpenSettingsFailed =>
      _real(_long(super.vaultTotpOpenSettingsFailed, original.vaultTotpOpenSettingsFailed), (l) => l.vaultTotpOpenSettingsFailed);
  @override
  String get vaultA11yShow =>
      _real(_long(super.vaultA11yShow, original.vaultA11yShow), (l) => l.vaultA11yShow);
  @override
  String get vaultA11yHide =>
      _real(_long(super.vaultA11yHide, original.vaultA11yHide), (l) => l.vaultA11yHide);
  @override
  String get vaultA11yOpenUrl =>
      _real(_long(super.vaultA11yOpenUrl, original.vaultA11yOpenUrl), (l) => l.vaultA11yOpenUrl);
  @override
  String get vaultA11yFavorite =>
      _real(_long(super.vaultA11yFavorite, original.vaultA11yFavorite), (l) => l.vaultA11yFavorite);
  @override
  String get vaultA11yUnfavorite =>
      _real(_long(super.vaultA11yUnfavorite, original.vaultA11yUnfavorite), (l) => l.vaultA11yUnfavorite);
  @override
  String get vaultA11ySearch =>
      _real(_long(super.vaultA11ySearch, original.vaultA11ySearch), (l) => l.vaultA11ySearch);
  @override
  String get vaultA11yLock =>
      _real(_long(super.vaultA11yLock, original.vaultA11yLock), (l) => l.vaultA11yLock);
  @override
  String get vaultA11yBack =>
      _real(_long(super.vaultA11yBack, original.vaultA11yBack), (l) => l.vaultA11yBack);
  @override
  String get vaultA11yGeneratePassword =>
      _real(_long(super.vaultA11yGeneratePassword, original.vaultA11yGeneratePassword), (l) => l.vaultA11yGeneratePassword);
  @override
  String get vaultA11yNewItem =>
      _real(_long(super.vaultA11yNewItem, original.vaultA11yNewItem), (l) => l.vaultA11yNewItem);
  @override
  String get vaultA11yScanQr =>
      _real(_long(super.vaultA11yScanQr, original.vaultA11yScanQr), (l) => l.vaultA11yScanQr);
  @override
  String get vaultA11yRemove =>
      _real(_long(super.vaultA11yRemove, original.vaultA11yRemove), (l) => l.vaultA11yRemove);
  @override
  String get catA11yReorder =>
      _real(_long(super.catA11yReorder, original.catA11yReorder), (l) => l.catA11yReorder);
  @override
  String get vaultListFilterFavorites =>
      _real(_long(super.vaultListFilterFavorites, original.vaultListFilterFavorites), (l) => l.vaultListFilterFavorites);
  @override
  String get vaultListRecentlyUsed =>
      _real(_long(super.vaultListRecentlyUsed, original.vaultListRecentlyUsed), (l) => l.vaultListRecentlyUsed);
  @override
  String get vaultA11ySort =>
      _real(_long(super.vaultA11ySort, original.vaultA11ySort), (l) => l.vaultA11ySort);
  @override
  String get vaultA11yRefresh =>
      _real(_long(super.vaultA11yRefresh, original.vaultA11yRefresh), (l) => l.vaultA11yRefresh);
  @override
  String get vaultDetailTotpCode =>
      _real(_long(super.vaultDetailTotpCode, original.vaultDetailTotpCode), (l) => l.vaultDetailTotpCode);
  @override
  String get settingsSectionVault =>
      _real(_long(super.settingsSectionVault, original.settingsSectionVault), (l) => l.settingsSectionVault);
  @override
  String get settingsSectionBackupSync =>
      _real(_long(super.settingsSectionBackupSync, original.settingsSectionBackupSync), (l) => l.settingsSectionBackupSync);
  @override
  String get settingsBackupLocalGroup =>
      _real(_long(super.settingsBackupLocalGroup, original.settingsBackupLocalGroup), (l) => l.settingsBackupLocalGroup);
  @override
  String get settingsBackupCloudGroup =>
      _real(_long(super.settingsBackupCloudGroup, original.settingsBackupCloudGroup), (l) => l.settingsBackupCloudGroup);
  @override
  String get settingsDataTransfer =>
      _real(_long(super.settingsDataTransfer, original.settingsDataTransfer), (l) => l.settingsDataTransfer);
  @override
  String get genA11yHistory =>
      _real(_long(super.genA11yHistory, original.genA11yHistory), (l) => l.genA11yHistory);
  @override
  String get settingsAppearance =>
      _real(_long(super.settingsAppearance, original.settingsAppearance), (l) => l.settingsAppearance);
  @override
  String get appearanceTitle =>
      _real(_long(super.appearanceTitle, original.appearanceTitle), (l) => l.appearanceTitle);
  @override
  String get themeModeSystem =>
      _real(_long(super.themeModeSystem, original.themeModeSystem), (l) => l.themeModeSystem);
  @override
  String get themeModeLight =>
      _real(_long(super.themeModeLight, original.themeModeLight), (l) => l.themeModeLight);
  @override
  String get themeModeDark =>
      _real(_long(super.themeModeDark, original.themeModeDark), (l) => l.themeModeDark);
  @override
  String get syncNameSeparator =>
      _real(_long(super.syncNameSeparator, original.syncNameSeparator), (l) => l.syncNameSeparator);
  @override
  String get syncedJustNow =>
      _real(_long(super.syncedJustNow, original.syncedJustNow), (l) => l.syncedJustNow);
  @override
  String get syncLinkOffline =>
      _real(_long(super.syncLinkOffline, original.syncLinkOffline), (l) => l.syncLinkOffline);
  @override
  String get syncLinkConnecting =>
      _real(_long(super.syncLinkConnecting, original.syncLinkConnecting), (l) => l.syncLinkConnecting);
  @override
  String get syncLinkConnected =>
      _real(_long(super.syncLinkConnected, original.syncLinkConnected), (l) => l.syncLinkConnected);
  @override
  String get syncLinkPeerLocked =>
      _real(_long(super.syncLinkPeerLocked, original.syncLinkPeerLocked), (l) => l.syncLinkPeerLocked);
  @override
  String get syncLinkPeerTooOld =>
      _real(_long(super.syncLinkPeerTooOld, original.syncLinkPeerTooOld), (l) => l.syncLinkPeerTooOld);
  @override
  String get syncLinkSelfTooOld =>
      _real(_long(super.syncLinkSelfTooOld, original.syncLinkSelfTooOld), (l) => l.syncLinkSelfTooOld);
  @override
  String get syncLinkSyncing =>
      _real(_long(super.syncLinkSyncing, original.syncLinkSyncing), (l) => l.syncLinkSyncing);
  @override
  String get syncHintSelfTooOld =>
      _real(_long(super.syncHintSelfTooOld, original.syncHintSelfTooOld), (l) => l.syncHintSelfTooOld);
  @override
  String get syncUnnamedDevice =>
      _real(_long(super.syncUnnamedDevice, original.syncUnnamedDevice), (l) => l.syncUnnamedDevice);
  @override
  String get syncErrBadCodeTitle =>
      _real(_long(super.syncErrBadCodeTitle, original.syncErrBadCodeTitle), (l) => l.syncErrBadCodeTitle);
  @override
  String get syncErrBadCodeBody =>
      _real(_long(super.syncErrBadCodeBody, original.syncErrBadCodeBody), (l) => l.syncErrBadCodeBody);
  @override
  String get syncErrExpiredTitle =>
      _real(_long(super.syncErrExpiredTitle, original.syncErrExpiredTitle), (l) => l.syncErrExpiredTitle);
  @override
  String get syncErrExpiredBody =>
      _real(_long(super.syncErrExpiredBody, original.syncErrExpiredBody), (l) => l.syncErrExpiredBody);
  @override
  String get syncErrUnreachableBody =>
      _real(_long(super.syncErrUnreachableBody, original.syncErrUnreachableBody), (l) => l.syncErrUnreachableBody);
  @override
  String get syncErrRejectedTitle =>
      _real(_long(super.syncErrRejectedTitle, original.syncErrRejectedTitle), (l) => l.syncErrRejectedTitle);
  @override
  String get syncErrNotMergedTitle =>
      _real(_long(super.syncErrNotMergedTitle, original.syncErrNotMergedTitle), (l) => l.syncErrNotMergedTitle);
  @override
  String get syncErrPeerTooOldTitle =>
      _real(_long(super.syncErrPeerTooOldTitle, original.syncErrPeerTooOldTitle), (l) => l.syncErrPeerTooOldTitle);
  @override
  String get syncErrSelfTooOldTitle =>
      _real(_long(super.syncErrSelfTooOldTitle, original.syncErrSelfTooOldTitle), (l) => l.syncErrSelfTooOldTitle);
  @override
  String get syncErrNoPermissionTitle =>
      _real(_long(super.syncErrNoPermissionTitle, original.syncErrNoPermissionTitle), (l) => l.syncErrNoPermissionTitle);
  @override
  String get syncErrNoPermissionBody =>
      _real(_long(super.syncErrNoPermissionBody, original.syncErrNoPermissionBody), (l) => l.syncErrNoPermissionBody);
  @override
  String get syncErrFailedTitle =>
      _real(_long(super.syncErrFailedTitle, original.syncErrFailedTitle), (l) => l.syncErrFailedTitle);
  @override
  String get syncErrFailedBody =>
      _real(_long(super.syncErrFailedBody, original.syncErrFailedBody), (l) => l.syncErrFailedBody);
  @override
  String get syncSendTooLong =>
      _real(_long(super.syncSendTooLong, original.syncSendTooLong), (l) => l.syncSendTooLong);
  @override
  String get syncSendEmpty =>
      _real(_long(super.syncSendEmpty, original.syncSendEmpty), (l) => l.syncSendEmpty);
  @override
  String get syncSendOffline =>
      _real(_long(super.syncSendOffline, original.syncSendOffline), (l) => l.syncSendOffline);
  @override
  String get syncTitle =>
      _real(_long(super.syncTitle, original.syncTitle), (l) => l.syncTitle);
  @override
  String get syncNow =>
      _real(_long(super.syncNow, original.syncNow), (l) => l.syncNow);
  @override
  String get syncNowFailed =>
      _real(_long(super.syncNowFailed, original.syncNowFailed), (l) => l.syncNowFailed);
  @override
  String get syncNowDone =>
      _real(_long(super.syncNowDone, original.syncNowDone), (l) => l.syncNowDone);
  @override
  String get syncOtherDevices =>
      _real(_long(super.syncOtherDevices, original.syncOtherDevices), (l) => l.syncOtherDevices);
  @override
  String get syncPairedDevices =>
      _real(_long(super.syncPairedDevices, original.syncPairedDevices), (l) => l.syncPairedDevices);
  @override
  String get syncClipboard =>
      _real(_long(super.syncClipboard, original.syncClipboard), (l) => l.syncClipboard);
  @override
  String get syncClipboardOnNone =>
      _real(_long(super.syncClipboardOnNone, original.syncClipboardOnNone), (l) => l.syncClipboardOnNone);
  @override
  String get syncClipboardOff =>
      _real(_long(super.syncClipboardOff, original.syncClipboardOff), (l) => l.syncClipboardOff);
  @override
  String get syncHowTitle =>
      _real(_long(super.syncHowTitle, original.syncHowTitle), (l) => l.syncHowTitle);
  @override
  String get syncHowBody =>
      _real(_long(super.syncHowBody, original.syncHowBody), (l) => l.syncHowBody);
  @override
  String get syncScanToPair =>
      _real(_long(super.syncScanToPair, original.syncScanToPair), (l) => l.syncScanToPair);
  @override
  String get syncShowMyCode =>
      _real(_long(super.syncShowMyCode, original.syncShowMyCode), (l) => l.syncShowMyCode);
  @override
  String get syncEmptyTitle =>
      _real(_long(super.syncEmptyTitle, original.syncEmptyTitle), (l) => l.syncEmptyTitle);
  @override
  String get syncEmptyBody =>
      _real(_long(super.syncEmptyBody, original.syncEmptyBody), (l) => l.syncEmptyBody);
  @override
  String get syncEmptyStep1 =>
      _real(_long(super.syncEmptyStep1, original.syncEmptyStep1), (l) => l.syncEmptyStep1);
  @override
  String get syncEmptyStep1Body =>
      _real(_long(super.syncEmptyStep1Body, original.syncEmptyStep1Body), (l) => l.syncEmptyStep1Body);
  @override
  String get syncEmptyStep2Body =>
      _real(_long(super.syncEmptyStep2Body, original.syncEmptyStep2Body), (l) => l.syncEmptyStep2Body);
  @override
  String get syncEmptyStep3 =>
      _real(_long(super.syncEmptyStep3, original.syncEmptyStep3), (l) => l.syncEmptyStep3);
  @override
  String get syncEmptyStep3Body =>
      _real(_long(super.syncEmptyStep3Body, original.syncEmptyStep3Body), (l) => l.syncEmptyStep3Body);
  @override
  String get syncUndoTitle =>
      _real(_long(super.syncUndoTitle, original.syncUndoTitle), (l) => l.syncUndoTitle);
  @override
  String get syncUndoConfirm =>
      _real(_long(super.syncUndoConfirm, original.syncUndoConfirm), (l) => l.syncUndoConfirm);
  @override
  String get syncUndoDone =>
      _real(_long(super.syncUndoDone, original.syncUndoDone), (l) => l.syncUndoDone);
  @override
  String get syncPausedTitle =>
      _real(_long(super.syncPausedTitle, original.syncPausedTitle), (l) => l.syncPausedTitle);
  @override
  String get syncPausedBody =>
      _real(_long(super.syncPausedBody, original.syncPausedBody), (l) => l.syncPausedBody);
  @override
  String get syncPausedPush =>
      _real(_long(super.syncPausedPush, original.syncPausedPush), (l) => l.syncPausedPush);
  @override
  String get syncPausedPushConfirm =>
      _real(_long(super.syncPausedPushConfirm, original.syncPausedPushConfirm), (l) => l.syncPausedPushConfirm);
  @override
  String get syncPausedOnlyHere =>
      _real(_long(super.syncPausedOnlyHere, original.syncPausedOnlyHere), (l) => l.syncPausedOnlyHere);
  @override
  String get syncPausedOnlyHereBody =>
      _real(_long(super.syncPausedOnlyHereBody, original.syncPausedOnlyHereBody), (l) => l.syncPausedOnlyHereBody);
  @override
  String get syncPausedOnlyHereConfirm =>
      _real(_long(super.syncPausedOnlyHereConfirm, original.syncPausedOnlyHereConfirm), (l) => l.syncPausedOnlyHereConfirm);
  @override
  String get syncProblemUnavailable =>
      _real(_long(super.syncProblemUnavailable, original.syncProblemUnavailable), (l) => l.syncProblemUnavailable);
  @override
  String get syncOpenSettings =>
      _real(_long(super.syncOpenSettings, original.syncOpenSettings), (l) => l.syncOpenSettings);
  @override
  String get syncOpenSettingsFailed =>
      _real(_long(super.syncOpenSettingsFailed, original.syncOpenSettingsFailed), (l) => l.syncOpenSettingsFailed);
  @override
  String get syncDeviceTitle =>
      _real(_long(super.syncDeviceTitle, original.syncDeviceTitle), (l) => l.syncDeviceTitle);
  @override
  String get syncConnect =>
      _real(_long(super.syncConnect, original.syncConnect), (l) => l.syncConnect);
  @override
  String get syncRename =>
      _real(_long(super.syncRename, original.syncRename), (l) => l.syncRename);
  @override
  String get syncRenameTitle =>
      _real(_long(super.syncRenameTitle, original.syncRenameTitle), (l) => l.syncRenameTitle);
  @override
  String get syncRenameNote =>
      _real(_long(super.syncRenameNote, original.syncRenameNote), (l) => l.syncRenameNote);
  @override
  String get syncVaultSwitch =>
      _real(_long(super.syncVaultSwitch, original.syncVaultSwitch), (l) => l.syncVaultSwitch);
  @override
  String get syncVaultSwitchBody =>
      _real(_long(super.syncVaultSwitchBody, original.syncVaultSwitchBody), (l) => l.syncVaultSwitchBody);
  @override
  String get syncClipboardSwitch =>
      _real(_long(super.syncClipboardSwitch, original.syncClipboardSwitch), (l) => l.syncClipboardSwitch);
  @override
  String get syncClipboardSwitchBody =>
      _real(_long(super.syncClipboardSwitchBody, original.syncClipboardSwitchBody), (l) => l.syncClipboardSwitchBody);
  @override
  String get syncLastSync =>
      _real(_long(super.syncLastSync, original.syncLastSync), (l) => l.syncLastSync);
  @override
  String get syncLastSyncNever =>
      _real(_long(super.syncLastSyncNever, original.syncLastSyncNever), (l) => l.syncLastSyncNever);
  @override
  String get syncPairedAt =>
      _real(_long(super.syncPairedAt, original.syncPairedAt), (l) => l.syncPairedAt);
  @override
  String get syncPairedAtBody =>
      _real(_long(super.syncPairedAtBody, original.syncPairedAtBody), (l) => l.syncPairedAtBody);
  @override
  String get syncRemoveNote =>
      _real(_long(super.syncRemoveNote, original.syncRemoveNote), (l) => l.syncRemoveNote);
  @override
  String get syncRemove =>
      _real(_long(super.syncRemove, original.syncRemove), (l) => l.syncRemove);
  @override
  String get syncRemoveConfirm =>
      _real(_long(super.syncRemoveConfirm, original.syncRemoveConfirm), (l) => l.syncRemoveConfirm);
  @override
  String get syncTroubleLink =>
      _real(_long(super.syncTroubleLink, original.syncTroubleLink), (l) => l.syncTroubleLink);
  @override
  String get syncScanTitle =>
      _real(_long(super.syncScanTitle, original.syncScanTitle), (l) => l.syncScanTitle);
  @override
  String get syncScanHint =>
      _real(_long(super.syncScanHint, original.syncScanHint), (l) => l.syncScanHint);
  @override
  String get syncScanCameraDenied =>
      _real(_long(super.syncScanCameraDenied, original.syncScanCameraDenied), (l) => l.syncScanCameraDenied);
  @override
  String get syncScanCameraError =>
      _real(_long(super.syncScanCameraError, original.syncScanCameraError), (l) => l.syncScanCameraError);
  @override
  String get syncTorch =>
      _real(_long(super.syncTorch, original.syncTorch), (l) => l.syncTorch);
  @override
  String get syncPairTitle =>
      _real(_long(super.syncPairTitle, original.syncPairTitle), (l) => l.syncPairTitle);
  @override
  String get syncPairConnecting =>
      _real(_long(super.syncPairConnecting, original.syncPairConnecting), (l) => l.syncPairConnecting);
  @override
  String get syncPairKeepOpen =>
      _real(_long(super.syncPairKeepOpen, original.syncPairKeepOpen), (l) => l.syncPairKeepOpen);
  @override
  String get syncPairTargetComputer =>
      _real(_long(super.syncPairTargetComputer, original.syncPairTargetComputer), (l) => l.syncPairTargetComputer);
  @override
  String get syncPairTargetPhone =>
      _real(_long(super.syncPairTargetPhone, original.syncPairTargetPhone), (l) => l.syncPairTargetPhone);
  @override
  String get syncPairAfter =>
      _real(_long(super.syncPairAfter, original.syncPairAfter), (l) => l.syncPairAfter);
  @override
  String get syncPairMergeTitle =>
      _real(_long(super.syncPairMergeTitle, original.syncPairMergeTitle), (l) => l.syncPairMergeTitle);
  @override
  String get syncPairMergeBody =>
      _real(_long(super.syncPairMergeBody, original.syncPairMergeBody), (l) => l.syncPairMergeBody);
  @override
  String get syncPairMasterTitle =>
      _real(_long(super.syncPairMasterTitle, original.syncPairMasterTitle), (l) => l.syncPairMasterTitle);
  @override
  String get syncPairMasterBody =>
      _real(_long(super.syncPairMasterBody, original.syncPairMasterBody), (l) => l.syncPairMasterBody);
  @override
  String get syncPairSecureTitle =>
      _real(_long(super.syncPairSecureTitle, original.syncPairSecureTitle), (l) => l.syncPairSecureTitle);
  @override
  String get syncPairSecureBody =>
      _real(_long(super.syncPairSecureBody, original.syncPairSecureBody), (l) => l.syncPairSecureBody);
  @override
  String get syncPairSameCode =>
      _real(_long(super.syncPairSameCode, original.syncPairSameCode), (l) => l.syncPairSameCode);
  @override
  String get syncPairConfirmFace =>
      _real(_long(super.syncPairConfirmFace, original.syncPairConfirmFace), (l) => l.syncPairConfirmFace);
  @override
  String get syncPairConfirmTouch =>
      _real(_long(super.syncPairConfirmTouch, original.syncPairConfirmTouch), (l) => l.syncPairConfirmTouch);
  @override
  String get syncPairConfirmBiometric =>
      _real(_long(super.syncPairConfirmBiometric, original.syncPairConfirmBiometric), (l) => l.syncPairConfirmBiometric);
  @override
  String get syncPairConfirmPassword =>
      _real(_long(super.syncPairConfirmPassword, original.syncPairConfirmPassword), (l) => l.syncPairConfirmPassword);
  @override
  String get syncPairNotVerified =>
      _real(_long(super.syncPairNotVerified, original.syncPairNotVerified), (l) => l.syncPairNotVerified);
  @override
  String get syncPairCodeTitle =>
      _real(_long(super.syncPairCodeTitle, original.syncPairCodeTitle), (l) => l.syncPairCodeTitle);
  @override
  String get syncPairCodeSame =>
      _real(_long(super.syncPairCodeSame, original.syncPairCodeSame), (l) => l.syncPairCodeSame);
  @override
  String get syncPairCodeDifferent =>
      _real(_long(super.syncPairCodeDifferent, original.syncPairCodeDifferent), (l) => l.syncPairCodeDifferent);
  @override
  String get syncPairWaitingBody =>
      _real(_long(super.syncPairWaitingBody, original.syncPairWaitingBody), (l) => l.syncPairWaitingBody);
  @override
  String get syncMerging =>
      _real(_long(super.syncMerging, original.syncMerging), (l) => l.syncMerging);
  @override
  String get syncDoneBody =>
      _real(_long(super.syncDoneBody, original.syncDoneBody), (l) => l.syncDoneBody);
  @override
  String get syncPairRescan =>
      _real(_long(super.syncPairRescan, original.syncPairRescan), (l) => l.syncPairRescan);
  @override
  String get syncPairNewCode =>
      _real(_long(super.syncPairNewCode, original.syncPairNewCode), (l) => l.syncPairNewCode);
  @override
  String get syncShowCodeTitle =>
      _real(_long(super.syncShowCodeTitle, original.syncShowCodeTitle), (l) => l.syncShowCodeTitle);
  @override
  String get syncShowCodeBody =>
      _real(_long(super.syncShowCodeBody, original.syncShowCodeBody), (l) => l.syncShowCodeBody);
  @override
  String get syncShowCodeA11y =>
      _real(_long(super.syncShowCodeA11y, original.syncShowCodeA11y), (l) => l.syncShowCodeA11y);
  @override
  String get syncMergeTitle =>
      _real(_long(super.syncMergeTitle, original.syncMergeTitle), (l) => l.syncMergeTitle);
  @override
  String get syncMergeGainPhone =>
      _real(_long(super.syncMergeGainPhone, original.syncMergeGainPhone), (l) => l.syncMergeGainPhone);
  @override
  String get syncMergeGainComputer =>
      _real(_long(super.syncMergeGainComputer, original.syncMergeGainComputer), (l) => l.syncMergeGainComputer);
  @override
  String get syncMergeGainPeer =>
      _real(_long(super.syncMergeGainPeer, original.syncMergeGainPeer), (l) => l.syncMergeGainPeer);
  @override
  String get syncMergeSame =>
      _real(_long(super.syncMergeSame, original.syncMergeSame), (l) => l.syncMergeSame);
  @override
  String get syncMergeSimilar =>
      _real(_long(super.syncMergeSimilar, original.syncMergeSimilar), (l) => l.syncMergeSimilar);
  @override
  String get syncMergeRemoved =>
      _real(_long(super.syncMergeRemoved, original.syncMergeRemoved), (l) => l.syncMergeRemoved);
  @override
  String get syncMergeRemovedBody =>
      _real(_long(super.syncMergeRemovedBody, original.syncMergeRemovedBody), (l) => l.syncMergeRemovedBody);
  @override
  String get syncMergeRemovedPhone =>
      _real(_long(super.syncMergeRemovedPhone, original.syncMergeRemovedPhone), (l) => l.syncMergeRemovedPhone);
  @override
  String get syncMergeRemovedComputer =>
      _real(_long(super.syncMergeRemovedComputer, original.syncMergeRemovedComputer), (l) => l.syncMergeRemovedComputer);
  @override
  String get syncMergeKeep =>
      _real(_long(super.syncMergeKeep, original.syncMergeKeep), (l) => l.syncMergeKeep);
  @override
  String get syncMergeDiffPassword =>
      _real(_long(super.syncMergeDiffPassword, original.syncMergeDiffPassword), (l) => l.syncMergeDiffPassword);
  @override
  String get syncMergeDiffWebsite =>
      _real(_long(super.syncMergeDiffWebsite, original.syncMergeDiffWebsite), (l) => l.syncMergeDiffWebsite);
  @override
  String get syncMergeDiffUsername =>
      _real(_long(super.syncMergeDiffUsername, original.syncMergeDiffUsername), (l) => l.syncMergeDiffUsername);
  @override
  String get syncMergeSnapshot =>
      _real(_long(super.syncMergeSnapshot, original.syncMergeSnapshot), (l) => l.syncMergeSnapshot);
  @override
  String get syncMergeStart =>
      _real(_long(super.syncMergeStart, original.syncMergeStart), (l) => l.syncMergeStart);
  @override
  String get syncMergeLater =>
      _real(_long(super.syncMergeLater, original.syncMergeLater), (l) => l.syncMergeLater);
  @override
  String get syncClipToComputer =>
      _real(_long(super.syncClipToComputer, original.syncClipToComputer), (l) => l.syncClipToComputer);
  @override
  String get syncClipToPhone =>
      _real(_long(super.syncClipToPhone, original.syncClipToPhone), (l) => l.syncClipToPhone);
  @override
  String get syncClipToDevices =>
      _real(_long(super.syncClipToDevices, original.syncClipToDevices), (l) => l.syncClipToDevices);
  @override
  String get syncClipToHint =>
      _real(_long(super.syncClipToHint, original.syncClipToHint), (l) => l.syncClipToHint);
  @override
  String get syncClipToComputerHint =>
      _real(_long(super.syncClipToComputerHint, original.syncClipToComputerHint), (l) => l.syncClipToComputerHint);
  @override
  String get syncClipAllDevices =>
      _real(_long(super.syncClipAllDevices, original.syncClipAllDevices), (l) => l.syncClipAllDevices);
  @override
  String get syncClipPick =>
      _real(_long(super.syncClipPick, original.syncClipPick), (l) => l.syncClipPick);
  @override
  String get syncClipPasteSend =>
      _real(_long(super.syncClipPasteSend, original.syncClipPasteSend), (l) => l.syncClipPasteSend);
  @override
  String get syncClipRecent =>
      _real(_long(super.syncClipRecent, original.syncClipRecent), (l) => l.syncClipRecent);
  @override
  String get syncClipRecentNote =>
      _real(_long(super.syncClipRecentNote, original.syncClipRecentNote), (l) => l.syncClipRecentNote);
  @override
  String get syncClipRecentEmpty =>
      _real(_long(super.syncClipRecentEmpty, original.syncClipRecentEmpty), (l) => l.syncClipRecentEmpty);
  @override
  String get syncClipClear =>
      _real(_long(super.syncClipClear, original.syncClipClear), (l) => l.syncClipClear);
  @override
  String get syncClipThisPhone =>
      _real(_long(super.syncClipThisPhone, original.syncClipThisPhone), (l) => l.syncClipThisPhone);
  @override
  String get syncClipCopied =>
      _real(_long(super.syncClipCopied, original.syncClipCopied), (l) => l.syncClipCopied);
  @override
  String get syncClipLimit =>
      _real(_long(super.syncClipLimit, original.syncClipLimit), (l) => l.syncClipLimit);
  @override
  String get syncClipSwitch =>
      _real(_long(super.syncClipSwitch, original.syncClipSwitch), (l) => l.syncClipSwitch);
  @override
  String get syncClipOffTitle =>
      _real(_long(super.syncClipOffTitle, original.syncClipOffTitle), (l) => l.syncClipOffTitle);
  @override
  String get syncClipOffBody =>
      _real(_long(super.syncClipOffBody, original.syncClipOffBody), (l) => l.syncClipOffBody);
  @override
  String get syncClipOffPrivacy =>
      _real(_long(super.syncClipOffPrivacy, original.syncClipOffPrivacy), (l) => l.syncClipOffPrivacy);
  @override
  String get syncClipChoose =>
      _real(_long(super.syncClipChoose, original.syncClipChoose), (l) => l.syncClipChoose);
  @override
  String get syncClipNoPeer =>
      _real(_long(super.syncClipNoPeer, original.syncClipNoPeer), (l) => l.syncClipNoPeer);
  @override
  String get syncSendTitle =>
      _real(_long(super.syncSendTitle, original.syncSendTitle), (l) => l.syncSendTitle);
  @override
  String get syncSendBody =>
      _real(_long(super.syncSendBody, original.syncSendBody), (l) => l.syncSendBody);
  @override
  String get syncSendPassword =>
      _real(_long(super.syncSendPassword, original.syncSendPassword), (l) => l.syncSendPassword);
  @override
  String get syncSendCode =>
      _real(_long(super.syncSendCode, original.syncSendCode), (l) => l.syncSendCode);
  @override
  String get syncSendUsername =>
      _real(_long(super.syncSendUsername, original.syncSendUsername), (l) => l.syncSendUsername);
  @override
  String get syncSend =>
      _real(_long(super.syncSend, original.syncSend), (l) => l.syncSend);
  @override
  String get syncSendNothing =>
      _real(_long(super.syncSendNothing, original.syncSendNothing), (l) => l.syncSendNothing);
  @override
  String get syncSendNoPeer =>
      _real(_long(super.syncSendNoPeer, original.syncSendNoPeer), (l) => l.syncSendNoPeer);
  @override
  String get syncClose =>
      _real(_long(super.syncClose, original.syncClose), (l) => l.syncClose);
  @override
  String get syncTroubleComputer =>
      _real(_long(super.syncTroubleComputer, original.syncTroubleComputer), (l) => l.syncTroubleComputer);
  @override
  String get syncTroublePhone =>
      _real(_long(super.syncTroublePhone, original.syncTroublePhone), (l) => l.syncTroublePhone);
  @override
  String get syncTroubleSteps =>
      _real(_long(super.syncTroubleSteps, original.syncTroubleSteps), (l) => l.syncTroubleSteps);
  @override
  String get syncTroubleWifi =>
      _real(_long(super.syncTroubleWifi, original.syncTroubleWifi), (l) => l.syncTroubleWifi);
  @override
  String get syncTroubleWifiBody =>
      _real(_long(super.syncTroubleWifiBody, original.syncTroubleWifiBody), (l) => l.syncTroubleWifiBody);
  @override
  String get syncTroubleOpenComputer =>
      _real(_long(super.syncTroubleOpenComputer, original.syncTroubleOpenComputer), (l) => l.syncTroubleOpenComputer);
  @override
  String get syncTroubleOpenComputerBody =>
      _real(_long(super.syncTroubleOpenComputerBody, original.syncTroubleOpenComputerBody), (l) => l.syncTroubleOpenComputerBody);
  @override
  String get syncTroubleOpenPhone =>
      _real(_long(super.syncTroubleOpenPhone, original.syncTroubleOpenPhone), (l) => l.syncTroubleOpenPhone);
  @override
  String get syncTroubleOpenPhoneBody =>
      _real(_long(super.syncTroubleOpenPhoneBody, original.syncTroubleOpenPhoneBody), (l) => l.syncTroubleOpenPhoneBody);
  @override
  String get syncTroublePermission =>
      _real(_long(super.syncTroublePermission, original.syncTroublePermission), (l) => l.syncTroublePermission);
  @override
  String get syncTroublePermissionBody =>
      _real(_long(super.syncTroublePermissionBody, original.syncTroublePermissionBody), (l) => l.syncTroublePermissionBody);
  @override
  String get syncTroubleRetry =>
      _real(_long(super.syncTroubleRetry, original.syncTroubleRetry), (l) => l.syncTroubleRetry);
  @override
  String get syncTroubleManualComputer =>
      _real(_long(super.syncTroubleManualComputer, original.syncTroubleManualComputer), (l) => l.syncTroubleManualComputer);
  @override
  String get syncTroubleManualPhone =>
      _real(_long(super.syncTroubleManualPhone, original.syncTroubleManualPhone), (l) => l.syncTroubleManualPhone);
  @override
  String get syncAddressLabel =>
      _real(_long(super.syncAddressLabel, original.syncAddressLabel), (l) => l.syncAddressLabel);
  @override
  String get syncAddressHint =>
      _real(_long(super.syncAddressHint, original.syncAddressHint), (l) => l.syncAddressHint);
  @override
  String get syncAddressBody =>
      _real(_long(super.syncAddressBody, original.syncAddressBody), (l) => l.syncAddressBody);
  @override
  String get syncAddressInvalid =>
      _real(_long(super.syncAddressInvalid, original.syncAddressInvalid), (l) => l.syncAddressInvalid);
  @override
  String get syncAddressFailed =>
      _real(_long(super.syncAddressFailed, original.syncAddressFailed), (l) => l.syncAddressFailed);
  @override
  String get syncDesktopAdd =>
      _real(_long(super.syncDesktopAdd, original.syncDesktopAdd), (l) => l.syncDesktopAdd);
  @override
  String get syncDesktopIntro =>
      _real(_long(super.syncDesktopIntro, original.syncDesktopIntro), (l) => l.syncDesktopIntro);
  @override
  String get syncDesktopThisComputer =>
      _real(_long(super.syncDesktopThisComputer, original.syncDesktopThisComputer), (l) => l.syncDesktopThisComputer);
  @override
  String get syncDesktopPaired =>
      _real(_long(super.syncDesktopPaired, original.syncDesktopPaired), (l) => l.syncDesktopPaired);
  @override
  String get syncDesktopNearby =>
      _real(_long(super.syncDesktopNearby, original.syncDesktopNearby), (l) => l.syncDesktopNearby);
  @override
  String get syncDesktopNotPaired =>
      _real(_long(super.syncDesktopNotPaired, original.syncDesktopNotPaired), (l) => l.syncDesktopNotPaired);
  @override
  String get syncDesktopClipHintPhone =>
      _real(_long(super.syncDesktopClipHintPhone, original.syncDesktopClipHintPhone), (l) => l.syncDesktopClipHintPhone);
  @override
  String get syncDesktopClipHintComputer =>
      _real(_long(super.syncDesktopClipHintComputer, original.syncDesktopClipHintComputer), (l) => l.syncDesktopClipHintComputer);
  @override
  String get syncDesktopClipNeedsMain =>
      _real(_long(super.syncDesktopClipNeedsMain, original.syncDesktopClipNeedsMain), (l) => l.syncDesktopClipNeedsMain);
  @override
  String get syncDesktopSelfNameNote =>
      _real(_long(super.syncDesktopSelfNameNote, original.syncDesktopSelfNameNote), (l) => l.syncDesktopSelfNameNote);
  @override
  String get syncDesktopTroubleComputer =>
      _real(_long(super.syncDesktopTroubleComputer, original.syncDesktopTroubleComputer), (l) => l.syncDesktopTroubleComputer);
  @override
  String get syncDesktopTroublePhone =>
      _real(_long(super.syncDesktopTroublePhone, original.syncDesktopTroublePhone), (l) => l.syncDesktopTroublePhone);
  @override
  String get syncDesktopAddPhone =>
      _real(_long(super.syncDesktopAddPhone, original.syncDesktopAddPhone), (l) => l.syncDesktopAddPhone);
  @override
  String get syncDesktopAddPhoneSub =>
      _real(_long(super.syncDesktopAddPhoneSub, original.syncDesktopAddPhoneSub), (l) => l.syncDesktopAddPhoneSub);
  @override
  String get syncDesktopStep1 =>
      _real(_long(super.syncDesktopStep1, original.syncDesktopStep1), (l) => l.syncDesktopStep1);
  @override
  String get syncDesktopStep2 =>
      _real(_long(super.syncDesktopStep2, original.syncDesktopStep2), (l) => l.syncDesktopStep2);
  @override
  String get syncDesktopStep3 =>
      _real(_long(super.syncDesktopStep3, original.syncDesktopStep3), (l) => l.syncDesktopStep3);
  @override
  String get syncDesktopCodeExpired =>
      _real(_long(super.syncDesktopCodeExpired, original.syncDesktopCodeExpired), (l) => l.syncDesktopCodeExpired);
  @override
  String get syncDesktopNewCode =>
      _real(_long(super.syncDesktopNewCode, original.syncDesktopNewCode), (l) => l.syncDesktopNewCode);
  @override
  String get syncDesktopPairWithSub =>
      _real(_long(super.syncDesktopPairWithSub, original.syncDesktopPairWithSub), (l) => l.syncDesktopPairWithSub);
  @override
  String get syncDesktopSameTouch =>
      _real(_long(super.syncDesktopSameTouch, original.syncDesktopSameTouch), (l) => l.syncDesktopSameTouch);
  @override
  String get syncDesktopSamePassword =>
      _real(_long(super.syncDesktopSamePassword, original.syncDesktopSamePassword), (l) => l.syncDesktopSamePassword);
  @override
  String get syncDesktopMergeGainSelf =>
      _real(_long(super.syncDesktopMergeGainSelf, original.syncDesktopMergeGainSelf), (l) => l.syncDesktopMergeGainSelf);
  @override
  String get syncDesktopDoneBody =>
      _real(_long(super.syncDesktopDoneBody, original.syncDesktopDoneBody), (l) => l.syncDesktopDoneBody);
  @override
  String get syncDesktopRetry =>
      _real(_long(super.syncDesktopRetry, original.syncDesktopRetry), (l) => l.syncDesktopRetry);
  @override
  String get syncDesktopClipSub =>
      _real(_long(super.syncDesktopClipSub, original.syncDesktopClipSub), (l) => l.syncDesktopClipSub);
  @override
  String get syncDesktopClipMainHint =>
      _real(_long(super.syncDesktopClipMainHint, original.syncDesktopClipMainHint), (l) => l.syncDesktopClipMainHint);
  @override
  String get syncDesktopClipSkip =>
      _real(_long(super.syncDesktopClipSkip, original.syncDesktopClipSkip), (l) => l.syncDesktopClipSkip);
  @override
  String get syncDesktopClipSkipHint =>
      _real(_long(super.syncDesktopClipSkipHint, original.syncDesktopClipSkipHint), (l) => l.syncDesktopClipSkipHint);
  @override
  String get syncDesktopClipFooter =>
      _real(_long(super.syncDesktopClipFooter, original.syncDesktopClipFooter), (l) => l.syncDesktopClipFooter);
  @override
  String get syncDesktopClipBlocked =>
      _real(_long(super.syncDesktopClipBlocked, original.syncDesktopClipBlocked), (l) => l.syncDesktopClipBlocked);
  @override
  String get syncDesktopClipBlockedBody =>
      _real(_long(super.syncDesktopClipBlockedBody, original.syncDesktopClipBlockedBody), (l) => l.syncDesktopClipBlockedBody);
  @override
  String get syncDesktopOpenSettings =>
      _real(_long(super.syncDesktopOpenSettings, original.syncDesktopOpenSettings), (l) => l.syncDesktopOpenSettings);
  @override
  String get syncDesktopConflictTitle =>
      _real(_long(super.syncDesktopConflictTitle, original.syncDesktopConflictTitle), (l) => l.syncDesktopConflictTitle);
  @override
  String get syncDesktopConflictSub =>
      _real(_long(super.syncDesktopConflictSub, original.syncDesktopConflictSub), (l) => l.syncDesktopConflictSub);
  @override
  String get syncDesktopConflictSubLong =>
      _real(_long(super.syncDesktopConflictSubLong, original.syncDesktopConflictSubLong), (l) => l.syncDesktopConflictSubLong);
  @override
  String get syncDesktopConflictIntro =>
      _real(_long(super.syncDesktopConflictIntro, original.syncDesktopConflictIntro), (l) => l.syncDesktopConflictIntro);
  @override
  String get syncDesktopConflictKeep =>
      _real(_long(super.syncDesktopConflictKeep, original.syncDesktopConflictKeep), (l) => l.syncDesktopConflictKeep);
  @override
  String get syncDesktopConflictUse =>
      _real(_long(super.syncDesktopConflictUse, original.syncDesktopConflictUse), (l) => l.syncDesktopConflictUse);
  @override
  String get syncDesktopConflictBoth =>
      _real(_long(super.syncDesktopConflictBoth, original.syncDesktopConflictBoth), (l) => l.syncDesktopConflictBoth);
  @override
  String get syncDesktopConflictNotePassword =>
      _real(_long(super.syncDesktopConflictNotePassword, original.syncDesktopConflictNotePassword), (l) => l.syncDesktopConflictNotePassword);
  @override
  String get syncDesktopConflictEmpty =>
      _real(_long(super.syncDesktopConflictEmpty, original.syncDesktopConflictEmpty), (l) => l.syncDesktopConflictEmpty);
  @override
  String get syncDesktopConflictDone =>
      _real(_long(super.syncDesktopConflictDone, original.syncDesktopConflictDone), (l) => l.syncDesktopConflictDone);
  @override
  String get syncDesktopConflictDoneBody =>
      _real(_long(super.syncDesktopConflictDoneBody, original.syncDesktopConflictDoneBody), (l) => l.syncDesktopConflictDoneBody);
  @override
  String get syncDesktopConflictOtherField =>
      _real(_long(super.syncDesktopConflictOtherField, original.syncDesktopConflictOtherField), (l) => l.syncDesktopConflictOtherField);
  @override
  String get shellMenuAbout =>
      _real(_long(super.shellMenuAbout, original.shellMenuAbout), (l) => l.shellMenuAbout);
  @override
  String get shellMenuSettings =>
      _real(_long(super.shellMenuSettings, original.shellMenuSettings), (l) => l.shellMenuSettings);
  @override
  String get shellMenuServices =>
      _real(_long(super.shellMenuServices, original.shellMenuServices), (l) => l.shellMenuServices);
  @override
  String get shellMenuHide =>
      _real(_long(super.shellMenuHide, original.shellMenuHide), (l) => l.shellMenuHide);
  @override
  String get shellMenuHideOthers =>
      _real(_long(super.shellMenuHideOthers, original.shellMenuHideOthers), (l) => l.shellMenuHideOthers);
  @override
  String get shellMenuShowAll =>
      _real(_long(super.shellMenuShowAll, original.shellMenuShowAll), (l) => l.shellMenuShowAll);
  @override
  String get shellMenuQuit =>
      _real(_long(super.shellMenuQuit, original.shellMenuQuit), (l) => l.shellMenuQuit);
  @override
  String get shellMenuFile =>
      _real(_long(super.shellMenuFile, original.shellMenuFile), (l) => l.shellMenuFile);
  @override
  String get shellMenuLock =>
      _real(_long(super.shellMenuLock, original.shellMenuLock), (l) => l.shellMenuLock);
  @override
  String get shellMenuCloseWindow =>
      _real(_long(super.shellMenuCloseWindow, original.shellMenuCloseWindow), (l) => l.shellMenuCloseWindow);
  @override
  String get shellMenuEdit =>
      _real(_long(super.shellMenuEdit, original.shellMenuEdit), (l) => l.shellMenuEdit);
  @override
  String get shellMenuUndo =>
      _real(_long(super.shellMenuUndo, original.shellMenuUndo), (l) => l.shellMenuUndo);
  @override
  String get shellMenuRedo =>
      _real(_long(super.shellMenuRedo, original.shellMenuRedo), (l) => l.shellMenuRedo);
  @override
  String get shellMenuCut =>
      _real(_long(super.shellMenuCut, original.shellMenuCut), (l) => l.shellMenuCut);
  @override
  String get shellMenuCopy =>
      _real(_long(super.shellMenuCopy, original.shellMenuCopy), (l) => l.shellMenuCopy);
  @override
  String get shellMenuPaste =>
      _real(_long(super.shellMenuPaste, original.shellMenuPaste), (l) => l.shellMenuPaste);
  @override
  String get shellMenuSelectAll =>
      _real(_long(super.shellMenuSelectAll, original.shellMenuSelectAll), (l) => l.shellMenuSelectAll);
  @override
  String get shellMenuFind =>
      _real(_long(super.shellMenuFind, original.shellMenuFind), (l) => l.shellMenuFind);
  @override
  String get shellMenuView =>
      _real(_long(super.shellMenuView, original.shellMenuView), (l) => l.shellMenuView);
  @override
  String get shellMenuFullScreen =>
      _real(_long(super.shellMenuFullScreen, original.shellMenuFullScreen), (l) => l.shellMenuFullScreen);
  @override
  String get shellMenuWindow =>
      _real(_long(super.shellMenuWindow, original.shellMenuWindow), (l) => l.shellMenuWindow);
  @override
  String get shellMenuMinimize =>
      _real(_long(super.shellMenuMinimize, original.shellMenuMinimize), (l) => l.shellMenuMinimize);
  @override
  String get shellMenuZoom =>
      _real(_long(super.shellMenuZoom, original.shellMenuZoom), (l) => l.shellMenuZoom);
  @override
  String get shellMenuBringAllToFront =>
      _real(_long(super.shellMenuBringAllToFront, original.shellMenuBringAllToFront), (l) => l.shellMenuBringAllToFront);
  @override
  String get shellOpenMain =>
      _real(_long(super.shellOpenMain, original.shellOpenMain), (l) => l.shellOpenMain);
  @override
  String get shellOpenItem =>
      _real(_long(super.shellOpenItem, original.shellOpenItem), (l) => l.shellOpenItem);
  @override
  String get shellLocked =>
      _real(_long(super.shellLocked, original.shellLocked), (l) => l.shellLocked);
  @override
  String get shellUnlockTouchId =>
      _real(_long(super.shellUnlockTouchId, original.shellUnlockTouchId), (l) => l.shellUnlockTouchId);
  @override
  String get shellPasswordOr =>
      _real(_long(super.shellPasswordOr, original.shellPasswordOr), (l) => l.shellPasswordOr);
  @override
  String get shellSetup =>
      _real(_long(super.shellSetup, original.shellSetup), (l) => l.shellSetup);
  @override
  String get shellEmpty =>
      _real(_long(super.shellEmpty, original.shellEmpty), (l) => l.shellEmpty);
  @override
  String get desktopSyncOk =>
      _real(_long(super.desktopSyncOk, original.desktopSyncOk), (l) => l.desktopSyncOk);
  @override
  String get desktopSyncBusy =>
      _real(_long(super.desktopSyncBusy, original.desktopSyncBusy), (l) => l.desktopSyncBusy);
  @override
  String get desktopSyncAttention =>
      _real(_long(super.desktopSyncAttention, original.desktopSyncAttention), (l) => l.desktopSyncAttention);
  @override
  String get desktopSyncOffline =>
      _real(_long(super.desktopSyncOffline, original.desktopSyncOffline), (l) => l.desktopSyncOffline);
  @override
  String get desktopSendButton =>
      _real(_long(super.desktopSendButton, original.desktopSendButton), (l) => l.desktopSendButton);
  @override
  String get desktopTotpFromImage =>
      _real(_long(super.desktopTotpFromImage, original.desktopTotpFromImage), (l) => l.desktopTotpFromImage);
  @override
  String get desktopTotpNoCode =>
      _real(_long(super.desktopTotpNoCode, original.desktopTotpNoCode), (l) => l.desktopTotpNoCode);
  @override
  String get desktopClipboardA11y =>
      _real(_long(super.desktopClipboardA11y, original.desktopClipboardA11y), (l) => l.desktopClipboardA11y);
  @override
  String get syncDesktopConflictKeepShort =>
      _real(_long(super.syncDesktopConflictKeepShort, original.syncDesktopConflictKeepShort), (l) => l.syncDesktopConflictKeepShort);
  @override
  String get syncDesktopConflictIconDiff =>
      _real(_long(super.syncDesktopConflictIconDiff, original.syncDesktopConflictIconDiff), (l) => l.syncDesktopConflictIconDiff);
  @override
  String get desktopEntryHint =>
      _real(_long(super.desktopEntryHint, original.desktopEntryHint), (l) => l.desktopEntryHint);
  @override
  String get desktopEntryFromDevice =>
      _real(_long(super.desktopEntryFromDevice, original.desktopEntryFromDevice), (l) => l.desktopEntryFromDevice);
  @override
  String get desktopEntryNew =>
      _real(_long(super.desktopEntryNew, original.desktopEntryNew), (l) => l.desktopEntryNew);
  @override
  String get desktopSetupForSync =>
      _real(_long(super.desktopSetupForSync, original.desktopSetupForSync), (l) => l.desktopSetupForSync);
  @override
  String get desktopUnlockTouchId =>
      _real(_long(super.desktopUnlockTouchId, original.desktopUnlockTouchId), (l) => l.desktopUnlockTouchId);
  @override
  String get desktopOrMasterPassword =>
      _real(_long(super.desktopOrMasterPassword, original.desktopOrMasterPassword), (l) => l.desktopOrMasterPassword);
  @override
  String get desktopLockSyncNote =>
      _real(_long(super.desktopLockSyncNote, original.desktopLockSyncNote), (l) => l.desktopLockSyncNote);
  @override
  String get desktopGenNewItem =>
      _real(_long(super.desktopGenNewItem, original.desktopGenNewItem), (l) => l.desktopGenNewItem);
  @override
  String get desktopSectionBackup =>
      _real(_long(super.desktopSectionBackup, original.desktopSectionBackup), (l) => l.desktopSectionBackup);
  @override
  String get desktopOnlyHere =>
      _real(_long(super.desktopOnlyHere, original.desktopOnlyHere), (l) => l.desktopOnlyHere);
  @override
  String get desktopWindow =>
      _real(_long(super.desktopWindow, original.desktopWindow), (l) => l.desktopWindow);
  @override
  String get desktopOpenAtLogin =>
      _real(_long(super.desktopOpenAtLogin, original.desktopOpenAtLogin), (l) => l.desktopOpenAtLogin);
  @override
  String get desktopOpenAtLoginDetail =>
      _real(_long(super.desktopOpenAtLoginDetail, original.desktopOpenAtLoginDetail), (l) => l.desktopOpenAtLoginDetail);
  @override
  String get desktopMenuBar =>
      _real(_long(super.desktopMenuBar, original.desktopMenuBar), (l) => l.desktopMenuBar);
  @override
  String get desktopMenuBarDetail =>
      _real(_long(super.desktopMenuBarDetail, original.desktopMenuBarDetail), (l) => l.desktopMenuBarDetail);
  @override
  String get desktopHotkey =>
      _real(_long(super.desktopHotkey, original.desktopHotkey), (l) => l.desktopHotkey);
  @override
  String get desktopHotkeyDetail =>
      _real(_long(super.desktopHotkeyDetail, original.desktopHotkeyDetail), (l) => l.desktopHotkeyDetail);
  @override
  String get desktopHotkeyTaken =>
      _real(_long(super.desktopHotkeyTaken, original.desktopHotkeyTaken), (l) => l.desktopHotkeyTaken);
  @override
  String get desktopHotkeyNone =>
      _real(_long(super.desktopHotkeyNone, original.desktopHotkeyNone), (l) => l.desktopHotkeyNone);
  @override
  String get desktopHotkeyPress =>
      _real(_long(super.desktopHotkeyPress, original.desktopHotkeyPress), (l) => l.desktopHotkeyPress);
  @override
  String get desktopHotkeyClear =>
      _real(_long(super.desktopHotkeyClear, original.desktopHotkeyClear), (l) => l.desktopHotkeyClear);
  @override
  String get desktopCloseAfterCopy =>
      _real(_long(super.desktopCloseAfterCopy, original.desktopCloseAfterCopy), (l) => l.desktopCloseAfterCopy);
  @override
  String get desktopAutoLockDetail =>
      _real(_long(super.desktopAutoLockDetail, original.desktopAutoLockDetail), (l) => l.desktopAutoLockDetail);
  @override
  String get desktopSleepLock =>
      _real(_long(super.desktopSleepLock, original.desktopSleepLock), (l) => l.desktopSleepLock);
  @override
  String get desktopSleepLockDetail =>
      _real(_long(super.desktopSleepLockDetail, original.desktopSleepLockDetail), (l) => l.desktopSleepLockDetail);
  @override
  String get desktopTouchIdUnlock =>
      _real(_long(super.desktopTouchIdUnlock, original.desktopTouchIdUnlock), (l) => l.desktopTouchIdUnlock);
  @override
  String get desktopChangePwdDetail =>
      _real(_long(super.desktopChangePwdDetail, original.desktopChangePwdDetail), (l) => l.desktopChangePwdDetail);
  @override
  String get desktopScreenCaptureDetail =>
      _real(_long(super.desktopScreenCaptureDetail, original.desktopScreenCaptureDetail), (l) => l.desktopScreenCaptureDetail);
  @override
  String get desktopClipClear =>
      _real(_long(super.desktopClipClear, original.desktopClipClear), (l) => l.desktopClipClear);
  @override
  String get desktopClipClearDetail =>
      _real(_long(super.desktopClipClearDetail, original.desktopClipClearDetail), (l) => l.desktopClipClearDetail);
  @override
  String get desktopBackupNote =>
      _real(_long(super.desktopBackupNote, original.desktopBackupNote), (l) => l.desktopBackupNote);
  @override
  String get desktopBackupChange =>
      _real(_long(super.desktopBackupChange, original.desktopBackupChange), (l) => l.desktopBackupChange);
  @override
  String get desktopCropHint =>
      _real(_long(super.desktopCropHint, original.desktopCropHint), (l) => l.desktopCropHint);
  @override
  String get syncDesktopScannedSub =>
      _real(_long(super.syncDesktopScannedSub, original.syncDesktopScannedSub), (l) => l.syncDesktopScannedSub);
  @override
  String get syncDesktopPairAfter =>
      _real(_long(super.syncDesktopPairAfter, original.syncDesktopPairAfter), (l) => l.syncDesktopPairAfter);
  @override
  String get syncEmptyStep2 =>
      _real(_long(super.syncEmptyStep2, original.syncEmptyStep2), (l) => l.syncEmptyStep2);
  @override
  String get syncUndoConfirmBody =>
      _real(_long(super.syncUndoConfirmBody, original.syncUndoConfirmBody), (l) => l.syncUndoConfirmBody);
  @override
  String get syncPausedPushBody =>
      _real(_long(super.syncPausedPushBody, original.syncPausedPushBody), (l) => l.syncPausedPushBody);
  @override
  String get navDevices =>
      _real(_long(super.navDevices, original.navDevices), (l) => l.navDevices);
  @override
  String get shellTotpFromClipboard =>
      _real(_long(super.shellTotpFromClipboard, original.shellTotpFromClipboard), (l) => l.shellTotpFromClipboard);
  @override
  String get shellClipboardNoImage =>
      _real(_long(super.shellClipboardNoImage, original.shellClipboardNoImage), (l) => l.shellClipboardNoImage);
  @override
  String get desktopTotpHint =>
      _real(_long(super.desktopTotpHint, original.desktopTotpHint), (l) => l.desktopTotpHint);
  @override
  String get restoreNoVaultBody =>
      _real(_long(super.restoreNoVaultBody, original.restoreNoVaultBody), (l) => l.restoreNoVaultBody);
  @override
  String get syncErrKeyringTitle =>
      _real(_long(super.syncErrKeyringTitle, original.syncErrKeyringTitle), (l) => l.syncErrKeyringTitle);
  @override
  String get syncErrKeyringBody =>
      _real(_long(super.syncErrKeyringBody, original.syncErrKeyringBody), (l) => l.syncErrKeyringBody);
  @override
  String get syncTroubleFirewall =>
      _real(_long(super.syncTroubleFirewall, original.syncTroubleFirewall), (l) => l.syncTroubleFirewall);
  @override
  String get syncTroubleFirewallBody =>
      _real(_long(super.syncTroubleFirewallBody, original.syncTroubleFirewallBody), (l) => l.syncTroubleFirewallBody);
  @override
  String get vaultErrorAlreadyExists =>
      _real(_long(super.vaultErrorAlreadyExists, original.vaultErrorAlreadyExists), (l) => l.vaultErrorAlreadyExists);
  @override
  String get vaultErrorBiometricsChanged =>
      _real(_long(super.vaultErrorBiometricsChanged, original.vaultErrorBiometricsChanged), (l) => l.vaultErrorBiometricsChanged);
  @override
  String get syncDesktopClipWaylandHint =>
      _real(_long(super.syncDesktopClipWaylandHint, original.syncDesktopClipWaylandHint), (l) => l.syncDesktopClipWaylandHint);
  @override
  String get settingsImportUntitled =>
      _real(_long(super.settingsImportUntitled, original.settingsImportUntitled), (l) => l.settingsImportUntitled);
  @override
  String get settingsBannerBackupDirLost =>
      _real(_long(super.settingsBannerBackupDirLost, original.settingsBannerBackupDirLost), (l) => l.settingsBannerBackupDirLost);
  @override
  String get syncMergeDiffOther =>
      _real(_long(super.syncMergeDiffOther, original.syncMergeDiffOther), (l) => l.syncMergeDiffOther);
  @override
  String get syncConflictChanged =>
      _real(_long(super.syncConflictChanged, original.syncConflictChanged), (l) => l.syncConflictChanged);
  @override
  String snackCopyFailed(String error) =>
      _real(_long(super.snackCopyFailed(error), original.snackCopyFailed(error)),
          (l) => l.snackCopyFailed(error));
  @override
  String authLockWrongPasswordCount(int count) =>
      _real(_long(super.authLockWrongPasswordCount(count), original.authLockWrongPasswordCount(count)),
          (l) => l.authLockWrongPasswordCount(count));
  @override
  String authLockThrottled(String wait) =>
      _real(_long(super.authLockThrottled(wait), original.authLockThrottled(wait)),
          (l) => l.authLockThrottled(wait));
  @override
  String authLockWaitSeconds(int count) =>
      _real(_long(super.authLockWaitSeconds(count), original.authLockWaitSeconds(count)),
          (l) => l.authLockWaitSeconds(count));
  @override
  String authLockWaitMinutes(int count) =>
      _real(_long(super.authLockWaitMinutes(count), original.authLockWaitMinutes(count)),
          (l) => l.authLockWaitMinutes(count));
  @override
  String vaultListItemCount(int count) =>
      _real(_long(super.vaultListItemCount(count), original.vaultListItemCount(count)),
          (l) => l.vaultListItemCount(count));
  @override
  String vaultListSearchError(String error) =>
      _real(_long(super.vaultListSearchError(error), original.vaultListSearchError(error)),
          (l) => l.vaultListSearchError(error));
  @override
  String vaultListErrorLoading(String error) =>
      _real(_long(super.vaultListErrorLoading(error), original.vaultListErrorLoading(error)),
          (l) => l.vaultListErrorLoading(error));
  @override
  String vaultListTrashDialogContent(String title) =>
      _real(_long(super.vaultListTrashDialogContent(title), original.vaultListTrashDialogContent(title)),
          (l) => l.vaultListTrashDialogContent(title));
  @override
  String vaultListQuickCopyCopied(String label) =>
      _real(_long(super.vaultListQuickCopyCopied(label), original.vaultListQuickCopyCopied(label)),
          (l) => l.vaultListQuickCopyCopied(label));
  @override
  String vaultListQuickCopyLoadError(String error) =>
      _real(_long(super.vaultListQuickCopyLoadError(error), original.vaultListQuickCopyLoadError(error)),
          (l) => l.vaultListQuickCopyLoadError(error));
  @override
  String vaultListIosDirEnabled(String dir) =>
      _real(_long(super.vaultListIosDirEnabled(dir), original.vaultListIosDirEnabled(dir)),
          (l) => l.vaultListIosDirEnabled(dir));
  @override
  String vaultEditSaveFailed(String error) =>
      _real(_long(super.vaultEditSaveFailed(error), original.vaultEditSaveFailed(error)),
          (l) => l.vaultEditSaveFailed(error));
  @override
  String vaultDetailLoadError(String error) =>
      _real(_long(super.vaultDetailLoadError(error), original.vaultDetailLoadError(error)),
          (l) => l.vaultDetailLoadError(error));
  @override
  String vaultDetailCopiedAutoClear(String label) =>
      _real(_long(super.vaultDetailCopiedAutoClear(label), original.vaultDetailCopiedAutoClear(label)),
          (l) => l.vaultDetailCopiedAutoClear(label));
  @override
  String vaultTrashDaysLeft(int days) =>
      _real(_long(super.vaultTrashDaysLeft(days), original.vaultTrashDaysLeft(days)),
          (l) => l.vaultTrashDaysLeft(days));
  @override
  String vaultTrashConfirmDeleteContent(String title) =>
      _real(_long(super.vaultTrashConfirmDeleteContent(title), original.vaultTrashConfirmDeleteContent(title)),
          (l) => l.vaultTrashConfirmDeleteContent(title));
  @override
  String vaultTrashRestoredSnack(String title) =>
      _real(_long(super.vaultTrashRestoredSnack(title), original.vaultTrashRestoredSnack(title)),
          (l) => l.vaultTrashRestoredSnack(title));
  @override
  String vaultTrashDeletedSnack(String title) =>
      _real(_long(super.vaultTrashDeletedSnack(title), original.vaultTrashDeletedSnack(title)),
          (l) => l.vaultTrashDeletedSnack(title));
  @override
  String vaultTrashLoadError(String error) =>
      _real(_long(super.vaultTrashLoadError(error), original.vaultTrashLoadError(error)),
          (l) => l.vaultTrashLoadError(error));
  @override
  String vaultHealthScanError(String error) =>
      _real(_long(super.vaultHealthScanError(error), original.vaultHealthScanError(error)),
          (l) => l.vaultHealthScanError(error));
  @override
  String vaultHealthIssuesCount(int count) =>
      _real(_long(super.vaultHealthIssuesCount(count), original.vaultHealthIssuesCount(count)),
          (l) => l.vaultHealthIssuesCount(count));
  @override
  String vaultHealthNeedsAttentionDetail(int issues, int total) =>
      _real(_long(super.vaultHealthNeedsAttentionDetail(issues, total), original.vaultHealthNeedsAttentionDetail(issues, total)),
          (l) => l.vaultHealthNeedsAttentionDetail(issues, total));
  @override
  String vaultIconUploadError(String error) =>
      _real(_long(super.vaultIconUploadError(error), original.vaultIconUploadError(error)),
          (l) => l.vaultIconUploadError(error));
  @override
  String catCountLabel(int count) =>
      _real(_long(super.catCountLabel(count), original.catCountLabel(count)),
          (l) => l.catCountLabel(count));
  @override
  String catItemCount(int count) =>
      _real(_long(super.catItemCount(count), original.catItemCount(count)),
          (l) => l.catItemCount(count));
  @override
  String catDeleteContent(String name) =>
      _real(_long(super.catDeleteContent(name), original.catDeleteContent(name)),
          (l) => l.catDeleteContent(name));
  @override
  String genWordCount(int count) =>
      _real(_long(super.genWordCount(count), original.genWordCount(count)),
          (l) => l.genWordCount(count));
  @override
  String genEntropyHint(int chars, int bits) =>
      _real(_long(super.genEntropyHint(chars, bits), original.genEntropyHint(chars, bits)),
          (l) => l.genEntropyHint(chars, bits));
  @override
  String genHistoryTitle(int count) =>
      _real(_long(super.genHistoryTitle(count), original.genHistoryTitle(count)),
          (l) => l.genHistoryTitle(count));
  @override
  String settingsExportFailed(String error) =>
      _real(_long(super.settingsExportFailed(error), original.settingsExportFailed(error)),
          (l) => l.settingsExportFailed(error));
  @override
  String settingsImportProgressCount(int current, int total) =>
      _real(_long(super.settingsImportProgressCount(current, total), original.settingsImportProgressCount(current, total)),
          (l) => l.settingsImportProgressCount(current, total));
  @override
  String settingsImportBitwardenFailed(String error) =>
      _real(_long(super.settingsImportBitwardenFailed(error), original.settingsImportBitwardenFailed(error)),
          (l) => l.settingsImportBitwardenFailed(error));
  @override
  String settingsImportSuccess(int added, String replaced, String skipped, String errors) =>
      _real(_long(super.settingsImportSuccess(added, replaced, skipped, errors), original.settingsImportSuccess(added, replaced, skipped, errors)),
          (l) => l.settingsImportSuccess(added, replaced, skipped, errors));
  @override
  String settingsImportSuccessReplaced(int n) =>
      _real(_long(super.settingsImportSuccessReplaced(n), original.settingsImportSuccessReplaced(n)),
          (l) => l.settingsImportSuccessReplaced(n));
  @override
  String settingsImportSuccessSkipped(int n) =>
      _real(_long(super.settingsImportSuccessSkipped(n), original.settingsImportSuccessSkipped(n)),
          (l) => l.settingsImportSuccessSkipped(n));
  @override
  String settingsImportSuccessErrors(int n) =>
      _real(_long(super.settingsImportSuccessErrors(n), original.settingsImportSuccessErrors(n)),
          (l) => l.settingsImportSuccessErrors(n));
  @override
  String settingsImportBitwardenSuccess(int imported, String skipped, String errors) =>
      _real(_long(super.settingsImportBitwardenSuccess(imported, skipped, errors), original.settingsImportBitwardenSuccess(imported, skipped, errors)),
          (l) => l.settingsImportBitwardenSuccess(imported, skipped, errors));
  @override
  String settingsImportLostPasskeys(int n) =>
      _real(_long(super.settingsImportLostPasskeys(n), original.settingsImportLostPasskeys(n)),
          (l) => l.settingsImportLostPasskeys(n));
  @override
  String settingsImportLostAttachments(int n) =>
      _real(_long(super.settingsImportLostAttachments(n), original.settingsImportLostAttachments(n)),
          (l) => l.settingsImportLostAttachments(n));
  @override
  String vaultDetailTimeMinutesAgo(int count) =>
      _real(_long(super.vaultDetailTimeMinutesAgo(count), original.vaultDetailTimeMinutesAgo(count)),
          (l) => l.vaultDetailTimeMinutesAgo(count));
  @override
  String vaultDetailTimeHoursAgo(int count) =>
      _real(_long(super.vaultDetailTimeHoursAgo(count), original.vaultDetailTimeHoursAgo(count)),
          (l) => l.vaultDetailTimeHoursAgo(count));
  @override
  String routerLoadFailed(String error) =>
      _real(_long(super.routerLoadFailed(error), original.routerLoadFailed(error)),
          (l) => l.routerLoadFailed(error));
  @override
  String routerPageNotFound(String error) =>
      _real(_long(super.routerPageNotFound(error), original.routerPageNotFound(error)),
          (l) => l.routerPageNotFound(error));
  @override
  String catDeleteFailed(String error) =>
      _real(_long(super.catDeleteFailed(error), original.catDeleteFailed(error)),
          (l) => l.catDeleteFailed(error));
  @override
  String settingsBannerLastBackupFailed(String targets) =>
      _real(_long(super.settingsBannerLastBackupFailed(targets), original.settingsBannerLastBackupFailed(targets)),
          (l) => l.settingsBannerLastBackupFailed(targets));
  @override
  String settingsImportInterrupted(int imported, int total) =>
      _real(_long(super.settingsImportInterrupted(imported, total), original.settingsImportInterrupted(imported, total)),
          (l) => l.settingsImportInterrupted(imported, total));
  @override
  String lockForgotBiometricBody(String item) =>
      _real(_long(super.lockForgotBiometricBody(item), original.lockForgotBiometricBody(item)),
          (l) => l.lockForgotBiometricBody(item));
  @override
  String settingsBackupAfterSetup(String setting, String result) =>
      _real(_long(super.settingsBackupAfterSetup(setting, result), original.settingsBackupAfterSetup(setting, result)),
          (l) => l.settingsBackupAfterSetup(setting, result));
  @override
  String restoreBackupInfo(String time, int count) =>
      _real(_long(super.restoreBackupInfo(time, count), original.restoreBackupInfo(time, count)),
          (l) => l.restoreBackupInfo(time, count));
  @override
  String restoreBackupInfoTrash(int n) =>
      _real(_long(super.restoreBackupInfoTrash(n), original.restoreBackupInfoTrash(n)),
          (l) => l.restoreBackupInfoTrash(n));
  @override
  String restoreFailedTitlesTitle(int n) =>
      _real(_long(super.restoreFailedTitlesTitle(n), original.restoreFailedTitlesTitle(n)),
          (l) => l.restoreFailedTitlesTitle(n));
  @override
  String restoreFailedTitlesMore(int n) =>
      _real(_long(super.restoreFailedTitlesMore(n), original.restoreFailedTitlesMore(n)),
          (l) => l.restoreFailedTitlesMore(n));
  @override
  String restoreSwitchAccountContent(String email) =>
      _real(_long(super.restoreSwitchAccountContent(email), original.restoreSwitchAccountContent(email)),
          (l) => l.restoreSwitchAccountContent(email));
  @override
  String settingsImportUnsupportedFile(String detail) =>
      _real(_long(super.settingsImportUnsupportedFile(detail), original.settingsImportUnsupportedFile(detail)),
          (l) => l.settingsImportUnsupportedFile(detail));
  @override
  String vaultDetailPasswordHistoryShow(int count) =>
      _real(_long(super.vaultDetailPasswordHistoryShow(count), original.vaultDetailPasswordHistoryShow(count)),
          (l) => l.vaultDetailPasswordHistoryShow(count));
  @override
  String vaultDetailPasswordHistoryEntry(String date) =>
      _real(_long(super.vaultDetailPasswordHistoryEntry(date), original.vaultDetailPasswordHistoryEntry(date)),
          (l) => l.vaultDetailPasswordHistoryEntry(date));
  @override
  String vaultHealthReusedGroup(int count) =>
      _real(_long(super.vaultHealthReusedGroup(count), original.vaultHealthReusedGroup(count)),
          (l) => l.vaultHealthReusedGroup(count));
  @override
  String vaultListBackupFailingBanner(int count) =>
      _real(_long(super.vaultListBackupFailingBanner(count), original.vaultListBackupFailingBanner(count)),
          (l) => l.vaultListBackupFailingBanner(count));
  @override
  String vaultListSearchCount(int count) =>
      _real(_long(super.vaultListSearchCount(count), original.vaultListSearchCount(count)),
          (l) => l.vaultListSearchCount(count));
  @override
  String vaultListHealthWeak(int count) =>
      _real(_long(super.vaultListHealthWeak(count), original.vaultListHealthWeak(count)),
          (l) => l.vaultListHealthWeak(count));
  @override
  String vaultListHealthReused(int count) =>
      _real(_long(super.vaultListHealthReused(count), original.vaultListHealthReused(count)),
          (l) => l.vaultListHealthReused(count));
  @override
  String vaultA11yCopyPasswordOf(String title) =>
      _real(_long(super.vaultA11yCopyPasswordOf(title), original.vaultA11yCopyPasswordOf(title)),
          (l) => l.vaultA11yCopyPasswordOf(title));
  @override
  String syncJoin(String a, String b) =>
      _real(_long(super.syncJoin(a, b), original.syncJoin(a, b)),
          (l) => l.syncJoin(a, b));
  @override
  String syncTimeToday(String time) =>
      _real(_long(super.syncTimeToday(time), original.syncTimeToday(time)),
          (l) => l.syncTimeToday(time));
  @override
  String syncTimeYesterday(String time) =>
      _real(_long(super.syncTimeYesterday(time), original.syncTimeYesterday(time)),
          (l) => l.syncTimeYesterday(time));
  @override
  String syncHintPeerLocked(String name) =>
      _real(_long(super.syncHintPeerLocked(name), original.syncHintPeerLocked(name)),
          (l) => l.syncHintPeerLocked(name));
  @override
  String syncHintPeerTooOld(String name) =>
      _real(_long(super.syncHintPeerTooOld(name), original.syncHintPeerTooOld(name)),
          (l) => l.syncHintPeerTooOld(name));
  @override
  String syncHintOffline(String name) =>
      _real(_long(super.syncHintOffline(name), original.syncHintOffline(name)),
          (l) => l.syncHintOffline(name));
  @override
  String syncErrUnreachableTitle(String name) =>
      _real(_long(super.syncErrUnreachableTitle(name), original.syncErrUnreachableTitle(name)),
          (l) => l.syncErrUnreachableTitle(name));
  @override
  String syncErrRejectedBody(String name) =>
      _real(_long(super.syncErrRejectedBody(name), original.syncErrRejectedBody(name)),
          (l) => l.syncErrRejectedBody(name));
  @override
  String syncErrNotMergedBody(String name) =>
      _real(_long(super.syncErrNotMergedBody(name), original.syncErrNotMergedBody(name)),
          (l) => l.syncErrNotMergedBody(name));
  @override
  String syncClipboardOnWith(String names) =>
      _real(_long(super.syncClipboardOnWith(names), original.syncClipboardOnWith(names)),
          (l) => l.syncClipboardOnWith(names));
  @override
  String syncConflictsBanner(int n) =>
      _real(_long(super.syncConflictsBanner(n), original.syncConflictsBanner(n)),
          (l) => l.syncConflictsBanner(n));
  @override
  String syncLastSyncCounts(int received, int sent) =>
      _real(_long(super.syncLastSyncCounts(received, sent), original.syncLastSyncCounts(received, sent)),
          (l) => l.syncLastSyncCounts(received, sent));
  @override
  String syncPairedOn(String date) =>
      _real(_long(super.syncPairedOn(date), original.syncPairedOn(date)),
          (l) => l.syncPairedOn(date));
  @override
  String syncNamePaired(String name, String date) =>
      _real(_long(super.syncNamePaired(name, date), original.syncNamePaired(name, date)),
          (l) => l.syncNamePaired(name, date));
  @override
  String syncRemoveTitle(String name) =>
      _real(_long(super.syncRemoveTitle(name), original.syncRemoveTitle(name)),
          (l) => l.syncRemoveTitle(name));
  @override
  String syncedAt(String time) =>
      _real(_long(super.syncedAt(time), original.syncedAt(time)),
          (l) => l.syncedAt(time));
  @override
  String syncedAgo(String time) =>
      _real(_long(super.syncedAgo(time), original.syncedAgo(time)),
          (l) => l.syncedAgo(time));
  @override
  String syncPairConnectingTo(String name) =>
      _real(_long(super.syncPairConnectingTo(name), original.syncPairConnectingTo(name)),
          (l) => l.syncPairConnectingTo(name));
  @override
  String syncPairReason(String name) =>
      _real(_long(super.syncPairReason(name), original.syncPairReason(name)),
          (l) => l.syncPairReason(name));
  @override
  String syncPairCodeBody(String name) =>
      _real(_long(super.syncPairCodeBody(name), original.syncPairCodeBody(name)),
          (l) => l.syncPairCodeBody(name));
  @override
  String syncPairWaiting(String name) =>
      _real(_long(super.syncPairWaiting(name), original.syncPairWaiting(name)),
          (l) => l.syncPairWaiting(name));
  @override
  String syncMergingBody(String name) =>
      _real(_long(super.syncMergingBody(name), original.syncMergingBody(name)),
          (l) => l.syncMergingBody(name));
  @override
  String syncDoneTitle(String name) =>
      _real(_long(super.syncDoneTitle(name), original.syncDoneTitle(name)),
          (l) => l.syncDoneTitle(name));
  @override
  String syncShowCodeLeft(String time) =>
      _real(_long(super.syncShowCodeLeft(time), original.syncShowCodeLeft(time)),
          (l) => l.syncShowCodeLeft(time));
  @override
  String syncMergeSummary(int local, String name, int remote, int total) =>
      _real(_long(super.syncMergeSummary(local, name, remote, total), original.syncMergeSummary(local, name, remote, total)),
          (l) => l.syncMergeSummary(local, name, remote, total));
  @override
  String syncMergeSimilarCount(int n) =>
      _real(_long(super.syncMergeSimilarCount(n), original.syncMergeSimilarCount(n)),
          (l) => l.syncMergeSimilarCount(n));
  @override
  String syncMergeRemovedPeer(String name) =>
      _real(_long(super.syncMergeRemovedPeer(name), original.syncMergeRemovedPeer(name)),
          (l) => l.syncMergeRemovedPeer(name));
  @override
  String syncSendTo(String name) =>
      _real(_long(super.syncSendTo(name), original.syncSendTo(name)),
          (l) => l.syncSendTo(name));
  @override
  String syncSendDone(String name) =>
      _real(_long(super.syncSendDone(name), original.syncSendDone(name)),
          (l) => l.syncSendDone(name));
  @override
  String syncTroubleNotFound(String name) =>
      _real(_long(super.syncTroubleNotFound(name), original.syncTroubleNotFound(name)),
          (l) => l.syncTroubleNotFound(name));
  @override
  String syncTroubleStillNot(String name) =>
      _real(_long(super.syncTroubleStillNot(name), original.syncTroubleStillNot(name)),
          (l) => l.syncTroubleStillNot(name));
  @override
  String syncTroubleFound(String name) =>
      _real(_long(super.syncTroubleFound(name), original.syncTroubleFound(name)),
          (l) => l.syncTroubleFound(name));
  @override
  String syncDesktopItems(int n) =>
      _real(_long(super.syncDesktopItems(n), original.syncDesktopItems(n)),
          (l) => l.syncDesktopItems(n));
  @override
  String syncDesktopClipOn(int n) =>
      _real(_long(super.syncDesktopClipOn(n), original.syncDesktopClipOn(n)),
          (l) => l.syncDesktopClipOn(n));
  @override
  String syncDesktopCodeLeft(String time) =>
      _real(_long(super.syncDesktopCodeLeft(time), original.syncDesktopCodeLeft(time)),
          (l) => l.syncDesktopCodeLeft(time));
  @override
  String syncDesktopPairWith(String name) =>
      _real(_long(super.syncDesktopPairWith(name), original.syncDesktopPairWith(name)),
          (l) => l.syncDesktopPairWith(name));
  @override
  String syncDesktopPairCheck(String name, String different) =>
      _real(_long(super.syncDesktopPairCheck(name, different), original.syncDesktopPairCheck(name, different)),
          (l) => l.syncDesktopPairCheck(name, different));
  @override
  String syncDesktopMergeSummary(int local, String name, int remote, int total) =>
      _real(_long(super.syncDesktopMergeSummary(local, name, remote, total), original.syncDesktopMergeSummary(local, name, remote, total)),
          (l) => l.syncDesktopMergeSummary(local, name, remote, total));
  @override
  String syncDesktopClipNoDevice(String toggle) =>
      _real(_long(super.syncDesktopClipNoDevice(toggle), original.syncDesktopClipNoDevice(toggle)),
          (l) => l.syncDesktopClipNoDevice(toggle));
  @override
  String syncDesktopConflictCurrent(String time) =>
      _real(_long(super.syncDesktopConflictCurrent(time), original.syncDesktopConflictCurrent(time)),
          (l) => l.syncDesktopConflictCurrent(time));
  @override
  String syncDesktopConflictNoteOther(String both) =>
      _real(_long(super.syncDesktopConflictNoteOther(both), original.syncDesktopConflictNoteOther(both)),
          (l) => l.syncDesktopConflictNoteOther(both));
  @override
  String shellHotkeyHint(String keys) =>
      _real(_long(super.shellHotkeyHint(keys), original.shellHotkeyHint(keys)),
          (l) => l.shellHotkeyHint(keys));
  @override
  String shellCopied(String label) =>
      _real(_long(super.shellCopied(label), original.shellCopied(label)),
          (l) => l.shellCopied(label));
  @override
  String shellMissing(String label) =>
      _real(_long(super.shellMissing(label), original.shellMissing(label)),
          (l) => l.shellMissing(label));
  @override
  String shellSynced(String name) =>
      _real(_long(super.shellSynced(name), original.shellSynced(name)),
          (l) => l.shellSynced(name));
  @override
  String desktopClipboardOnlineA11y(String name) =>
      _real(_long(super.desktopClipboardOnlineA11y(name), original.desktopClipboardOnlineA11y(name)),
          (l) => l.desktopClipboardOnlineA11y(name));
  @override
  String syncUndoUntil(String date) =>
      _real(_long(super.syncUndoUntil(date), original.syncUndoUntil(date)),
          (l) => l.syncUndoUntil(date));
  @override
  String desktopGenAnother(String key) =>
      _real(_long(super.desktopGenAnother(key), original.desktopGenAnother(key)),
          (l) => l.desktopGenAnother(key));
  @override
  String desktopBackedUpAt(String time) =>
      _real(_long(super.desktopBackedUpAt(time), original.desktopBackedUpAt(time)),
          (l) => l.desktopBackedUpAt(time));
  @override
  String desktopBackedUpAgo(String time) =>
      _real(_long(super.desktopBackedUpAgo(time), original.desktopBackedUpAgo(time)),
          (l) => l.desktopBackedUpAgo(time));
  @override
  String syncDesktopScannedBody(String name) =>
      _real(_long(super.syncDesktopScannedBody(name), original.syncDesktopScannedBody(name)),
          (l) => l.syncDesktopScannedBody(name));
  @override
  String settingsImportSuccessInTrash(int n) =>
      _real(_long(super.settingsImportSuccessInTrash(n), original.settingsImportSuccessInTrash(n)),
          (l) => l.settingsImportSuccessInTrash(n));
  @override
  String syncSendOffHere(String name, String toggle) =>
      _real(_long(super.syncSendOffHere(name, toggle), original.syncSendOffHere(name, toggle)),
          (l) => l.syncSendOffHere(name, toggle));
  @override
  String syncSendOffThere(String name, String toggle) =>
      _real(_long(super.syncSendOffThere(name, toggle), original.syncSendOffThere(name, toggle)),
          (l) => l.syncSendOffThere(name, toggle));
  @override
  String syncSendPeerLocked(String name) =>
      _real(_long(super.syncSendPeerLocked(name), original.syncSendPeerLocked(name)),
          (l) => l.syncSendPeerLocked(name));
  @override
  String syncSendPartly(String names, String toggle) =>
      _real(_long(super.syncSendPartly(names, toggle), original.syncSendPartly(names, toggle)),
          (l) => l.syncSendPartly(names, toggle));
}

class PseudoDelegate extends LocalizationsDelegate<AppLocalizations> {
  const PseudoDelegate();
  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.delegate.isSupported(locale);
  @override
  Future<AppLocalizations> load(Locale locale) => AppLocalizations.delegate
      .load(locale)
      .then((l) => PseudoLocalizations(wrapLineBreak(l)));
  @override
  bool shouldReload(PseudoDelegate old) => false;
}
