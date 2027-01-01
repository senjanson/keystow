// ignore_for_file: text_direction_code_point_in_literal
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale('ru'),
    Locale('tr'),
    Locale('vi'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')
  ];

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get commonCopy;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get commonNotNow;

  /// No description provided for @snackCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Copy failed: {error}'**
  String snackCopyFailed(String error);

  /// No description provided for @navVault.
  ///
  /// In en, this message translates to:
  /// **'Vault'**
  String get navVault;

  /// No description provided for @navGenerator.
  ///
  /// In en, this message translates to:
  /// **'Gen'**
  String get navGenerator;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @localeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get localeSystem;

  /// No description provided for @localeChooseDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get localeChooseDialogTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSectionGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsSectionGeneral;

  /// No description provided for @settingsSectionSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSectionSecurity;

  /// No description provided for @settingsSectionData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsSectionData;

  /// No description provided for @settingsSectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsSectionAbout;

  /// No description provided for @settingsLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageTitle;

  /// No description provided for @authSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set master password'**
  String get authSetupTitle;

  /// No description provided for @authSetupHelp.
  ///
  /// In en, this message translates to:
  /// **'This password unlocks your entire vault. It cannot be recovered.'**
  String get authSetupHelp;

  /// No description provided for @authSetupMasterPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Master password'**
  String get authSetupMasterPasswordLabel;

  /// No description provided for @authSetupConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authSetupConfirmPasswordLabel;

  /// No description provided for @authSetupPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get authSetupPasswordTooShort;

  /// No description provided for @authSetupPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a password'**
  String get authSetupPasswordRequired;

  /// No description provided for @authSetupPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authSetupPasswordMismatch;

  /// No description provided for @authSetupStrengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get authSetupStrengthLabel;

  /// No description provided for @authSetupStrengthUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not entered'**
  String get authSetupStrengthUnknown;

  /// No description provided for @authSetupStrengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get authSetupStrengthWeak;

  /// No description provided for @authSetupStrengthFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get authSetupStrengthFair;

  /// No description provided for @authSetupStrengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get authSetupStrengthStrong;

  /// No description provided for @authSetupStrengthVeryStrong.
  ///
  /// In en, this message translates to:
  /// **'Very strong'**
  String get authSetupStrengthVeryStrong;

  /// No description provided for @authSetupBiometricUnlock.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock'**
  String get authSetupBiometricUnlock;

  /// No description provided for @authSetupBiometricReason.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity to enable biometric unlock'**
  String get authSetupBiometricReason;

  /// No description provided for @authSetupBiometricSkipped.
  ///
  /// In en, this message translates to:
  /// **'Biometric verification canceled; biometric unlock not enabled.'**
  String get authSetupBiometricSkipped;

  /// No description provided for @authSetupCreateButton.
  ///
  /// In en, this message translates to:
  /// **'Create vault'**
  String get authSetupCreateButton;

  /// No description provided for @authLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter master password'**
  String get authLockSubtitle;

  /// No description provided for @authLockPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Master password'**
  String get authLockPasswordHint;

  /// No description provided for @authLockWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password, please try again'**
  String get authLockWrongPassword;

  /// No description provided for @authLockWrongPasswordCount.
  ///
  /// In en, this message translates to:
  /// **'Wrong password ({count} failed attempts)'**
  String authLockWrongPasswordCount(int count);

  /// No description provided for @authLockThrottled.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong attempts. Try again in {wait}'**
  String authLockThrottled(String wait);

  /// No description provided for @authLockWaitSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 second} other{{count} seconds}}'**
  String authLockWaitSeconds(int count);

  /// No description provided for @authLockWaitMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String authLockWaitMinutes(int count);

  /// No description provided for @authLockUnlockButton.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get authLockUnlockButton;

  /// No description provided for @authLockFaceId.
  ///
  /// In en, this message translates to:
  /// **'Face ID'**
  String get authLockFaceId;

  /// No description provided for @authLockTouchId.
  ///
  /// In en, this message translates to:
  /// **'Touch ID'**
  String get authLockTouchId;

  /// No description provided for @vaultListTitle.
  ///
  /// In en, this message translates to:
  /// **'Vault'**
  String get vaultListTitle;

  /// No description provided for @vaultListItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 items} =1{1 item} other{{count} items}}'**
  String vaultListItemCount(int count);

  /// No description provided for @vaultListSortGrouped.
  ///
  /// In en, this message translates to:
  /// **'Grouped'**
  String get vaultListSortGrouped;

  /// No description provided for @vaultListSortAlphabetical.
  ///
  /// In en, this message translates to:
  /// **'A → Z'**
  String get vaultListSortAlphabetical;

  /// No description provided for @vaultListSortRecentlyUsed.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get vaultListSortRecentlyUsed;

  /// No description provided for @vaultListSortAddedTime.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get vaultListSortAddedTime;

  /// No description provided for @vaultListSortSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get vaultListSortSheetTitle;

  /// No description provided for @vaultListSortLabelGrouped.
  ///
  /// In en, this message translates to:
  /// **'Grouped'**
  String get vaultListSortLabelGrouped;

  /// No description provided for @vaultListSortLabelAlphabetical.
  ///
  /// In en, this message translates to:
  /// **'Alphabetical'**
  String get vaultListSortLabelAlphabetical;

  /// No description provided for @vaultListSortLabelRecentlyUsed.
  ///
  /// In en, this message translates to:
  /// **'Recently used'**
  String get vaultListSortLabelRecentlyUsed;

  /// No description provided for @vaultListSortLabelNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get vaultListSortLabelNewest;

  /// No description provided for @vaultListFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get vaultListFilterAll;

  /// No description provided for @vaultListOverflowCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get vaultListOverflowCategories;

  /// No description provided for @vaultListOverflowTrash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get vaultListOverflowTrash;

  /// No description provided for @vaultListSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search title, username, URL…'**
  String get vaultListSearchHint;

  /// No description provided for @vaultListSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'Type to start searching'**
  String get vaultListSearchEmpty;

  /// No description provided for @vaultListSearchNoResult.
  ///
  /// In en, this message translates to:
  /// **'No matching items found'**
  String get vaultListSearchNoResult;

  /// No description provided for @vaultListSearchError.
  ///
  /// In en, this message translates to:
  /// **'Search failed: {error}'**
  String vaultListSearchError(String error);

  /// No description provided for @vaultListSectionFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get vaultListSectionFavorites;

  /// No description provided for @vaultListSectionOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get vaultListSectionOther;

  /// No description provided for @vaultListErrorLoading.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String vaultListErrorLoading(String error);

  /// No description provided for @vaultListTrashDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Move to Trash'**
  String get vaultListTrashDialogTitle;

  /// No description provided for @vaultListTrashDialogContent.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will be moved to the Trash. You can restore or permanently delete it there.'**
  String vaultListTrashDialogContent(String title);

  /// No description provided for @vaultListTrashConfirm.
  ///
  /// In en, this message translates to:
  /// **'Move to Trash'**
  String get vaultListTrashConfirm;

  /// No description provided for @vaultListQuickCopyCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied {label} (auto-clears in 30 s)'**
  String vaultListQuickCopyCopied(String label);

  /// No description provided for @vaultListQuickCopyLoadError.
  ///
  /// In en, this message translates to:
  /// **'Load failed: {error}'**
  String vaultListQuickCopyLoadError(String error);

  /// No description provided for @vaultListQuickCopyNoData.
  ///
  /// In en, this message translates to:
  /// **'Unable to load data'**
  String get vaultListQuickCopyNoData;

  /// No description provided for @vaultListQuickCopyNoFields.
  ///
  /// In en, this message translates to:
  /// **'No quick-copy fields for this item type'**
  String get vaultListQuickCopyNoFields;

  /// No description provided for @vaultListQuickCopyCopyUsername.
  ///
  /// In en, this message translates to:
  /// **'Copy username'**
  String get vaultListQuickCopyCopyUsername;

  /// No description provided for @vaultListQuickCopyCopyPassword.
  ///
  /// In en, this message translates to:
  /// **'Copy password'**
  String get vaultListQuickCopyCopyPassword;

  /// No description provided for @vaultListQuickCopyCopyTotpSecret.
  ///
  /// In en, this message translates to:
  /// **'Copy TOTP secret'**
  String get vaultListQuickCopyCopyTotpSecret;

  /// No description provided for @vaultListQuickCopyCopyCardNumber.
  ///
  /// In en, this message translates to:
  /// **'Copy card number'**
  String get vaultListQuickCopyCopyCardNumber;

  /// No description provided for @vaultListQuickCopyCopyCvv.
  ///
  /// In en, this message translates to:
  /// **'Copy CVV'**
  String get vaultListQuickCopyCopyCvv;

  /// No description provided for @vaultListQuickCopyLabelUsername.
  ///
  /// In en, this message translates to:
  /// **'username'**
  String get vaultListQuickCopyLabelUsername;

  /// No description provided for @vaultListQuickCopyLabelPassword.
  ///
  /// In en, this message translates to:
  /// **'password'**
  String get vaultListQuickCopyLabelPassword;

  /// No description provided for @vaultListQuickCopyLabelTotpSecret.
  ///
  /// In en, this message translates to:
  /// **'TOTP secret'**
  String get vaultListQuickCopyLabelTotpSecret;

  /// No description provided for @vaultListQuickCopyLabelCardNumber.
  ///
  /// In en, this message translates to:
  /// **'card number'**
  String get vaultListQuickCopyLabelCardNumber;

  /// No description provided for @vaultListQuickCopyLabelCvv.
  ///
  /// In en, this message translates to:
  /// **'CVV'**
  String get vaultListQuickCopyLabelCvv;

  /// No description provided for @vaultListEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No items yet'**
  String get vaultListEmptyTitle;

  /// No description provided for @vaultListEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add your first item'**
  String get vaultListEmptySubtitle;

  /// No description provided for @vaultListDbIntegrityTitle.
  ///
  /// In en, this message translates to:
  /// **'Database Integrity Check Failed'**
  String get vaultListDbIntegrityTitle;

  /// No description provided for @vaultListDbIntegrityContent.
  ///
  /// In en, this message translates to:
  /// **'The database may be corrupted.\n\nIt is recommended to restore from a backup immediately, or contact the developer for help.'**
  String get vaultListDbIntegrityContent;

  /// No description provided for @vaultListDbIntegrityIgnore.
  ///
  /// In en, this message translates to:
  /// **'Ignore'**
  String get vaultListDbIntegrityIgnore;

  /// No description provided for @vaultListDbIntegrityRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get vaultListDbIntegrityRestore;

  /// No description provided for @vaultListIosBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Configure Auto Backup'**
  String get vaultListIosBackupTitle;

  /// No description provided for @vaultListIosBackupContent.
  ///
  /// In en, this message translates to:
  /// **'To prevent data loss if the app crashes or is deleted, it is strongly recommended to enable auto backup now: choose a folder in the Files app (a folder in iCloud Drive or a third-party cloud service is recommended), and encrypted backups will be written there automatically.\n\nYou can change this later in Settings.'**
  String get vaultListIosBackupContent;

  /// No description provided for @vaultListIosBackupLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get vaultListIosBackupLater;

  /// No description provided for @vaultListIosBackupIcloud.
  ///
  /// In en, this message translates to:
  /// **'Enable iCloud'**
  String get vaultListIosBackupIcloud;

  /// No description provided for @vaultListIosBackupChooseDir.
  ///
  /// In en, this message translates to:
  /// **'Choose folder'**
  String get vaultListIosBackupChooseDir;

  /// No description provided for @vaultListIosIcloudUnavailable.
  ///
  /// In en, this message translates to:
  /// **'iCloud is not available on this device. Please choose an external folder instead.'**
  String get vaultListIosIcloudUnavailable;

  /// No description provided for @vaultListIosIcloudSignIn.
  ///
  /// In en, this message translates to:
  /// **'iCloud is unavailable. Make sure you are signed in to iCloud with iCloud Drive turned on. If it still fails, this build has no iCloud access; choose a folder instead.'**
  String get vaultListIosIcloudSignIn;

  /// No description provided for @vaultListIosIcloudEnabled.
  ///
  /// In en, this message translates to:
  /// **'iCloud Drive backup enabled'**
  String get vaultListIosIcloudEnabled;

  /// No description provided for @vaultListIosNoDirSelected.
  ///
  /// In en, this message translates to:
  /// **'No folder selected. You will be reminded on next launch.'**
  String get vaultListIosNoDirSelected;

  /// No description provided for @vaultListIosDirEnabled.
  ///
  /// In en, this message translates to:
  /// **'Auto backup enabled: {dir}'**
  String vaultListIosDirEnabled(String dir);

  /// No description provided for @vaultEditNavCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get vaultEditNavCancel;

  /// No description provided for @vaultEditNavSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get vaultEditNavSave;

  /// No description provided for @vaultEditNavTitleNew.
  ///
  /// In en, this message translates to:
  /// **'New item'**
  String get vaultEditNavTitleNew;

  /// No description provided for @vaultEditNavTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get vaultEditNavTitleEdit;

  /// No description provided for @vaultEditDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get vaultEditDiscardTitle;

  /// No description provided for @vaultEditDiscardContent.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes.\nDiscarding cannot be undone.'**
  String get vaultEditDiscardContent;

  /// No description provided for @vaultEditDiscardKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get vaultEditDiscardKeepEditing;

  /// No description provided for @vaultEditDiscardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get vaultEditDiscardConfirm;

  /// No description provided for @vaultDraftLossTitle.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes'**
  String get vaultDraftLossTitle;

  /// No description provided for @vaultDraftLossContent.
  ///
  /// In en, this message translates to:
  /// **'You were editing an item when Keystow locked, and it wasn\'t saved.\nUnlock to keep editing. If you quit now, the changes are lost.'**
  String get vaultDraftLossContent;

  /// No description provided for @vaultDraftLossStay.
  ///
  /// In en, this message translates to:
  /// **'Don\'t quit'**
  String get vaultDraftLossStay;

  /// No description provided for @vaultDraftLossQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit anyway'**
  String get vaultDraftLossQuit;

  /// No description provided for @vaultEditLeftoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Some content won’t be saved'**
  String get vaultEditLeftoverTitle;

  /// No description provided for @vaultEditLeftoverBody.
  ///
  /// In en, this message translates to:
  /// **'After changing the type there’s no place for these, so they won’t be saved:'**
  String get vaultEditLeftoverBody;

  /// No description provided for @vaultEditLeftoverSave.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get vaultEditLeftoverSave;

  /// No description provided for @vaultEditSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Save failed: {error}'**
  String vaultEditSaveFailed(String error);

  /// No description provided for @vaultEditFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get vaultEditFieldTitle;

  /// No description provided for @vaultEditFieldTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. GitHub'**
  String get vaultEditFieldTitleHint;

  /// No description provided for @vaultEditFieldTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a title'**
  String get vaultEditFieldTitleRequired;

  /// No description provided for @vaultEditTypeLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get vaultEditTypeLogin;

  /// No description provided for @vaultEditTypeCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get vaultEditTypeCard;

  /// No description provided for @vaultEditTypeIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get vaultEditTypeIdentity;

  /// No description provided for @vaultEditTypeNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get vaultEditTypeNote;

  /// No description provided for @vaultEditSectionCredentials.
  ///
  /// In en, this message translates to:
  /// **'Credentials'**
  String get vaultEditSectionCredentials;

  /// No description provided for @vaultEditSectionNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get vaultEditSectionNotes;

  /// No description provided for @vaultEditSectionCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get vaultEditSectionCard;

  /// No description provided for @vaultEditSectionIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get vaultEditSectionIdentity;

  /// No description provided for @vaultEditSectionAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get vaultEditSectionAddress;

  /// No description provided for @vaultEditSectionNoteContent.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get vaultEditSectionNoteContent;

  /// No description provided for @vaultEditSectionOrganise.
  ///
  /// In en, this message translates to:
  /// **'Organize'**
  String get vaultEditSectionOrganise;

  /// No description provided for @vaultEditFieldUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get vaultEditFieldUsername;

  /// No description provided for @vaultEditFieldPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get vaultEditFieldPassword;

  /// No description provided for @vaultEditFieldTotp.
  ///
  /// In en, this message translates to:
  /// **'TOTP'**
  String get vaultEditFieldTotp;

  /// No description provided for @vaultEditFieldNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get vaultEditFieldNote;

  /// No description provided for @vaultEditFieldCardholder.
  ///
  /// In en, this message translates to:
  /// **'Cardholder'**
  String get vaultEditFieldCardholder;

  /// No description provided for @vaultEditFieldCardNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get vaultEditFieldCardNumber;

  /// No description provided for @vaultEditFieldCardBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get vaultEditFieldCardBrand;

  /// No description provided for @vaultEditFieldExpMonth.
  ///
  /// In en, this message translates to:
  /// **'Exp month'**
  String get vaultEditFieldExpMonth;

  /// No description provided for @vaultEditFieldExpYear.
  ///
  /// In en, this message translates to:
  /// **'Exp year'**
  String get vaultEditFieldExpYear;

  /// No description provided for @vaultEditFieldCvv.
  ///
  /// In en, this message translates to:
  /// **'CVV'**
  String get vaultEditFieldCvv;

  /// No description provided for @vaultEditFieldFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get vaultEditFieldFirstName;

  /// No description provided for @vaultEditFieldLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get vaultEditFieldLastName;

  /// No description provided for @vaultEditFieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get vaultEditFieldEmail;

  /// No description provided for @vaultEditFieldPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get vaultEditFieldPhone;

  /// No description provided for @vaultEditFieldAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get vaultEditFieldAddress;

  /// No description provided for @vaultEditHintOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get vaultEditHintOptional;

  /// No description provided for @vaultEditHintCardholderName.
  ///
  /// In en, this message translates to:
  /// **'Name on card'**
  String get vaultEditHintCardholderName;

  /// No description provided for @vaultEditHintCardNumber.
  ///
  /// In en, this message translates to:
  /// **'0000 0000 0000 0000'**
  String get vaultEditHintCardNumber;

  /// No description provided for @vaultEditHintCardBrand.
  ///
  /// In en, this message translates to:
  /// **'Visa / Mastercard…'**
  String get vaultEditHintCardBrand;

  /// No description provided for @vaultEditHintExpMonth.
  ///
  /// In en, this message translates to:
  /// **'MM'**
  String get vaultEditHintExpMonth;

  /// No description provided for @vaultEditHintExpYear.
  ///
  /// In en, this message translates to:
  /// **'YYYY'**
  String get vaultEditHintExpYear;

  /// No description provided for @vaultEditHintCvv.
  ///
  /// In en, this message translates to:
  /// **'•••'**
  String get vaultEditHintCvv;

  /// No description provided for @vaultEditHintSecureNote.
  ///
  /// In en, this message translates to:
  /// **'Enter encrypted note here…'**
  String get vaultEditHintSecureNote;

  /// No description provided for @vaultEditNoteRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter content'**
  String get vaultEditNoteRequired;

  /// No description provided for @vaultEditPasswordHintAutoGenerate.
  ///
  /// In en, this message translates to:
  /// **'Tap the button to generate'**
  String get vaultEditPasswordHintAutoGenerate;

  /// No description provided for @vaultEditTotpHint.
  ///
  /// In en, this message translates to:
  /// **'Scan QR or enter manually'**
  String get vaultEditTotpHint;

  /// No description provided for @vaultEditNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Add notes…'**
  String get vaultEditNotesHint;

  /// No description provided for @vaultEditAddUrl.
  ///
  /// In en, this message translates to:
  /// **'Add URL'**
  String get vaultEditAddUrl;

  /// No description provided for @vaultEditFieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get vaultEditFieldCategory;

  /// No description provided for @vaultEditFieldFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get vaultEditFieldFavorite;

  /// No description provided for @vaultEditCategoryNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get vaultEditCategoryNone;

  /// No description provided for @vaultEditCategoryPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose category'**
  String get vaultEditCategoryPickerTitle;

  /// No description provided for @vaultEditCategoryPickerNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get vaultEditCategoryPickerNone;

  /// No description provided for @vaultDetailLoadError.
  ///
  /// In en, this message translates to:
  /// **'Load failed: {error}'**
  String vaultDetailLoadError(String error);

  /// No description provided for @vaultDetailNotFound.
  ///
  /// In en, this message translates to:
  /// **'Item not found'**
  String get vaultDetailNotFound;

  /// No description provided for @vaultDetailSectionCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get vaultDetailSectionCustom;

  /// No description provided for @vaultDetailSectionHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get vaultDetailSectionHistory;

  /// No description provided for @vaultDetailFieldWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get vaultDetailFieldWebsite;

  /// No description provided for @vaultDetailFieldExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry'**
  String get vaultDetailFieldExpiry;

  /// No description provided for @vaultDetailFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get vaultDetailFieldName;

  /// No description provided for @vaultDetailFieldContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get vaultDetailFieldContent;

  /// No description provided for @vaultDetailTotpInvalidKey.
  ///
  /// In en, this message translates to:
  /// **'Invalid key'**
  String get vaultDetailTotpInvalidKey;

  /// No description provided for @vaultDetailCopiedAutoClear.
  ///
  /// In en, this message translates to:
  /// **'Copied {label} (auto-clears in 30 s)'**
  String vaultDetailCopiedAutoClear(String label);

  /// No description provided for @vaultDetailHistoryLastUsed.
  ///
  /// In en, this message translates to:
  /// **'Last used'**
  String get vaultDetailHistoryLastUsed;

  /// No description provided for @vaultDetailHistoryModified.
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get vaultDetailHistoryModified;

  /// No description provided for @vaultDetailHistoryCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get vaultDetailHistoryCreated;

  /// No description provided for @vaultDetailTimeJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get vaultDetailTimeJustNow;

  /// No description provided for @vaultDetailMoreTooltip.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get vaultDetailMoreTooltip;

  /// No description provided for @vaultTrashTitle.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get vaultTrashTitle;

  /// No description provided for @vaultTrashEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get vaultTrashEmpty;

  /// No description provided for @vaultTrashBannerText.
  ///
  /// In en, this message translates to:
  /// **'Items auto-delete after 30 days.'**
  String get vaultTrashBannerText;

  /// No description provided for @vaultTrashEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Trash is empty'**
  String get vaultTrashEmptyTitle;

  /// No description provided for @vaultTrashDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days}d left'**
  String vaultTrashDaysLeft(int days);

  /// No description provided for @vaultTrashMenuRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get vaultTrashMenuRestore;

  /// No description provided for @vaultTrashMenuDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get vaultTrashMenuDelete;

  /// No description provided for @vaultTrashMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get vaultTrashMenuTooltip;

  /// No description provided for @vaultTrashConfirmEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Empty Trash'**
  String get vaultTrashConfirmEmptyTitle;

  /// No description provided for @vaultTrashConfirmEmptyContent.
  ///
  /// In en, this message translates to:
  /// **'All items in the Trash will be permanently deleted and cannot be recovered.'**
  String get vaultTrashConfirmEmptyContent;

  /// No description provided for @vaultTrashConfirmEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get vaultTrashConfirmEmptyAction;

  /// No description provided for @vaultTrashConfirmDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get vaultTrashConfirmDeleteTitle;

  /// No description provided for @vaultTrashConfirmDeleteContent.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will be permanently deleted and cannot be recovered.'**
  String vaultTrashConfirmDeleteContent(String title);

  /// No description provided for @vaultTrashRestoredSnack.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" restored'**
  String vaultTrashRestoredSnack(String title);

  /// No description provided for @vaultTrashDeletedSnack.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" permanently deleted'**
  String vaultTrashDeletedSnack(String title);

  /// No description provided for @vaultTrashLoadError.
  ///
  /// In en, this message translates to:
  /// **'Load failed: {error}'**
  String vaultTrashLoadError(String error);

  /// No description provided for @vaultHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Password Health'**
  String get vaultHealthTitle;

  /// No description provided for @vaultHealthScanError.
  ///
  /// In en, this message translates to:
  /// **'Scan failed: {error}'**
  String vaultHealthScanError(String error);

  /// No description provided for @vaultHealthScanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning vault…'**
  String get vaultHealthScanning;

  /// No description provided for @vaultHealthHeadlineAllClear.
  ///
  /// In en, this message translates to:
  /// **'All clear'**
  String get vaultHealthHeadlineAllClear;

  /// No description provided for @vaultHealthHeadlineGood.
  ///
  /// In en, this message translates to:
  /// **'Good, but…'**
  String get vaultHealthHeadlineGood;

  /// No description provided for @vaultHealthHeadlineNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get vaultHealthHeadlineNeedsAttention;

  /// No description provided for @vaultHealthScoreOf100.
  ///
  /// In en, this message translates to:
  /// **'OF 100'**
  String get vaultHealthScoreOf100;

  /// No description provided for @vaultHealthIssuesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String vaultHealthIssuesCount(int count);

  /// No description provided for @vaultHealthNeedsAttentionDetail.
  ///
  /// In en, this message translates to:
  /// **'{issues} of {total} items need attention.'**
  String vaultHealthNeedsAttentionDetail(int issues, int total);

  /// No description provided for @vaultHealthStatWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get vaultHealthStatWeak;

  /// No description provided for @vaultHealthStatReused.
  ///
  /// In en, this message translates to:
  /// **'Reused'**
  String get vaultHealthStatReused;

  /// No description provided for @vaultHealthKindWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get vaultHealthKindWeak;

  /// No description provided for @vaultHealthKindReused.
  ///
  /// In en, this message translates to:
  /// **'Reused'**
  String get vaultHealthKindReused;

  /// No description provided for @vaultHealthKindUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Unreadable'**
  String get vaultHealthKindUnreadable;

  /// No description provided for @vaultHealthAllClearTitle.
  ///
  /// In en, this message translates to:
  /// **'All clear'**
  String get vaultHealthAllClearTitle;

  /// No description provided for @vaultHealthAllClearSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No weak or reused passwords found'**
  String get vaultHealthAllClearSubtitle;

  /// No description provided for @vaultTotpNavCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get vaultTotpNavCancel;

  /// No description provided for @vaultTotpTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get vaultTotpTitle;

  /// No description provided for @vaultTotpFrameHint.
  ///
  /// In en, this message translates to:
  /// **'Position the code within the frame'**
  String get vaultTotpFrameHint;

  /// No description provided for @vaultTotpEnterManually.
  ///
  /// In en, this message translates to:
  /// **'Enter key manually'**
  String get vaultTotpEnterManually;

  /// No description provided for @vaultIconTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose icon'**
  String get vaultIconTitle;

  /// No description provided for @vaultIconSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get vaultIconSearchHint;

  /// No description provided for @vaultIconTabBrands.
  ///
  /// In en, this message translates to:
  /// **'Brands'**
  String get vaultIconTabBrands;

  /// No description provided for @vaultIconTabUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get vaultIconTabUpload;

  /// No description provided for @vaultIconCurrentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get vaultIconCurrentLabel;

  /// No description provided for @vaultIconPickFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get vaultIconPickFromGallery;

  /// No description provided for @vaultIconAutoCrop.
  ///
  /// In en, this message translates to:
  /// **'Auto-cropped to square'**
  String get vaultIconAutoCrop;

  /// No description provided for @vaultIconSelectButton.
  ///
  /// In en, this message translates to:
  /// **'Select photo'**
  String get vaultIconSelectButton;

  /// No description provided for @vaultIconUploadError.
  ///
  /// In en, this message translates to:
  /// **'Image processing failed: {error}'**
  String vaultIconUploadError(String error);

  /// No description provided for @vaultIconResetToAuto.
  ///
  /// In en, this message translates to:
  /// **'Reset to auto'**
  String get vaultIconResetToAuto;

  /// No description provided for @vaultIconNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No matching brands found'**
  String get vaultIconNoMatch;

  /// No description provided for @vaultIconCropTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop icon'**
  String get vaultIconCropTitle;

  /// No description provided for @catTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get catTitle;

  /// No description provided for @catCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 categories} =1{1 category} other{{count} categories}}'**
  String catCountLabel(int count);

  /// No description provided for @catItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 items} =1{1 item} other{{count} items}}'**
  String catItemCount(int count);

  /// No description provided for @catEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get catEmptyTitle;

  /// No description provided for @catEmptyAddFirst.
  ///
  /// In en, this message translates to:
  /// **'Add first category'**
  String get catEmptyAddFirst;

  /// No description provided for @catDialogTitleNew.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get catDialogTitleNew;

  /// No description provided for @catDialogTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get catDialogTitleEdit;

  /// No description provided for @catFieldNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get catFieldNameLabel;

  /// No description provided for @catFieldNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Work'**
  String get catFieldNameHint;

  /// No description provided for @catSectionIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get catSectionIcon;

  /// No description provided for @catSectionColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get catSectionColor;

  /// No description provided for @catDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete category'**
  String get catDeleteTitle;

  /// No description provided for @catDeleteContent.
  ///
  /// In en, this message translates to:
  /// **'Delete category \"{name}\"? Items in this category will become uncategorized.'**
  String catDeleteContent(String name);

  /// No description provided for @genTitle.
  ///
  /// In en, this message translates to:
  /// **'Generator'**
  String get genTitle;

  /// No description provided for @genCopiedSnack.
  ///
  /// In en, this message translates to:
  /// **'Copied · auto-clears in 30 s'**
  String get genCopiedSnack;

  /// No description provided for @genGeneratedLabel.
  ///
  /// In en, this message translates to:
  /// **'Generated'**
  String get genGeneratedLabel;

  /// No description provided for @genWordCount.
  ///
  /// In en, this message translates to:
  /// **'{count} words'**
  String genWordCount(int count);

  /// No description provided for @genEntropyHint.
  ///
  /// In en, this message translates to:
  /// **'{chars} chars · entropy {bits} bits'**
  String genEntropyHint(int chars, int bits);

  /// No description provided for @genStrengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get genStrengthLabel;

  /// No description provided for @genModeRandom.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get genModeRandom;

  /// No description provided for @genModePassphrase.
  ///
  /// In en, this message translates to:
  /// **'Passphrase'**
  String get genModePassphrase;

  /// No description provided for @genModePassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get genModePassword;

  /// No description provided for @genModePin.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get genModePin;

  /// No description provided for @genLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get genLength;

  /// No description provided for @genWords.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get genWords;

  /// No description provided for @genUppercase.
  ///
  /// In en, this message translates to:
  /// **'Uppercase'**
  String get genUppercase;

  /// No description provided for @genLowercase.
  ///
  /// In en, this message translates to:
  /// **'Lowercase'**
  String get genLowercase;

  /// No description provided for @genDigits.
  ///
  /// In en, this message translates to:
  /// **'Digits'**
  String get genDigits;

  /// No description provided for @genSymbols.
  ///
  /// In en, this message translates to:
  /// **'Symbols'**
  String get genSymbols;

  /// No description provided for @genSeparatorLabel.
  ///
  /// In en, this message translates to:
  /// **'Separator'**
  String get genSeparatorLabel;

  /// No description provided for @genSepHyphen.
  ///
  /// In en, this message translates to:
  /// **'Hyphen'**
  String get genSepHyphen;

  /// No description provided for @genSepUnderscore.
  ///
  /// In en, this message translates to:
  /// **'Underscore'**
  String get genSepUnderscore;

  /// No description provided for @genSepDot.
  ///
  /// In en, this message translates to:
  /// **'Dot'**
  String get genSepDot;

  /// No description provided for @genSepSpace.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get genSepSpace;

  /// No description provided for @genHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent · {count}'**
  String genHistoryTitle(int count);

  /// No description provided for @genClearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get genClearHistory;

  /// No description provided for @genUsePassword.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get genUsePassword;

  /// No description provided for @genUseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Use this password'**
  String get genUseTooltip;

  /// No description provided for @genSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Generate password'**
  String get genSheetTitle;

  /// No description provided for @settingsAutoLockPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'AUTO-LOCK'**
  String get settingsAutoLockPickerTitle;

  /// No description provided for @settingsTimeout30s.
  ///
  /// In en, this message translates to:
  /// **'30 seconds'**
  String get settingsTimeout30s;

  /// No description provided for @settingsTimeout1m.
  ///
  /// In en, this message translates to:
  /// **'1 minute'**
  String get settingsTimeout1m;

  /// No description provided for @settingsTimeout5m.
  ///
  /// In en, this message translates to:
  /// **'5 minutes'**
  String get settingsTimeout5m;

  /// No description provided for @settingsTimeout15m.
  ///
  /// In en, this message translates to:
  /// **'15 minutes'**
  String get settingsTimeout15m;

  /// No description provided for @settingsTimeoutNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get settingsTimeoutNever;

  /// No description provided for @settingsAutoLock.
  ///
  /// In en, this message translates to:
  /// **'Auto-lock'**
  String get settingsAutoLock;

  /// No description provided for @settingsHealthReport.
  ///
  /// In en, this message translates to:
  /// **'Health report'**
  String get settingsHealthReport;

  /// No description provided for @settingsChangeMasterPassword.
  ///
  /// In en, this message translates to:
  /// **'Change master password'**
  String get settingsChangeMasterPassword;

  /// No description provided for @settingsRebindBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Rebind biometrics'**
  String get settingsRebindBiometrics;

  /// No description provided for @settingsChangePwdTitle.
  ///
  /// In en, this message translates to:
  /// **'Change master password'**
  String get settingsChangePwdTitle;

  /// No description provided for @settingsChangePwdCurrentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get settingsChangePwdCurrentLabel;

  /// No description provided for @settingsChangePwdCurrentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter current password'**
  String get settingsChangePwdCurrentRequired;

  /// No description provided for @settingsChangePwdNewLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get settingsChangePwdNewLabel;

  /// No description provided for @settingsChangePwdConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get settingsChangePwdConfirmLabel;

  /// No description provided for @settingsChangePwdInputHint.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get settingsChangePwdInputHint;

  /// No description provided for @settingsChangePwdSuccess.
  ///
  /// In en, this message translates to:
  /// **'Master password updated'**
  String get settingsChangePwdSuccess;

  /// No description provided for @settingsBackupFolder.
  ///
  /// In en, this message translates to:
  /// **'Backup folder'**
  String get settingsBackupFolder;

  /// No description provided for @settingsBackupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get settingsBackupNow;

  /// No description provided for @settingsResetToDefaultFolder.
  ///
  /// In en, this message translates to:
  /// **'Reset to default folder'**
  String get settingsResetToDefaultFolder;

  /// No description provided for @settingsCompleteIosSetup.
  ///
  /// In en, this message translates to:
  /// **'Complete iOS setup'**
  String get settingsCompleteIosSetup;

  /// No description provided for @settingsBackupNowUnlockFirst.
  ///
  /// In en, this message translates to:
  /// **'Please unlock the vault first'**
  String get settingsBackupNowUnlockFirst;

  /// No description provided for @settingsBackupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup completed'**
  String get settingsBackupSuccess;

  /// No description provided for @settingsBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed. Check folder permissions or cloud connection'**
  String get settingsBackupFailed;

  /// No description provided for @settingsAutoBackupDirSet.
  ///
  /// In en, this message translates to:
  /// **'Backup folder set. iOS auto-backup enabled'**
  String get settingsAutoBackupDirSet;

  /// No description provided for @settingsAutoBackupDirSetGeneric.
  ///
  /// In en, this message translates to:
  /// **'Backup folder set'**
  String get settingsAutoBackupDirSetGeneric;

  /// No description provided for @settingsPickFolderDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Select backup folder'**
  String get settingsPickFolderDialogTitle;

  /// No description provided for @settingsBackupDirCleared.
  ///
  /// In en, this message translates to:
  /// **'Stopped backing up to this folder. Automatic backups are off until you set them up again'**
  String get settingsBackupDirCleared;

  /// No description provided for @settingsBackupDirClearedGeneric.
  ///
  /// In en, this message translates to:
  /// **'Restored default backup folder'**
  String get settingsBackupDirClearedGeneric;

  /// No description provided for @settingsSandboxWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Warning: folder is inside the app sandbox'**
  String get settingsSandboxWarningTitle;

  /// No description provided for @settingsSandboxWarningContent.
  ///
  /// In en, this message translates to:
  /// **'The folder you selected is inside the current app sandbox. Uninstalling or reinstalling the app will delete all backup files permanently.\n\nPlease choose a folder outside the app, for example:\n• macOS: ~/Documents, external drive, iCloud Drive\n• Android: Downloads, Documents, or a public folder on an SD card\n• iOS: Use the Files app to pick a folder in iCloud Drive or outside the app\n\nUse this folder anyway?'**
  String get settingsSandboxWarningContent;

  /// No description provided for @settingsSandboxWarningUseAnyway.
  ///
  /// In en, this message translates to:
  /// **'Use anyway'**
  String get settingsSandboxWarningUseAnyway;

  /// No description provided for @settingsIosAutoBackupSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable iOS auto-backup'**
  String get settingsIosAutoBackupSetupTitle;

  /// No description provided for @settingsIosAutoBackupSetupContent.
  ///
  /// In en, this message translates to:
  /// **'To prevent the default Documents folder from being cleared by the system when the app is uninstalled or reinstalled, iOS auto-backup requires a one-time setup.\n\nChoose one of the following:\n1. Select a folder outside the app sandbox (iCloud Drive recommended)\n2. Enable iCloud Drive cloud backup'**
  String get settingsIosAutoBackupSetupContent;

  /// No description provided for @settingsIosAutoBackupSetupEnableIcloud.
  ///
  /// In en, this message translates to:
  /// **'Enable iCloud'**
  String get settingsIosAutoBackupSetupEnableIcloud;

  /// No description provided for @settingsIosAutoBackupSetupChooseFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose folder'**
  String get settingsIosAutoBackupSetupChooseFolder;

  /// No description provided for @iosBackupWirelessDataNote.
  ///
  /// In en, this message translates to:
  /// **'After you choose a folder, iOS may ask whether to allow wireless data. The system shows this when the folder is accessed; the backup is only written to the folder you chose, and this step doesn\'t need a network connection.'**
  String get iosBackupWirelessDataNote;

  /// No description provided for @settingsBannerIosNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'iOS auto-backup is not enabled. You must first select a folder outside the app sandbox or enable cloud backup.'**
  String get settingsBannerIosNotConfigured;

  /// No description provided for @settingsBannerAndroidDefault.
  ///
  /// In en, this message translates to:
  /// **'When no folder is configured, auto-backup writes to \"PasswordVault Backups\" in the system Downloads folder, which is preserved after uninstalling. It is lost if the phone is lost or factory reset, so copy the backup files to a computer or cloud drive from time to time.'**
  String get settingsBannerAndroidDefault;

  /// No description provided for @settingsBannerIosCloudOnly.
  ///
  /// In en, this message translates to:
  /// **'On iOS, local auto-backup requires selecting an external folder via the Files app. Currently only cloud backup is enabled; consider also selecting an external folder as a second layer.'**
  String get settingsBannerIosCloudOnly;

  /// No description provided for @settingsBannerDefault.
  ///
  /// In en, this message translates to:
  /// **'When no folder is configured, backup writes to the default location. It is recommended to also enable cloud backup or choose a folder outside the app.'**
  String get settingsBannerDefault;

  /// No description provided for @settingsBannerSandboxWarning.
  ///
  /// In en, this message translates to:
  /// **'⚠ The current backup folder is inside the app sandbox. Uninstalling or reinstalling the app will delete all backups. Please switch to a folder outside the sandbox or enable cloud backup.'**
  String get settingsBannerSandboxWarning;

  /// No description provided for @settingsBackupDirDetailNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get settingsBackupDirDetailNotConfigured;

  /// No description provided for @settingsBackupDirDetailNoLocalFolder.
  ///
  /// In en, this message translates to:
  /// **'No local folder selected'**
  String get settingsBackupDirDetailNoLocalFolder;

  /// No description provided for @settingsBackupDirDetailDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get settingsBackupDirDetailDefault;

  /// No description provided for @settingsBackupDirDetailLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get settingsBackupDirDetailLoading;

  /// No description provided for @settingsICloudUploaded.
  ///
  /// In en, this message translates to:
  /// **'Latest backup is in iCloud'**
  String get settingsICloudUploaded;

  /// No description provided for @settingsICloudUploading.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device, waiting to upload'**
  String get settingsICloudUploading;

  /// No description provided for @settingsICloudQuotaExceeded.
  ///
  /// In en, this message translates to:
  /// **'iCloud is full. Latest backup not uploaded'**
  String get settingsICloudQuotaExceeded;

  /// No description provided for @settingsICloudUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Latest backup could not be uploaded'**
  String get settingsICloudUploadFailed;

  /// No description provided for @settingsICloudBackupMissing.
  ///
  /// In en, this message translates to:
  /// **'Latest backup is missing. Back up now'**
  String get settingsICloudBackupMissing;

  /// No description provided for @settingsICloudBackup.
  ///
  /// In en, this message translates to:
  /// **'iCloud Drive backup'**
  String get settingsICloudBackup;

  /// No description provided for @settingsICloudUnavailableHint.
  ///
  /// In en, this message translates to:
  /// **'Not available. Turn on iCloud Drive in iOS Settings, then come back'**
  String get settingsICloudUnavailableHint;

  /// No description provided for @settingsICloudUnavailable.
  ///
  /// In en, this message translates to:
  /// **'iCloud is unavailable. Make sure you are signed in to iCloud with iCloud Drive turned on. If it still fails, this build has no iCloud access; use a backup folder instead.'**
  String get settingsICloudUnavailable;

  /// No description provided for @settingsICloudEnabled.
  ///
  /// In en, this message translates to:
  /// **'iCloud Drive backup enabled'**
  String get settingsICloudEnabled;

  /// No description provided for @settingsICloudDisabledIosWarning.
  ///
  /// In en, this message translates to:
  /// **'iCloud Drive backup disabled. iOS auto-backup is now paused'**
  String get settingsICloudDisabledIosWarning;

  /// No description provided for @settingsICloudDisabled.
  ///
  /// In en, this message translates to:
  /// **'iCloud Drive backup disabled'**
  String get settingsICloudDisabled;

  /// No description provided for @settingsGDriveSignInCanceled.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in was not completed'**
  String get settingsGDriveSignInCanceled;

  /// No description provided for @settingsGDrivePermissionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Drive access was not granted. Try again and tick the Google Drive box on Google\'s page'**
  String get settingsGDrivePermissionNeeded;

  /// No description provided for @settingsGDrivePermissionMissing.
  ///
  /// In en, this message translates to:
  /// **'No Drive access. Tap to allow it again'**
  String get settingsGDrivePermissionMissing;

  /// No description provided for @settingsGDriveQuotaExceeded.
  ///
  /// In en, this message translates to:
  /// **'Google Drive is full. Latest backup not uploaded'**
  String get settingsGDriveQuotaExceeded;

  /// No description provided for @settingsGDriveOffline.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach Google. Check your network'**
  String get settingsGDriveOffline;

  /// No description provided for @settingsGDriveUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Last Google Drive request failed. Tap Back up now to retry'**
  String get settingsGDriveUploadFailed;

  /// No description provided for @settingsGDriveDisabledIosWarning.
  ///
  /// In en, this message translates to:
  /// **'Google Drive backup disabled. iOS auto-backup is now paused'**
  String get settingsGDriveDisabledIosWarning;

  /// No description provided for @settingsGDriveBackup.
  ///
  /// In en, this message translates to:
  /// **'Google Drive backup'**
  String get settingsGDriveBackup;

  /// No description provided for @settingsGDriveConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get settingsGDriveConnected;

  /// No description provided for @settingsGDriveSignInRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Google required'**
  String get settingsGDriveSignInRequired;

  /// No description provided for @settingsGDriveSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed. Please try again'**
  String get settingsGDriveSignInFailed;

  /// No description provided for @settingsGDriveEnabled.
  ///
  /// In en, this message translates to:
  /// **'Google Drive backup enabled'**
  String get settingsGDriveEnabled;

  /// No description provided for @settingsGDriveDisabled.
  ///
  /// In en, this message translates to:
  /// **'Google Drive backup disabled'**
  String get settingsGDriveDisabled;

  /// No description provided for @settingsExportEncryptedBackup.
  ///
  /// In en, this message translates to:
  /// **'Export encrypted backup'**
  String get settingsExportEncryptedBackup;

  /// No description provided for @settingsImportBackup.
  ///
  /// In en, this message translates to:
  /// **'Import from .pvbak file'**
  String get settingsImportBackup;

  /// No description provided for @settingsExportBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Protected by your current master password'**
  String get settingsExportBackupHint;

  /// No description provided for @settingsImportBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the master password used at the time'**
  String get settingsImportBackupHint;

  /// No description provided for @settingsImportBitwarden.
  ///
  /// In en, this message translates to:
  /// **'Import from Bitwarden CSV'**
  String get settingsImportBitwarden;

  /// No description provided for @settingsExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export as CSV'**
  String get settingsExportCsv;

  /// No description provided for @settingsExportCsvTitle.
  ///
  /// In en, this message translates to:
  /// **'Export plaintext CSV'**
  String get settingsExportCsvTitle;

  /// No description provided for @settingsExportCsvContent.
  ///
  /// In en, this message translates to:
  /// **'The CSV file will contain all plaintext passwords (including username, password, and TOTP secret).\n\nOnly do this in a secure environment. Delete the file promptly after export and do not transmit it over insecure channels.'**
  String get settingsExportCsvContent;

  /// No description provided for @settingsExportCsvConfirm.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get settingsExportCsvConfirm;

  /// No description provided for @settingsExportSubject.
  ///
  /// In en, this message translates to:
  /// **'Keystow CSV Export'**
  String get settingsExportSubject;

  /// No description provided for @settingsExportJson.
  ///
  /// In en, this message translates to:
  /// **'Export as JSON'**
  String get settingsExportJson;

  /// No description provided for @settingsExportJsonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Includes cards and identities; can be imported back'**
  String get settingsExportJsonSubtitle;

  /// No description provided for @settingsExportJsonContent.
  ///
  /// In en, this message translates to:
  /// **'The JSON file will contain every item in plaintext: usernames, passwords, TOTP secrets, card numbers and security codes, identities and notes.\n\nOnly do this in a secure environment. Delete the file promptly after export and do not transmit it over insecure channels.'**
  String get settingsExportJsonContent;

  /// No description provided for @settingsExportJsonNotIncluded.
  ///
  /// In en, this message translates to:
  /// **'Items in the trash and custom icons are not included. To move everything to a new device, use an encrypted backup.'**
  String get settingsExportJsonNotIncluded;

  /// No description provided for @settingsExportJsonSubject.
  ///
  /// In en, this message translates to:
  /// **'Keystow JSON Export'**
  String get settingsExportJsonSubject;

  /// No description provided for @settingsExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String settingsExportFailed(String error);

  /// No description provided for @settingsImportModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose import mode'**
  String get settingsImportModeTitle;

  /// No description provided for @settingsImportModeContent.
  ///
  /// In en, this message translates to:
  /// **'Overwrite restore: items from the backup overwrite existing data; items only in the current vault are kept.\n\nAppend merge: only items not already in the vault are imported; existing items are skipped.'**
  String get settingsImportModeContent;

  /// No description provided for @settingsImportModeAppend.
  ///
  /// In en, this message translates to:
  /// **'Append merge'**
  String get settingsImportModeAppend;

  /// No description provided for @settingsImportModeOverwrite.
  ///
  /// In en, this message translates to:
  /// **'Overwrite restore'**
  String get settingsImportModeOverwrite;

  /// No description provided for @settingsImportPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter backup master password'**
  String get settingsImportPasswordTitle;

  /// No description provided for @settingsImportPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Master password'**
  String get settingsImportPasswordLabel;

  /// No description provided for @settingsImportOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get settingsImportOk;

  /// No description provided for @settingsImportReadFileFailed.
  ///
  /// In en, this message translates to:
  /// **'Cannot read file'**
  String get settingsImportReadFileFailed;

  /// No description provided for @settingsImportUnlockFirst.
  ///
  /// In en, this message translates to:
  /// **'Please unlock the vault first'**
  String get settingsImportUnlockFirst;

  /// No description provided for @settingsImportProgress.
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get settingsImportProgress;

  /// No description provided for @settingsImportProgressCount.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total} items'**
  String settingsImportProgressCount(int current, int total);

  /// No description provided for @settingsImportAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing file…'**
  String get settingsImportAnalyzing;

  /// No description provided for @settingsImportBitwardenFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String settingsImportBitwardenFailed(String error);

  /// No description provided for @settingsImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup restored: {added} added{replaced}{skipped}{errors}'**
  String settingsImportSuccess(
      int added, String replaced, String skipped, String errors);

  /// No description provided for @settingsImportSuccessReplaced.
  ///
  /// In en, this message translates to:
  /// **', {n} overwritten'**
  String settingsImportSuccessReplaced(int n);

  /// No description provided for @settingsImportSuccessSkipped.
  ///
  /// In en, this message translates to:
  /// **', {n} skipped'**
  String settingsImportSuccessSkipped(int n);

  /// No description provided for @settingsImportSuccessErrors.
  ///
  /// In en, this message translates to:
  /// **', {n} failed'**
  String settingsImportSuccessErrors(int n);

  /// No description provided for @settingsImportBitwardenSuccess.
  ///
  /// In en, this message translates to:
  /// **'{imported, plural, =1{Imported 1 item{skipped}{errors}} other{Imported {imported} items{skipped}{errors}}}'**
  String settingsImportBitwardenSuccess(
      int imported, String skipped, String errors);

  /// No description provided for @settingsImportLostPasskeys.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{The passkey of 1 item was not imported. Keep your old vault, or you may not be able to sign in to that account.} other{The passkeys of {n} items were not imported. Keep your old vault, or you may not be able to sign in to those accounts.}}'**
  String settingsImportLostPasskeys(int n);

  /// No description provided for @settingsImportLostAttachments.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 item has attachments, and its files were not imported. Keep the original files.} other{{n} items have attachments, and their files were not imported. Keep the original files.}}'**
  String settingsImportLostAttachments(int n);

  /// No description provided for @settingsVersionTitle.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersionTitle;

  /// No description provided for @vaultDetailTimeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1m ago} other{{count}m ago}}'**
  String vaultDetailTimeMinutesAgo(int count);

  /// No description provided for @vaultDetailTimeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1h ago} other{{count}h ago}}'**
  String vaultDetailTimeHoursAgo(int count);

  /// No description provided for @routerLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load: {error}'**
  String routerLoadFailed(String error);

  /// No description provided for @routerItemNotFound.
  ///
  /// In en, this message translates to:
  /// **'Item does not exist or has been deleted'**
  String get routerItemNotFound;

  /// No description provided for @routerPageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found: {error}'**
  String routerPageNotFound(String error);

  /// No description provided for @brandCatPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get brandCatPopular;

  /// No description provided for @brandCatCnSocial.
  ///
  /// In en, this message translates to:
  /// **'Social & Messaging (CN)'**
  String get brandCatCnSocial;

  /// No description provided for @brandCatCnShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping & Lifestyle (CN)'**
  String get brandCatCnShopping;

  /// No description provided for @brandCatCnFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance (CN)'**
  String get brandCatCnFinance;

  /// No description provided for @brandCatGlobalTech.
  ///
  /// In en, this message translates to:
  /// **'Global Tech'**
  String get brandCatGlobalTech;

  /// No description provided for @brandCatGlobalSocial.
  ///
  /// In en, this message translates to:
  /// **'Global Messaging'**
  String get brandCatGlobalSocial;

  /// No description provided for @brandCatGlobalFinance.
  ///
  /// In en, this message translates to:
  /// **'Global Finance'**
  String get brandCatGlobalFinance;

  /// No description provided for @brandCatGlobalShopping.
  ///
  /// In en, this message translates to:
  /// **'Global Shopping'**
  String get brandCatGlobalShopping;

  /// No description provided for @brandCatGlobalMedia.
  ///
  /// In en, this message translates to:
  /// **'Streaming & News'**
  String get brandCatGlobalMedia;

  /// No description provided for @brandCatTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get brandCatTravel;

  /// No description provided for @brandCatFood.
  ///
  /// In en, this message translates to:
  /// **'Food & Delivery'**
  String get brandCatFood;

  /// No description provided for @brandCatCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get brandCatCloud;

  /// No description provided for @brandCatEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get brandCatEmail;

  /// No description provided for @brandCatGaming.
  ///
  /// In en, this message translates to:
  /// **'Gaming'**
  String get brandCatGaming;

  /// No description provided for @brandCatSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security & Tools'**
  String get brandCatSecurity;

  /// No description provided for @vaultErrorSetupFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to initialize vault, please try again'**
  String get vaultErrorSetupFailed;

  /// No description provided for @vaultErrorUnlockUnknown.
  ///
  /// In en, this message translates to:
  /// **'Vault error, please try again later'**
  String get vaultErrorUnlockUnknown;

  /// No description provided for @vaultErrorBiometricFailed.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock failed, please use master password'**
  String get vaultErrorBiometricFailed;

  /// No description provided for @vaultEditDraftRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored the edits you hadn\'t saved before the vault locked'**
  String get vaultEditDraftRestored;

  /// No description provided for @vaultErrorBiometricNeedsPassword.
  ///
  /// In en, this message translates to:
  /// **'This update needs one unlock with your master password. Biometric unlock will work again afterwards.'**
  String get vaultErrorBiometricNeedsPassword;

  /// No description provided for @vaultErrorOldPasswordWrong.
  ///
  /// In en, this message translates to:
  /// **'Current password is incorrect'**
  String get vaultErrorOldPasswordWrong;

  /// No description provided for @vaultErrorSaveNewMasterFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save new master password'**
  String get vaultErrorSaveNewMasterFailed;

  /// No description provided for @vaultErrorChangeMasterRollbackFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to change master password and rollback incomplete, please check data immediately'**
  String get vaultErrorChangeMasterRollbackFailed;

  /// No description provided for @vaultErrorChangeMasterRolledBack.
  ///
  /// In en, this message translates to:
  /// **'Failed to change master password, data has been rolled back'**
  String get vaultErrorChangeMasterRolledBack;

  /// No description provided for @vaultErrorBackupCorrupted.
  ///
  /// In en, this message translates to:
  /// **'The backup file is corrupted or not a supported backup'**
  String get vaultErrorBackupCorrupted;

  /// No description provided for @authLockBiometricReason.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity to unlock the vault'**
  String get authLockBiometricReason;

  /// No description provided for @settingsExportShareSubject.
  ///
  /// In en, this message translates to:
  /// **'Keystow Backup'**
  String get settingsExportShareSubject;

  /// No description provided for @vaultDetailOpenUrlFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this link'**
  String get vaultDetailOpenUrlFailed;

  /// No description provided for @vaultEditLabelUrl.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get vaultEditLabelUrl;

  /// No description provided for @vaultEditLabelTotp.
  ///
  /// In en, this message translates to:
  /// **'TOTP'**
  String get vaultEditLabelTotp;

  /// No description provided for @vaultEditLabelCvv.
  ///
  /// In en, this message translates to:
  /// **'CVV'**
  String get vaultEditLabelCvv;

  /// No description provided for @vaultTotpUnsupportedCode.
  ///
  /// In en, this message translates to:
  /// **'This QR code isn\'t supported. Scan a TOTP two-factor code.'**
  String get vaultTotpUnsupportedCode;

  /// No description provided for @catNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a category name'**
  String get catNameRequired;

  /// No description provided for @catNameDuplicate.
  ///
  /// In en, this message translates to:
  /// **'A category with this name already exists'**
  String get catNameDuplicate;

  /// No description provided for @catDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Delete failed: {error}'**
  String catDeleteFailed(String error);

  /// No description provided for @settingsBannerLastBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'⚠ The last backup failed ({targets}), so recent changes may not be backed up. Check the backup folder permission or cloud connection, then tap \"Back up now\" to retry.'**
  String settingsBannerLastBackupFailed(String targets);

  /// No description provided for @settingsExportCsvNotIncluded.
  ///
  /// In en, this message translates to:
  /// **'Cards, identities and items in the trash are not included, because the Bitwarden CSV format does not support them.'**
  String get settingsExportCsvNotIncluded;

  /// No description provided for @settingsBackupDirInsideApp.
  ///
  /// In en, this message translates to:
  /// **'You can\'t use the app\'s own folder: backups there are deleted when the app is uninstalled. Choose iCloud Drive or another folder under On My iPhone.'**
  String get settingsBackupDirInsideApp;

  /// No description provided for @settingsImportInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Import was interrupted by auto-lock: {imported} imported out of {total} rows. Import the same file again to finish; items already imported are skipped.'**
  String settingsImportInterrupted(int imported, int total);

  /// No description provided for @settingsImportBackupInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Restore was interrupted by auto-lock and did not finish. Please import again.'**
  String get settingsImportBackupInterrupted;

  /// No description provided for @vaultEditAddCustomField.
  ///
  /// In en, this message translates to:
  /// **'Add custom field'**
  String get vaultEditAddCustomField;

  /// No description provided for @vaultEditCustomFieldNameHint.
  ///
  /// In en, this message translates to:
  /// **'Field name'**
  String get vaultEditCustomFieldNameHint;

  /// No description provided for @vaultEditCustomFieldValueHint.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get vaultEditCustomFieldValueHint;

  /// No description provided for @vaultEditCustomFieldHide.
  ///
  /// In en, this message translates to:
  /// **'Hide on the details page'**
  String get vaultEditCustomFieldHide;

  /// No description provided for @vaultEditExpMonthInvalid.
  ///
  /// In en, this message translates to:
  /// **'Expiry month must be between 1 and 12'**
  String get vaultEditExpMonthInvalid;

  /// No description provided for @vaultEditExpYearInvalid.
  ///
  /// In en, this message translates to:
  /// **'Expiry year must be 2 or 4 digits'**
  String get vaultEditExpYearInvalid;

  /// No description provided for @vaultEditKeyboardNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get vaultEditKeyboardNext;

  /// No description provided for @vaultEditKeyboardDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get vaultEditKeyboardDone;

  /// No description provided for @settingsRebindBiometricsDone.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock has been set up again'**
  String get settingsRebindBiometricsDone;

  /// No description provided for @bioPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity'**
  String get bioPromptTitle;

  /// No description provided for @bioPromptHint.
  ///
  /// In en, this message translates to:
  /// **'Verify your biometrics'**
  String get bioPromptHint;

  /// No description provided for @bioNotRecognized.
  ///
  /// In en, this message translates to:
  /// **'Not recognized. Try again.'**
  String get bioNotRecognized;

  /// No description provided for @bioSuccess.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get bioSuccess;

  /// No description provided for @bioRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Biometrics required'**
  String get bioRequiredTitle;

  /// No description provided for @bioScreenLockRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Screen lock required'**
  String get bioScreenLockRequiredTitle;

  /// No description provided for @bioScreenLockSetupDescription.
  ///
  /// In en, this message translates to:
  /// **'Set up a screen lock in system settings first.'**
  String get bioScreenLockSetupDescription;

  /// No description provided for @bioGoToSettings.
  ///
  /// In en, this message translates to:
  /// **'Go to settings'**
  String get bioGoToSettings;

  /// No description provided for @bioGoToSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'No biometrics are enrolled on this device. Add them in system settings.'**
  String get bioGoToSettingsDescription;

  /// iOS 系统弹窗：生物识别因失败次数过多被锁定时的说明
  ///
  /// In en, this message translates to:
  /// **'Biometrics are locked after too many failed attempts. Lock your device and unlock it with its passcode to use them again.'**
  String get bioLockedOut;

  /// No description provided for @commonErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get commonErrorGeneric;

  /// No description provided for @vaultErrorBackupWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong backup password'**
  String get vaultErrorBackupWrongPassword;

  /// No description provided for @vaultErrorBackupNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of the app. Update the app first.'**
  String get vaultErrorBackupNewerVersion;

  /// No description provided for @lockForgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot master password?'**
  String get lockForgotPasswordLink;

  /// No description provided for @lockForgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot your master password'**
  String get lockForgotTitle;

  /// No description provided for @lockForgotNoRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Your master password can\'t be recovered'**
  String get lockForgotNoRecoveryTitle;

  /// No description provided for @lockForgotNoRecoveryBody.
  ///
  /// In en, this message translates to:
  /// **'Only you know your master password. The app doesn\'t store or upload it, and the developer can\'t see or reset it. Without it, the vault on this device can\'t be opened.'**
  String get lockForgotNoRecoveryBody;

  /// No description provided for @lockForgotBiometricBody.
  ///
  /// In en, this message translates to:
  /// **'If your face or fingerprint still unlocks Keystow, unlock it first, then choose “{item}” in Settings. You can import that file into a new vault. Don\'t use an encrypted backup: it needs the master password you forgot.'**
  String lockForgotBiometricBody(String item);

  /// No description provided for @lockForgotRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'You can erase the data and restore from a backup'**
  String get lockForgotRestoreTitle;

  /// No description provided for @lockForgotRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'If you made a backup, erase the data on this device (uninstall and reinstall the app; on Android you can also clear the app\'s data in system settings), create a new vault, then restore from the backup. Anything on this device that wasn\'t backed up will be lost.'**
  String get lockForgotRestoreBody;

  /// No description provided for @lockForgotRestoreIosBody.
  ///
  /// In en, this message translates to:
  /// **'If your backup is in the Keystow folder in the Files app, move it somewhere else first. Uninstalling the app deletes that folder too.'**
  String get lockForgotRestoreIosBody;

  /// No description provided for @lockForgotDesktopTitle.
  ///
  /// In en, this message translates to:
  /// **'You can create a new vault and restore from a backup'**
  String get lockForgotDesktopTitle;

  /// No description provided for @lockForgotDesktopBody.
  ///
  /// In en, this message translates to:
  /// **'On this computer, uninstalling the app doesn\'t remove your data. If you made a backup, quit Keystow completely, then rename the folder below and keep it. Don\'t delete it. Open Keystow again, create a new vault, then restore from the backup. Anything that wasn\'t backed up stays in the renamed folder, in case you remember the master password.'**
  String get lockForgotDesktopBody;

  /// No description provided for @lockForgotDesktopFolder.
  ///
  /// In en, this message translates to:
  /// **'Data folder'**
  String get lockForgotDesktopFolder;

  /// No description provided for @lockForgotBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Restoring a backup needs the master password it was made with'**
  String get lockForgotBackupTitle;

  /// No description provided for @lockForgotBackupBody.
  ///
  /// In en, this message translates to:
  /// **'A backup is encrypted with the master password in use when it was made, and you need that password to restore it. If the backup was made with the password you forgot, it can\'t be restored either.'**
  String get lockForgotBackupBody;

  /// No description provided for @lockForgotBack.
  ///
  /// In en, this message translates to:
  /// **'Back to unlock'**
  String get lockForgotBack;

  /// No description provided for @lockShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get lockShowPassword;

  /// No description provided for @lockHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get lockHidePassword;

  /// No description provided for @setupNoRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Remember your master password'**
  String get setupNoRecoveryTitle;

  /// No description provided for @setupNoRecoveryBody.
  ///
  /// In en, this message translates to:
  /// **'Your master password can\'t be recovered or reset. If you forget it, neither your vault nor the backups encrypted with it can be opened. Write it down and keep it somewhere safe.'**
  String get setupNoRecoveryBody;

  /// No description provided for @setupWeakTitle.
  ///
  /// In en, this message translates to:
  /// **'This master password is weak'**
  String get setupWeakTitle;

  /// No description provided for @setupWeakBody.
  ///
  /// In en, this message translates to:
  /// **'This master password is easy to guess: anyone who gets your device or a backup file can try passwords offline as many times as they like. Use 12 or more characters mixing upper- and lowercase letters, numbers and symbols, or a few random words.'**
  String get setupWeakBody;

  /// No description provided for @setupWeakUseAnyway.
  ///
  /// In en, this message translates to:
  /// **'Use anyway'**
  String get setupWeakUseAnyway;

  /// No description provided for @setupWeakChange.
  ///
  /// In en, this message translates to:
  /// **'Change it'**
  String get setupWeakChange;

  /// No description provided for @setupHaveBackup.
  ///
  /// In en, this message translates to:
  /// **'Have a backup? Restore it'**
  String get setupHaveBackup;

  /// No description provided for @appErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong here'**
  String get appErrorTitle;

  /// No description provided for @appErrorBody.
  ///
  /// In en, this message translates to:
  /// **'This part of the screen couldn\'t be shown. Go back and try again; if it keeps happening, restart the app.'**
  String get appErrorBody;

  /// No description provided for @settingsLastBackupLocal.
  ///
  /// In en, this message translates to:
  /// **'Last local backup'**
  String get settingsLastBackupLocal;

  /// No description provided for @settingsLastBackupICloud.
  ///
  /// In en, this message translates to:
  /// **'Last iCloud backup'**
  String get settingsLastBackupICloud;

  /// No description provided for @settingsLastBackupGDrive.
  ///
  /// In en, this message translates to:
  /// **'Last Google Drive backup'**
  String get settingsLastBackupGDrive;

  /// No description provided for @settingsLastBackupNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get settingsLastBackupNever;

  /// No description provided for @settingsBackupLocalFailed.
  ///
  /// In en, this message translates to:
  /// **'Local backup failed. Check the backup folder\'s permissions.'**
  String get settingsBackupLocalFailed;

  /// No description provided for @settingsBackupICloudFailed.
  ///
  /// In en, this message translates to:
  /// **'iCloud backup failed. Check your iCloud sign-in and storage.'**
  String get settingsBackupICloudFailed;

  /// No description provided for @settingsBackupGDriveFailed.
  ///
  /// In en, this message translates to:
  /// **'Google Drive backup failed. See the Google Drive row in Settings for the reason.'**
  String get settingsBackupGDriveFailed;

  /// No description provided for @settingsBackupTargetLocal.
  ///
  /// In en, this message translates to:
  /// **'local'**
  String get settingsBackupTargetLocal;

  /// No description provided for @settingsBackupTargetSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get settingsBackupTargetSeparator;

  /// No description provided for @settingsBackupUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Nothing has changed since the last backup. It\'s up to date.'**
  String get settingsBackupUpToDate;

  /// No description provided for @settingsBackupInProgress.
  ///
  /// In en, this message translates to:
  /// **'Backing up…'**
  String get settingsBackupInProgress;

  /// No description provided for @settingsGDriveSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Signed out. Tap to sign in again'**
  String get settingsGDriveSessionExpired;

  /// No description provided for @settingsGDriveChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get settingsGDriveChecking;

  /// No description provided for @settingsBackupAfterSetup.
  ///
  /// In en, this message translates to:
  /// **'{setting}. {result}'**
  String settingsBackupAfterSetup(String setting, String result);

  /// No description provided for @restoreBackupInfo.
  ///
  /// In en, this message translates to:
  /// **'Backup from {time}\n{count} items'**
  String restoreBackupInfo(String time, int count);

  /// No description provided for @restoreBackupInfoTrash.
  ///
  /// In en, this message translates to:
  /// **' ({n} in trash)'**
  String restoreBackupInfoTrash(int n);

  /// No description provided for @restoreBackupTimeUnknown.
  ///
  /// In en, this message translates to:
  /// **'unknown time'**
  String get restoreBackupTimeUnknown;

  /// No description provided for @restoreWrongPasswordRetry.
  ///
  /// In en, this message translates to:
  /// **'Wrong password. Enter the master password used when this backup was made.'**
  String get restoreWrongPasswordRetry;

  /// No description provided for @restoreFailedTitlesTitle.
  ///
  /// In en, this message translates to:
  /// **'{n} items couldn\'t be restored'**
  String restoreFailedTitlesTitle(int n);

  /// No description provided for @restoreFailedTitlesMore.
  ///
  /// In en, this message translates to:
  /// **'…and {n} more'**
  String restoreFailedTitlesMore(int n);

  /// No description provided for @restoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get restoreTitle;

  /// No description provided for @restoreIntro.
  ///
  /// In en, this message translates to:
  /// **'Pick a backup to restore. You\'ll need the master password that was in use when the backup was made.'**
  String get restoreIntro;

  /// No description provided for @restoreNoVaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a vault first'**
  String get restoreNoVaultTitle;

  /// No description provided for @restoreNoVaultAction.
  ///
  /// In en, this message translates to:
  /// **'Set master password'**
  String get restoreNoVaultAction;

  /// No description provided for @restoreSectionLocal.
  ///
  /// In en, this message translates to:
  /// **'Backup folder'**
  String get restoreSectionLocal;

  /// No description provided for @restoreSectionICloud.
  ///
  /// In en, this message translates to:
  /// **'iCloud Drive'**
  String get restoreSectionICloud;

  /// No description provided for @restoreEmpty.
  ///
  /// In en, this message translates to:
  /// **'No backups found'**
  String get restoreEmpty;

  /// No description provided for @restoreEmptyReinstallHint.
  ///
  /// In en, this message translates to:
  /// **'If you reinstalled the app, your earlier backups are still on this phone — Android just doesn\'t let the app list them. Tap \"Choose another backup file…\" below and pick the newest file in Downloads › PasswordVault Backups.'**
  String get restoreEmptyReinstallHint;

  /// No description provided for @restoreLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load backups'**
  String get restoreLoadFailed;

  /// No description provided for @restoreSignInRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Google Drive again to see backups'**
  String get restoreSignInRequired;

  /// No description provided for @restoreGoogleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Google to see backups in Drive'**
  String get restoreGoogleSignIn;

  /// No description provided for @restoreTapToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Tap to sign in'**
  String get restoreTapToSignIn;

  /// No description provided for @restoreTapToRetry.
  ///
  /// In en, this message translates to:
  /// **'Tap to try again'**
  String get restoreTapToRetry;

  /// No description provided for @restoreICloudEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'On a new or reset phone, iCloud may take a while to show them. Tap to check again'**
  String get restoreICloudEmptyHint;

  /// No description provided for @restoreICloudSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to iCloud first'**
  String get restoreICloudSignIn;

  /// No description provided for @restoreICloudSignInHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in to iCloud and turn on iCloud Drive in iOS Settings, then come back'**
  String get restoreICloudSignInHint;

  /// No description provided for @restoreSwitchAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Back up to this account from now on?'**
  String get restoreSwitchAccountTitle;

  /// No description provided for @restoreSwitchAccountContent.
  ///
  /// In en, this message translates to:
  /// **'{email} is not the account your automatic backups use. If you choose “Only to restore”, it is signed out when you leave this page. Automatic backups stay with the previous account and continue only after you sign in to it again in Settings.'**
  String restoreSwitchAccountContent(String email);

  /// No description provided for @restoreSwitchAccountKeep.
  ///
  /// In en, this message translates to:
  /// **'Only to restore'**
  String get restoreSwitchAccountKeep;

  /// No description provided for @restoreSwitchAccountUse.
  ///
  /// In en, this message translates to:
  /// **'Back up to this account'**
  String get restoreSwitchAccountUse;

  /// No description provided for @restoreThisVault.
  ///
  /// In en, this message translates to:
  /// **'This vault'**
  String get restoreThisVault;

  /// No description provided for @restoreOtherVault.
  ///
  /// In en, this message translates to:
  /// **'Another vault'**
  String get restoreOtherVault;

  /// No description provided for @restorePickFile.
  ///
  /// In en, this message translates to:
  /// **'Choose another backup file…'**
  String get restorePickFile;

  /// No description provided for @restoreReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read this backup'**
  String get restoreReadFailed;

  /// No description provided for @settingsRestoreFromBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get settingsRestoreFromBackup;

  /// No description provided for @settingsTimeoutImmediate.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get settingsTimeoutImmediate;

  /// No description provided for @settingsBiometricUnlock.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock'**
  String get settingsBiometricUnlock;

  /// No description provided for @settingsBiometricEnabled.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock turned on'**
  String get settingsBiometricEnabled;

  /// No description provided for @settingsBiometricDisabled.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock turned off'**
  String get settingsBiometricDisabled;

  /// No description provided for @settingsBiometricWeakFace.
  ///
  /// In en, this message translates to:
  /// **'Face recognition on this phone has a low security level, so it can\'t be used for unlocking or autofill. Add a fingerprint in system settings.'**
  String get settingsBiometricWeakFace;

  /// No description provided for @settingsAllowScreenshots.
  ///
  /// In en, this message translates to:
  /// **'Allow screenshots'**
  String get settingsAllowScreenshots;

  /// No description provided for @settingsAllowScreenshotsDetail.
  ///
  /// In en, this message translates to:
  /// **'When off, the app can\'t be captured in screenshots or screen recordings'**
  String get settingsAllowScreenshotsDetail;

  /// No description provided for @settingsAutofill.
  ///
  /// In en, this message translates to:
  /// **'Autofill'**
  String get settingsAutofill;

  /// No description provided for @settingsAutofillOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsAutofillOn;

  /// No description provided for @settingsAutofillOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsAutofillOff;

  /// No description provided for @settingsAutofillCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy verification code'**
  String get settingsAutofillCopyCode;

  /// No description provided for @settingsAutofillCopyCodeDetail.
  ///
  /// In en, this message translates to:
  /// **'Copies the login\'s current code when autofill fills its password'**
  String get settingsAutofillCopyCodeDetail;

  /// No description provided for @settingsAutofillDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Autofill passwords'**
  String get settingsAutofillDialogTitle;

  /// No description provided for @settingsAutofillStatusOn.
  ///
  /// In en, this message translates to:
  /// **'This app is your autofill service.'**
  String get settingsAutofillStatusOn;

  /// No description provided for @settingsAutofillStatusOff.
  ///
  /// In en, this message translates to:
  /// **'This app isn\'t your autofill service yet. Choose it in system settings.'**
  String get settingsAutofillStatusOff;

  /// No description provided for @settingsAutofillRequirements.
  ///
  /// In en, this message translates to:
  /// **'Before it works:\n1. Turn on biometric unlock here in Settings — you\'ll confirm with it before anything is filled.\n2. For an app (not a website), add its address to the item as androidapp://package name, for example androidapp://com.example.app.\n3. In Chrome, open Settings › Autofill services and choose “Autofill using another service”.\n\nWhen a page marks its verification code field, Keystow can fill the code too.'**
  String get settingsAutofillRequirements;

  /// No description provided for @settingsAutofillStatusOnIos.
  ///
  /// In en, this message translates to:
  /// **'Keystow is turned on in AutoFill & Passwords.'**
  String get settingsAutofillStatusOnIos;

  /// No description provided for @settingsAutofillStatusOffIos.
  ///
  /// In en, this message translates to:
  /// **'Not turned on yet. Go to Settings › General › AutoFill & Passwords and turn on Keystow.'**
  String get settingsAutofillStatusOffIos;

  /// No description provided for @settingsAutofillRequirementsIos.
  ///
  /// In en, this message translates to:
  /// **'How to use it: in a sign-in form in Safari or another app, tap the suggestion above the keyboard, or tap Passwords and choose Keystow, then unlock with Face ID or your master password.\nAdd the website address to a login so it shows up as a suggestion for that site.\nOn iOS 18 or later, Keystow can also fill verification codes for logins that have one.'**
  String get settingsAutofillRequirementsIos;

  /// No description provided for @settingsAutofillOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open system settings'**
  String get settingsAutofillOpenSettings;

  /// No description provided for @settingsExportBackupNote.
  ///
  /// In en, this message translates to:
  /// **'This backup is protected with your current master password. You\'ll need that password to restore it — even if you change your master password later.'**
  String get settingsExportBackupNote;

  /// No description provided for @settingsExportBackupContinue.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get settingsExportBackupContinue;

  /// No description provided for @settingsBackupInAppFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Your backup is in the Keystow folder'**
  String get settingsBackupInAppFolderTitle;

  /// No description provided for @settingsBackupInAppFolderContent.
  ///
  /// In en, this message translates to:
  /// **'Uninstalling the app deletes this folder too. Move the backup somewhere else in the Files app.'**
  String get settingsBackupInAppFolderContent;

  /// No description provided for @settingsBackupInAppFolderOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get settingsBackupInAppFolderOk;

  /// No description provided for @settingsChangePwdSuccessOldBackups.
  ///
  /// In en, this message translates to:
  /// **'Master password updated. Backups made before now still need the old password to restore.'**
  String get settingsChangePwdSuccessOldBackups;

  /// No description provided for @settingsImportCsv.
  ///
  /// In en, this message translates to:
  /// **'Import from another password manager'**
  String get settingsImportCsv;

  /// No description provided for @settingsImportCsvSources.
  ///
  /// In en, this message translates to:
  /// **'Exports from Bitwarden, 1Password, KeePass, LastPass, Enpass, Chrome, Safari and more'**
  String get settingsImportCsvSources;

  /// No description provided for @settingsImportCsvUnrecognized.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t recognized. Supported: Bitwarden (CSV or JSON, including password-protected JSON); 1Password (.1pux or CSV); KeePass / KeePassXC (.kdbx, XML or CSV); Enpass (JSON); Dashlane (the exported zip or its CSV files); and CSV exports from LastPass, Proton Pass, NordPass, RoboForm, Chrome, Edge, Firefox and Safari.'**
  String get settingsImportCsvUnrecognized;

  /// No description provided for @settingsImportEncryptedFile.
  ///
  /// In en, this message translates to:
  /// **'This Bitwarden export is encrypted with your account key and can only be opened by that Bitwarden account. Export again from Bitwarden as .json, or as encrypted .json with a file password.'**
  String get settingsImportEncryptedFile;

  /// No description provided for @settingsImportFilePasswordBitwarden.
  ///
  /// In en, this message translates to:
  /// **'Enter the export file password'**
  String get settingsImportFilePasswordBitwarden;

  /// No description provided for @settingsImportFilePasswordKeePass.
  ///
  /// In en, this message translates to:
  /// **'Enter the KeePass master password'**
  String get settingsImportFilePasswordKeePass;

  /// No description provided for @settingsImportFilePasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'File password'**
  String get settingsImportFilePasswordLabel;

  /// No description provided for @settingsImportFileWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password. Please try again.'**
  String get settingsImportFileWrongPassword;

  /// No description provided for @settingsImportKeePassWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong master password or key file. Please try again.'**
  String get settingsImportKeePassWrongPassword;

  /// No description provided for @settingsImportKeyFile.
  ///
  /// In en, this message translates to:
  /// **'Key file'**
  String get settingsImportKeyFile;

  /// No description provided for @settingsImportKeyFileNone.
  ///
  /// In en, this message translates to:
  /// **'None (optional)'**
  String get settingsImportKeyFileNone;

  /// No description provided for @settingsImportKeyFileChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get settingsImportKeyFileChoose;

  /// No description provided for @settingsImportKeyFileRemove.
  ///
  /// In en, this message translates to:
  /// **'Don\'t use a key file'**
  String get settingsImportKeyFileRemove;

  /// No description provided for @settingsImportUnsupportedFile.
  ///
  /// In en, this message translates to:
  /// **'This file uses a version or encryption method that isn\'t supported yet ({detail}). Export it as XML or CSV from the original app and import that instead.'**
  String settingsImportUnsupportedFile(String detail);

  /// No description provided for @settingsBackupDirNotWritable.
  ///
  /// In en, this message translates to:
  /// **'Can\'t write to this folder. Choose a different one.'**
  String get settingsBackupDirNotWritable;

  /// No description provided for @settingsIosStopLocalBackup.
  ///
  /// In en, this message translates to:
  /// **'Stop backing up to this folder'**
  String get settingsIosStopLocalBackup;

  /// No description provided for @settingsIosStopLocalBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop local backup?'**
  String get settingsIosStopLocalBackupTitle;

  /// No description provided for @settingsIosStopLocalBackupContent.
  ///
  /// In en, this message translates to:
  /// **'Automatic backups will no longer be written to this folder. Backup files already there are kept.'**
  String get settingsIosStopLocalBackupContent;

  /// No description provided for @settingsIosStopLocalBackupNoCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup is off, so automatic backups will stop until you set them up again.'**
  String get settingsIosStopLocalBackupNoCloud;

  /// No description provided for @settingsIosStopLocalBackupConfirm.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get settingsIosStopLocalBackupConfirm;

  /// No description provided for @settingsIosLocalBackupStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped backing up to this folder. Cloud backup continues'**
  String get settingsIosLocalBackupStopped;

  /// No description provided for @settingsLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get settingsLicenses;

  /// No description provided for @settingsFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get settingsFeedback;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get settingsComingSoon;

  /// No description provided for @settingsOpenLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link'**
  String get settingsOpenLinkFailed;

  /// No description provided for @vaultDetailSectionPasswordHistory.
  ///
  /// In en, this message translates to:
  /// **'Password history'**
  String get vaultDetailSectionPasswordHistory;

  /// No description provided for @vaultDetailPasswordHistoryShow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 previous password} other{Show {count} previous passwords}}'**
  String vaultDetailPasswordHistoryShow(int count);

  /// No description provided for @vaultDetailPasswordHistoryHide.
  ///
  /// In en, this message translates to:
  /// **'Hide previous passwords'**
  String get vaultDetailPasswordHistoryHide;

  /// No description provided for @vaultDetailPasswordHistoryEntry.
  ///
  /// In en, this message translates to:
  /// **'Replaced {date}'**
  String vaultDetailPasswordHistoryEntry(String date);

  /// No description provided for @vaultListQuickCopyCopyTotpCode.
  ///
  /// In en, this message translates to:
  /// **'Copy verification code'**
  String get vaultListQuickCopyCopyTotpCode;

  /// No description provided for @vaultListQuickCopyLabelTotpCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get vaultListQuickCopyLabelTotpCode;

  /// No description provided for @vaultListEmptyRestoreHint.
  ///
  /// In en, this message translates to:
  /// **'Have a backup? Restore it'**
  String get vaultListEmptyRestoreHint;

  /// No description provided for @vaultHealthReusedGroup.
  ///
  /// In en, this message translates to:
  /// **'{count} items share this password'**
  String vaultHealthReusedGroup(int count);

  /// No description provided for @vaultTotpPermissionDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off'**
  String get vaultTotpPermissionDeniedTitle;

  /// No description provided for @vaultTotpPermissionDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'Scanning needs the camera. Allow camera access for this app in system settings, or enter the key manually.'**
  String get vaultTotpPermissionDeniedBody;

  /// No description provided for @vaultTotpCameraErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable'**
  String get vaultTotpCameraErrorTitle;

  /// No description provided for @vaultTotpCameraErrorBody.
  ///
  /// In en, this message translates to:
  /// **'The camera couldn\'t start. You can enter the key manually.'**
  String get vaultTotpCameraErrorBody;

  /// No description provided for @vaultTotpOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get vaultTotpOpenSettings;

  /// No description provided for @vaultTotpOpenSettingsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open system settings. Turn on camera access for this app in system settings.'**
  String get vaultTotpOpenSettingsFailed;

  /// No description provided for @vaultA11yShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get vaultA11yShow;

  /// No description provided for @vaultA11yHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get vaultA11yHide;

  /// No description provided for @vaultA11yOpenUrl.
  ///
  /// In en, this message translates to:
  /// **'Open website'**
  String get vaultA11yOpenUrl;

  /// No description provided for @vaultA11yFavorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get vaultA11yFavorite;

  /// No description provided for @vaultA11yUnfavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get vaultA11yUnfavorite;

  /// No description provided for @vaultA11ySearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get vaultA11ySearch;

  /// No description provided for @vaultA11yLock.
  ///
  /// In en, this message translates to:
  /// **'Lock vault'**
  String get vaultA11yLock;

  /// No description provided for @vaultA11yBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get vaultA11yBack;

  /// No description provided for @vaultA11yGeneratePassword.
  ///
  /// In en, this message translates to:
  /// **'Generate password'**
  String get vaultA11yGeneratePassword;

  /// No description provided for @vaultA11yNewItem.
  ///
  /// In en, this message translates to:
  /// **'New item'**
  String get vaultA11yNewItem;

  /// No description provided for @vaultA11yScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get vaultA11yScanQr;

  /// No description provided for @vaultA11yRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get vaultA11yRemove;

  /// No description provided for @catA11yReorder.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get catA11yReorder;

  /// No description provided for @vaultListBackupFailingBanner.
  ///
  /// In en, this message translates to:
  /// **'Backup has failed {count} times in a row. Tap to check.'**
  String vaultListBackupFailingBanner(int count);

  /// No description provided for @vaultListSearchCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Search} =1{Search 1 item} other{Search {count} items}}'**
  String vaultListSearchCount(int count);

  /// No description provided for @vaultListFilterFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get vaultListFilterFavorites;

  /// No description provided for @vaultListHealthWeak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 weak password} other{{count} weak passwords}}'**
  String vaultListHealthWeak(int count);

  /// No description provided for @vaultListHealthReused.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 group of reused passwords} other{{count} groups of reused passwords}}'**
  String vaultListHealthReused(int count);

  /// No description provided for @vaultListRecentlyUsed.
  ///
  /// In en, this message translates to:
  /// **'Recently used'**
  String get vaultListRecentlyUsed;

  /// No description provided for @vaultA11yCopyPasswordOf.
  ///
  /// In en, this message translates to:
  /// **'Copy password for {title}'**
  String vaultA11yCopyPasswordOf(String title);

  /// No description provided for @vaultA11ySort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get vaultA11ySort;

  /// No description provided for @vaultA11yRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get vaultA11yRefresh;

  /// No description provided for @vaultDetailTotpCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get vaultDetailTotpCode;

  /// No description provided for @settingsSectionVault.
  ///
  /// In en, this message translates to:
  /// **'Vault'**
  String get settingsSectionVault;

  /// No description provided for @settingsSectionBackupSync.
  ///
  /// In en, this message translates to:
  /// **'Backup & sync'**
  String get settingsSectionBackupSync;

  /// No description provided for @settingsBackupLocalGroup.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get settingsBackupLocalGroup;

  /// No description provided for @settingsBackupCloudGroup.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get settingsBackupCloudGroup;

  /// No description provided for @settingsDataTransfer.
  ///
  /// In en, this message translates to:
  /// **'Import & export'**
  String get settingsDataTransfer;

  /// No description provided for @genA11yHistory.
  ///
  /// In en, this message translates to:
  /// **'Generation history'**
  String get genA11yHistory;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @themeModeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeModeSystem;

  /// No description provided for @themeModeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeModeDark;

  /// No description provided for @syncJoin.
  ///
  /// In en, this message translates to:
  /// **'{a}, {b}'**
  String syncJoin(String a, String b);

  /// No description provided for @syncNameSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get syncNameSeparator;

  /// No description provided for @syncTimeToday.
  ///
  /// In en, this message translates to:
  /// **'today {time}'**
  String syncTimeToday(String time);

  /// No description provided for @syncTimeYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday {time}'**
  String syncTimeYesterday(String time);

  /// No description provided for @syncedJustNow.
  ///
  /// In en, this message translates to:
  /// **'synced just now'**
  String get syncedJustNow;

  /// No description provided for @syncLinkOffline.
  ///
  /// In en, this message translates to:
  /// **'Not on this network'**
  String get syncLinkOffline;

  /// No description provided for @syncLinkConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get syncLinkConnecting;

  /// No description provided for @syncLinkConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get syncLinkConnected;

  /// No description provided for @syncLinkPeerLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get syncLinkPeerLocked;

  /// No description provided for @syncLinkPeerTooOld.
  ///
  /// In en, this message translates to:
  /// **'Needs a Keystow update'**
  String get syncLinkPeerTooOld;

  /// No description provided for @syncLinkSelfTooOld.
  ///
  /// In en, this message translates to:
  /// **'Update Keystow on this device'**
  String get syncLinkSelfTooOld;

  /// No description provided for @syncLinkSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get syncLinkSyncing;

  /// No description provided for @syncHintPeerLocked.
  ///
  /// In en, this message translates to:
  /// **'{name} is locked. Sync resumes once it’s unlocked.'**
  String syncHintPeerLocked(String name);

  /// No description provided for @syncHintPeerTooOld.
  ///
  /// In en, this message translates to:
  /// **'Update Keystow on {name} to the latest version.'**
  String syncHintPeerTooOld(String name);

  /// No description provided for @syncHintSelfTooOld.
  ///
  /// In en, this message translates to:
  /// **'Update Keystow on this device to the latest version.'**
  String get syncHintSelfTooOld;

  /// No description provided for @syncHintOffline.
  ///
  /// In en, this message translates to:
  /// **'Can’t find {name}. Both devices must be on the same Wi-Fi.'**
  String syncHintOffline(String name);

  /// No description provided for @syncUnnamedDevice.
  ///
  /// In en, this message translates to:
  /// **'the other device'**
  String get syncUnnamedDevice;

  /// No description provided for @syncErrBadCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Not a pairing code'**
  String get syncErrBadCodeTitle;

  /// No description provided for @syncErrBadCodeBody.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code shown in Keystow on the other device.'**
  String get syncErrBadCodeBody;

  /// No description provided for @syncErrExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'This code has expired'**
  String get syncErrExpiredTitle;

  /// No description provided for @syncErrExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'Codes last 2 minutes and work once. Get a new one on the other device, then scan again.'**
  String get syncErrExpiredBody;

  /// No description provided for @syncErrUnreachableTitle.
  ///
  /// In en, this message translates to:
  /// **'Can’t reach {name}'**
  String syncErrUnreachableTitle(String name);

  /// No description provided for @syncErrUnreachableBody.
  ///
  /// In en, this message translates to:
  /// **'Both devices must be on the same Wi-Fi. Guest networks often keep devices apart, so try another network.'**
  String get syncErrUnreachableBody;

  /// No description provided for @syncErrRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Pairing was cancelled'**
  String get syncErrRejectedTitle;

  /// No description provided for @syncErrRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'{name} didn’t confirm, or the identity check failed. No data was sent.'**
  String syncErrRejectedBody(String name);

  /// No description provided for @syncErrNotMergedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not merged'**
  String get syncErrNotMergedTitle;

  /// No description provided for @syncErrNotMergedBody.
  ///
  /// In en, this message translates to:
  /// **'{name} cancelled, or the connection dropped. Data sent for the preview wasn’t saved, and neither vault was changed.'**
  String syncErrNotMergedBody(String name);

  /// No description provided for @syncErrPeerTooOldTitle.
  ///
  /// In en, this message translates to:
  /// **'The other device is out of date'**
  String get syncErrPeerTooOldTitle;

  /// No description provided for @syncErrSelfTooOldTitle.
  ///
  /// In en, this message translates to:
  /// **'This device is out of date'**
  String get syncErrSelfTooOldTitle;

  /// No description provided for @syncErrNoPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'No local network access'**
  String get syncErrNoPermissionTitle;

  /// No description provided for @syncErrNoPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'Keystow uses it to find your other devices on the same Wi-Fi. Turn it on in system settings.'**
  String get syncErrNoPermissionBody;

  /// No description provided for @syncErrFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Pairing didn’t finish'**
  String get syncErrFailedTitle;

  /// No description provided for @syncErrFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Your vault wasn’t changed. Please try again.'**
  String get syncErrFailedBody;

  /// No description provided for @syncSendTooLong.
  ///
  /// In en, this message translates to:
  /// **'Too long. The limit is 100 KB'**
  String get syncSendTooLong;

  /// No description provided for @syncSendEmpty.
  ///
  /// In en, this message translates to:
  /// **'No text on the clipboard'**
  String get syncSendEmpty;

  /// No description provided for @syncSendOffline.
  ///
  /// In en, this message translates to:
  /// **'Not sent. The device is offline'**
  String get syncSendOffline;

  /// No description provided for @syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Devices & sync'**
  String get syncTitle;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncNowFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync didn’t finish. Try again'**
  String get syncNowFailed;

  /// No description provided for @syncNowDone.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncNowDone;

  /// No description provided for @syncOtherDevices.
  ///
  /// In en, this message translates to:
  /// **'Other devices'**
  String get syncOtherDevices;

  /// No description provided for @syncPairedDevices.
  ///
  /// In en, this message translates to:
  /// **'Paired devices'**
  String get syncPairedDevices;

  /// No description provided for @syncClipboard.
  ///
  /// In en, this message translates to:
  /// **'Clipboard'**
  String get syncClipboard;

  /// No description provided for @syncClipboardOnWith.
  ///
  /// In en, this message translates to:
  /// **'On, with {names}'**
  String syncClipboardOnWith(String names);

  /// No description provided for @syncClipboardOnNone.
  ///
  /// In en, this message translates to:
  /// **'On, no device selected'**
  String get syncClipboardOnNone;

  /// No description provided for @syncClipboardOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get syncClipboardOff;

  /// No description provided for @syncHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get syncHowTitle;

  /// No description provided for @syncHowBody.
  ///
  /// In en, this message translates to:
  /// **'Put both devices on the same Wi-Fi and unlock Keystow on each. They sync on their own. Data is encrypted and sent directly, never through a server.'**
  String get syncHowBody;

  /// No description provided for @syncScanToPair.
  ///
  /// In en, this message translates to:
  /// **'Scan to pair a device'**
  String get syncScanToPair;

  /// No description provided for @syncShowMyCode.
  ///
  /// In en, this message translates to:
  /// **'Show this phone’s code'**
  String get syncShowMyCode;

  /// No description provided for @syncConflictsBanner.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 item was changed on both devices} other{{n} items were changed on both devices}}'**
  String syncConflictsBanner(int n);

  /// No description provided for @syncEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync with your computer'**
  String get syncEmptyTitle;

  /// No description provided for @syncEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your vault and clipboard sync directly over the same Wi-Fi. Data is encrypted and never goes through a server.'**
  String get syncEmptyBody;

  /// No description provided for @syncEmptyStep1.
  ///
  /// In en, this message translates to:
  /// **'Install Keystow on your computer'**
  String get syncEmptyStep1;

  /// No description provided for @syncEmptyStep1Body.
  ///
  /// In en, this message translates to:
  /// **'The computer and phone must be on the same Wi-Fi'**
  String get syncEmptyStep1Body;

  /// No description provided for @syncEmptyStep2Body.
  ///
  /// In en, this message translates to:
  /// **'A QR code appears on the computer'**
  String get syncEmptyStep2Body;

  /// No description provided for @syncEmptyStep3.
  ///
  /// In en, this message translates to:
  /// **'Scan it with this phone'**
  String get syncEmptyStep3;

  /// No description provided for @syncEmptyStep3Body.
  ///
  /// In en, this message translates to:
  /// **'This also works with another phone'**
  String get syncEmptyStep3Body;

  /// No description provided for @syncUndoTitle.
  ///
  /// In en, this message translates to:
  /// **'Undo the first merge'**
  String get syncUndoTitle;

  /// No description provided for @syncUndoConfirm.
  ///
  /// In en, this message translates to:
  /// **'Undo merge'**
  String get syncUndoConfirm;

  /// No description provided for @syncUndoDone.
  ///
  /// In en, this message translates to:
  /// **'Undone. Your vault is back to before the merge'**
  String get syncUndoDone;

  /// No description provided for @syncPausedTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync is paused'**
  String get syncPausedTitle;

  /// No description provided for @syncPausedBody.
  ///
  /// In en, this message translates to:
  /// **'You just restored your vault from a backup. Choose whether your other devices should follow.'**
  String get syncPausedBody;

  /// No description provided for @syncPausedPush.
  ///
  /// In en, this message translates to:
  /// **'Update other devices too'**
  String get syncPausedPush;

  /// No description provided for @syncPausedPushConfirm.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get syncPausedPushConfirm;

  /// No description provided for @syncPausedOnlyHere.
  ///
  /// In en, this message translates to:
  /// **'Restore this device only'**
  String get syncPausedOnlyHere;

  /// No description provided for @syncPausedOnlyHereBody.
  ///
  /// In en, this message translates to:
  /// **'All devices will be unpaired and stay as they are. To sync again, pair them again.'**
  String get syncPausedOnlyHereBody;

  /// No description provided for @syncPausedOnlyHereConfirm.
  ///
  /// In en, this message translates to:
  /// **'Unpair'**
  String get syncPausedOnlyHereConfirm;

  /// No description provided for @syncProblemUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Sync isn’t available right now. Quit and reopen Keystow. If that doesn’t help, restart the device.'**
  String get syncProblemUnavailable;

  /// No description provided for @syncOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get syncOpenSettings;

  /// No description provided for @syncOpenSettingsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open system settings. Open them yourself and find Keystow'**
  String get syncOpenSettingsFailed;

  /// No description provided for @syncDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get syncDeviceTitle;

  /// No description provided for @syncConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get syncConnect;

  /// No description provided for @syncRename.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get syncRename;

  /// No description provided for @syncRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get syncRenameTitle;

  /// No description provided for @syncRenameNote.
  ///
  /// In en, this message translates to:
  /// **'This only changes the name you see on this device.'**
  String get syncRenameNote;

  /// No description provided for @syncVaultSwitch.
  ///
  /// In en, this message translates to:
  /// **'Sync vault'**
  String get syncVaultSwitch;

  /// No description provided for @syncVaultSwitchBody.
  ///
  /// In en, this message translates to:
  /// **'Items, categories, icons and trash'**
  String get syncVaultSwitchBody;

  /// No description provided for @syncClipboardSwitch.
  ///
  /// In en, this message translates to:
  /// **'Sync clipboard'**
  String get syncClipboardSwitch;

  /// No description provided for @syncClipboardSwitchBody.
  ///
  /// In en, this message translates to:
  /// **'Send and receive text while Keystow is open'**
  String get syncClipboardSwitchBody;

  /// No description provided for @syncLastSync.
  ///
  /// In en, this message translates to:
  /// **'Last sync'**
  String get syncLastSync;

  /// No description provided for @syncLastSyncNever.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncLastSyncNever;

  /// No description provided for @syncLastSyncCounts.
  ///
  /// In en, this message translates to:
  /// **'Received {received}, sent {sent}'**
  String syncLastSyncCounts(int received, int sent);

  /// No description provided for @syncPairedAt.
  ///
  /// In en, this message translates to:
  /// **'Paired on'**
  String get syncPairedAt;

  /// No description provided for @syncPairedOn.
  ///
  /// In en, this message translates to:
  /// **'Paired {date}'**
  String syncPairedOn(String date);

  /// No description provided for @syncNamePaired.
  ///
  /// In en, this message translates to:
  /// **'{name} (paired {date})'**
  String syncNamePaired(String name, String date);

  /// No description provided for @syncPairedAtBody.
  ///
  /// In en, this message translates to:
  /// **'Encrypted. The device’s identity is checked every time'**
  String get syncPairedAtBody;

  /// No description provided for @syncRemoveNote.
  ///
  /// In en, this message translates to:
  /// **'Removing stops syncing. Data already on that device is not deleted.'**
  String get syncRemoveNote;

  /// No description provided for @syncRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove device'**
  String get syncRemove;

  /// No description provided for @syncRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String syncRemoveTitle(String name);

  /// No description provided for @syncRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get syncRemoveConfirm;

  /// No description provided for @syncTroubleLink.
  ///
  /// In en, this message translates to:
  /// **'Can’t connect?'**
  String get syncTroubleLink;

  /// No description provided for @syncedAt.
  ///
  /// In en, this message translates to:
  /// **'synced {time}'**
  String syncedAt(String time);

  /// No description provided for @syncedAgo.
  ///
  /// In en, this message translates to:
  /// **'synced {time}'**
  String syncedAgo(String time);

  /// No description provided for @syncScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan to pair'**
  String get syncScanTitle;

  /// No description provided for @syncScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point at the code shown in Keystow on the other device'**
  String get syncScanHint;

  /// No description provided for @syncScanCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Scanning needs the camera. Allow Keystow to use it in system settings.'**
  String get syncScanCameraDenied;

  /// No description provided for @syncScanCameraError.
  ///
  /// In en, this message translates to:
  /// **'The camera didn’t start. You can show a code on this phone and scan it with another phone instead.'**
  String get syncScanCameraError;

  /// No description provided for @syncTorch.
  ///
  /// In en, this message translates to:
  /// **'Flashlight'**
  String get syncTorch;

  /// No description provided for @syncPairTitle.
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get syncPairTitle;

  /// No description provided for @syncPairConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get syncPairConnecting;

  /// No description provided for @syncPairConnectingTo.
  ///
  /// In en, this message translates to:
  /// **'Connecting to {name}'**
  String syncPairConnectingTo(String name);

  /// No description provided for @syncPairKeepOpen.
  ///
  /// In en, this message translates to:
  /// **'Keep Keystow open on both devices.'**
  String get syncPairKeepOpen;

  /// No description provided for @syncPairTargetComputer.
  ///
  /// In en, this message translates to:
  /// **'Computer to pair'**
  String get syncPairTargetComputer;

  /// No description provided for @syncPairTargetPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone to pair'**
  String get syncPairTargetPhone;

  /// No description provided for @syncPairAfter.
  ///
  /// In en, this message translates to:
  /// **'After pairing'**
  String get syncPairAfter;

  /// No description provided for @syncPairMergeTitle.
  ///
  /// In en, this message translates to:
  /// **'Both vaults are merged'**
  String get syncPairMergeTitle;

  /// No description provided for @syncPairMergeBody.
  ///
  /// In en, this message translates to:
  /// **'Later changes sync to all your paired devices'**
  String get syncPairMergeBody;

  /// No description provided for @syncPairMasterTitle.
  ///
  /// In en, this message translates to:
  /// **'Each keeps its own master password'**
  String get syncPairMasterTitle;

  /// No description provided for @syncPairMasterBody.
  ///
  /// In en, this message translates to:
  /// **'Changing it on one device doesn’t affect the other'**
  String get syncPairMasterBody;

  /// No description provided for @syncPairSecureTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted all the way'**
  String get syncPairSecureTitle;

  /// No description provided for @syncPairSecureBody.
  ///
  /// In en, this message translates to:
  /// **'Others on the same Wi-Fi can’t see anything'**
  String get syncPairSecureBody;

  /// No description provided for @syncPairSameCode.
  ///
  /// In en, this message translates to:
  /// **'The other device must show the same number'**
  String get syncPairSameCode;

  /// No description provided for @syncPairConfirmFace.
  ///
  /// In en, this message translates to:
  /// **'Confirm with Face ID'**
  String get syncPairConfirmFace;

  /// No description provided for @syncPairConfirmTouch.
  ///
  /// In en, this message translates to:
  /// **'Confirm with Touch ID'**
  String get syncPairConfirmTouch;

  /// No description provided for @syncPairConfirmBiometric.
  ///
  /// In en, this message translates to:
  /// **'Verify and confirm'**
  String get syncPairConfirmBiometric;

  /// No description provided for @syncPairConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm with master password'**
  String get syncPairConfirmPassword;

  /// No description provided for @syncPairReason.
  ///
  /// In en, this message translates to:
  /// **'Verify it’s you to sync your vault with {name}'**
  String syncPairReason(String name);

  /// No description provided for @syncPairNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Not verified, so nothing was paired'**
  String get syncPairNotVerified;

  /// No description provided for @syncPairCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Do the numbers match?'**
  String get syncPairCodeTitle;

  /// No description provided for @syncPairCodeBody.
  ///
  /// In en, this message translates to:
  /// **'{name} shows 6 digits too. Continue only if they match.'**
  String syncPairCodeBody(String name);

  /// No description provided for @syncPairCodeSame.
  ///
  /// In en, this message translates to:
  /// **'They match'**
  String get syncPairCodeSame;

  /// No description provided for @syncPairCodeDifferent.
  ///
  /// In en, this message translates to:
  /// **'They don’t match'**
  String get syncPairCodeDifferent;

  /// No description provided for @syncPairWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name}'**
  String syncPairWaiting(String name);

  /// No description provided for @syncPairWaitingBody.
  ///
  /// In en, this message translates to:
  /// **'Confirm on that device.'**
  String get syncPairWaitingBody;

  /// No description provided for @syncMerging.
  ///
  /// In en, this message translates to:
  /// **'Merging'**
  String get syncMerging;

  /// No description provided for @syncMergingBody.
  ///
  /// In en, this message translates to:
  /// **'Merging your vault with {name}. This won’t take long. Keep Keystow open.'**
  String syncMergingBody(String name);

  /// No description provided for @syncDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Paired with {name}'**
  String syncDoneTitle(String name);

  /// No description provided for @syncDoneBody.
  ///
  /// In en, this message translates to:
  /// **'From now on they sync whenever both have Keystow open on the same Wi-Fi. You can undo this merge in Devices & sync for 7 days.'**
  String get syncDoneBody;

  /// No description provided for @syncPairRescan.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get syncPairRescan;

  /// No description provided for @syncPairNewCode.
  ///
  /// In en, this message translates to:
  /// **'Get a new code'**
  String get syncPairNewCode;

  /// No description provided for @syncShowCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan with your other phone'**
  String get syncShowCodeTitle;

  /// No description provided for @syncShowCodeBody.
  ///
  /// In en, this message translates to:
  /// **'On the other phone, open Keystow, go to Devices & sync and tap Scan to pair a device.'**
  String get syncShowCodeBody;

  /// No description provided for @syncShowCodeLeft.
  ///
  /// In en, this message translates to:
  /// **'Expires in {time}. Works once'**
  String syncShowCodeLeft(String time);

  /// No description provided for @syncShowCodeA11y.
  ///
  /// In en, this message translates to:
  /// **'Pairing QR code'**
  String get syncShowCodeA11y;

  /// No description provided for @syncMergeTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge vaults'**
  String get syncMergeTitle;

  /// No description provided for @syncMergeSummary.
  ///
  /// In en, this message translates to:
  /// **'This phone has {local} items and {name} has {remote}. After merging, both have {total}.'**
  String syncMergeSummary(int local, String name, int remote, int total);

  /// No description provided for @syncMergeGainPhone.
  ///
  /// In en, this message translates to:
  /// **'New on phone'**
  String get syncMergeGainPhone;

  /// No description provided for @syncMergeGainComputer.
  ///
  /// In en, this message translates to:
  /// **'New on computer'**
  String get syncMergeGainComputer;

  /// No description provided for @syncMergeGainPeer.
  ///
  /// In en, this message translates to:
  /// **'New on the other'**
  String get syncMergeGainPeer;

  /// No description provided for @syncMergeSame.
  ///
  /// In en, this message translates to:
  /// **'Same, merged'**
  String get syncMergeSame;

  /// No description provided for @syncMergeSimilar.
  ///
  /// In en, this message translates to:
  /// **'Possible duplicates'**
  String get syncMergeSimilar;

  /// No description provided for @syncMergeSimilarCount.
  ///
  /// In en, this message translates to:
  /// **'{n}, all kept'**
  String syncMergeSimilarCount(int n);

  /// No description provided for @syncMergeRemoved.
  ///
  /// In en, this message translates to:
  /// **'Deleted on one device'**
  String get syncMergeRemoved;

  /// No description provided for @syncMergeRemovedBody.
  ///
  /// In en, this message translates to:
  /// **'Items you delete go to the trash on both devices. You can restore them for 30 days.'**
  String get syncMergeRemovedBody;

  /// No description provided for @syncMergeRemovedPhone.
  ///
  /// In en, this message translates to:
  /// **'Deleted on this phone'**
  String get syncMergeRemovedPhone;

  /// No description provided for @syncMergeRemovedComputer.
  ///
  /// In en, this message translates to:
  /// **'Deleted on this computer'**
  String get syncMergeRemovedComputer;

  /// No description provided for @syncMergeRemovedPeer.
  ///
  /// In en, this message translates to:
  /// **'Deleted on {name}'**
  String syncMergeRemovedPeer(String name);

  /// No description provided for @syncMergeKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get syncMergeKeep;

  /// No description provided for @syncMergeDiffPassword.
  ///
  /// In en, this message translates to:
  /// **'different password'**
  String get syncMergeDiffPassword;

  /// No description provided for @syncMergeDiffWebsite.
  ///
  /// In en, this message translates to:
  /// **'different website'**
  String get syncMergeDiffWebsite;

  /// No description provided for @syncMergeDiffUsername.
  ///
  /// In en, this message translates to:
  /// **'different username'**
  String get syncMergeDiffUsername;

  /// No description provided for @syncMergeSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Both devices save a snapshot before merging. You can undo for 7 days.'**
  String get syncMergeSnapshot;

  /// No description provided for @syncMergeStart.
  ///
  /// In en, this message translates to:
  /// **'Start merging'**
  String get syncMergeStart;

  /// No description provided for @syncMergeLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get syncMergeLater;

  /// No description provided for @syncClipToComputer.
  ///
  /// In en, this message translates to:
  /// **'Send to computer'**
  String get syncClipToComputer;

  /// No description provided for @syncClipToPhone.
  ///
  /// In en, this message translates to:
  /// **'Send to phone'**
  String get syncClipToPhone;

  /// No description provided for @syncClipToDevices.
  ///
  /// In en, this message translates to:
  /// **'Send to other devices'**
  String get syncClipToDevices;

  /// No description provided for @syncClipToHint.
  ///
  /// In en, this message translates to:
  /// **'Then paste on that device within 30 seconds, before it clears'**
  String get syncClipToHint;

  /// No description provided for @syncClipToComputerHint.
  ///
  /// In en, this message translates to:
  /// **'Then paste on the computer within 30 seconds, before it clears'**
  String get syncClipToComputerHint;

  /// No description provided for @syncClipAllDevices.
  ///
  /// In en, this message translates to:
  /// **'All online devices'**
  String get syncClipAllDevices;

  /// No description provided for @syncClipPick.
  ///
  /// In en, this message translates to:
  /// **'Send to'**
  String get syncClipPick;

  /// No description provided for @syncClipPasteSend.
  ///
  /// In en, this message translates to:
  /// **'Paste and send'**
  String get syncClipPasteSend;

  /// No description provided for @syncClipRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get syncClipRecent;

  /// No description provided for @syncClipRecentNote.
  ///
  /// In en, this message translates to:
  /// **'Cleared when locked'**
  String get syncClipRecentNote;

  /// No description provided for @syncClipRecentEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get syncClipRecentEmpty;

  /// No description provided for @syncClipClear.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get syncClipClear;

  /// No description provided for @syncClipThisPhone.
  ///
  /// In en, this message translates to:
  /// **'This phone'**
  String get syncClipThisPhone;

  /// No description provided for @syncClipCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get syncClipCopied;

  /// No description provided for @syncClipLimit.
  ///
  /// In en, this message translates to:
  /// **'Works only while Keystow is open. This is a limit of phone systems.'**
  String get syncClipLimit;

  /// No description provided for @syncClipSwitch.
  ///
  /// In en, this message translates to:
  /// **'Clipboard sync'**
  String get syncClipSwitch;

  /// No description provided for @syncClipOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Move text between computer and phone'**
  String get syncClipOffTitle;

  /// No description provided for @syncClipOffBody.
  ///
  /// In en, this message translates to:
  /// **'Text you copy on the computer arrives when Keystow is open on the phone. Tap to copy it. On the phone, tap Paste and send, then paste on the computer.'**
  String get syncClipOffBody;

  /// No description provided for @syncClipOffPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Encrypted between paired devices only, never through a server. Text that other password managers mark as hidden isn’t sent automatically.'**
  String get syncClipOffPrivacy;

  /// No description provided for @syncClipChoose.
  ///
  /// In en, this message translates to:
  /// **'Sync with'**
  String get syncClipChoose;

  /// No description provided for @syncClipNoPeer.
  ///
  /// In en, this message translates to:
  /// **'Pair a device first.'**
  String get syncClipNoPeer;

  /// No description provided for @syncSendTitle.
  ///
  /// In en, this message translates to:
  /// **'Send to another device'**
  String get syncSendTitle;

  /// No description provided for @syncSendBody.
  ///
  /// In en, this message translates to:
  /// **'Paste it there right away. It clears after 30 seconds.'**
  String get syncSendBody;

  /// No description provided for @syncSendPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get syncSendPassword;

  /// No description provided for @syncSendCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get syncSendCode;

  /// No description provided for @syncSendUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get syncSendUsername;

  /// No description provided for @syncSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get syncSend;

  /// No description provided for @syncSendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to {name}'**
  String syncSendTo(String name);

  /// No description provided for @syncSendDone.
  ///
  /// In en, this message translates to:
  /// **'Sent to {name}. Clears in 30 seconds'**
  String syncSendDone(String name);

  /// No description provided for @syncSendNothing.
  ///
  /// In en, this message translates to:
  /// **'This item has no password, code or username to send.'**
  String get syncSendNothing;

  /// No description provided for @syncSendNoPeer.
  ///
  /// In en, this message translates to:
  /// **'No paired devices yet.'**
  String get syncSendNoPeer;

  /// No description provided for @syncClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get syncClose;

  /// No description provided for @syncTroubleComputer.
  ///
  /// In en, this message translates to:
  /// **'Can’t reach the computer'**
  String get syncTroubleComputer;

  /// No description provided for @syncTroublePhone.
  ///
  /// In en, this message translates to:
  /// **'Can’t reach the phone'**
  String get syncTroublePhone;

  /// No description provided for @syncTroubleNotFound.
  ///
  /// In en, this message translates to:
  /// **'Can’t find {name}'**
  String syncTroubleNotFound(String name);

  /// No description provided for @syncTroubleSteps.
  ///
  /// In en, this message translates to:
  /// **'Check these in order:'**
  String get syncTroubleSteps;

  /// No description provided for @syncTroubleWifi.
  ///
  /// In en, this message translates to:
  /// **'Use the same Wi-Fi'**
  String get syncTroubleWifi;

  /// No description provided for @syncTroubleWifiBody.
  ///
  /// In en, this message translates to:
  /// **'Guest networks often keep devices apart'**
  String get syncTroubleWifiBody;

  /// No description provided for @syncTroubleOpenComputer.
  ///
  /// In en, this message translates to:
  /// **'Open and unlock Keystow on the computer'**
  String get syncTroubleOpenComputer;

  /// No description provided for @syncTroubleOpenComputerBody.
  ///
  /// In en, this message translates to:
  /// **'It can’t connect while asleep'**
  String get syncTroubleOpenComputerBody;

  /// No description provided for @syncTroubleOpenPhone.
  ///
  /// In en, this message translates to:
  /// **'Open and unlock Keystow on the other phone'**
  String get syncTroubleOpenPhone;

  /// No description provided for @syncTroubleOpenPhoneBody.
  ///
  /// In en, this message translates to:
  /// **'Switching apps disconnects it'**
  String get syncTroubleOpenPhoneBody;

  /// No description provided for @syncTroublePermission.
  ///
  /// In en, this message translates to:
  /// **'Allow local network access'**
  String get syncTroublePermission;

  /// No description provided for @syncTroublePermissionBody.
  ///
  /// In en, this message translates to:
  /// **'In system settings, find Keystow and turn it on'**
  String get syncTroublePermissionBody;

  /// No description provided for @syncTroubleRetry.
  ///
  /// In en, this message translates to:
  /// **'Search again'**
  String get syncTroubleRetry;

  /// No description provided for @syncTroubleManualComputer.
  ///
  /// In en, this message translates to:
  /// **'Enter the computer’s address'**
  String get syncTroubleManualComputer;

  /// No description provided for @syncTroubleManualPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter the phone’s address'**
  String get syncTroubleManualPhone;

  /// No description provided for @syncTroubleStillNot.
  ///
  /// In en, this message translates to:
  /// **'Still can’t find {name}'**
  String syncTroubleStillNot(String name);

  /// No description provided for @syncTroubleFound.
  ///
  /// In en, this message translates to:
  /// **'Connected to {name}'**
  String syncTroubleFound(String name);

  /// No description provided for @syncAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get syncAddressLabel;

  /// No description provided for @syncAddressHint.
  ///
  /// In en, this message translates to:
  /// **'For example 192.168.1.8'**
  String get syncAddressHint;

  /// No description provided for @syncAddressBody.
  ///
  /// In en, this message translates to:
  /// **'Find it in that device’s network settings.'**
  String get syncAddressBody;

  /// No description provided for @syncAddressInvalid.
  ///
  /// In en, this message translates to:
  /// **'That’s not a valid address. Use 192.168.1.8 or 192.168.1.8:51234'**
  String get syncAddressInvalid;

  /// No description provided for @syncAddressFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t connect to this address. Check it and try again'**
  String get syncAddressFailed;

  /// No description provided for @syncDesktopAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get syncDesktopAdd;

  /// No description provided for @syncDesktopIntro.
  ///
  /// In en, this message translates to:
  /// **'Syncs directly over your local network, with no server in between.'**
  String get syncDesktopIntro;

  /// No description provided for @syncDesktopThisComputer.
  ///
  /// In en, this message translates to:
  /// **'This computer'**
  String get syncDesktopThisComputer;

  /// No description provided for @syncDesktopPaired.
  ///
  /// In en, this message translates to:
  /// **'Paired'**
  String get syncDesktopPaired;

  /// No description provided for @syncDesktopNearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby computers'**
  String get syncDesktopNearby;

  /// No description provided for @syncDesktopNotPaired.
  ///
  /// In en, this message translates to:
  /// **'Not paired yet'**
  String get syncDesktopNotPaired;

  /// No description provided for @syncDesktopItems.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 item} other{{n} items}}'**
  String syncDesktopItems(int n);

  /// No description provided for @syncDesktopClipOn.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{On, with 1 device} other{On, with {n} devices}}'**
  String syncDesktopClipOn(int n);

  /// No description provided for @syncDesktopClipHintPhone.
  ///
  /// In en, this message translates to:
  /// **'Text copied here reaches the phone while Keystow is open on it'**
  String get syncDesktopClipHintPhone;

  /// No description provided for @syncDesktopClipHintComputer.
  ///
  /// In en, this message translates to:
  /// **'Copy on one computer, paste on the other'**
  String get syncDesktopClipHintComputer;

  /// No description provided for @syncDesktopClipNeedsMain.
  ///
  /// In en, this message translates to:
  /// **'Takes effect after you turn on Clipboard sync on the left'**
  String get syncDesktopClipNeedsMain;

  /// No description provided for @syncDesktopSelfNameNote.
  ///
  /// In en, this message translates to:
  /// **'This is the name your other devices see.'**
  String get syncDesktopSelfNameNote;

  /// No description provided for @syncDesktopTroubleComputer.
  ///
  /// In en, this message translates to:
  /// **'Open and unlock Keystow on the other computer'**
  String get syncDesktopTroubleComputer;

  /// No description provided for @syncDesktopTroublePhone.
  ///
  /// In en, this message translates to:
  /// **'Open and unlock Keystow on the phone'**
  String get syncDesktopTroublePhone;

  /// No description provided for @syncDesktopAddPhone.
  ///
  /// In en, this message translates to:
  /// **'Add a phone'**
  String get syncDesktopAddPhone;

  /// No description provided for @syncDesktopAddPhoneSub.
  ///
  /// In en, this message translates to:
  /// **'Scan with Keystow on your phone'**
  String get syncDesktopAddPhoneSub;

  /// No description provided for @syncDesktopStep1.
  ///
  /// In en, this message translates to:
  /// **'Open Keystow on your phone'**
  String get syncDesktopStep1;

  /// No description provided for @syncDesktopStep2.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings, then Devices & sync'**
  String get syncDesktopStep2;

  /// No description provided for @syncDesktopStep3.
  ///
  /// In en, this message translates to:
  /// **'Tap Scan to pair a device, then point at the code'**
  String get syncDesktopStep3;

  /// No description provided for @syncDesktopCodeLeft.
  ///
  /// In en, this message translates to:
  /// **'Expires in {time}. Works only once.'**
  String syncDesktopCodeLeft(String time);

  /// No description provided for @syncDesktopCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired'**
  String get syncDesktopCodeExpired;

  /// No description provided for @syncDesktopNewCode.
  ///
  /// In en, this message translates to:
  /// **'New code'**
  String get syncDesktopNewCode;

  /// No description provided for @syncDesktopPairWith.
  ///
  /// In en, this message translates to:
  /// **'Pair with {name}'**
  String syncDesktopPairWith(String name);

  /// No description provided for @syncDesktopPairWithSub.
  ///
  /// In en, this message translates to:
  /// **'Continue only if both computers show the same number'**
  String get syncDesktopPairWithSub;

  /// No description provided for @syncDesktopPairCheck.
  ///
  /// In en, this message translates to:
  /// **'Look at the screen of {name}. If the numbers differ, another device is posing as it. Click “{different}”.'**
  String syncDesktopPairCheck(String name, String different);

  /// No description provided for @syncDesktopSameTouch.
  ///
  /// In en, this message translates to:
  /// **'They match, confirm with Touch ID'**
  String get syncDesktopSameTouch;

  /// No description provided for @syncDesktopSamePassword.
  ///
  /// In en, this message translates to:
  /// **'They match, enter master password'**
  String get syncDesktopSamePassword;

  /// No description provided for @syncDesktopMergeSummary.
  ///
  /// In en, this message translates to:
  /// **'This computer has {local} items and {name} has {remote}. After merging, both have {total}.'**
  String syncDesktopMergeSummary(int local, String name, int remote, int total);

  /// No description provided for @syncDesktopMergeGainSelf.
  ///
  /// In en, this message translates to:
  /// **'New on this computer'**
  String get syncDesktopMergeGainSelf;

  /// No description provided for @syncDesktopDoneBody.
  ///
  /// In en, this message translates to:
  /// **'From now on they sync whenever both are on the same Wi-Fi with Keystow open and unlocked. You can undo this merge in Devices within 7 days.'**
  String get syncDesktopDoneBody;

  /// No description provided for @syncDesktopRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get syncDesktopRetry;

  /// No description provided for @syncDesktopClipSub.
  ///
  /// In en, this message translates to:
  /// **'Copy on one device, paste on another'**
  String get syncDesktopClipSub;

  /// No description provided for @syncDesktopClipMainHint.
  ///
  /// In en, this message translates to:
  /// **'Automatic between computers; on phones while Keystow is open'**
  String get syncDesktopClipMainHint;

  /// No description provided for @syncDesktopClipSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip hidden content'**
  String get syncDesktopClipSkip;

  /// No description provided for @syncDesktopClipSkipHint.
  ///
  /// In en, this message translates to:
  /// **'Only skips content marked as hidden. Some password managers don’t mark it, so passwords copied from them are still sent.'**
  String get syncDesktopClipSkipHint;

  /// No description provided for @syncDesktopClipFooter.
  ///
  /// In en, this message translates to:
  /// **'Text only. Up to 20 entries, kept in memory.'**
  String get syncDesktopClipFooter;

  /// No description provided for @syncDesktopClipBlocked.
  ///
  /// In en, this message translates to:
  /// **'The system is blocking clipboard access'**
  String get syncDesktopClipBlocked;

  /// No description provided for @syncDesktopClipBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'In System Settings → Privacy & Security → Paste from Other Apps, set Keystow to Allow.'**
  String get syncDesktopClipBlockedBody;

  /// No description provided for @syncDesktopClipNoDevice.
  ///
  /// In en, this message translates to:
  /// **'No device is using it yet. Pick a paired device and turn on “{toggle}”.'**
  String syncDesktopClipNoDevice(String toggle);

  /// No description provided for @syncDesktopOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open System Settings'**
  String get syncDesktopOpenSettings;

  /// No description provided for @syncDesktopConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Changed on both'**
  String get syncDesktopConflictTitle;

  /// No description provided for @syncDesktopConflictSub.
  ///
  /// In en, this message translates to:
  /// **'Changed on both devices'**
  String get syncDesktopConflictSub;

  /// No description provided for @syncDesktopConflictSubLong.
  ///
  /// In en, this message translates to:
  /// **'Both devices changed this item while disconnected'**
  String get syncDesktopConflictSubLong;

  /// No description provided for @syncDesktopConflictIntro.
  ///
  /// In en, this message translates to:
  /// **'The later version is in use for now. Only the differences are shown:'**
  String get syncDesktopConflictIntro;

  /// No description provided for @syncDesktopConflictCurrent.
  ///
  /// In en, this message translates to:
  /// **'{time}, in use'**
  String syncDesktopConflictCurrent(String time);

  /// No description provided for @syncDesktopConflictKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep this one'**
  String get syncDesktopConflictKeep;

  /// No description provided for @syncDesktopConflictUse.
  ///
  /// In en, this message translates to:
  /// **'Use this one'**
  String get syncDesktopConflictUse;

  /// No description provided for @syncDesktopConflictBoth.
  ///
  /// In en, this message translates to:
  /// **'Keep both'**
  String get syncDesktopConflictBoth;

  /// No description provided for @syncDesktopConflictNotePassword.
  ///
  /// In en, this message translates to:
  /// **'The password you don’t pick is kept in password history.'**
  String get syncDesktopConflictNotePassword;

  /// No description provided for @syncDesktopConflictNoteOther.
  ///
  /// In en, this message translates to:
  /// **'The version you don’t pick is discarded. To have both, choose “{both}”.'**
  String syncDesktopConflictNoteOther(String both);

  /// No description provided for @syncDesktopConflictEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get syncDesktopConflictEmpty;

  /// No description provided for @syncDesktopConflictDone.
  ///
  /// In en, this message translates to:
  /// **'All done'**
  String get syncDesktopConflictDone;

  /// No description provided for @syncDesktopConflictDoneBody.
  ///
  /// In en, this message translates to:
  /// **'No items were changed on both devices.'**
  String get syncDesktopConflictDoneBody;

  /// No description provided for @syncDesktopConflictOtherField.
  ///
  /// In en, this message translates to:
  /// **'Other content'**
  String get syncDesktopConflictOtherField;

  /// No description provided for @shellMenuAbout.
  ///
  /// In en, this message translates to:
  /// **'About Keystow'**
  String get shellMenuAbout;

  /// No description provided for @shellMenuSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings…'**
  String get shellMenuSettings;

  /// No description provided for @shellMenuServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get shellMenuServices;

  /// No description provided for @shellMenuHide.
  ///
  /// In en, this message translates to:
  /// **'Hide Keystow'**
  String get shellMenuHide;

  /// No description provided for @shellMenuHideOthers.
  ///
  /// In en, this message translates to:
  /// **'Hide Others'**
  String get shellMenuHideOthers;

  /// No description provided for @shellMenuShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show All'**
  String get shellMenuShowAll;

  /// No description provided for @shellMenuQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit Keystow'**
  String get shellMenuQuit;

  /// No description provided for @shellMenuFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get shellMenuFile;

  /// No description provided for @shellMenuLock.
  ///
  /// In en, this message translates to:
  /// **'Lock Vault'**
  String get shellMenuLock;

  /// No description provided for @shellMenuCloseWindow.
  ///
  /// In en, this message translates to:
  /// **'Close Window'**
  String get shellMenuCloseWindow;

  /// No description provided for @shellMenuEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get shellMenuEdit;

  /// No description provided for @shellMenuUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get shellMenuUndo;

  /// No description provided for @shellMenuRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get shellMenuRedo;

  /// No description provided for @shellMenuCut.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get shellMenuCut;

  /// No description provided for @shellMenuCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get shellMenuCopy;

  /// No description provided for @shellMenuPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get shellMenuPaste;

  /// No description provided for @shellMenuSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get shellMenuSelectAll;

  /// No description provided for @shellMenuFind.
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get shellMenuFind;

  /// No description provided for @shellMenuView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get shellMenuView;

  /// No description provided for @shellMenuFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Toggle Full Screen'**
  String get shellMenuFullScreen;

  /// No description provided for @shellMenuWindow.
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get shellMenuWindow;

  /// No description provided for @shellMenuMinimize.
  ///
  /// In en, this message translates to:
  /// **'Minimize'**
  String get shellMenuMinimize;

  /// No description provided for @shellMenuZoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get shellMenuZoom;

  /// No description provided for @shellMenuBringAllToFront.
  ///
  /// In en, this message translates to:
  /// **'Bring All to Front'**
  String get shellMenuBringAllToFront;

  /// No description provided for @shellOpenMain.
  ///
  /// In en, this message translates to:
  /// **'Open main window'**
  String get shellOpenMain;

  /// No description provided for @shellHotkeyHint.
  ///
  /// In en, this message translates to:
  /// **'{keys} to open'**
  String shellHotkeyHint(String keys);

  /// No description provided for @shellOpenItem.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get shellOpenItem;

  /// No description provided for @shellLocked.
  ///
  /// In en, this message translates to:
  /// **'Vault is locked'**
  String get shellLocked;

  /// No description provided for @shellUnlockTouchId.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Touch ID'**
  String get shellUnlockTouchId;

  /// No description provided for @shellPasswordOr.
  ///
  /// In en, this message translates to:
  /// **'Or enter master password'**
  String get shellPasswordOr;

  /// No description provided for @shellSetup.
  ///
  /// In en, this message translates to:
  /// **'No vault yet. Create one in the main window.'**
  String get shellSetup;

  /// No description provided for @shellEmpty.
  ///
  /// In en, this message translates to:
  /// **'No items yet'**
  String get shellEmpty;

  /// No description provided for @shellCopied.
  ///
  /// In en, this message translates to:
  /// **'{label} copied. Clears in 30 seconds.'**
  String shellCopied(String label);

  /// No description provided for @shellMissing.
  ///
  /// In en, this message translates to:
  /// **'This item has no {label}'**
  String shellMissing(String label);

  /// No description provided for @shellSynced.
  ///
  /// In en, this message translates to:
  /// **'{name} synced'**
  String shellSynced(String name);

  /// No description provided for @desktopSyncOk.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get desktopSyncOk;

  /// No description provided for @desktopSyncBusy.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get desktopSyncBusy;

  /// No description provided for @desktopSyncAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs you'**
  String get desktopSyncAttention;

  /// No description provided for @desktopSyncOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get desktopSyncOffline;

  /// No description provided for @desktopSendButton.
  ///
  /// In en, this message translates to:
  /// **'Send to device'**
  String get desktopSendButton;

  /// No description provided for @desktopTotpFromImage.
  ///
  /// In en, this message translates to:
  /// **'Read from image'**
  String get desktopTotpFromImage;

  /// No description provided for @desktopTotpNoCode.
  ///
  /// In en, this message translates to:
  /// **'No verification code QR found in this image'**
  String get desktopTotpNoCode;

  /// No description provided for @desktopClipboardA11y.
  ///
  /// In en, this message translates to:
  /// **'Clipboard'**
  String get desktopClipboardA11y;

  /// No description provided for @desktopClipboardOnlineA11y.
  ///
  /// In en, this message translates to:
  /// **'Clipboard, connected to {name}'**
  String desktopClipboardOnlineA11y(String name);

  /// No description provided for @syncDesktopConflictKeepShort.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get syncDesktopConflictKeepShort;

  /// No description provided for @syncDesktopConflictIconDiff.
  ///
  /// In en, this message translates to:
  /// **'Different from the other one'**
  String get syncDesktopConflictIconDiff;

  /// No description provided for @syncUndoUntil.
  ///
  /// In en, this message translates to:
  /// **'Available until {date}'**
  String syncUndoUntil(String date);

  /// No description provided for @desktopEntryHint.
  ///
  /// In en, this message translates to:
  /// **'Already using it on your phone? Sync straight from there.'**
  String get desktopEntryHint;

  /// No description provided for @desktopEntryFromDevice.
  ///
  /// In en, this message translates to:
  /// **'Sync from another device'**
  String get desktopEntryFromDevice;

  /// No description provided for @desktopEntryNew.
  ///
  /// In en, this message translates to:
  /// **'Create a new vault'**
  String get desktopEntryNew;

  /// No description provided for @desktopSetupForSync.
  ///
  /// In en, this message translates to:
  /// **'First set a master password for this computer. It can differ from the one on your phone.'**
  String get desktopSetupForSync;

  /// No description provided for @desktopUnlockTouchId.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Touch ID'**
  String get desktopUnlockTouchId;

  /// No description provided for @desktopOrMasterPassword.
  ///
  /// In en, this message translates to:
  /// **'Or enter master password'**
  String get desktopOrMasterPassword;

  /// No description provided for @desktopLockSyncNote.
  ///
  /// In en, this message translates to:
  /// **'Vault sync pauses while locked and catches up after you unlock.'**
  String get desktopLockSyncNote;

  /// No description provided for @desktopGenNewItem.
  ///
  /// In en, this message translates to:
  /// **'New item with it'**
  String get desktopGenNewItem;

  /// No description provided for @desktopGenAnother.
  ///
  /// In en, this message translates to:
  /// **'Generate another ({key})'**
  String desktopGenAnother(String key);

  /// No description provided for @desktopSectionBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get desktopSectionBackup;

  /// No description provided for @desktopOnlyHere.
  ///
  /// In en, this message translates to:
  /// **'Only affects this computer. Not synced.'**
  String get desktopOnlyHere;

  /// No description provided for @desktopWindow.
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get desktopWindow;

  /// No description provided for @desktopOpenAtLogin.
  ///
  /// In en, this message translates to:
  /// **'Open at login'**
  String get desktopOpenAtLogin;

  /// No description provided for @desktopOpenAtLoginDetail.
  ///
  /// In en, this message translates to:
  /// **'Runs in the menu bar without opening a window'**
  String get desktopOpenAtLoginDetail;

  /// No description provided for @desktopMenuBar.
  ///
  /// In en, this message translates to:
  /// **'Show in menu bar'**
  String get desktopMenuBar;

  /// No description provided for @desktopMenuBarDetail.
  ///
  /// In en, this message translates to:
  /// **'When off, closing the window quits the app and stops clipboard and vault sync'**
  String get desktopMenuBarDetail;

  /// No description provided for @desktopHotkey.
  ///
  /// In en, this message translates to:
  /// **'Quick panel shortcut'**
  String get desktopHotkey;

  /// No description provided for @desktopHotkeyDetail.
  ///
  /// In en, this message translates to:
  /// **'Works in any app'**
  String get desktopHotkeyDetail;

  /// No description provided for @desktopHotkeyTaken.
  ///
  /// In en, this message translates to:
  /// **'Another app is using this shortcut. Choose a different one.'**
  String get desktopHotkeyTaken;

  /// No description provided for @desktopHotkeyNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get desktopHotkeyNone;

  /// No description provided for @desktopHotkeyPress.
  ///
  /// In en, this message translates to:
  /// **'Press the new shortcut. Include ⌘, ⌥ or ⌃.'**
  String get desktopHotkeyPress;

  /// No description provided for @desktopHotkeyClear.
  ///
  /// In en, this message translates to:
  /// **'No shortcut'**
  String get desktopHotkeyClear;

  /// No description provided for @desktopCloseAfterCopy.
  ///
  /// In en, this message translates to:
  /// **'Close quick panel after copying'**
  String get desktopCloseAfterCopy;

  /// No description provided for @desktopAutoLockDetail.
  ///
  /// In en, this message translates to:
  /// **'Locks after this long without activity'**
  String get desktopAutoLockDetail;

  /// No description provided for @desktopSleepLock.
  ///
  /// In en, this message translates to:
  /// **'Lock when the computer sleeps or locks'**
  String get desktopSleepLock;

  /// No description provided for @desktopSleepLockDetail.
  ///
  /// In en, this message translates to:
  /// **'Always on'**
  String get desktopSleepLockDetail;

  /// No description provided for @desktopTouchIdUnlock.
  ///
  /// In en, this message translates to:
  /// **'Touch ID unlock'**
  String get desktopTouchIdUnlock;

  /// No description provided for @desktopChangePwdDetail.
  ///
  /// In en, this message translates to:
  /// **'Other devices keep their own master password'**
  String get desktopChangePwdDetail;

  /// No description provided for @desktopScreenCaptureDetail.
  ///
  /// In en, this message translates to:
  /// **'When off, Keystow windows don\'t appear in screenshots or recordings'**
  String get desktopScreenCaptureDetail;

  /// No description provided for @desktopClipClear.
  ///
  /// In en, this message translates to:
  /// **'Clear clipboard automatically'**
  String get desktopClipClear;

  /// No description provided for @desktopClipClearDetail.
  ///
  /// In en, this message translates to:
  /// **'After copying a password or code'**
  String get desktopClipClearDetail;

  /// No description provided for @desktopBackupNote.
  ///
  /// In en, this message translates to:
  /// **'Sync is not a backup. Deleted items disappear from your other devices too; a backup can bring them back.'**
  String get desktopBackupNote;

  /// No description provided for @desktopBackupChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get desktopBackupChange;

  /// No description provided for @desktopBackedUpAt.
  ///
  /// In en, this message translates to:
  /// **'Backed up {time}'**
  String desktopBackedUpAt(String time);

  /// No description provided for @desktopCropHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to move. Scroll or pinch to zoom.'**
  String get desktopCropHint;

  /// No description provided for @desktopBackedUpAgo.
  ///
  /// In en, this message translates to:
  /// **'Backed up {time}'**
  String desktopBackedUpAgo(String time);

  /// No description provided for @syncDesktopScannedSub.
  ///
  /// In en, this message translates to:
  /// **'Just scanned the code'**
  String get syncDesktopScannedSub;

  /// No description provided for @syncDesktopScannedBody.
  ///
  /// In en, this message translates to:
  /// **'Continue only if “{name}” is your device. If you didn’t scan the code, click Cancel.'**
  String syncDesktopScannedBody(String name);

  /// No description provided for @syncDesktopPairAfter.
  ///
  /// In en, this message translates to:
  /// **'After you confirm, both vaults are merged. Each device keeps its own master password.'**
  String get syncDesktopPairAfter;

  /// No description provided for @syncEmptyStep2.
  ///
  /// In en, this message translates to:
  /// **'Open Devices and choose Add'**
  String get syncEmptyStep2;

  /// No description provided for @syncUndoConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The vault on this device goes back to how it was before the merge, and items from the other device are removed. Items you added or changed here since then are kept.\n\nAll devices are unpaired from this one. The other device isn’t affected. Undo it there separately.'**
  String get syncUndoConfirmBody;

  /// No description provided for @syncPausedPushBody.
  ///
  /// In en, this message translates to:
  /// **'Your other devices get what you restored. If they have changes that weren’t synced yet, both versions are kept for you to choose from.'**
  String get syncPausedPushBody;

  /// No description provided for @navDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get navDevices;

  /// No description provided for @shellTotpFromClipboard.
  ///
  /// In en, this message translates to:
  /// **'Read image from clipboard'**
  String get shellTotpFromClipboard;

  /// No description provided for @shellClipboardNoImage.
  ///
  /// In en, this message translates to:
  /// **'There is no image on the clipboard'**
  String get shellClipboardNoImage;

  /// No description provided for @desktopTotpHint.
  ///
  /// In en, this message translates to:
  /// **'Scan or enter key'**
  String get desktopTotpHint;

  /// No description provided for @restoreNoVaultBody.
  ///
  /// In en, this message translates to:
  /// **'Restoring needs a vault to restore into. Set a master password first, then pick your backup.\n\nWhen restoring you\'ll enter the master password that was in use when the backup was made. The new vault can use the same master password or a new one.'**
  String get restoreNoVaultBody;

  /// No description provided for @settingsImportSuccessInTrash.
  ///
  /// In en, this message translates to:
  /// **' ({n} in Trash)'**
  String settingsImportSuccessInTrash(int n);

  /// No description provided for @syncErrKeyringTitle.
  ///
  /// In en, this message translates to:
  /// **'Can’t use the system keyring'**
  String get syncErrKeyringTitle;

  /// No description provided for @syncErrKeyringBody.
  ///
  /// In en, this message translates to:
  /// **'Keystow keeps its pairing key in the system keyring (GNOME Keyring or KWallet). Unlock the keyring, or install one if your system doesn’t have it, then try again. Your vault wasn’t changed.'**
  String get syncErrKeyringBody;

  /// No description provided for @syncTroubleFirewall.
  ///
  /// In en, this message translates to:
  /// **'Allow Keystow through the firewall'**
  String get syncTroubleFirewall;

  /// No description provided for @syncTroubleFirewallBody.
  ///
  /// In en, this message translates to:
  /// **'This computer’s firewall may be blocking connections'**
  String get syncTroubleFirewallBody;

  /// No description provided for @vaultErrorAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'There’s already a vault on this device. Enter its master password'**
  String get vaultErrorAlreadyExists;

  /// No description provided for @vaultErrorBiometricsChanged.
  ///
  /// In en, this message translates to:
  /// **'The fingerprints or faces enrolled on this device have changed, so biometric unlock was turned off. Unlock with your master password, then turn it back on in Settings'**
  String get vaultErrorBiometricsChanged;

  /// No description provided for @syncDesktopClipWaylandHint.
  ///
  /// In en, this message translates to:
  /// **'Text copied on this computer is sent only after you switch back to Keystow. Received text goes to the clipboard automatically.'**
  String get syncDesktopClipWaylandHint;

  /// No description provided for @settingsImportUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get settingsImportUntitled;

  /// No description provided for @settingsBannerBackupDirLost.
  ///
  /// In en, this message translates to:
  /// **'⚠ Can\'t open the backup folder, so recent changes aren\'t being backed up. If it\'s on an external drive, connect the drive. Otherwise, choose the backup folder again.'**
  String get settingsBannerBackupDirLost;

  /// No description provided for @syncSendOffHere.
  ///
  /// In en, this message translates to:
  /// **'Not sent. Select {name} on this device and turn on “{toggle}”. It must be on there too.'**
  String syncSendOffHere(String name, String toggle);

  /// No description provided for @syncSendOffThere.
  ///
  /// In en, this message translates to:
  /// **'Not sent. “{toggle}” is off on {name}, or its screen is locked. In Keystow on {name}, select this device and turn on “{toggle}”.'**
  String syncSendOffThere(String name, String toggle);

  /// No description provided for @syncSendPeerLocked.
  ///
  /// In en, this message translates to:
  /// **'Not sent. {name} is locked. Unlock it and send again.'**
  String syncSendPeerLocked(String name);

  /// No description provided for @syncSendPartly.
  ///
  /// In en, this message translates to:
  /// **'Not sent to {names}. Check that they’re online and “{toggle}” is on.'**
  String syncSendPartly(String names, String toggle);

  /// No description provided for @syncMergeDiffOther.
  ///
  /// In en, this message translates to:
  /// **'other details differ'**
  String get syncMergeDiffOther;

  /// No description provided for @syncConflictChanged.
  ///
  /// In en, this message translates to:
  /// **'This item just changed again. Check the new content, then choose.'**
  String get syncConflictChanged;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'ar',
        'de',
        'en',
        'es',
        'fr',
        'it',
        'ja',
        'ko',
        'pt',
        'ru',
        'tr',
        'vi',
        'zh'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
