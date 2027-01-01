// ignore_for_file: text_direction_code_point_in_literal

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get commonSave => 'Speichern';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get commonConfirm => 'Bestätigen';

  @override
  String get commonDelete => 'Löschen';

  @override
  String get commonDone => 'Fertig';

  @override
  String get commonCopy => 'Kopieren';

  @override
  String get commonEdit => 'Bearbeiten';

  @override
  String get commonNotNow => 'Nicht jetzt';

  @override
  String snackCopyFailed(String error) {
    return 'Kopieren fehlgeschlagen: $error';
  }

  @override
  String get navVault => 'Tresor';

  @override
  String get navGenerator => 'Generator';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get localeSystem => 'Wie System';

  @override
  String get localeChooseDialogTitle => 'Sprache wählen';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsSectionGeneral => 'Allgemein';

  @override
  String get settingsSectionSecurity => 'Sicherheit';

  @override
  String get settingsSectionData => 'Daten';

  @override
  String get settingsSectionAbout => 'Info';

  @override
  String get settingsLanguageTitle => 'Sprache';

  @override
  String get authSetupTitle => 'Master-Passwort festlegen';

  @override
  String get authSetupHelp =>
      'Dieses Passwort entsperrt deinen gesamten Tresor. Es kann nicht wiederhergestellt werden.';

  @override
  String get authSetupMasterPasswordLabel => 'Master-Passwort';

  @override
  String get authSetupConfirmPasswordLabel => 'Passwort bestätigen';

  @override
  String get authSetupPasswordTooShort =>
      'Das Passwort muss mindestens 8 Zeichen lang sein';

  @override
  String get authSetupPasswordRequired => 'Bitte gib ein Passwort ein';

  @override
  String get authSetupPasswordMismatch =>
      'Die Passwörter stimmen nicht überein';

  @override
  String get authSetupStrengthLabel => 'Stärke';

  @override
  String get authSetupStrengthUnknown => 'Nicht eingegeben';

  @override
  String get authSetupStrengthWeak => 'Schwach';

  @override
  String get authSetupStrengthFair => 'Mittel';

  @override
  String get authSetupStrengthStrong => 'Stark';

  @override
  String get authSetupStrengthVeryStrong => 'Sehr stark';

  @override
  String get authSetupBiometricUnlock => 'Biometrisches Entsperren';

  @override
  String get authSetupBiometricReason =>
      'Bestätige deine Identität, um biometrisches Entsperren zu aktivieren';

  @override
  String get authSetupBiometricSkipped =>
      'Biometrische Prüfung abgebrochen. Biometrisches Entsperren ist nicht aktiviert.';

  @override
  String get authSetupCreateButton => 'Tresor erstellen';

  @override
  String get authLockSubtitle => 'Master-Passwort eingeben';

  @override
  String get authLockPasswordHint => 'Master-Passwort';

  @override
  String get authLockWrongPassword =>
      'Falsches Passwort, bitte versuche es erneut';

  @override
  String authLockWrongPasswordCount(int count) {
    return 'Falsches Passwort (Fehlversuche: $count)';
  }

  @override
  String authLockThrottled(String wait) {
    return 'Zu viele Fehlversuche. Versuche es in $wait erneut';
  }

  @override
  String authLockWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sekunden',
      one: '1 Sekunde',
    );
    return '$_temp0';
  }

  @override
  String authLockWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Minuten',
      one: '1 Minute',
    );
    return '$_temp0';
  }

  @override
  String get authLockUnlockButton => 'Entsperren';

  @override
  String get authLockFaceId => 'Face ID';

  @override
  String get authLockTouchId => 'Touch ID';

  @override
  String get vaultListTitle => 'Tresor';

  @override
  String vaultListItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
      zero: '0 Einträge',
    );
    return '$_temp0';
  }

  @override
  String get vaultListSortGrouped => 'Gruppiert';

  @override
  String get vaultListSortAlphabetical => 'A → Z';

  @override
  String get vaultListSortRecentlyUsed => 'Zuletzt';

  @override
  String get vaultListSortAddedTime => 'Neueste';

  @override
  String get vaultListSortSheetTitle => 'Sortieren';

  @override
  String get vaultListSortLabelGrouped => 'Gruppiert';

  @override
  String get vaultListSortLabelAlphabetical => 'Alphabetisch';

  @override
  String get vaultListSortLabelRecentlyUsed => 'Zuletzt verwendet';

  @override
  String get vaultListSortLabelNewest => 'Neueste zuerst';

  @override
  String get vaultListFilterAll => 'Alle';

  @override
  String get vaultListOverflowCategories => 'Kategorien';

  @override
  String get vaultListOverflowTrash => 'Papierkorb';

  @override
  String get vaultListSearchHint => 'Titel, Name oder URL suchen …';

  @override
  String get vaultListSearchEmpty => 'Tippe, um die Suche zu starten';

  @override
  String get vaultListSearchNoResult => 'Keine passenden Einträge gefunden';

  @override
  String vaultListSearchError(String error) {
    return 'Suche fehlgeschlagen: $error';
  }

  @override
  String get vaultListSectionFavorites => 'Favoriten';

  @override
  String get vaultListSectionOther => 'Andere';

  @override
  String vaultListErrorLoading(String error) {
    return 'Fehler: $error';
  }

  @override
  String get vaultListTrashDialogTitle => 'In den Papierkorb legen';

  @override
  String vaultListTrashDialogContent(String title) {
    return '„$title“ wird in den Papierkorb gelegt. Dort kannst du es wiederherstellen oder endgültig löschen.';
  }

  @override
  String get vaultListTrashConfirm => 'In den Papierkorb';

  @override
  String vaultListQuickCopyCopied(String label) {
    return '$label kopiert (wird nach 30 s gelöscht)';
  }

  @override
  String vaultListQuickCopyLoadError(String error) {
    return 'Laden fehlgeschlagen: $error';
  }

  @override
  String get vaultListQuickCopyNoData => 'Daten konnten nicht geladen werden';

  @override
  String get vaultListQuickCopyNoFields =>
      'Keine Schnellkopie-Felder für diesen Eintragstyp';

  @override
  String get vaultListQuickCopyCopyUsername => 'Benutzername kopieren';

  @override
  String get vaultListQuickCopyCopyPassword => 'Passwort kopieren';

  @override
  String get vaultListQuickCopyCopyTotpSecret => 'TOTP-Schlüssel kopieren';

  @override
  String get vaultListQuickCopyCopyCardNumber => 'Kartennummer kopieren';

  @override
  String get vaultListQuickCopyCopyCvv => 'CVV kopieren';

  @override
  String get vaultListQuickCopyLabelUsername => 'Benutzername';

  @override
  String get vaultListQuickCopyLabelPassword => 'Passwort';

  @override
  String get vaultListQuickCopyLabelTotpSecret => 'TOTP-Schlüssel';

  @override
  String get vaultListQuickCopyLabelCardNumber => 'Kartennummer';

  @override
  String get vaultListQuickCopyLabelCvv => 'CVV';

  @override
  String get vaultListEmptyTitle => 'Noch keine Einträge';

  @override
  String get vaultListEmptySubtitle =>
      'Tippe auf +, um deinen ersten Eintrag hinzuzufügen';

  @override
  String get vaultListDbIntegrityTitle =>
      'Integritätsprüfung der Datenbank fehlgeschlagen';

  @override
  String get vaultListDbIntegrityContent =>
      'Die Datenbank ist möglicherweise beschädigt.\n\nEs wird empfohlen, sofort ein Backup wiederherzustellen oder den Entwickler um Hilfe zu bitten.';

  @override
  String get vaultListDbIntegrityIgnore => 'Ignorieren';

  @override
  String get vaultListDbIntegrityRestore => 'Backup wiederherstellen';

  @override
  String get vaultListIosBackupTitle => 'Automatisches Backup einrichten';

  @override
  String get vaultListIosBackupContent =>
      'Damit keine Daten verloren gehen, falls die App abstürzt oder gelöscht wird, solltest du jetzt unbedingt das automatische Backup aktivieren: Wähle einen Ordner in der App „Dateien“ (empfohlen: ein Ordner in iCloud Drive oder bei einem anderen Cloud-Anbieter). Verschlüsselte Backups werden dann automatisch dort gespeichert.\n\nDu kannst das später in den Einstellungen ändern.';

  @override
  String get vaultListIosBackupLater => 'Später';

  @override
  String get vaultListIosBackupIcloud => 'iCloud aktivieren';

  @override
  String get vaultListIosBackupChooseDir => 'Ordner wählen';

  @override
  String get vaultListIosIcloudUnavailable =>
      'iCloud ist auf diesem Gerät nicht verfügbar. Wähle stattdessen einen externen Ordner.';

  @override
  String get vaultListIosIcloudSignIn =>
      'iCloud ist nicht verfügbar. Stelle sicher, dass du bei iCloud angemeldet bist und iCloud Drive aktiviert ist. Wenn es weiterhin nicht klappt, hat dieser Build keinen iCloud-Zugriff; wähle stattdessen einen Ordner.';

  @override
  String get vaultListIosIcloudEnabled => 'iCloud Drive-Backup aktiviert';

  @override
  String get vaultListIosNoDirSelected =>
      'Kein Ordner ausgewählt. Du wirst beim nächsten Start erinnert.';

  @override
  String vaultListIosDirEnabled(String dir) {
    return 'Automatisches Backup aktiviert: $dir';
  }

  @override
  String get vaultEditNavCancel => 'Abbrechen';

  @override
  String get vaultEditNavSave => 'Speichern';

  @override
  String get vaultEditNavTitleNew => 'Neuer Eintrag';

  @override
  String get vaultEditNavTitleEdit => 'Bearbeiten';

  @override
  String get vaultEditDiscardTitle => 'Änderungen verwerfen?';

  @override
  String get vaultEditDiscardContent =>
      'Du hast nicht gespeicherte Änderungen.\nDas Verwerfen kann nicht widerrufen werden.';

  @override
  String get vaultEditDiscardKeepEditing => 'Weiter bearbeiten';

  @override
  String get vaultEditDiscardConfirm => 'Verwerfen';

  @override
  String get vaultDraftLossTitle => 'Nicht gespeicherte Änderungen';

  @override
  String get vaultDraftLossContent =>
      'Du hast vor dem Sperren einen Eintrag bearbeitet und nicht gespeichert.\nNach dem Entsperren kannst du weiter bearbeiten. Wenn du jetzt beendest, gehen die Änderungen verloren.';

  @override
  String get vaultDraftLossStay => 'Nicht beenden';

  @override
  String get vaultDraftLossQuit => 'Trotzdem beenden';

  @override
  String get vaultEditLeftoverTitle =>
      'Einige Inhalte werden nicht gespeichert';

  @override
  String get vaultEditLeftoverBody =>
      'Nach dem Wechsel des Typs gibt es für diese Inhalte keinen Platz. Sie werden nicht gespeichert:';

  @override
  String get vaultEditLeftoverSave => 'Trotzdem speichern';

  @override
  String vaultEditSaveFailed(String error) {
    return 'Speichern fehlgeschlagen: $error';
  }

  @override
  String get vaultEditFieldTitle => 'Titel';

  @override
  String get vaultEditFieldTitleHint => 'z. B. GitHub';

  @override
  String get vaultEditFieldTitleRequired => 'Bitte gib einen Titel ein';

  @override
  String get vaultEditTypeLogin => 'Login';

  @override
  String get vaultEditTypeCard => 'Karte';

  @override
  String get vaultEditTypeIdentity => 'Identität';

  @override
  String get vaultEditTypeNote => 'Notiz';

  @override
  String get vaultEditSectionCredentials => 'Zugangsdaten';

  @override
  String get vaultEditSectionNotes => 'Notizen';

  @override
  String get vaultEditSectionCard => 'Karte';

  @override
  String get vaultEditSectionIdentity => 'Identität';

  @override
  String get vaultEditSectionAddress => 'Adresse';

  @override
  String get vaultEditSectionNoteContent => 'Notiz';

  @override
  String get vaultEditSectionOrganise => 'Organisieren';

  @override
  String get vaultEditFieldUsername => 'Benutzername';

  @override
  String get vaultEditFieldPassword => 'Passwort';

  @override
  String get vaultEditFieldTotp => 'TOTP';

  @override
  String get vaultEditFieldNote => 'Notiz';

  @override
  String get vaultEditFieldCardholder => 'Karteninhaber';

  @override
  String get vaultEditFieldCardNumber => 'Nummer';

  @override
  String get vaultEditFieldCardBrand => 'Marke';

  @override
  String get vaultEditFieldExpMonth => 'Ablaufmonat';

  @override
  String get vaultEditFieldExpYear => 'Ablaufjahr';

  @override
  String get vaultEditFieldCvv => 'CVV';

  @override
  String get vaultEditFieldFirstName => 'Vorname';

  @override
  String get vaultEditFieldLastName => 'Nachname';

  @override
  String get vaultEditFieldEmail => 'E-Mail';

  @override
  String get vaultEditFieldPhone => 'Telefon';

  @override
  String get vaultEditFieldAddress => 'Adresse';

  @override
  String get vaultEditHintOptional => 'Optional';

  @override
  String get vaultEditHintCardholderName => 'Name auf der Karte';

  @override
  String get vaultEditHintCardNumber => '0000 0000 0000 0000';

  @override
  String get vaultEditHintCardBrand => 'Visa / Mastercard …';

  @override
  String get vaultEditHintExpMonth => 'MM';

  @override
  String get vaultEditHintExpYear => 'JJJJ';

  @override
  String get vaultEditHintCvv => '•••';

  @override
  String get vaultEditHintSecureNote => 'Verschlüsselte Notiz hier eingeben …';

  @override
  String get vaultEditNoteRequired => 'Bitte gib einen Inhalt ein';

  @override
  String get vaultEditPasswordHintAutoGenerate =>
      'Zum Generieren auf die Taste tippen';

  @override
  String get vaultEditTotpHint => 'QR-Code scannen oder manuell eingeben';

  @override
  String get vaultEditNotesHint => 'Notizen hinzufügen …';

  @override
  String get vaultEditAddUrl => 'URL hinzufügen';

  @override
  String get vaultEditFieldCategory => 'Kategorie';

  @override
  String get vaultEditFieldFavorite => 'Favorit';

  @override
  String get vaultEditCategoryNone => 'Keine';

  @override
  String get vaultEditCategoryPickerTitle => 'Kategorie wählen';

  @override
  String get vaultEditCategoryPickerNone => 'Keine';

  @override
  String vaultDetailLoadError(String error) {
    return 'Laden fehlgeschlagen: $error';
  }

  @override
  String get vaultDetailNotFound => 'Eintrag nicht gefunden';

  @override
  String get vaultDetailSectionCustom => 'Benutzerdefiniert';

  @override
  String get vaultDetailSectionHistory => 'Verlauf';

  @override
  String get vaultDetailFieldWebsite => 'Website';

  @override
  String get vaultDetailFieldExpiry => 'Ablaufdatum';

  @override
  String get vaultDetailFieldName => 'Name';

  @override
  String get vaultDetailFieldContent => 'Inhalt';

  @override
  String get vaultDetailTotpInvalidKey => 'Ungültiger Schlüssel';

  @override
  String vaultDetailCopiedAutoClear(String label) {
    return '$label kopiert (wird nach 30 s gelöscht)';
  }

  @override
  String get vaultDetailHistoryLastUsed => 'Zuletzt verwendet';

  @override
  String get vaultDetailHistoryModified => 'Geändert';

  @override
  String get vaultDetailHistoryCreated => 'Erstellt';

  @override
  String get vaultDetailTimeJustNow => 'gerade eben';

  @override
  String get vaultDetailMoreTooltip => 'Mehr';

  @override
  String get vaultTrashTitle => 'Papierkorb';

  @override
  String get vaultTrashEmpty => 'Leeren';

  @override
  String get vaultTrashBannerText =>
      'Einträge werden nach 30 Tagen automatisch gelöscht.';

  @override
  String get vaultTrashEmptyTitle => 'Papierkorb ist leer';

  @override
  String vaultTrashDaysLeft(int days) {
    return 'Tage übrig: $days';
  }

  @override
  String get vaultTrashMenuRestore => 'Wiederherstellen';

  @override
  String get vaultTrashMenuDelete => 'Endgültig löschen';

  @override
  String get vaultTrashMenuTooltip => 'Aktionen';

  @override
  String get vaultTrashConfirmEmptyTitle => 'Papierkorb leeren';

  @override
  String get vaultTrashConfirmEmptyContent =>
      'Alle Einträge im Papierkorb werden endgültig gelöscht und können nicht wiederhergestellt werden.';

  @override
  String get vaultTrashConfirmEmptyAction => 'Leeren';

  @override
  String get vaultTrashConfirmDeleteTitle => 'Endgültig löschen';

  @override
  String vaultTrashConfirmDeleteContent(String title) {
    return '„$title“ wird endgültig gelöscht und kann nicht wiederhergestellt werden.';
  }

  @override
  String vaultTrashRestoredSnack(String title) {
    return '„$title“ wiederhergestellt';
  }

  @override
  String vaultTrashDeletedSnack(String title) {
    return '„$title“ endgültig gelöscht';
  }

  @override
  String vaultTrashLoadError(String error) {
    return 'Laden fehlgeschlagen: $error';
  }

  @override
  String get vaultHealthTitle => 'Passwortsicherheit';

  @override
  String vaultHealthScanError(String error) {
    return 'Prüfung fehlgeschlagen: $error';
  }

  @override
  String get vaultHealthScanning => 'Tresor wird geprüft …';

  @override
  String get vaultHealthHeadlineAllClear => 'Alles in Ordnung';

  @override
  String get vaultHealthHeadlineGood => 'Gut, aber …';

  @override
  String get vaultHealthHeadlineNeedsAttention => 'Handlungsbedarf';

  @override
  String get vaultHealthScoreOf100 => 'VON 100';

  @override
  String vaultHealthIssuesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
    );
    return '$_temp0';
  }

  @override
  String vaultHealthNeedsAttentionDetail(int issues, int total) {
    return 'Handlungsbedarf bei $issues von $total Einträgen.';
  }

  @override
  String get vaultHealthStatWeak => 'Schwach';

  @override
  String get vaultHealthStatReused => 'Mehrfach verwendet';

  @override
  String get vaultHealthKindWeak => 'Schwach';

  @override
  String get vaultHealthKindReused => 'Mehrfach verwendet';

  @override
  String get vaultHealthKindUnreadable => 'Nicht lesbar';

  @override
  String get vaultHealthAllClearTitle => 'Alles in Ordnung';

  @override
  String get vaultHealthAllClearSubtitle =>
      'Keine schwachen oder mehrfach verwendeten Passwörter gefunden';

  @override
  String get vaultTotpNavCancel => 'Abbrechen';

  @override
  String get vaultTotpTitle => 'QR-Code scannen';

  @override
  String get vaultTotpFrameHint => 'Richte den Code im Rahmen aus';

  @override
  String get vaultTotpEnterManually => 'Schlüssel manuell eingeben';

  @override
  String get vaultIconTitle => 'Symbol wählen';

  @override
  String get vaultIconSearchHint => 'Suchen';

  @override
  String get vaultIconTabBrands => 'Marken';

  @override
  String get vaultIconTabUpload => 'Hochladen';

  @override
  String get vaultIconCurrentLabel => 'Aktuell';

  @override
  String get vaultIconPickFromGallery => 'Aus Fotomediathek wählen';

  @override
  String get vaultIconAutoCrop => 'Wird automatisch quadratisch zugeschnitten';

  @override
  String get vaultIconSelectButton => 'Foto auswählen';

  @override
  String vaultIconUploadError(String error) {
    return 'Bildverarbeitung fehlgeschlagen: $error';
  }

  @override
  String get vaultIconResetToAuto => 'Auf automatisch zurücksetzen';

  @override
  String get vaultIconNoMatch => 'Keine passenden Marken gefunden';

  @override
  String get vaultIconCropTitle => 'Symbol zuschneiden';

  @override
  String get catTitle => 'Kategorien';

  @override
  String catCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kategorien',
      one: '1 Kategorie',
      zero: '0 Kategorien',
    );
    return '$_temp0';
  }

  @override
  String catItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
      zero: '0 Einträge',
    );
    return '$_temp0';
  }

  @override
  String get catEmptyTitle => 'Noch keine Kategorien';

  @override
  String get catEmptyAddFirst => 'Erste Kategorie hinzufügen';

  @override
  String get catDialogTitleNew => 'Neue Kategorie';

  @override
  String get catDialogTitleEdit => 'Kategorie bearbeiten';

  @override
  String get catFieldNameLabel => 'Kategoriename';

  @override
  String get catFieldNameHint => 'z. B. Arbeit';

  @override
  String get catSectionIcon => 'Symbol';

  @override
  String get catSectionColor => 'Farbe';

  @override
  String get catDeleteTitle => 'Kategorie löschen';

  @override
  String catDeleteContent(String name) {
    return 'Kategorie „$name“ löschen? Einträge in dieser Kategorie sind danach keiner Kategorie mehr zugeordnet.';
  }

  @override
  String get genTitle => 'Generator';

  @override
  String get genCopiedSnack => 'Kopiert · wird nach 30 s gelöscht';

  @override
  String get genGeneratedLabel => 'Generiert';

  @override
  String genWordCount(int count) {
    return '$count Wörter';
  }

  @override
  String genEntropyHint(int chars, int bits) {
    return '$chars Zeichen · Entropie $bits Bit';
  }

  @override
  String get genStrengthLabel => 'Stärke';

  @override
  String get genModeRandom => 'Zufällig';

  @override
  String get genModePassphrase => 'Passphrase';

  @override
  String get genModePassword => 'Passwort';

  @override
  String get genModePin => 'PIN';

  @override
  String get genLength => 'Länge';

  @override
  String get genWords => 'Wörter';

  @override
  String get genUppercase => 'Großbuchstaben';

  @override
  String get genLowercase => 'Kleinbuchstaben';

  @override
  String get genDigits => 'Ziffern';

  @override
  String get genSymbols => 'Sonderzeichen';

  @override
  String get genSeparatorLabel => 'Trennzeichen';

  @override
  String get genSepHyphen => 'Bindestrich';

  @override
  String get genSepUnderscore => 'Unterstrich';

  @override
  String get genSepDot => 'Punkt';

  @override
  String get genSepSpace => 'Leerzeichen';

  @override
  String genHistoryTitle(int count) {
    return 'Zuletzt · $count';
  }

  @override
  String get genClearHistory => 'Verlauf löschen';

  @override
  String get genUsePassword => 'Verwenden';

  @override
  String get genUseTooltip => 'Dieses Passwort verwenden';

  @override
  String get genSheetTitle => 'Passwort generieren';

  @override
  String get settingsAutoLockPickerTitle => 'AUTOMATISCHE SPERRE';

  @override
  String get settingsTimeout30s => '30 Sekunden';

  @override
  String get settingsTimeout1m => '1 Minute';

  @override
  String get settingsTimeout5m => '5 Minuten';

  @override
  String get settingsTimeout15m => '15 Minuten';

  @override
  String get settingsTimeoutNever => 'Nie';

  @override
  String get settingsAutoLock => 'Automatische Sperre';

  @override
  String get settingsHealthReport => 'Sicherheitsbericht';

  @override
  String get settingsChangeMasterPassword => 'Master-Passwort ändern';

  @override
  String get settingsRebindBiometrics => 'Biometrie neu verknüpfen';

  @override
  String get settingsChangePwdTitle => 'Master-Passwort ändern';

  @override
  String get settingsChangePwdCurrentLabel => 'Aktuelles Passwort';

  @override
  String get settingsChangePwdCurrentRequired =>
      'Bitte gib das aktuelle Passwort ein';

  @override
  String get settingsChangePwdNewLabel => 'Neues Passwort';

  @override
  String get settingsChangePwdConfirmLabel => 'Neues Passwort bestätigen';

  @override
  String get settingsChangePwdInputHint => 'Passwort eingeben';

  @override
  String get settingsChangePwdSuccess => 'Master-Passwort geändert';

  @override
  String get settingsBackupFolder => 'Backup-Ordner';

  @override
  String get settingsBackupNow => 'Jetzt sichern';

  @override
  String get settingsResetToDefaultFolder => 'Auf Standardordner zurücksetzen';

  @override
  String get settingsCompleteIosSetup => 'iOS-Einrichtung abschließen';

  @override
  String get settingsBackupNowUnlockFirst =>
      'Bitte entsperre zuerst den Tresor';

  @override
  String get settingsBackupSuccess => 'Backup abgeschlossen';

  @override
  String get settingsBackupFailed =>
      'Backup fehlgeschlagen. Prüfe die Ordnerberechtigungen oder die Cloud-Verbindung';

  @override
  String get settingsAutoBackupDirSet =>
      'Backup-Ordner festgelegt. Automatisches iOS-Backup aktiviert';

  @override
  String get settingsAutoBackupDirSetGeneric => 'Backup-Ordner festgelegt';

  @override
  String get settingsPickFolderDialogTitle => 'Backup-Ordner auswählen';

  @override
  String get settingsBackupDirCleared =>
      'In diesem Ordner wird nicht mehr gesichert. Automatische Backups laufen erst wieder, wenn du sie neu einrichtest';

  @override
  String get settingsBackupDirClearedGeneric =>
      'Standard-Backup-Ordner wiederhergestellt';

  @override
  String get settingsSandboxWarningTitle =>
      'Achtung: Ordner liegt in der App-Sandbox';

  @override
  String get settingsSandboxWarningContent =>
      'Der ausgewählte Ordner liegt in der Sandbox dieser App. Beim Deinstallieren oder Neuinstallieren der App werden alle Backup-Dateien endgültig gelöscht.\n\nWähle bitte einen Ordner außerhalb der App, zum Beispiel:\n• macOS: ~/Documents, ein externes Laufwerk, iCloud Drive\n• Android: Downloads, Dokumente oder ein öffentlicher Ordner auf einer SD-Karte\n• iOS: Wähle in der App „Dateien“ einen Ordner in iCloud Drive oder außerhalb der App\n\nDiesen Ordner trotzdem verwenden?';

  @override
  String get settingsSandboxWarningUseAnyway => 'Trotzdem verwenden';

  @override
  String get settingsIosAutoBackupSetupTitle =>
      'Automatisches iOS-Backup aktivieren';

  @override
  String get settingsIosAutoBackupSetupContent =>
      'Damit der Standardordner „Documents“ der App beim Deinstallieren oder Neuinstallieren nicht vom System geleert wird, muss das automatische iOS-Backup einmalig eingerichtet werden.\n\nWähle eine der folgenden Möglichkeiten:\n1. Einen Ordner außerhalb der App-Sandbox auswählen (iCloud Drive empfohlen)\n2. Cloud-Backup in iCloud Drive aktivieren';

  @override
  String get settingsIosAutoBackupSetupEnableIcloud => 'iCloud aktivieren';

  @override
  String get settingsIosAutoBackupSetupChooseFolder => 'Ordner wählen';

  @override
  String get iosBackupWirelessDataNote =>
      'Nachdem du einen Ordner gewählt hast, fragt iOS eventuell, ob die App drahtlose Daten verwenden darf. Das System zeigt diese Abfrage beim Zugriff auf den Ordner an; das Backup wird nur in den gewählten Ordner geschrieben, und für diesen Schritt ist keine Netzwerkverbindung nötig.';

  @override
  String get settingsBannerIosNotConfigured =>
      'Das automatische iOS-Backup ist nicht aktiviert. Wähle zuerst einen Ordner außerhalb der App-Sandbox oder aktiviere das Cloud-Backup.';

  @override
  String get settingsBannerAndroidDefault =>
      'Ohne festgelegten Ordner schreibt das automatische Backup in „PasswordVault Backups“ im Systemordner „Downloads“; dieser bleibt nach dem Deinstallieren erhalten. Geht das Handy verloren oder wird es auf die Werkseinstellungen zurückgesetzt, ist er weg. Kopiere die Backup-Dateien deshalb ab und zu auf einen Computer oder in einen Cloud-Speicher.';

  @override
  String get settingsBannerIosCloudOnly =>
      'Unter iOS erfordert das lokale automatische Backup einen externen Ordner, den du in der App „Dateien“ auswählst. Derzeit ist nur das Cloud-Backup aktiviert; wähle als zusätzliche Absicherung auch einen externen Ordner.';

  @override
  String get settingsBannerDefault =>
      'Ohne festgelegten Ordner wird das Backup am Standardort gespeichert. Es wird empfohlen, zusätzlich das Cloud-Backup zu aktivieren oder einen Ordner außerhalb der App zu wählen.';

  @override
  String get settingsBannerSandboxWarning =>
      '⚠ Der aktuelle Backup-Ordner liegt in der App-Sandbox. Beim Deinstallieren oder Neuinstallieren der App werden alle Backups gelöscht. Wechsle zu einem Ordner außerhalb der Sandbox oder aktiviere das Cloud-Backup.';

  @override
  String get settingsBackupDirDetailNotConfigured => 'Nicht eingerichtet';

  @override
  String get settingsBackupDirDetailNoLocalFolder =>
      'Kein lokaler Ordner ausgewählt';

  @override
  String get settingsBackupDirDetailDefault => 'Standard';

  @override
  String get settingsBackupDirDetailLoading => 'Wird geladen …';

  @override
  String get settingsICloudUploaded => 'Neuestes Backup ist in iCloud';

  @override
  String get settingsICloudUploading =>
      'Auf diesem Gerät gesichert, wartet auf Upload';

  @override
  String get settingsICloudQuotaExceeded =>
      'iCloud ist voll. Neuestes Backup nicht hochgeladen';

  @override
  String get settingsICloudUploadFailed =>
      'Neuestes Backup konnte nicht hochgeladen werden';

  @override
  String get settingsICloudBackupMissing =>
      'Neuestes Backup fehlt. Jetzt sichern';

  @override
  String get settingsICloudBackup => 'iCloud Drive-Backup';

  @override
  String get settingsICloudUnavailableHint =>
      'Nicht verfügbar. Aktiviere iCloud Drive in den iOS-Einstellungen und komm dann zurück';

  @override
  String get settingsICloudUnavailable =>
      'iCloud ist nicht verfügbar. Stelle sicher, dass du bei iCloud angemeldet bist und iCloud Drive aktiviert ist. Wenn es weiterhin nicht klappt, hat dieser Build keinen iCloud-Zugriff; verwende stattdessen einen Backup-Ordner.';

  @override
  String get settingsICloudEnabled => 'iCloud Drive-Backup aktiviert';

  @override
  String get settingsICloudDisabledIosWarning =>
      'iCloud Drive-Backup deaktiviert. Das automatische iOS-Backup ist jetzt pausiert';

  @override
  String get settingsICloudDisabled => 'iCloud Drive-Backup deaktiviert';

  @override
  String get settingsGDriveSignInCanceled =>
      'Google-Anmeldung wurde nicht abgeschlossen';

  @override
  String get settingsGDrivePermissionNeeded =>
      'Kein Zugriff auf Drive erteilt. Versuche es erneut und setze auf der Google-Seite das Häkchen bei Google Drive';

  @override
  String get settingsGDrivePermissionMissing =>
      'Kein Zugriff auf Drive. Tippe, um ihn erneut zu erlauben';

  @override
  String get settingsGDriveQuotaExceeded =>
      'Google Drive ist voll. Neuestes Backup nicht hochgeladen';

  @override
  String get settingsGDriveOffline =>
      'Google nicht erreichbar. Prüfe deine Netzwerkverbindung';

  @override
  String get settingsGDriveUploadFailed =>
      'Letzte Google Drive-Anfrage fehlgeschlagen. Tippe zum Wiederholen auf „Jetzt sichern“';

  @override
  String get settingsGDriveDisabledIosWarning =>
      'Google Drive-Backup deaktiviert. Das automatische iOS-Backup ist jetzt pausiert';

  @override
  String get settingsGDriveBackup => 'Google Drive-Backup';

  @override
  String get settingsGDriveConnected => 'Verbunden';

  @override
  String get settingsGDriveSignInRequired =>
      'Anmeldung bei Google erforderlich';

  @override
  String get settingsGDriveSignInFailed =>
      'Google-Anmeldung fehlgeschlagen. Bitte versuche es erneut';

  @override
  String get settingsGDriveEnabled => 'Google Drive-Backup aktiviert';

  @override
  String get settingsGDriveDisabled => 'Google Drive-Backup deaktiviert';

  @override
  String get settingsExportEncryptedBackup =>
      'Verschlüsseltes Backup exportieren';

  @override
  String get settingsImportBackup => 'Aus .pvbak-Datei importieren';

  @override
  String get settingsExportBackupHint =>
      'Geschützt durch dein aktuelles Master-Passwort';

  @override
  String get settingsImportBackupHint =>
      'Gib das Master-Passwort ein, das beim Erstellen galt';

  @override
  String get settingsImportBitwarden => 'Aus Bitwarden-CSV importieren';

  @override
  String get settingsExportCsv => 'Als CSV exportieren';

  @override
  String get settingsExportCsvTitle => 'CSV im Klartext exportieren';

  @override
  String get settingsExportCsvContent =>
      'Die CSV-Datei enthält alle Passwörter im Klartext (einschließlich Benutzername, Passwort und TOTP-Schlüssel).\n\nTu dies nur in einer sicheren Umgebung. Lösche die Datei nach dem Export umgehend und übertrage sie nicht über unsichere Kanäle.';

  @override
  String get settingsExportCsvConfirm => 'Exportieren';

  @override
  String get settingsExportSubject => 'Keystow-CSV-Export';

  @override
  String get settingsExportJson => 'Als JSON exportieren';

  @override
  String get settingsExportJsonSubtitle =>
      'Mit Karten und Identitäten; kann wieder importiert werden';

  @override
  String get settingsExportJsonContent =>
      'Die JSON-Datei enthält jeden Eintrag im Klartext: Benutzernamen, Passwörter, TOTP-Schlüssel, Kartennummern und Sicherheitscodes, Identitäten und Notizen.\n\nTu dies nur in einer sicheren Umgebung. Lösche die Datei nach dem Export umgehend und übertrage sie nicht über unsichere Kanäle.';

  @override
  String get settingsExportJsonNotIncluded =>
      'Einträge im Papierkorb und eigene Symbole sind nicht enthalten. Um alles auf ein neues Gerät zu übertragen, verwende ein verschlüsseltes Backup.';

  @override
  String get settingsExportJsonSubject => 'Keystow-JSON-Export';

  @override
  String settingsExportFailed(String error) {
    return 'Export fehlgeschlagen: $error';
  }

  @override
  String get settingsImportModeTitle => 'Importmodus wählen';

  @override
  String get settingsImportModeContent =>
      'Überschreiben: Einträge aus dem Backup überschreiben vorhandene Daten; Einträge, die nur im aktuellen Tresor sind, bleiben erhalten.\n\nHinzufügen: Nur Einträge, die noch nicht im Tresor sind, werden importiert; vorhandene Einträge werden übersprungen.';

  @override
  String get settingsImportModeAppend => 'Hinzufügen';

  @override
  String get settingsImportModeOverwrite => 'Überschreiben';

  @override
  String get settingsImportPasswordTitle =>
      'Master-Passwort des Backups eingeben';

  @override
  String get settingsImportPasswordLabel => 'Master-Passwort';

  @override
  String get settingsImportOk => 'OK';

  @override
  String get settingsImportReadFileFailed => 'Datei kann nicht gelesen werden';

  @override
  String get settingsImportUnlockFirst => 'Bitte entsperre zuerst den Tresor';

  @override
  String get settingsImportProgress => 'Wird importiert …';

  @override
  String settingsImportProgressCount(int current, int total) {
    return '$current / $total Einträge';
  }

  @override
  String get settingsImportAnalyzing => 'Datei wird analysiert …';

  @override
  String settingsImportBitwardenFailed(String error) {
    return 'Import fehlgeschlagen: $error';
  }

  @override
  String settingsImportSuccess(
      int added, String replaced, String skipped, String errors) {
    return 'Backup wiederhergestellt: $added hinzugefügt$replaced$skipped$errors';
  }

  @override
  String settingsImportSuccessReplaced(int n) {
    return ', $n überschrieben';
  }

  @override
  String settingsImportSuccessSkipped(int n) {
    return ', $n übersprungen';
  }

  @override
  String settingsImportSuccessErrors(int n) {
    return ', $n fehlgeschlagen';
  }

  @override
  String settingsImportBitwardenSuccess(
      int imported, String skipped, String errors) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported Einträge importiert$skipped$errors',
      one: '1 Eintrag importiert$skipped$errors',
    );
    return '$_temp0';
  }

  @override
  String settingsImportLostPasskeys(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Die Passkeys von $n Einträgen wurden nicht importiert. Behalte deinen alten Tresor, sonst kannst du dich bei diesen Accounts möglicherweise nicht mehr anmelden.',
      one:
          'Der Passkey von 1 Eintrag wurde nicht importiert. Behalte deinen alten Tresor, sonst kannst du dich bei diesem Account möglicherweise nicht mehr anmelden.',
    );
    return '$_temp0';
  }

  @override
  String settingsImportLostAttachments(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n Einträge haben Anhänge, deren Dateien nicht importiert wurden. Behalte die Originaldateien.',
      one:
          '1 Eintrag hat Anhänge, deren Dateien nicht importiert wurden. Behalte die Originaldateien.',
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
      other: 'vor $count Min.',
      one: 'vor 1 Min.',
    );
    return '$_temp0';
  }

  @override
  String vaultDetailTimeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Std.',
      one: 'vor 1 Std.',
    );
    return '$_temp0';
  }

  @override
  String routerLoadFailed(String error) {
    return 'Laden fehlgeschlagen: $error';
  }

  @override
  String get routerItemNotFound =>
      'Eintrag existiert nicht oder wurde gelöscht';

  @override
  String routerPageNotFound(String error) {
    return 'Seite nicht gefunden: $error';
  }

  @override
  String get brandCatPopular => 'Beliebt';

  @override
  String get brandCatCnSocial => 'Soziale Netzwerke & Messenger (CN)';

  @override
  String get brandCatCnShopping => 'Shopping & Alltag (CN)';

  @override
  String get brandCatCnFinance => 'Finanzen (CN)';

  @override
  String get brandCatGlobalTech => 'Tech international';

  @override
  String get brandCatGlobalSocial => 'Messenger international';

  @override
  String get brandCatGlobalFinance => 'Finanzen international';

  @override
  String get brandCatGlobalShopping => 'Shopping international';

  @override
  String get brandCatGlobalMedia => 'Streaming & News';

  @override
  String get brandCatTravel => 'Reisen';

  @override
  String get brandCatFood => 'Essen & Lieferdienste';

  @override
  String get brandCatCloud => 'Cloud';

  @override
  String get brandCatEmail => 'E-Mail';

  @override
  String get brandCatGaming => 'Gaming';

  @override
  String get brandCatSecurity => 'Sicherheit & Tools';

  @override
  String get vaultErrorSetupFailed =>
      'Tresor konnte nicht eingerichtet werden. Bitte versuche es erneut';

  @override
  String get vaultErrorUnlockUnknown =>
      'Tresorfehler. Bitte versuche es später erneut';

  @override
  String get vaultErrorBiometricFailed =>
      'Biometrisches Entsperren fehlgeschlagen. Bitte verwende dein Master-Passwort';

  @override
  String get vaultEditDraftRestored =>
      'Deine Änderungen, die vor dem Sperren des Tresors nicht gespeichert waren, wurden wiederhergestellt';

  @override
  String get vaultErrorBiometricNeedsPassword =>
      'Nach diesem Update musst du einmal mit deinem Master-Passwort entsperren. Danach funktioniert das biometrische Entsperren wieder.';

  @override
  String get vaultErrorOldPasswordWrong => 'Aktuelles Passwort ist falsch';

  @override
  String get vaultErrorSaveNewMasterFailed =>
      'Neues Master-Passwort konnte nicht gespeichert werden';

  @override
  String get vaultErrorChangeMasterRollbackFailed =>
      'Master-Passwort konnte nicht geändert werden und das Zurücksetzen ist unvollständig. Prüfe sofort deine Daten';

  @override
  String get vaultErrorChangeMasterRolledBack =>
      'Master-Passwort konnte nicht geändert werden. Die Daten wurden auf den vorherigen Stand zurückgesetzt';

  @override
  String get vaultErrorBackupCorrupted =>
      'Die Backup-Datei ist beschädigt oder kein unterstütztes Backup';

  @override
  String get authLockBiometricReason =>
      'Bestätige deine Identität, um den Tresor zu entsperren';

  @override
  String get settingsExportShareSubject => 'Keystow-Backup';

  @override
  String get vaultDetailOpenUrlFailed =>
      'Dieser Link konnte nicht geöffnet werden';

  @override
  String get vaultEditLabelUrl => 'URL';

  @override
  String get vaultEditLabelTotp => 'TOTP';

  @override
  String get vaultEditLabelCvv => 'CVV';

  @override
  String get vaultTotpUnsupportedCode =>
      'Dieser QR-Code wird nicht unterstützt. Scanne einen TOTP-Code für die Zwei-Faktor-Authentifizierung.';

  @override
  String get catNameRequired => 'Gib einen Kategorienamen ein';

  @override
  String get catNameDuplicate =>
      'Eine Kategorie mit diesem Namen gibt es bereits';

  @override
  String catDeleteFailed(String error) {
    return 'Löschen fehlgeschlagen: $error';
  }

  @override
  String settingsBannerLastBackupFailed(String targets) {
    return '⚠ Das letzte Backup ist fehlgeschlagen ($targets), daher sind neuere Änderungen möglicherweise nicht gesichert. Prüfe die Berechtigung des Backup-Ordners oder die Cloud-Verbindung und tippe dann zum Wiederholen auf „Jetzt sichern“.';
  }

  @override
  String get settingsExportCsvNotIncluded =>
      'Karten, Identitäten und Einträge im Papierkorb sind nicht enthalten, da das Bitwarden-CSV-Format sie nicht unterstützt.';

  @override
  String get settingsBackupDirInsideApp =>
      'Der eigene Ordner der App kann nicht verwendet werden: Backups dort werden beim Deinstallieren der App gelöscht. Wähle iCloud Drive oder einen anderen Ordner unter „Auf meinem iPhone“.';

  @override
  String settingsImportInterrupted(int imported, int total) {
    return 'Der Import wurde durch die automatische Sperre unterbrochen: $imported von $total Zeilen importiert. Importiere dieselbe Datei erneut, um den Vorgang abzuschließen; bereits importierte Einträge werden übersprungen.';
  }

  @override
  String get settingsImportBackupInterrupted =>
      'Die Wiederherstellung wurde durch die automatische Sperre unterbrochen und nicht abgeschlossen. Bitte importiere erneut.';

  @override
  String get vaultEditAddCustomField => 'Eigenes Feld hinzufügen';

  @override
  String get vaultEditCustomFieldNameHint => 'Feldname';

  @override
  String get vaultEditCustomFieldValueHint => 'Wert';

  @override
  String get vaultEditCustomFieldHide => 'In den Details ausblenden';

  @override
  String get vaultEditExpMonthInvalid =>
      'Der Ablaufmonat muss zwischen 1 und 12 liegen';

  @override
  String get vaultEditExpYearInvalid =>
      'Das Ablaufjahr muss 2 oder 4 Ziffern haben';

  @override
  String get vaultEditKeyboardNext => 'Weiter';

  @override
  String get vaultEditKeyboardDone => 'Fertig';

  @override
  String get settingsRebindBiometricsDone =>
      'Biometrisches Entsperren wurde neu eingerichtet';

  @override
  String get bioPromptTitle => 'Identität bestätigen';

  @override
  String get bioPromptHint => 'Biometrische Daten bestätigen';

  @override
  String get bioNotRecognized => 'Nicht erkannt. Versuche es erneut.';

  @override
  String get bioSuccess => 'Bestätigt';

  @override
  String get bioRequiredTitle => 'Biometrie erforderlich';

  @override
  String get bioScreenLockRequiredTitle => 'Displaysperre erforderlich';

  @override
  String get bioScreenLockSetupDescription =>
      'Richte zuerst in den Systemeinstellungen eine Displaysperre ein.';

  @override
  String get bioGoToSettings => 'Zu den Einstellungen';

  @override
  String get bioGoToSettingsDescription =>
      'Auf diesem Gerät sind keine biometrischen Daten registriert. Füge sie in den Systemeinstellungen hinzu.';

  @override
  String get bioLockedOut =>
      'Die Biometrie wurde nach zu vielen Fehlversuchen gesperrt. Sperre dein Gerät und entsperre es mit dem Code, um sie wieder zu verwenden.';

  @override
  String get commonErrorGeneric =>
      'Etwas ist schiefgelaufen. Bitte versuche es erneut.';

  @override
  String get vaultErrorBackupWrongPassword => 'Falsches Backup-Passwort';

  @override
  String get vaultErrorBackupNewerVersion =>
      'Dieses Backup wurde mit einer neueren Version der App erstellt. Aktualisiere zuerst die App.';

  @override
  String get lockForgotPasswordLink => 'Master-Passwort vergessen?';

  @override
  String get lockForgotTitle => 'Master-Passwort vergessen';

  @override
  String get lockForgotNoRecoveryTitle =>
      'Dein Master-Passwort kann nicht wiederhergestellt werden';

  @override
  String get lockForgotNoRecoveryBody =>
      'Nur du kennst dein Master-Passwort. Die App speichert es nicht und lädt es nicht hoch, und der Entwickler kann es weder sehen noch zurücksetzen. Ohne dieses Passwort lässt sich der Tresor auf diesem Gerät nicht öffnen.';

  @override
  String lockForgotBiometricBody(String item) {
    return 'Wenn du Keystow noch mit Gesicht oder Fingerabdruck entsperren kannst, entsperre es zuerst und wähle dann in den Einstellungen „$item“. Diese Datei kannst du in einen neuen Tresor importieren. Verwende kein verschlüsseltes Backup, denn dafür brauchst du das vergessene Master-Passwort.';
  }

  @override
  String get lockForgotRestoreTitle =>
      'Du kannst die Daten löschen und ein Backup wiederherstellen';

  @override
  String get lockForgotRestoreBody =>
      'Wenn du ein Backup erstellt hast, lösche die Daten auf diesem Gerät (App deinstallieren und neu installieren; unter Android kannst du auch die App-Daten in den Systemeinstellungen löschen), erstelle einen neuen Tresor und stelle dann das Backup wieder her. Alles auf diesem Gerät, was nicht gesichert wurde, geht verloren.';

  @override
  String get lockForgotRestoreIosBody =>
      'Wenn dein Backup im Keystow-Ordner in der App „Dateien“ liegt, verschiebe es zuerst an einen anderen Ort. Beim Deinstallieren der App wird dieser Ordner mitgelöscht.';

  @override
  String get lockForgotDesktopTitle =>
      'Du kannst einen neuen Tresor erstellen und ein Backup wiederherstellen';

  @override
  String get lockForgotDesktopBody =>
      'Auf diesem Computer bleiben deine Daten erhalten, wenn du die App deinstallierst. Wenn du ein Backup erstellt hast, beende Keystow vollständig, benenne den Ordner unten um und behalte ihn. Lösche ihn nicht. Öffne Keystow wieder, erstelle einen neuen Tresor und stelle dann das Backup wieder her. Alles, was nicht gesichert wurde, bleibt im umbenannten Ordner, falls dir das Master-Passwort wieder einfällt.';

  @override
  String get lockForgotDesktopFolder => 'Datenordner';

  @override
  String get lockForgotBackupTitle =>
      'Zum Wiederherstellen eines Backups brauchst du das Master-Passwort, mit dem es erstellt wurde';

  @override
  String get lockForgotBackupBody =>
      'Ein Backup ist mit dem Master-Passwort verschlüsselt, das beim Erstellen verwendet wurde, und du brauchst dieses Passwort, um es wiederherzustellen. Wurde das Backup mit dem vergessenen Passwort erstellt, kann es ebenfalls nicht wiederhergestellt werden.';

  @override
  String get lockForgotBack => 'Zurück zum Entsperren';

  @override
  String get lockShowPassword => 'Passwort einblenden';

  @override
  String get lockHidePassword => 'Passwort ausblenden';

  @override
  String get setupNoRecoveryTitle => 'Merk dir dein Master-Passwort';

  @override
  String get setupNoRecoveryBody =>
      'Dein Master-Passwort kann weder wiederhergestellt noch zurückgesetzt werden. Wenn du es vergisst, lassen sich weder dein Tresor noch die damit verschlüsselten Backups öffnen. Schreib es auf und bewahre es an einem sicheren Ort auf.';

  @override
  String get setupWeakTitle => 'Dieses Master-Passwort ist schwach';

  @override
  String get setupWeakBody =>
      'Dieses Master-Passwort ist leicht zu erraten: Wer an dein Gerät oder eine Backup-Datei gelangt, kann offline beliebig oft Passwörter ausprobieren. Verwende 12 oder mehr Zeichen aus Groß- und Kleinbuchstaben, Ziffern und Sonderzeichen oder ein paar zufällige Wörter.';

  @override
  String get setupWeakUseAnyway => 'Trotzdem verwenden';

  @override
  String get setupWeakChange => 'Ändern';

  @override
  String get setupHaveBackup => 'Backup vorhanden? Wiederherstellen';

  @override
  String get appErrorTitle => 'Hier ist etwas schiefgelaufen';

  @override
  String get appErrorBody =>
      'Dieser Teil des Bildschirms konnte nicht angezeigt werden. Geh zurück und versuche es erneut; tritt das Problem weiter auf, starte die App neu.';

  @override
  String get settingsLastBackupLocal => 'Letztes lokales Backup';

  @override
  String get settingsLastBackupICloud => 'Letztes iCloud-Backup';

  @override
  String get settingsLastBackupGDrive => 'Letztes Google Drive-Backup';

  @override
  String get settingsLastBackupNever => 'Nie';

  @override
  String get settingsBackupLocalFailed =>
      'Lokales Backup fehlgeschlagen. Prüfe die Berechtigungen des Backup-Ordners.';

  @override
  String get settingsBackupICloudFailed =>
      'iCloud-Backup fehlgeschlagen. Prüfe deine iCloud-Anmeldung und deinen Speicherplatz.';

  @override
  String get settingsBackupGDriveFailed =>
      'Google Drive-Backup fehlgeschlagen. Den Grund findest du in der Zeile „Google Drive“ in den Einstellungen.';

  @override
  String get settingsBackupTargetLocal => 'lokal';

  @override
  String get settingsBackupTargetSeparator => ', ';

  @override
  String get settingsBackupUpToDate =>
      'Seit dem letzten Backup hat sich nichts geändert. Es ist auf dem neuesten Stand.';

  @override
  String get settingsBackupInProgress => 'Backup läuft …';

  @override
  String get settingsGDriveSessionExpired =>
      'Abgemeldet. Tippe, um dich erneut anzumelden';

  @override
  String get settingsGDriveChecking => 'Wird geprüft …';

  @override
  String settingsBackupAfterSetup(String setting, String result) {
    return '$setting. $result';
  }

  @override
  String restoreBackupInfo(String time, int count) {
    return 'Backup: $time\nEinträge: $count';
  }

  @override
  String restoreBackupInfoTrash(int n) {
    return ' ($n im Papierkorb)';
  }

  @override
  String get restoreBackupTimeUnknown => 'unbekannter Zeitpunkt';

  @override
  String get restoreWrongPasswordRetry =>
      'Falsches Passwort. Gib das Master-Passwort ein, das beim Erstellen dieses Backups verwendet wurde.';

  @override
  String restoreFailedTitlesTitle(int n) {
    return 'Nicht wiederhergestellte Einträge: $n';
  }

  @override
  String restoreFailedTitlesMore(int n) {
    return '… und $n weitere';
  }

  @override
  String get restoreTitle => 'Aus Backup wiederherstellen';

  @override
  String get restoreIntro =>
      'Wähle ein Backup zum Wiederherstellen. Du brauchst das Master-Passwort, das beim Erstellen des Backups verwendet wurde.';

  @override
  String get restoreNoVaultTitle => 'Erstelle zuerst einen Tresor';

  @override
  String get restoreNoVaultAction => 'Master-Passwort festlegen';

  @override
  String get restoreSectionLocal => 'Backup-Ordner';

  @override
  String get restoreSectionICloud => 'iCloud Drive';

  @override
  String get restoreEmpty => 'Keine Backups gefunden';

  @override
  String get restoreEmptyReinstallHint =>
      'Wenn du die App neu installiert hast, sind deine früheren Backups noch auf diesem Handy – Android lässt die App sie nur nicht auflisten. Tippe unten auf „Andere Backup-Datei wählen …“ und wähle die neueste Datei in Downloads › PasswordVault Backups.';

  @override
  String get restoreLoadFailed => 'Backups konnten nicht geladen werden';

  @override
  String get restoreSignInRequired =>
      'Melde dich erneut bei Google Drive an, um Backups zu sehen';

  @override
  String get restoreGoogleSignIn =>
      'Bei Google anmelden, um Backups in Drive zu sehen';

  @override
  String get restoreTapToSignIn => 'Zum Anmelden tippen';

  @override
  String get restoreTapToRetry => 'Für neuen Versuch tippen';

  @override
  String get restoreICloudEmptyHint =>
      'Auf einem neuen oder zurückgesetzten Handy kann es eine Weile dauern, bis iCloud sie anzeigt. Tippe, um erneut zu prüfen';

  @override
  String get restoreICloudSignIn => 'Zuerst bei iCloud anmelden';

  @override
  String get restoreICloudSignInHint =>
      'Melde dich in den iOS-Einstellungen bei iCloud an, aktiviere iCloud Drive und komm dann zurück';

  @override
  String get restoreSwitchAccountTitle => 'Künftig in diesem Account sichern?';

  @override
  String restoreSwitchAccountContent(String email) {
    return '$email ist nicht der Account deiner automatischen Backups. Wenn du „Nur wiederherstellen“ wählst, wird er beim Verlassen dieser Seite abgemeldet. Die automatischen Backups bleiben beim bisherigen Account und laufen erst weiter, wenn du dich dort in den Einstellungen wieder anmeldest.';
  }

  @override
  String get restoreSwitchAccountKeep => 'Nur wiederherstellen';

  @override
  String get restoreSwitchAccountUse => 'In diesem Account sichern';

  @override
  String get restoreThisVault => 'Dieser Tresor';

  @override
  String get restoreOtherVault => 'Anderer Tresor';

  @override
  String get restorePickFile => 'Andere Backup-Datei wählen …';

  @override
  String get restoreReadFailed => 'Dieses Backup konnte nicht gelesen werden';

  @override
  String get settingsRestoreFromBackup => 'Aus Backup wiederherstellen';

  @override
  String get settingsTimeoutImmediate => 'Sofort';

  @override
  String get settingsBiometricUnlock => 'Biometrisches Entsperren';

  @override
  String get settingsBiometricEnabled => 'Biometrisches Entsperren aktiviert';

  @override
  String get settingsBiometricDisabled =>
      'Biometrisches Entsperren deaktiviert';

  @override
  String get settingsBiometricWeakFace =>
      'Die Gesichtserkennung dieses Smartphones hat eine niedrige Sicherheitsstufe und kann nicht zum Entsperren oder automatischen Ausfüllen verwendet werden. Füge in den Systemeinstellungen einen Fingerabdruck hinzu.';

  @override
  String get settingsAllowScreenshots => 'Bildschirmfotos erlauben';

  @override
  String get settingsAllowScreenshotsDetail =>
      'Wenn deaktiviert, kann die App nicht in Bildschirmfotos oder Bildschirmaufnahmen erfasst werden';

  @override
  String get settingsAutofill => 'Automatisch ausfüllen';

  @override
  String get settingsAutofillOn => 'Ein';

  @override
  String get settingsAutofillOff => 'Aus';

  @override
  String get settingsAutofillCopyCode => 'Bestätigungscode kopieren';

  @override
  String get settingsAutofillCopyCodeDetail =>
      'Kopiert den aktuellen Code des Logins, wenn beim automatischen Ausfüllen sein Passwort eingesetzt wird';

  @override
  String get settingsAutofillDialogTitle => 'Passwörter automatisch ausfüllen';

  @override
  String get settingsAutofillStatusOn => 'Diese App ist dein Autofill-Dienst.';

  @override
  String get settingsAutofillStatusOff =>
      'Diese App ist noch nicht dein Autofill-Dienst. Wähle sie in den Systemeinstellungen aus.';

  @override
  String get settingsAutofillRequirements =>
      'Damit es funktioniert:\n1. Aktiviere hier in den Einstellungen das biometrische Entsperren – damit bestätigst du, bevor etwas ausgefüllt wird.\n2. Für eine App (keine Website) füge dem Eintrag ihre Adresse als androidapp://Paketname hinzu, zum Beispiel androidapp://com.example.app.\n3. Öffne in Chrome Einstellungen › Autofill-Dienste und wähle „Autofill über einen anderen Dienst“.\n\nWenn eine Seite ihr Feld für den Bestätigungscode kennzeichnet, kann Keystow auch den Code ausfüllen.';

  @override
  String get settingsAutofillStatusOnIos =>
      'Keystow ist unter „Automatisch ausfüllen & Passwörter“ aktiviert.';

  @override
  String get settingsAutofillStatusOffIos =>
      'Noch nicht aktiviert. Öffne Einstellungen › Allgemein › Automatisch ausfüllen & Passwörter und aktiviere Keystow.';

  @override
  String get settingsAutofillRequirementsIos =>
      'So verwendest du es: Tippe in einem Anmeldeformular in Safari oder einer anderen App auf den Vorschlag über der Tastatur oder tippe auf „Passwörter“ und wähle Keystow. Entsperre dann mit Face ID oder deinem Master-Passwort.\nFüge einem Login die Website-Adresse hinzu, damit es für diese Website als Vorschlag erscheint.\nAb iOS 18 kann Keystow auch Bestätigungscodes für Logins ausfüllen, die einen haben.';

  @override
  String get settingsAutofillOpenSettings => 'Systemeinstellungen öffnen';

  @override
  String get settingsExportBackupNote =>
      'Dieses Backup ist mit deinem aktuellen Master-Passwort geschützt. Du brauchst dieses Passwort, um es wiederherzustellen – auch wenn du dein Master-Passwort später änderst.';

  @override
  String get settingsExportBackupContinue => 'Exportieren';

  @override
  String get settingsBackupInAppFolderTitle =>
      'Dein Backup liegt im Keystow-Ordner';

  @override
  String get settingsBackupInAppFolderContent =>
      'Beim Deinstallieren der App wird dieser Ordner mitgelöscht. Verschiebe das Backup in der App „Dateien“ an einen anderen Ort.';

  @override
  String get settingsBackupInAppFolderOk => 'OK';

  @override
  String get settingsChangePwdSuccessOldBackups =>
      'Master-Passwort geändert. Für bisher erstellte Backups brauchst du zum Wiederherstellen weiterhin das alte Passwort.';

  @override
  String get settingsImportCsv => 'Aus anderem Passwort-Manager importieren';

  @override
  String get settingsImportCsvSources =>
      'Exporte aus Bitwarden, 1Password, KeePass, LastPass, Enpass, Chrome, Safari und weiteren';

  @override
  String get settingsImportCsvUnrecognized =>
      'Diese Datei wird nicht erkannt. Unterstützt: Bitwarden (CSV oder JSON, auch passwortgeschütztes JSON); 1Password (.1pux oder CSV); KeePass / KeePassXC (.kdbx, XML oder CSV); Enpass (JSON); Dashlane (die exportierte ZIP-Datei oder ihre CSV-Dateien) sowie CSV-Exporte aus LastPass, Proton Pass, NordPass, RoboForm, Chrome, Edge, Firefox und Safari.';

  @override
  String get settingsImportEncryptedFile =>
      'Dieser Bitwarden-Export ist mit deinem Kontoschlüssel verschlüsselt und kann nur von diesem Bitwarden-Konto geöffnet werden. Exportiere in Bitwarden erneut als .json oder als verschlüsseltes .json mit Dateipasswort.';

  @override
  String get settingsImportFilePasswordBitwarden =>
      'Passwort der Exportdatei eingeben';

  @override
  String get settingsImportFilePasswordKeePass =>
      'KeePass-Master-Passwort eingeben';

  @override
  String get settingsImportFilePasswordLabel => 'Dateipasswort';

  @override
  String get settingsImportFileWrongPassword =>
      'Falsches Passwort. Bitte versuche es erneut.';

  @override
  String get settingsImportKeePassWrongPassword =>
      'Falsches Master-Passwort oder falsche Schlüsseldatei. Bitte versuche es erneut.';

  @override
  String get settingsImportKeyFile => 'Schlüsseldatei';

  @override
  String get settingsImportKeyFileNone => 'Keine (optional)';

  @override
  String get settingsImportKeyFileChoose => 'Auswählen';

  @override
  String get settingsImportKeyFileRemove => 'Keine Schlüsseldatei verwenden';

  @override
  String settingsImportUnsupportedFile(String detail) {
    return 'Diese Datei verwendet eine Version oder Verschlüsselung, die noch nicht unterstützt wird ($detail). Exportiere sie in der ursprünglichen App als XML oder CSV und importiere diese Datei.';
  }

  @override
  String get settingsBackupDirNotWritable =>
      'In diesen Ordner kann nicht geschrieben werden. Wähle einen anderen.';

  @override
  String get settingsIosStopLocalBackup =>
      'Nicht mehr in diesem Ordner sichern';

  @override
  String get settingsIosStopLocalBackupTitle => 'Lokales Backup beenden?';

  @override
  String get settingsIosStopLocalBackupContent =>
      'Automatische Backups werden nicht mehr in diesen Ordner geschrieben. Dort bereits vorhandene Backup-Dateien bleiben erhalten.';

  @override
  String get settingsIosStopLocalBackupNoCloud =>
      'Das Cloud-Backup ist deaktiviert, daher werden keine automatischen Backups mehr erstellt, bis du sie erneut einrichtest.';

  @override
  String get settingsIosStopLocalBackupConfirm => 'Beenden';

  @override
  String get settingsIosLocalBackupStopped =>
      'In diesem Ordner wird nicht mehr gesichert. Das Cloud-Backup läuft weiter';

  @override
  String get settingsLicenses => 'Open-Source-Lizenzen';

  @override
  String get settingsFeedback => 'Feedback';

  @override
  String get settingsPrivacyPolicy => 'Datenschutzerklärung';

  @override
  String get settingsComingSoon => 'Demnächst verfügbar';

  @override
  String get settingsOpenLinkFailed => 'Der Link konnte nicht geöffnet werden';

  @override
  String get vaultDetailSectionPasswordHistory => 'Passwortverlauf';

  @override
  String vaultDetailPasswordHistoryShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frühere Passwörter anzeigen',
      one: '1 früheres Passwort anzeigen',
    );
    return '$_temp0';
  }

  @override
  String get vaultDetailPasswordHistoryHide => 'Frühere Passwörter ausblenden';

  @override
  String vaultDetailPasswordHistoryEntry(String date) {
    return 'Ersetzt: $date';
  }

  @override
  String get vaultListQuickCopyCopyTotpCode => 'Bestätigungscode kopieren';

  @override
  String get vaultListQuickCopyLabelTotpCode => 'Bestätigungscode';

  @override
  String get vaultListEmptyRestoreHint => 'Backup vorhanden? Wiederherstellen';

  @override
  String vaultHealthReusedGroup(int count) {
    return '$count Einträge verwenden dieses Passwort';
  }

  @override
  String get vaultTotpPermissionDeniedTitle => 'Kamerazugriff ist deaktiviert';

  @override
  String get vaultTotpPermissionDeniedBody =>
      'Zum Scannen wird die Kamera benötigt. Erlaube dieser App in den Systemeinstellungen den Kamerazugriff oder gib den Schlüssel manuell ein.';

  @override
  String get vaultTotpCameraErrorTitle => 'Kamera nicht verfügbar';

  @override
  String get vaultTotpCameraErrorBody =>
      'Die Kamera konnte nicht gestartet werden. Du kannst den Schlüssel manuell eingeben.';

  @override
  String get vaultTotpOpenSettings => 'Einstellungen öffnen';

  @override
  String get vaultTotpOpenSettingsFailed =>
      'Die Systemeinstellungen konnten nicht geöffnet werden. Aktiviere dort den Kamerazugriff für diese App.';

  @override
  String get vaultA11yShow => 'Einblenden';

  @override
  String get vaultA11yHide => 'Ausblenden';

  @override
  String get vaultA11yOpenUrl => 'Website öffnen';

  @override
  String get vaultA11yFavorite => 'Zu Favoriten hinzufügen';

  @override
  String get vaultA11yUnfavorite => 'Aus Favoriten entfernen';

  @override
  String get vaultA11ySearch => 'Suchen';

  @override
  String get vaultA11yLock => 'Tresor sperren';

  @override
  String get vaultA11yBack => 'Zurück';

  @override
  String get vaultA11yGeneratePassword => 'Passwort generieren';

  @override
  String get vaultA11yNewItem => 'Neuer Eintrag';

  @override
  String get vaultA11yScanQr => 'QR-Code scannen';

  @override
  String get vaultA11yRemove => 'Entfernen';

  @override
  String get catA11yReorder => 'Zum Neuordnen ziehen';

  @override
  String vaultListBackupFailingBanner(int count) {
    return 'Das Backup ist $count-mal hintereinander fehlgeschlagen. Tippe zum Prüfen.';
  }

  @override
  String vaultListSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge durchsuchen',
      one: '1 Eintrag durchsuchen',
      zero: 'Suchen',
    );
    return '$_temp0';
  }

  @override
  String get vaultListFilterFavorites => 'Favoriten';

  @override
  String vaultListHealthWeak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count schwache Passwörter',
      one: '1 schwaches Passwort',
    );
    return '$_temp0';
  }

  @override
  String vaultListHealthReused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gruppen mehrfach verwendeter Passwörter',
      one: '1 Gruppe mehrfach verwendeter Passwörter',
    );
    return '$_temp0';
  }

  @override
  String get vaultListRecentlyUsed => 'Zuletzt verwendet';

  @override
  String vaultA11yCopyPasswordOf(String title) {
    return 'Passwort für $title kopieren';
  }

  @override
  String get vaultA11ySort => 'Sortieren';

  @override
  String get vaultA11yRefresh => 'Aktualisieren';

  @override
  String get vaultDetailTotpCode => 'Bestätigungscode';

  @override
  String get settingsSectionVault => 'Tresor';

  @override
  String get settingsSectionBackupSync => 'Backup & Synchronisierung';

  @override
  String get settingsBackupLocalGroup => 'Auf diesem Gerät';

  @override
  String get settingsBackupCloudGroup => 'Cloud';

  @override
  String get settingsDataTransfer => 'Import & Export';

  @override
  String get genA11yHistory => 'Generierungsverlauf';

  @override
  String get settingsAppearance => 'Erscheinungsbild';

  @override
  String get appearanceTitle => 'Erscheinungsbild';

  @override
  String get themeModeSystem => 'Wie System';

  @override
  String get themeModeLight => 'Hell';

  @override
  String get themeModeDark => 'Dunkel';

  @override
  String syncJoin(String a, String b) {
    return '$a, $b';
  }

  @override
  String get syncNameSeparator => ', ';

  @override
  String syncTimeToday(String time) {
    return 'heute $time';
  }

  @override
  String syncTimeYesterday(String time) {
    return 'gestern $time';
  }

  @override
  String get syncedJustNow => 'gerade synchronisiert';

  @override
  String get syncLinkOffline => 'Nicht in diesem Netzwerk';

  @override
  String get syncLinkConnecting => 'Wird verbunden';

  @override
  String get syncLinkConnected => 'Verbunden';

  @override
  String get syncLinkPeerLocked => 'Gesperrt';

  @override
  String get syncLinkPeerTooOld => 'Keystow-Update dort nötig';

  @override
  String get syncLinkSelfTooOld => 'Keystow auf diesem Gerät aktualisieren';

  @override
  String get syncLinkSyncing => 'Wird synchronisiert';

  @override
  String syncHintPeerLocked(String name) {
    return '$name ist gesperrt. Die Synchronisierung läuft nach dem Entsperren weiter.';
  }

  @override
  String syncHintPeerTooOld(String name) {
    return '$name: Aktualisiere Keystow dort auf die neueste Version.';
  }

  @override
  String get syncHintSelfTooOld =>
      'Aktualisiere Keystow auf diesem Gerät auf die neueste Version.';

  @override
  String syncHintOffline(String name) {
    return '$name wurde nicht gefunden. Beide Geräte müssen im selben WLAN sein.';
  }

  @override
  String get syncUnnamedDevice => 'Anderes Gerät';

  @override
  String get syncErrBadCodeTitle => 'Das ist kein Kopplungscode';

  @override
  String get syncErrBadCodeBody =>
      'Scanne den QR-Code, den Keystow auf dem anderen Gerät anzeigt.';

  @override
  String get syncErrExpiredTitle => 'QR-Code ist abgelaufen';

  @override
  String get syncErrExpiredBody =>
      'QR-Codes gelten 2 Minuten und nur einmal. Erzeuge auf dem anderen Gerät einen neuen und scanne ihn.';

  @override
  String syncErrUnreachableTitle(String name) {
    return '$name ist nicht erreichbar';
  }

  @override
  String get syncErrUnreachableBody =>
      'Beide Geräte müssen im selben WLAN sein. Gastnetzwerke trennen Geräte oft voneinander. Versuche es dann mit einem anderen Netzwerk.';

  @override
  String get syncErrRejectedTitle => 'Kopplung abgebrochen';

  @override
  String syncErrRejectedBody(String name) {
    return '$name hat nicht bestätigt oder die Identitätsprüfung ist fehlgeschlagen. Es wurden keine Daten übertragen.';
  }

  @override
  String get syncErrNotMergedTitle => 'Nicht zusammengeführt';

  @override
  String syncErrNotMergedBody(String name) {
    return '$name hat abgebrochen oder die Verbindung wurde getrennt. Für die Vorschau übertragene Daten wurden nicht gespeichert und keiner der beiden Tresore wurde verändert.';
  }

  @override
  String get syncErrPeerTooOldTitle =>
      'Keystow ist auf dem anderen Gerät veraltet';

  @override
  String get syncErrSelfTooOldTitle => 'Keystow ist auf diesem Gerät veraltet';

  @override
  String get syncErrNoPermissionTitle => 'Kein Zugriff auf „Lokales Netzwerk“';

  @override
  String get syncErrNoPermissionBody =>
      'Keystow braucht diesen Zugriff, um deine anderen Geräte im selben WLAN zu finden. Aktiviere ihn in den Systemeinstellungen.';

  @override
  String get syncErrFailedTitle => 'Kopplung nicht abgeschlossen';

  @override
  String get syncErrFailedBody =>
      'Etwas ist schiefgelaufen. Dein Tresor wurde nicht verändert. Bitte versuche es erneut.';

  @override
  String get syncSendTooLong => 'Text zu lang, höchstens 100 KB';

  @override
  String get syncSendEmpty => 'Kein Text in der Zwischenablage';

  @override
  String get syncSendOffline => 'Nicht gesendet, das andere Gerät ist offline';

  @override
  String get syncTitle => 'Geräte & Synchronisierung';

  @override
  String get syncNow => 'Jetzt synchronisieren';

  @override
  String get syncNowFailed =>
      'Synchronisierung fehlgeschlagen. Versuche es erneut';

  @override
  String get syncNowDone => 'Synchronisiert';

  @override
  String get syncOtherDevices => 'Andere Geräte';

  @override
  String get syncPairedDevices => 'Gekoppelte Geräte';

  @override
  String get syncClipboard => 'Zwischenablage';

  @override
  String syncClipboardOnWith(String names) {
    return 'Ein, mit $names';
  }

  @override
  String get syncClipboardOnNone => 'Ein, kein Gerät ausgewählt';

  @override
  String get syncClipboardOff => 'Aus';

  @override
  String get syncHowTitle => 'So funktioniert’s';

  @override
  String get syncHowBody =>
      'Verbinde beide Geräte mit demselben WLAN und öffne und entsperre Keystow auf beiden. Sie synchronisieren sich dann automatisch. Die Daten werden verschlüsselt und direkt übertragen, nie über einen Server.';

  @override
  String get syncScanToPair => 'Zum Koppeln scannen';

  @override
  String get syncShowMyCode => 'QR-Code dieses Handys anzeigen';

  @override
  String syncConflictsBanner(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Einträge wurden auf beiden Geräten geändert',
      one: '1 Eintrag wurde auf beiden Geräten geändert',
    );
    return '$_temp0';
  }

  @override
  String get syncEmptyTitle => 'Mit dem Computer synchronisieren';

  @override
  String get syncEmptyBody =>
      'Tresor und Zwischenablage werden direkt im selben WLAN synchronisiert. Die Daten werden verschlüsselt und direkt übertragen, nie über einen Server.';

  @override
  String get syncEmptyStep1 => 'Keystow auf dem Computer installieren';

  @override
  String get syncEmptyStep1Body =>
      'Computer und Handy müssen im selben WLAN sein';

  @override
  String get syncEmptyStep2Body => 'Der Computer zeigt einen QR-Code an';

  @override
  String get syncEmptyStep3 => 'Mit diesem Handy scannen';

  @override
  String get syncEmptyStep3Body =>
      'So kannst du auch ein anderes Handy koppeln';

  @override
  String get syncUndoTitle => 'Erste Zusammenführung widerrufen';

  @override
  String get syncUndoConfirm => 'Zusammenführung widerrufen';

  @override
  String get syncUndoDone =>
      'Widerrufen. Dein Tresor ist wieder auf dem Stand vor dem Zusammenführen';

  @override
  String get syncPausedTitle => 'Synchronisierung ist angehalten';

  @override
  String get syncPausedBody =>
      'Du hast deinen Tresor gerade aus einem Backup wiederhergestellt. Wähle, ob deine anderen Geräte ebenfalls aktualisiert werden sollen.';

  @override
  String get syncPausedPush => 'Andere Geräte ebenfalls aktualisieren';

  @override
  String get syncPausedPushConfirm => 'Aktualisieren';

  @override
  String get syncPausedOnlyHere => 'Nur dieses Gerät wiederherstellen';

  @override
  String get syncPausedOnlyHereBody =>
      'Alle Geräte werden entkoppelt, die anderen bleiben unverändert. Um wieder zu synchronisieren, musst du sie neu koppeln.';

  @override
  String get syncPausedOnlyHereConfirm => 'Entkoppeln';

  @override
  String get syncProblemUnavailable =>
      'Synchronisierung ist gerade nicht möglich. Beende Keystow und öffne es erneut. Hilft das nicht, starte das Gerät neu.';

  @override
  String get syncOpenSettings => 'Einstellungen öffnen';

  @override
  String get syncOpenSettingsFailed =>
      'Systemeinstellungen konnten nicht geöffnet werden. Öffne sie selbst und suche dort nach Keystow';

  @override
  String get syncDeviceTitle => 'Gerät';

  @override
  String get syncConnect => 'Verbinden';

  @override
  String get syncRename => 'Name';

  @override
  String get syncRenameTitle => 'Umbenennen';

  @override
  String get syncRenameNote =>
      'Ändert nur den Namen, den du auf diesem Gerät siehst.';

  @override
  String get syncVaultSwitch => 'Tresor synchronisieren';

  @override
  String get syncVaultSwitchBody =>
      'Einträge, Kategorien, Symbole und Papierkorb';

  @override
  String get syncClipboardSwitch => 'Zwischenablage synchronisieren';

  @override
  String get syncClipboardSwitchBody =>
      'Text senden und empfangen, solange Keystow geöffnet ist';

  @override
  String get syncLastSync => 'Letzte Synchronisierung';

  @override
  String get syncLastSyncNever => 'Noch nie synchronisiert';

  @override
  String syncLastSyncCounts(int received, int sent) {
    return 'Änderungen empfangen: $received, gesendet: $sent';
  }

  @override
  String get syncPairedAt => 'Gekoppelt';

  @override
  String syncPairedOn(String date) {
    return 'Gekoppelt am $date';
  }

  @override
  String syncNamePaired(String name, String date) {
    return '$name (gekoppelt am $date)';
  }

  @override
  String get syncPairedAtBody =>
      'Die Verbindung ist verschlüsselt, die Identität des Geräts wird jedes Mal geprüft';

  @override
  String get syncRemoveNote =>
      'Nach dem Entfernen wird nicht mehr synchronisiert. Bereits auf dieses Gerät übertragene Daten werden dort nicht gelöscht.';

  @override
  String get syncRemove => 'Gerät entfernen';

  @override
  String syncRemoveTitle(String name) {
    return '$name entfernen?';
  }

  @override
  String get syncRemoveConfirm => 'Entfernen';

  @override
  String get syncTroubleLink => 'Keine Verbindung?';

  @override
  String syncedAt(String time) {
    return '$time synchronisiert';
  }

  @override
  String syncedAgo(String time) {
    return '$time synchronisiert';
  }

  @override
  String get syncScanTitle => 'QR-Code scannen';

  @override
  String get syncScanHint =>
      'Richte die Kamera auf den QR-Code, den Keystow auf dem anderen Gerät anzeigt';

  @override
  String get syncScanCameraDenied =>
      'Zum Scannen wird die Kamera benötigt. Erlaube Keystow in den Systemeinstellungen den Zugriff auf die Kamera.';

  @override
  String get syncScanCameraError =>
      'Die Kamera konnte nicht gestartet werden. Du kannst stattdessen auf diesem Handy einen QR-Code anzeigen und ihn mit dem anderen Handy scannen.';

  @override
  String get syncTorch => 'Taschenlampe';

  @override
  String get syncPairTitle => 'Koppeln';

  @override
  String get syncPairConnecting => 'Wird verbunden';

  @override
  String syncPairConnectingTo(String name) {
    return 'Verbindung mit $name wird hergestellt';
  }

  @override
  String get syncPairKeepOpen => 'Lass Keystow auf beiden Geräten geöffnet.';

  @override
  String get syncPairTargetComputer => 'Zu koppelnder Computer';

  @override
  String get syncPairTargetPhone => 'Zu koppelndes Handy';

  @override
  String get syncPairAfter => 'Nach dem Koppeln';

  @override
  String get syncPairMergeTitle =>
      'Die Tresore beider Geräte werden zusammengeführt';

  @override
  String get syncPairMergeBody =>
      'Danach werden Änderungen mit allen gekoppelten Geräten synchronisiert';

  @override
  String get syncPairMasterTitle =>
      'Jedes Gerät behält sein eigenes Master-Passwort';

  @override
  String get syncPairMasterBody =>
      'Änderst du es auf einem Gerät, bleibt es auf dem anderen gleich';

  @override
  String get syncPairSecureTitle => 'Immer verschlüsselt übertragen';

  @override
  String get syncPairSecureBody =>
      'Andere im selben WLAN können nichts davon sehen';

  @override
  String get syncPairSameCode => 'Das andere Gerät muss dieselbe Zahl anzeigen';

  @override
  String get syncPairConfirmFace => 'Kopplung mit Face ID bestätigen';

  @override
  String get syncPairConfirmTouch => 'Kopplung mit Touch ID bestätigen';

  @override
  String get syncPairConfirmBiometric => 'Identität bestätigen und koppeln';

  @override
  String get syncPairConfirmPassword => 'Mit Master-Passwort bestätigen';

  @override
  String syncPairReason(String name) {
    return 'Bestätige deine Identität, um deinen Tresor mit $name zu synchronisieren';
  }

  @override
  String get syncPairNotVerified =>
      'Identität nicht bestätigt, es wurde nichts gekoppelt';

  @override
  String get syncPairCodeTitle => 'Sind die Zahlen gleich?';

  @override
  String syncPairCodeBody(String name) {
    return '$name zeigt ebenfalls 6 Ziffern an. Fahre nur fort, wenn sie gleich sind.';
  }

  @override
  String get syncPairCodeSame => 'Gleich, Kopplung bestätigen';

  @override
  String get syncPairCodeDifferent => 'Nicht gleich';

  @override
  String syncPairWaiting(String name) {
    return 'Warten auf $name';
  }

  @override
  String get syncPairWaitingBody =>
      'Bestätige die Kopplung auf dem anderen Gerät.';

  @override
  String get syncMerging => 'Wird zusammengeführt';

  @override
  String syncMergingBody(String name) {
    return 'Dein Tresor wird mit dem von $name zusammengeführt. Das dauert nicht lange. Lass Keystow geöffnet.';
  }

  @override
  String syncDoneTitle(String name) {
    return 'Mit $name gekoppelt';
  }

  @override
  String get syncDoneBody =>
      'Ab jetzt synchronisieren sich beide Geräte automatisch, sobald sie im selben WLAN sind und Keystow auf beiden geöffnet ist. Du kannst diese Zusammenführung 7 Tage lang unter „Geräte & Synchronisierung“ widerrufen.';

  @override
  String get syncPairRescan => 'Erneut scannen';

  @override
  String get syncPairNewCode => 'Neuer QR-Code';

  @override
  String get syncShowCodeTitle => 'Mit dem anderen Handy scannen';

  @override
  String get syncShowCodeBody =>
      'Öffne Keystow auf dem anderen Handy, gehe zu „Geräte & Synchronisierung“ und tippe auf „Zum Koppeln scannen“.';

  @override
  String syncShowCodeLeft(String time) {
    return 'Läuft in $time ab, nur einmal verwendbar';
  }

  @override
  String get syncShowCodeA11y => 'QR-Code zum Koppeln';

  @override
  String get syncMergeTitle => 'Tresore zusammenführen';

  @override
  String syncMergeSummary(int local, String name, int remote, int total) {
    return 'Einträge: $local auf dem Handy, $remote auf $name. Nach dem Zusammenführen sind es auf beiden $total.';
  }

  @override
  String get syncMergeGainPhone => 'Neu auf dem Handy';

  @override
  String get syncMergeGainComputer => 'Neu auf dem Computer';

  @override
  String get syncMergeGainPeer => 'Neu auf dem anderen Gerät';

  @override
  String get syncMergeSame => 'Gleich, nur einmal behalten';

  @override
  String get syncMergeSimilar => 'Mögliche Duplikate';

  @override
  String syncMergeSimilarCount(int n) {
    return '$n, alle bleiben erhalten';
  }

  @override
  String get syncMergeRemoved => 'Auf einem Gerät gelöscht';

  @override
  String get syncMergeRemovedBody =>
      'Gelöschte Einträge kommen auf beiden Geräten in den Papierkorb. Du kannst sie 30 Tage lang wiederherstellen.';

  @override
  String get syncMergeRemovedPhone => 'Auf diesem Handy gelöscht';

  @override
  String get syncMergeRemovedComputer => 'Auf diesem Computer gelöscht';

  @override
  String syncMergeRemovedPeer(String name) {
    return 'Auf $name gelöscht';
  }

  @override
  String get syncMergeKeep => 'Behalten';

  @override
  String get syncMergeDiffPassword => 'anderes Passwort';

  @override
  String get syncMergeDiffWebsite => 'andere Website';

  @override
  String get syncMergeDiffUsername => 'anderer Benutzername';

  @override
  String get syncMergeSnapshot =>
      'Vor dem Zusammenführen speichern beide Geräte je einen Schnappschuss. Du kannst 7 Tage lang widerrufen.';

  @override
  String get syncMergeStart => 'Zusammenführen';

  @override
  String get syncMergeLater => 'Später';

  @override
  String get syncClipToComputer => 'An Computer senden';

  @override
  String get syncClipToPhone => 'An Handy senden';

  @override
  String get syncClipToDevices => 'An andere Geräte senden';

  @override
  String get syncClipToHint =>
      'Danach auf dem anderen Gerät direkt einsetzen. Wird nach 30 Sekunden gelöscht';

  @override
  String get syncClipToComputerHint =>
      'Danach am Computer direkt einsetzen. Wird nach 30 Sekunden gelöscht';

  @override
  String get syncClipAllDevices => 'Alle Geräte, die online sind';

  @override
  String get syncClipPick => 'Senden an';

  @override
  String get syncClipPasteSend => 'Einsetzen und senden';

  @override
  String get syncClipRecent => 'Zuletzt';

  @override
  String get syncClipRecentNote => 'Wird beim Sperren gelöscht';

  @override
  String get syncClipRecentEmpty => 'Noch keine Einträge';

  @override
  String get syncClipClear => 'Verlauf löschen';

  @override
  String get syncClipThisPhone => 'Dieses Handy';

  @override
  String get syncClipCopied => 'Kopiert';

  @override
  String get syncClipLimit =>
      'Senden und Empfangen geht nur, solange Keystow geöffnet ist. Das ist eine Einschränkung des Handysystems.';

  @override
  String get syncClipSwitch => 'Zwischenablage synchronisieren';

  @override
  String get syncClipOffTitle => 'Text zwischen Computer und Handy übertragen';

  @override
  String get syncClipOffBody =>
      'Text, den du am Computer kopierst, kommt auf dem Handy an, wenn Keystow dort geöffnet ist. Tippe darauf, um ihn zu kopieren. Tippe auf dem Handy auf „Einsetzen und senden“, dann kannst du ihn am Computer direkt einsetzen.';

  @override
  String get syncClipOffPrivacy =>
      'Wird nur zwischen gekoppelten Geräten und immer verschlüsselt übertragen, nie über einen Server. Inhalte, die andere Passwortmanager als verborgen markieren, werden nicht automatisch gesendet.';

  @override
  String get syncClipChoose => 'Synchronisieren mit';

  @override
  String get syncClipNoPeer =>
      'Kopple zuerst ein Gerät, um Text zu senden und zu empfangen.';

  @override
  String get syncSendTitle => 'An anderes Gerät senden';

  @override
  String get syncSendBody =>
      'Auf dem anderen Gerät direkt einsetzen. Wird nach 30 Sekunden automatisch gelöscht.';

  @override
  String get syncSendPassword => 'Passwort';

  @override
  String get syncSendCode => 'Bestätigungscode';

  @override
  String get syncSendUsername => 'Benutzername';

  @override
  String get syncSend => 'Senden';

  @override
  String syncSendTo(String name) {
    return 'An $name senden';
  }

  @override
  String syncSendDone(String name) {
    return 'An $name gesendet, wird nach 30 Sekunden gelöscht';
  }

  @override
  String get syncSendNothing =>
      'Dieser Eintrag enthält kein Passwort, keinen Bestätigungscode und keinen Benutzernamen zum Senden.';

  @override
  String get syncSendNoPeer => 'Noch keine gekoppelten Geräte.';

  @override
  String get syncClose => 'Schließen';

  @override
  String get syncTroubleComputer => 'Computer nicht erreichbar';

  @override
  String get syncTroublePhone => 'Handy nicht erreichbar';

  @override
  String syncTroubleNotFound(String name) {
    return '$name wurde nicht gefunden';
  }

  @override
  String get syncTroubleSteps => 'Prüfe diese Punkte der Reihe nach:';

  @override
  String get syncTroubleWifi => 'Beide Geräte mit demselben WLAN verbinden';

  @override
  String get syncTroubleWifiBody =>
      'Gastnetzwerke trennen Geräte oft voneinander';

  @override
  String get syncTroubleOpenComputer =>
      'Keystow auf dem Computer öffnen und entsperren';

  @override
  String get syncTroubleOpenComputerBody =>
      'Im Ruhezustand ist keine Verbindung möglich';

  @override
  String get syncTroubleOpenPhone =>
      'Keystow auf dem anderen Handy öffnen und entsperren';

  @override
  String get syncTroubleOpenPhoneBody =>
      'Beim Wechsel zu einer anderen App wird die Verbindung getrennt';

  @override
  String get syncTroublePermission => 'Zugriff auf „Lokales Netzwerk“ erlauben';

  @override
  String get syncTroublePermissionBody =>
      'Suche Keystow in den Einstellungen und schalte den Zugriff ein';

  @override
  String get syncTroubleRetry => 'Erneut suchen';

  @override
  String get syncTroubleManualComputer => 'Adresse des Computers eingeben';

  @override
  String get syncTroubleManualPhone => 'Adresse des Handys eingeben';

  @override
  String syncTroubleStillNot(String name) {
    return '$name wurde immer noch nicht gefunden';
  }

  @override
  String syncTroubleFound(String name) {
    return 'Mit $name verbunden';
  }

  @override
  String get syncAddressLabel => 'Adresse';

  @override
  String get syncAddressHint => 'Zum Beispiel 192.168.1.8';

  @override
  String get syncAddressBody =>
      'Du findest sie in den Netzwerkeinstellungen des anderen Geräts.';

  @override
  String get syncAddressInvalid =>
      'Ungültige Adresse. Richtig ist zum Beispiel 192.168.1.8 oder 192.168.1.8:51234';

  @override
  String get syncAddressFailed =>
      'Keine Verbindung zu dieser Adresse. Prüfe sie und versuche es erneut';

  @override
  String get syncDesktopAdd => 'Hinzufügen';

  @override
  String get syncDesktopIntro =>
      'Direkte Synchronisierung im lokalen Netzwerk, ohne Server.';

  @override
  String get syncDesktopThisComputer => 'Dieser Computer';

  @override
  String get syncDesktopPaired => 'Gekoppelt';

  @override
  String get syncDesktopNearby => 'Computer in der Nähe';

  @override
  String get syncDesktopNotPaired => 'Noch nicht gekoppelt';

  @override
  String syncDesktopItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Einträge',
      one: '1 Eintrag',
    );
    return '$_temp0';
  }

  @override
  String syncDesktopClipOn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ein, mit $n Geräten',
      one: 'Ein, mit 1 Gerät',
    );
    return '$_temp0';
  }

  @override
  String get syncDesktopClipHintPhone =>
      'Hier kopierter Text kommt auf dem Handy an, wenn Keystow dort geöffnet ist';

  @override
  String get syncDesktopClipHintComputer =>
      'Auf einem Computer kopieren, auf dem anderen direkt einsetzen';

  @override
  String get syncDesktopClipNeedsMain =>
      'Wirkt erst, wenn du links „Zwischenablage synchronisieren“ einschaltest';

  @override
  String get syncDesktopSelfNameNote =>
      'Unter diesem Namen erscheint er auf deinen anderen Geräten.';

  @override
  String get syncDesktopTroubleComputer =>
      'Keystow auf dem anderen Computer öffnen und entsperren';

  @override
  String get syncDesktopTroublePhone =>
      'Keystow auf dem Handy öffnen und entsperren';

  @override
  String get syncDesktopAddPhone => 'Handy hinzufügen';

  @override
  String get syncDesktopAddPhoneSub => 'Mit Keystow auf deinem Handy scannen';

  @override
  String get syncDesktopStep1 => 'Öffne Keystow auf deinem Handy';

  @override
  String get syncDesktopStep2 =>
      'Gehe zu Einstellungen > „Geräte & Synchronisierung“';

  @override
  String get syncDesktopStep3 =>
      'Tippe auf „Zum Koppeln scannen“ und richte die Kamera auf den QR-Code';

  @override
  String syncDesktopCodeLeft(String time) {
    return 'Der QR-Code läuft in $time ab und kann nur einmal verwendet werden.';
  }

  @override
  String get syncDesktopCodeExpired => 'QR-Code ist abgelaufen';

  @override
  String get syncDesktopNewCode => 'Neuer Code';

  @override
  String syncDesktopPairWith(String name) {
    return 'Mit $name koppeln';
  }

  @override
  String get syncDesktopPairWithSub =>
      'Fahre nur fort, wenn beide Computer dieselbe Zahl zeigen';

  @override
  String syncDesktopPairCheck(String name, String different) {
    return 'Sieh auf den Bildschirm von $name. Sind die Zahlen verschieden, gibt sich ein anderes Gerät dafür aus. Klicke dann auf „$different“.';
  }

  @override
  String get syncDesktopSameTouch => 'Gleich, mit Touch ID bestätigen';

  @override
  String get syncDesktopSamePassword =>
      'Gleich, mit Master-Passwort bestätigen';

  @override
  String syncDesktopMergeSummary(
      int local, String name, int remote, int total) {
    return 'Einträge: $local auf diesem Computer, $remote auf $name. Nach dem Zusammenführen sind es auf beiden $total.';
  }

  @override
  String get syncDesktopMergeGainSelf => 'Neu auf diesem Computer';

  @override
  String get syncDesktopDoneBody =>
      'Ab jetzt synchronisieren sich beide Geräte automatisch, sobald sie im selben WLAN sind und Keystow auf beiden geöffnet und entsperrt ist. Du kannst diese Zusammenführung 7 Tage lang unter „Geräte“ widerrufen.';

  @override
  String get syncDesktopRetry => 'Erneut versuchen';

  @override
  String get syncDesktopClipSub =>
      'Auf einem Gerät kopieren, auf einem anderen einsetzen';

  @override
  String get syncDesktopClipMainHint =>
      'Zwischen Computern automatisch, auf dem Handy bei geöffnetem Keystow';

  @override
  String get syncDesktopClipSkip => 'Verborgene Inhalte überspringen';

  @override
  String get syncDesktopClipSkipHint =>
      'Überspringt nur Inhalte, die als verborgen markiert sind. Manche Passwortmanager markieren sie nicht. Von dort kopierte Passwörter werden trotzdem gesendet.';

  @override
  String get syncDesktopClipFooter =>
      'Nur Text. Der Verlauf liegt nur im Arbeitsspeicher und umfasst höchstens 20 Einträge.';

  @override
  String get syncDesktopClipBlocked =>
      'Das System blockiert den Zugriff auf die Zwischenablage';

  @override
  String get syncDesktopClipBlockedBody =>
      'Stelle Keystow unter „Systemeinstellungen › Datenschutz & Sicherheit › Aus anderen Apps einsetzen“ auf „Erlauben“.';

  @override
  String syncDesktopClipNoDevice(String toggle) {
    return 'Noch kein Gerät nutzt sie. Wähle ein gekoppeltes Gerät und schalte „$toggle“ ein.';
  }

  @override
  String get syncDesktopOpenSettings => 'Systemeinstellungen öffnen';

  @override
  String get syncDesktopConflictTitle => 'Auf beiden geändert';

  @override
  String get syncDesktopConflictSub => 'Auf beiden Geräten geändert';

  @override
  String get syncDesktopConflictSubLong =>
      'Dieser Eintrag wurde ohne Verbindung auf beiden Geräten geändert';

  @override
  String get syncDesktopConflictIntro =>
      'Vorerst wird die neuere Version verwendet. Nur die Unterschiede sind aufgeführt:';

  @override
  String syncDesktopConflictCurrent(String time) {
    return '$time, wird verwendet';
  }

  @override
  String get syncDesktopConflictKeep => 'Diese behalten';

  @override
  String get syncDesktopConflictUse => 'Diese verwenden';

  @override
  String get syncDesktopConflictBoth => 'Beide behalten';

  @override
  String get syncDesktopConflictNotePassword =>
      'Das Passwort, das du nicht auswählst, bleibt im Passwortverlauf erhalten.';

  @override
  String syncDesktopConflictNoteOther(String both) {
    return 'Die Version, die du nicht auswählst, wird nicht aufbewahrt. Wenn du beide willst, wähle „$both“.';
  }

  @override
  String get syncDesktopConflictEmpty => 'Leer';

  @override
  String get syncDesktopConflictDone => 'Alles erledigt';

  @override
  String get syncDesktopConflictDoneBody =>
      'Es gibt keine Einträge, die auf beiden Geräten geändert wurden.';

  @override
  String get syncDesktopConflictOtherField => 'Weitere Inhalte';

  @override
  String get shellMenuAbout => 'Über Keystow';

  @override
  String get shellMenuSettings => 'Einstellungen …';

  @override
  String get shellMenuServices => 'Dienste';

  @override
  String get shellMenuHide => 'Keystow ausblenden';

  @override
  String get shellMenuHideOthers => 'Andere ausblenden';

  @override
  String get shellMenuShowAll => 'Alle einblenden';

  @override
  String get shellMenuQuit => 'Keystow beenden';

  @override
  String get shellMenuFile => 'Ablage';

  @override
  String get shellMenuLock => 'Tresor sperren';

  @override
  String get shellMenuCloseWindow => 'Fenster schließen';

  @override
  String get shellMenuEdit => 'Bearbeiten';

  @override
  String get shellMenuUndo => 'Widerrufen';

  @override
  String get shellMenuRedo => 'Wiederholen';

  @override
  String get shellMenuCut => 'Ausschneiden';

  @override
  String get shellMenuCopy => 'Kopieren';

  @override
  String get shellMenuPaste => 'Einsetzen';

  @override
  String get shellMenuSelectAll => 'Alles auswählen';

  @override
  String get shellMenuFind => 'Suchen';

  @override
  String get shellMenuView => 'Darstellung';

  @override
  String get shellMenuFullScreen => 'Vollbildmodus';

  @override
  String get shellMenuWindow => 'Fenster';

  @override
  String get shellMenuMinimize => 'Minimieren';

  @override
  String get shellMenuZoom => 'Zoomen';

  @override
  String get shellMenuBringAllToFront => 'Alle nach vorne bringen';

  @override
  String get shellOpenMain => 'Hauptfenster öffnen';

  @override
  String shellHotkeyHint(String keys) {
    return '$keys zum Öffnen';
  }

  @override
  String get shellOpenItem => 'Öffnen';

  @override
  String get shellLocked => 'Tresor ist gesperrt';

  @override
  String get shellUnlockTouchId => 'Mit Touch ID entsperren';

  @override
  String get shellPasswordOr => 'Oder Master-Passwort eingeben';

  @override
  String get shellSetup => 'Noch kein Tresor. Erstelle einen im Hauptfenster.';

  @override
  String get shellEmpty => 'Noch keine Einträge';

  @override
  String shellCopied(String label) {
    return 'Kopiert: $label. Wird nach 30 Sekunden gelöscht.';
  }

  @override
  String shellMissing(String label) {
    return 'In diesem Eintrag nicht vorhanden: $label';
  }

  @override
  String shellSynced(String name) {
    return '$name synchronisiert';
  }

  @override
  String get desktopSyncOk => 'Aktuell';

  @override
  String get desktopSyncBusy => 'Abgleich';

  @override
  String get desktopSyncAttention => 'Zu prüfen';

  @override
  String get desktopSyncOffline => 'Offline';

  @override
  String get desktopSendButton => 'An Gerät senden';

  @override
  String get desktopTotpFromImage => 'Aus Bild lesen';

  @override
  String get desktopTotpNoCode =>
      'In diesem Bild wurde kein QR-Code für Bestätigungscodes gefunden';

  @override
  String get desktopClipboardA11y => 'Zwischenablage';

  @override
  String desktopClipboardOnlineA11y(String name) {
    return 'Zwischenablage, verbunden mit $name';
  }

  @override
  String get syncDesktopConflictKeepShort => 'Behalten';

  @override
  String get syncDesktopConflictIconDiff => 'Anders als in der anderen Version';

  @override
  String syncUndoUntil(String date) {
    return 'Möglich bis $date';
  }

  @override
  String get desktopEntryHint =>
      'Nutzt du Keystow schon auf dem Handy? Synchronisiere direkt von dort.';

  @override
  String get desktopEntryFromDevice => 'Von anderem Gerät synchronisieren';

  @override
  String get desktopEntryNew => 'Neuen Tresor erstellen';

  @override
  String get desktopSetupForSync =>
      'Lege zuerst ein Master-Passwort für diesen Computer fest. Es kann sich von dem auf deinem Handy unterscheiden.';

  @override
  String get desktopUnlockTouchId => 'Mit Touch ID entsperren';

  @override
  String get desktopOrMasterPassword => 'Oder Master-Passwort eingeben';

  @override
  String get desktopLockSyncNote =>
      'Bei gesperrtem Tresor wird die Synchronisierung angehalten und nach dem Entsperren automatisch nachgeholt.';

  @override
  String get desktopGenNewItem => 'Neuer Eintrag damit';

  @override
  String desktopGenAnother(String key) {
    return 'Neu generieren ($key)';
  }

  @override
  String get desktopSectionBackup => 'Backup';

  @override
  String get desktopOnlyHere =>
      'Betrifft nur diesen Computer, wird nicht synchronisiert';

  @override
  String get desktopWindow => 'Fenster';

  @override
  String get desktopOpenAtLogin => 'Bei der Anmeldung öffnen';

  @override
  String get desktopOpenAtLoginDetail =>
      'Läuft nur in der Menüleiste, ohne ein Fenster zu öffnen';

  @override
  String get desktopMenuBar => 'In Menüleiste anzeigen';

  @override
  String get desktopMenuBarDetail =>
      'Wenn deaktiviert, wird die App beim Schließen des Fensters beendet, und Zwischenablage und Synchronisierung stoppen ebenfalls';

  @override
  String get desktopHotkey => 'Tastaturkurzbefehl für Schnellfenster';

  @override
  String get desktopHotkeyDetail => 'Funktioniert in jeder App';

  @override
  String get desktopHotkeyTaken =>
      'Dieser Kurzbefehl wird von einer anderen App verwendet. Wähle einen anderen.';

  @override
  String get desktopHotkeyNone => 'Nicht festgelegt';

  @override
  String get desktopHotkeyPress =>
      'Drücke den neuen Kurzbefehl. Er muss ⌘, ⌥ oder ⌃ enthalten.';

  @override
  String get desktopHotkeyClear => 'Kein Kurzbefehl';

  @override
  String get desktopCloseAfterCopy =>
      'Schnellfenster nach dem Kopieren schließen';

  @override
  String get desktopAutoLockDetail => 'Sperrt nach dieser Zeit ohne Aktivität';

  @override
  String get desktopSleepLock =>
      'Bei Ruhezustand oder Bildschirmsperre sperren';

  @override
  String get desktopSleepLockDetail =>
      'Immer aktiviert, kann nicht ausgeschaltet werden';

  @override
  String get desktopTouchIdUnlock => 'Entsperren mit Touch ID';

  @override
  String get desktopChangePwdDetail =>
      'Andere Geräte behalten ihr eigenes Master-Passwort';

  @override
  String get desktopScreenCaptureDetail =>
      'Wenn deaktiviert, sind Keystow-Fenster in Bildschirmfotos und Bildschirmaufnahmen nicht zu sehen';

  @override
  String get desktopClipClear => 'Zwischenablage automatisch löschen';

  @override
  String get desktopClipClearDetail =>
      'Nach dem Kopieren von Passwörtern oder Bestätigungscodes';

  @override
  String get desktopBackupNote =>
      'Synchronisierung ersetzt kein Backup. Gelöschte Einträge verschwinden auch von deinen anderen Geräten. Mit einem Backup kannst du sie zurückholen.';

  @override
  String get desktopBackupChange => 'Ändern';

  @override
  String desktopBackedUpAt(String time) {
    return 'Backup: $time';
  }

  @override
  String get desktopCropHint =>
      'Zum Verschieben ziehen. Zum Zoomen scrollen oder zwei Finger auf- oder zuziehen.';

  @override
  String desktopBackedUpAgo(String time) {
    return 'Backup: $time';
  }

  @override
  String get syncDesktopScannedSub => 'Hat gerade den QR-Code gescannt';

  @override
  String syncDesktopScannedBody(String name) {
    return 'Fahre nur fort, wenn „$name“ dein Gerät ist. Wenn du den Code nicht selbst gescannt hast, klicke auf „Abbrechen“.';
  }

  @override
  String get syncDesktopPairAfter =>
      'Nach deiner Bestätigung werden die Tresore beider Geräte zusammengeführt. Die Master-Passwörter bleiben unverändert.';

  @override
  String get syncEmptyStep2 => '„Geräte“ öffnen und auf „Hinzufügen“ klicken';

  @override
  String get syncUndoConfirmBody =>
      'Der Tresor auf diesem Gerät wird auf den Stand vor dem Zusammenführen zurückgesetzt, und die Einträge vom anderen Gerät werden entfernt. Einträge, die du seitdem hier hinzugefügt oder geändert hast, bleiben erhalten.\n\nAlle Geräte werden von diesem Gerät entkoppelt. Das andere Gerät ist nicht betroffen. Dort musst du die Zusammenführung separat widerrufen.';

  @override
  String get syncPausedPushBody =>
      'Die Inhalte auf deinen anderen Geräten werden durch die wiederhergestellten ersetzt. Gibt es dort noch nicht synchronisierte Änderungen, bleiben beide Versionen erhalten und du kannst wählen.';

  @override
  String get navDevices => 'Geräte';

  @override
  String get shellTotpFromClipboard => 'Bild aus Zwischenablage lesen';

  @override
  String get shellClipboardNoImage => 'In der Zwischenablage ist kein Bild';

  @override
  String get desktopTotpHint => 'Scannen oder eingeben';

  @override
  String get restoreNoVaultBody =>
      'Zum Wiederherstellen brauchst du einen Tresor, in den das Backup eingespielt wird. Lege zuerst ein Master-Passwort fest, wähle danach dein Backup aus.\n\nBeim Wiederherstellen gibst du das Master-Passwort ein, das beim Erstellen des Backups verwendet wurde. Der neue Tresor kann dasselbe oder ein neues Master-Passwort verwenden.';

  @override
  String settingsImportSuccessInTrash(int n) {
    return ' ($n davon im Papierkorb)';
  }

  @override
  String get syncErrKeyringTitle => 'Kein Zugriff auf den Schlüsselbund';

  @override
  String get syncErrKeyringBody =>
      'Keystow speichert den Kopplungsschlüssel im Schlüsselbund des Systems (GNOME-Schlüsselbund oder KWallet). Entsperre ihn oder installiere einen, falls dein System keinen hat, und versuche es erneut. Dein Tresor wurde nicht verändert.';

  @override
  String get syncTroubleFirewall => 'Keystow in der Firewall zulassen';

  @override
  String get syncTroubleFirewallBody =>
      'Die Firewall dieses Computers blockiert möglicherweise Verbindungen';

  @override
  String get vaultErrorAlreadyExists =>
      'Auf diesem Gerät gibt es schon einen Tresor. Gib sein Master-Passwort ein';

  @override
  String get vaultErrorBiometricsChanged =>
      'Die auf diesem Gerät registrierten Fingerabdrücke oder Gesichter haben sich geändert. Das biometrische Entsperren wurde deshalb ausgeschaltet. Entsperre mit deinem Master-Passwort und schalte es in den Einstellungen wieder ein';

  @override
  String get syncDesktopClipWaylandHint =>
      'Auf diesem Computer kopierter Text wird erst gesendet, wenn du zu Keystow zurückwechselst. Empfangener Text landet automatisch in der Zwischenablage.';

  @override
  String get settingsImportUntitled => 'Ohne Titel';

  @override
  String get settingsBannerBackupDirLost =>
      '⚠ Der Backup-Ordner lässt sich nicht öffnen, neue Änderungen werden nicht gesichert. Liegt er auf einer externen Festplatte, schließe sie an. Wähle andernfalls den Backup-Ordner erneut aus.';

  @override
  String syncSendOffHere(String name, String toggle) {
    return 'Nicht gesendet. Wähle auf diesem Gerät $name und schalte „$toggle“ ein. Es muss auch dort eingeschaltet sein.';
  }

  @override
  String syncSendOffThere(String name, String toggle) {
    return 'Nicht gesendet. „$toggle“ ist auf $name ausgeschaltet oder der Bildschirm ist gesperrt. Wähle in Keystow auf $name dieses Gerät und schalte „$toggle“ ein.';
  }

  @override
  String syncSendPeerLocked(String name) {
    return 'Nicht gesendet, $name ist gesperrt. Entsperre das Gerät und sende erneut.';
  }

  @override
  String syncSendPartly(String names, String toggle) {
    return 'Nicht gesendet an: $names. Prüfe, ob die Geräte online sind und „$toggle“ eingeschaltet ist.';
  }

  @override
  String get syncMergeDiffOther => 'andere Angaben unterschiedlich';

  @override
  String get syncConflictChanged =>
      'Dieser Eintrag wurde gerade erneut geändert. Sieh dir den neuen Inhalt an und wähle dann.';
}
