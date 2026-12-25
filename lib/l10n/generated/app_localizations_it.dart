// ignore_for_file: text_direction_code_point_in_literal

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get commonSave => 'Salva';

  @override
  String get commonCancel => 'Annulla';

  @override
  String get commonConfirm => 'Conferma';

  @override
  String get commonDelete => 'Elimina';

  @override
  String get commonDone => 'Fine';

  @override
  String get commonCopy => 'Copia';

  @override
  String get commonEdit => 'Modifica';

  @override
  String get commonNotNow => 'Non ora';

  @override
  String snackCopyFailed(String error) {
    return 'Copia non riuscita: $error';
  }

  @override
  String get navVault => 'Cassaforte';

  @override
  String get navGenerator => 'Generatore';

  @override
  String get navSettings => 'Impostazioni';

  @override
  String get localeSystem => 'Come il sistema';

  @override
  String get localeChooseDialogTitle => 'Scegli la lingua';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsSectionGeneral => 'Generali';

  @override
  String get settingsSectionSecurity => 'Sicurezza';

  @override
  String get settingsSectionData => 'Dati';

  @override
  String get settingsSectionAbout => 'Info';

  @override
  String get settingsLanguageTitle => 'Lingua';

  @override
  String get authSetupTitle => 'Imposta la password principale';

  @override
  String get authSetupHelp =>
      'Questa password sblocca l’intera cassaforte. Non può essere recuperata.';

  @override
  String get authSetupMasterPasswordLabel => 'Password principale';

  @override
  String get authSetupConfirmPasswordLabel => 'Conferma password';

  @override
  String get authSetupPasswordTooShort =>
      'La password deve contenere almeno 8 caratteri';

  @override
  String get authSetupPasswordRequired => 'Inserisci una password';

  @override
  String get authSetupPasswordMismatch => 'Le password non coincidono';

  @override
  String get authSetupStrengthLabel => 'Sicurezza';

  @override
  String get authSetupStrengthUnknown => 'Non inserita';

  @override
  String get authSetupStrengthWeak => 'Debole';

  @override
  String get authSetupStrengthFair => 'Discreta';

  @override
  String get authSetupStrengthStrong => 'Forte';

  @override
  String get authSetupStrengthVeryStrong => 'Molto forte';

  @override
  String get authSetupBiometricUnlock => 'Sblocco biometrico';

  @override
  String get authSetupBiometricReason =>
      'Verifica la tua identità per attivare lo sblocco biometrico';

  @override
  String get authSetupBiometricSkipped =>
      'Verifica biometrica annullata; lo sblocco biometrico non è stato attivato.';

  @override
  String get authSetupCreateButton => 'Crea cassaforte';

  @override
  String get authLockSubtitle => 'Inserisci la password principale';

  @override
  String get authLockPasswordHint => 'Password principale';

  @override
  String get authLockWrongPassword => 'Password errata, riprova';

  @override
  String authLockWrongPasswordCount(int count) {
    return 'Password errata (tentativi falliti: $count)';
  }

  @override
  String authLockThrottled(String wait) {
    return 'Troppi tentativi errati. Riprova tra $wait';
  }

  @override
  String authLockWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count secondi',
      one: '1 secondo',
    );
    return '$_temp0';
  }

  @override
  String authLockWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuti',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get authLockUnlockButton => 'Sblocca';

  @override
  String get authLockFaceId => 'Face ID';

  @override
  String get authLockTouchId => 'Touch ID';

  @override
  String get vaultListTitle => 'Cassaforte';

  @override
  String vaultListItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      one: '1 elemento',
      zero: '0 elementi',
    );
    return '$_temp0';
  }

  @override
  String get vaultListSortGrouped => 'Raggruppati';

  @override
  String get vaultListSortAlphabetical => 'A → Z';

  @override
  String get vaultListSortRecentlyUsed => 'Recenti';

  @override
  String get vaultListSortAddedTime => 'Più nuovi';

  @override
  String get vaultListSortSheetTitle => 'Ordina';

  @override
  String get vaultListSortLabelGrouped => 'Raggruppati';

  @override
  String get vaultListSortLabelAlphabetical => 'In ordine alfabetico';

  @override
  String get vaultListSortLabelRecentlyUsed => 'Usati di recente';

  @override
  String get vaultListSortLabelNewest => 'Prima i più nuovi';

  @override
  String get vaultListFilterAll => 'Tutti';

  @override
  String get vaultListOverflowCategories => 'Categorie';

  @override
  String get vaultListOverflowTrash => 'Cestino';

  @override
  String get vaultListSearchHint => 'Cerca titolo, utente o URL…';

  @override
  String get vaultListSearchEmpty => 'Digita per iniziare la ricerca';

  @override
  String get vaultListSearchNoResult => 'Nessun elemento corrispondente';

  @override
  String vaultListSearchError(String error) {
    return 'Ricerca non riuscita: $error';
  }

  @override
  String get vaultListSectionFavorites => 'Preferiti';

  @override
  String get vaultListSectionOther => 'Altro';

  @override
  String vaultListErrorLoading(String error) {
    return 'Errore: $error';
  }

  @override
  String get vaultListTrashDialogTitle => 'Sposta nel Cestino';

  @override
  String vaultListTrashDialogContent(String title) {
    return '“$title” verrà spostato nel Cestino. Da lì potrai ripristinarlo o eliminarlo definitivamente.';
  }

  @override
  String get vaultListTrashConfirm => 'Sposta nel Cestino';

  @override
  String vaultListQuickCopyCopied(String label) {
    return 'Copiato: $label (si cancella tra 30 s)';
  }

  @override
  String vaultListQuickCopyLoadError(String error) {
    return 'Caricamento non riuscito: $error';
  }

  @override
  String get vaultListQuickCopyNoData => 'Impossibile caricare i dati';

  @override
  String get vaultListQuickCopyNoFields =>
      'Nessun campo da copiare rapidamente per questo tipo di elemento';

  @override
  String get vaultListQuickCopyCopyUsername => 'Copia nome utente';

  @override
  String get vaultListQuickCopyCopyPassword => 'Copia password';

  @override
  String get vaultListQuickCopyCopyTotpSecret => 'Copia chiave TOTP';

  @override
  String get vaultListQuickCopyCopyCardNumber => 'Copia numero carta';

  @override
  String get vaultListQuickCopyCopyCvv => 'Copia CVV';

  @override
  String get vaultListQuickCopyLabelUsername => 'nome utente';

  @override
  String get vaultListQuickCopyLabelPassword => 'password';

  @override
  String get vaultListQuickCopyLabelTotpSecret => 'chiave TOTP';

  @override
  String get vaultListQuickCopyLabelCardNumber => 'numero carta';

  @override
  String get vaultListQuickCopyLabelCvv => 'CVV';

  @override
  String get vaultListEmptyTitle => 'Ancora nessun elemento';

  @override
  String get vaultListEmptySubtitle =>
      'Tocca + per aggiungere il primo elemento';

  @override
  String get vaultListDbIntegrityTitle =>
      'Controllo di integrità del database non riuscito';

  @override
  String get vaultListDbIntegrityContent =>
      'Il database potrebbe essere danneggiato.\n\nTi consigliamo di ripristinare subito da un backup o di contattare lo sviluppatore per assistenza.';

  @override
  String get vaultListDbIntegrityIgnore => 'Ignora';

  @override
  String get vaultListDbIntegrityRestore => 'Ripristina backup';

  @override
  String get vaultListIosBackupTitle => 'Configura il backup automatico';

  @override
  String get vaultListIosBackupContent =>
      'Per evitare di perdere dati se l’app si arresta in modo anomalo o viene eliminata, ti consigliamo vivamente di attivare subito il backup automatico: scegli una cartella nell’app File (meglio una cartella in iCloud Drive o in un servizio cloud di terze parti) e i backup crittografati verranno scritti lì automaticamente.\n\nPotrai cambiarlo più tardi in Impostazioni.';

  @override
  String get vaultListIosBackupLater => 'Più tardi';

  @override
  String get vaultListIosBackupIcloud => 'Attiva iCloud';

  @override
  String get vaultListIosBackupChooseDir => 'Scegli cartella';

  @override
  String get vaultListIosIcloudUnavailable =>
      'iCloud non è disponibile su questo dispositivo. Scegli invece una cartella esterna.';

  @override
  String get vaultListIosIcloudSignIn =>
      'iCloud non è disponibile. Assicurati di aver eseguito l’accesso a iCloud e di aver attivato iCloud Drive. Se continua a non funzionare, questa build non ha accesso a iCloud: scegli invece una cartella.';

  @override
  String get vaultListIosIcloudEnabled => 'Backup su iCloud Drive attivato';

  @override
  String get vaultListIosNoDirSelected =>
      'Nessuna cartella selezionata. Te lo ricorderemo al prossimo avvio.';

  @override
  String vaultListIosDirEnabled(String dir) {
    return 'Backup automatico attivato: $dir';
  }

  @override
  String get vaultEditNavCancel => 'Annulla';

  @override
  String get vaultEditNavSave => 'Salva';

  @override
  String get vaultEditNavTitleNew => 'Nuovo elemento';

  @override
  String get vaultEditNavTitleEdit => 'Modifica';

  @override
  String get vaultEditDiscardTitle => 'Scartare le modifiche?';

  @override
  String get vaultEditDiscardContent =>
      'Hai modifiche non salvate.\nSe le scarti, non potrai annullare l’operazione.';

  @override
  String get vaultEditDiscardKeepEditing => 'Continua a modificare';

  @override
  String get vaultEditDiscardConfirm => 'Scarta';

  @override
  String vaultEditSaveFailed(String error) {
    return 'Salvataggio non riuscito: $error';
  }

  @override
  String get vaultEditFieldTitle => 'Titolo';

  @override
  String get vaultEditFieldTitleHint => 'es. GitHub';

  @override
  String get vaultEditFieldTitleRequired => 'Inserisci un titolo';

  @override
  String get vaultEditTypeLogin => 'Login';

  @override
  String get vaultEditTypeCard => 'Carta';

  @override
  String get vaultEditTypeIdentity => 'Identità';

  @override
  String get vaultEditTypeNote => 'Nota';

  @override
  String get vaultEditSectionCredentials => 'Credenziali';

  @override
  String get vaultEditSectionNotes => 'Note';

  @override
  String get vaultEditSectionCard => 'Carta';

  @override
  String get vaultEditSectionIdentity => 'Identità';

  @override
  String get vaultEditSectionAddress => 'Indirizzo';

  @override
  String get vaultEditSectionNoteContent => 'Nota';

  @override
  String get vaultEditSectionOrganise => 'Organizza';

  @override
  String get vaultEditFieldUsername => 'Nome utente';

  @override
  String get vaultEditFieldPassword => 'Password';

  @override
  String get vaultEditFieldTotp => 'TOTP';

  @override
  String get vaultEditFieldNote => 'Nota';

  @override
  String get vaultEditFieldCardholder => 'Titolare';

  @override
  String get vaultEditFieldCardNumber => 'Numero';

  @override
  String get vaultEditFieldCardBrand => 'Circuito';

  @override
  String get vaultEditFieldExpMonth => 'Mese di scadenza';

  @override
  String get vaultEditFieldExpYear => 'Anno di scadenza';

  @override
  String get vaultEditFieldCvv => 'CVV';

  @override
  String get vaultEditFieldFirstName => 'Nome';

  @override
  String get vaultEditFieldLastName => 'Cognome';

  @override
  String get vaultEditFieldEmail => 'Email';

  @override
  String get vaultEditFieldPhone => 'Telefono';

  @override
  String get vaultEditFieldAddress => 'Indirizzo';

  @override
  String get vaultEditHintOptional => 'Facoltativo';

  @override
  String get vaultEditHintCardholderName => 'Nome sulla carta';

  @override
  String get vaultEditHintCardNumber => '0000 0000 0000 0000';

  @override
  String get vaultEditHintCardBrand => 'Visa / Mastercard…';

  @override
  String get vaultEditHintExpMonth => 'MM';

  @override
  String get vaultEditHintExpYear => 'AAAA';

  @override
  String get vaultEditHintCvv => '•••';

  @override
  String get vaultEditHintSecureNote => 'Inserisci qui la nota crittografata…';

  @override
  String get vaultEditNoteRequired => 'Inserisci un contenuto';

  @override
  String get vaultEditPasswordHintAutoGenerate =>
      'Tocca il pulsante per generarla';

  @override
  String get vaultEditTotpHint => 'Scansiona il QR o inserisci a mano';

  @override
  String get vaultEditNotesHint => 'Aggiungi note…';

  @override
  String get vaultEditAddUrl => 'Aggiungi URL';

  @override
  String get vaultEditFieldCategory => 'Categoria';

  @override
  String get vaultEditFieldFavorite => 'Preferito';

  @override
  String get vaultEditCategoryNone => 'Nessuna';

  @override
  String get vaultEditCategoryPickerTitle => 'Scegli categoria';

  @override
  String get vaultEditCategoryPickerNone => 'Nessuna';

  @override
  String vaultDetailLoadError(String error) {
    return 'Caricamento non riuscito: $error';
  }

  @override
  String get vaultDetailNotFound => 'Elemento non trovato';

  @override
  String get vaultDetailSectionCustom => 'Personalizzati';

  @override
  String get vaultDetailSectionHistory => 'Cronologia';

  @override
  String get vaultDetailFieldWebsite => 'Sito web';

  @override
  String get vaultDetailFieldExpiry => 'Scadenza';

  @override
  String get vaultDetailFieldName => 'Nome';

  @override
  String get vaultDetailFieldContent => 'Contenuto';

  @override
  String get vaultDetailTotpInvalidKey => 'Chiave non valida';

  @override
  String vaultDetailCopiedAutoClear(String label) {
    return 'Copiato: $label (si cancella tra 30 s)';
  }

  @override
  String get vaultDetailHistoryLastUsed => 'Ultimo utilizzo';

  @override
  String get vaultDetailHistoryModified => 'Modificato';

  @override
  String get vaultDetailHistoryCreated => 'Creato';

  @override
  String get vaultDetailTimeJustNow => 'adesso';

  @override
  String get vaultDetailMoreTooltip => 'Altro';

  @override
  String get vaultTrashTitle => 'Cestino';

  @override
  String get vaultTrashEmpty => 'Svuota';

  @override
  String get vaultTrashBannerText =>
      'Gli elementi vengono eliminati automaticamente dopo 30 giorni.';

  @override
  String get vaultTrashEmptyTitle => 'Il Cestino è vuoto';

  @override
  String vaultTrashDaysLeft(int days) {
    return 'Giorni rimasti: $days';
  }

  @override
  String get vaultTrashMenuRestore => 'Ripristina';

  @override
  String get vaultTrashMenuDelete => 'Elimina definitivamente';

  @override
  String get vaultTrashMenuTooltip => 'Azioni';

  @override
  String get vaultTrashConfirmEmptyTitle => 'Svuota il Cestino';

  @override
  String get vaultTrashConfirmEmptyContent =>
      'Tutti gli elementi nel Cestino verranno eliminati definitivamente e non potranno essere recuperati.';

  @override
  String get vaultTrashConfirmEmptyAction => 'Svuota';

  @override
  String get vaultTrashConfirmDeleteTitle => 'Elimina definitivamente';

  @override
  String vaultTrashConfirmDeleteContent(String title) {
    return '“$title” verrà eliminato definitivamente e non potrà essere recuperato.';
  }

  @override
  String vaultTrashRestoredSnack(String title) {
    return '“$title” ripristinato';
  }

  @override
  String vaultTrashDeletedSnack(String title) {
    return '“$title” eliminato definitivamente';
  }

  @override
  String vaultTrashLoadError(String error) {
    return 'Caricamento non riuscito: $error';
  }

  @override
  String get vaultHealthTitle => 'Salute delle password';

  @override
  String vaultHealthScanError(String error) {
    return 'Analisi non riuscita: $error';
  }

  @override
  String get vaultHealthScanning => 'Analisi della cassaforte…';

  @override
  String get vaultHealthHeadlineAllClear => 'Tutto a posto';

  @override
  String get vaultHealthHeadlineGood => 'Bene, ma…';

  @override
  String get vaultHealthHeadlineNeedsAttention => 'Richiede attenzione';

  @override
  String get vaultHealthScoreOf100 => 'SU 100';

  @override
  String vaultHealthIssuesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String vaultHealthNeedsAttentionDetail(int issues, int total) {
    return 'Elementi che richiedono attenzione: $issues su $total.';
  }

  @override
  String get vaultHealthStatWeak => 'Deboli';

  @override
  String get vaultHealthStatReused => 'Riutilizzate';

  @override
  String get vaultHealthKindWeak => 'Debole';

  @override
  String get vaultHealthKindReused => 'Riutilizzata';

  @override
  String get vaultHealthKindUnreadable => 'Illeggibile';

  @override
  String get vaultHealthAllClearTitle => 'Tutto a posto';

  @override
  String get vaultHealthAllClearSubtitle =>
      'Nessuna password debole o riutilizzata';

  @override
  String get vaultTotpNavCancel => 'Annulla';

  @override
  String get vaultTotpTitle => 'Scansiona QR';

  @override
  String get vaultTotpFrameHint => 'Inquadra il codice nella cornice';

  @override
  String get vaultTotpEnterManually => 'Inserisci la chiave a mano';

  @override
  String get vaultIconTitle => 'Scegli icona';

  @override
  String get vaultIconSearchHint => 'Cerca';

  @override
  String get vaultIconTabBrands => 'Marchi';

  @override
  String get vaultIconTabUpload => 'Carica';

  @override
  String get vaultIconCurrentLabel => 'Attuale';

  @override
  String get vaultIconPickFromGallery => 'Scegli dalla libreria foto';

  @override
  String get vaultIconAutoCrop =>
      'Ritagliata automaticamente in formato quadrato';

  @override
  String get vaultIconSelectButton => 'Seleziona foto';

  @override
  String vaultIconUploadError(String error) {
    return 'Elaborazione dell’immagine non riuscita: $error';
  }

  @override
  String get vaultIconResetToAuto => 'Torna all’icona automatica';

  @override
  String get vaultIconNoMatch => 'Nessun marchio corrispondente';

  @override
  String get vaultIconCropTitle => 'Ritaglia icona';

  @override
  String get catTitle => 'Categorie';

  @override
  String catCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorie',
      one: '1 categoria',
      zero: '0 categorie',
    );
    return '$_temp0';
  }

  @override
  String catItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      one: '1 elemento',
      zero: '0 elementi',
    );
    return '$_temp0';
  }

  @override
  String get catEmptyTitle => 'Ancora nessuna categoria';

  @override
  String get catEmptyAddFirst => 'Aggiungi la prima categoria';

  @override
  String get catDialogTitleNew => 'Nuova categoria';

  @override
  String get catDialogTitleEdit => 'Modifica categoria';

  @override
  String get catFieldNameLabel => 'Nome categoria';

  @override
  String get catFieldNameHint => 'es. Lavoro';

  @override
  String get catSectionIcon => 'Icona';

  @override
  String get catSectionColor => 'Colore';

  @override
  String get catDeleteTitle => 'Elimina categoria';

  @override
  String catDeleteContent(String name) {
    return 'Eliminare la categoria “$name”? Gli elementi di questa categoria resteranno senza categoria.';
  }

  @override
  String get genTitle => 'Generatore';

  @override
  String get genCopiedSnack => 'Copiato · si cancella tra 30 s';

  @override
  String get genGeneratedLabel => 'Generata';

  @override
  String genWordCount(int count) {
    return '$count parole';
  }

  @override
  String genEntropyHint(int chars, int bits) {
    return '$chars caratteri · entropia $bits bit';
  }

  @override
  String get genStrengthLabel => 'Sicurezza';

  @override
  String get genModeRandom => 'Casuale';

  @override
  String get genModePassphrase => 'Passphrase';

  @override
  String get genModePassword => 'Password';

  @override
  String get genModePin => 'PIN';

  @override
  String get genLength => 'Lunghezza';

  @override
  String get genWords => 'Parole';

  @override
  String get genUppercase => 'Maiuscole';

  @override
  String get genLowercase => 'Minuscole';

  @override
  String get genDigits => 'Cifre';

  @override
  String get genSymbols => 'Simboli';

  @override
  String get genSeparatorLabel => 'Separatore';

  @override
  String get genSepHyphen => 'Trattino';

  @override
  String get genSepUnderscore => 'Trattino basso';

  @override
  String get genSepDot => 'Punto';

  @override
  String get genSepSpace => 'Spazio';

  @override
  String genHistoryTitle(int count) {
    return 'Recenti · $count';
  }

  @override
  String get genClearHistory => 'Cancella cronologia';

  @override
  String get genUsePassword => 'Usa';

  @override
  String get genUseTooltip => 'Usa questa password';

  @override
  String get genSheetTitle => 'Genera password';

  @override
  String get settingsAutoLockPickerTitle => 'BLOCCO AUTOMATICO';

  @override
  String get settingsTimeout30s => '30 secondi';

  @override
  String get settingsTimeout1m => '1 minuto';

  @override
  String get settingsTimeout5m => '5 minuti';

  @override
  String get settingsTimeout15m => '15 minuti';

  @override
  String get settingsTimeoutNever => 'Mai';

  @override
  String get settingsAutoLock => 'Blocco automatico';

  @override
  String get settingsHealthReport => 'Rapporto sulla salute';

  @override
  String get settingsChangeMasterPassword => 'Cambia password principale';

  @override
  String get settingsRebindBiometrics => 'Riconfigura la biometria';

  @override
  String get settingsChangePwdTitle => 'Cambia password principale';

  @override
  String get settingsChangePwdCurrentLabel => 'Password attuale';

  @override
  String get settingsChangePwdCurrentRequired =>
      'Inserisci la password attuale';

  @override
  String get settingsChangePwdNewLabel => 'Nuova password';

  @override
  String get settingsChangePwdConfirmLabel => 'Conferma nuova password';

  @override
  String get settingsChangePwdInputHint => 'Inserisci la password';

  @override
  String get settingsChangePwdSuccess => 'Password principale aggiornata';

  @override
  String get settingsBackupFolder => 'Cartella di backup';

  @override
  String get settingsBackupNow => 'Esegui backup ora';

  @override
  String get settingsResetToDefaultFolder => 'Ripristina cartella predefinita';

  @override
  String get settingsCompleteIosSetup => 'Completa la configurazione iOS';

  @override
  String get settingsBackupNowUnlockFirst => 'Prima sblocca la cassaforte';

  @override
  String get settingsBackupSuccess => 'Backup completato';

  @override
  String get settingsBackupFailed =>
      'Backup non riuscito. Controlla i permessi della cartella o la connessione al cloud';

  @override
  String get settingsAutoBackupDirSet =>
      'Cartella di backup impostata. Backup automatico iOS attivato';

  @override
  String get settingsAutoBackupDirSetGeneric => 'Cartella di backup impostata';

  @override
  String get settingsPickFolderDialogTitle => 'Seleziona la cartella di backup';

  @override
  String get settingsBackupDirCleared =>
      'Cartella predefinita ripristinata. Il backup automatico iOS va configurato di nuovo';

  @override
  String get settingsBackupDirClearedGeneric =>
      'Cartella di backup predefinita ripristinata';

  @override
  String get settingsSandboxWarningTitle =>
      'Attenzione: la cartella è nella sandbox dell’app';

  @override
  String get settingsSandboxWarningContent =>
      'La cartella selezionata si trova nella sandbox di questa app. Disinstallando o reinstallando l’app, tutti i file di backup verranno eliminati definitivamente.\n\nScegli una cartella esterna all’app, ad esempio:\n• macOS: ~/Documents, un disco esterno, iCloud Drive\n• Android: Download, Documents o una cartella pubblica sulla scheda SD\n• iOS: usa l’app File per scegliere una cartella in iCloud Drive o fuori dall’app\n\nUsare comunque questa cartella?';

  @override
  String get settingsSandboxWarningUseAnyway => 'Usa comunque';

  @override
  String get settingsIosAutoBackupSetupTitle =>
      'Attiva il backup automatico iOS';

  @override
  String get settingsIosAutoBackupSetupContent =>
      'Per evitare che il sistema svuoti la cartella Documenti predefinita quando l’app viene disinstallata o reinstallata, il backup automatico iOS richiede una configurazione una tantum.\n\nScegli una delle opzioni:\n1. Seleziona una cartella fuori dalla sandbox dell’app (consigliato iCloud Drive)\n2. Attiva il backup su iCloud Drive';

  @override
  String get settingsIosAutoBackupSetupEnableIcloud => 'Attiva iCloud';

  @override
  String get settingsIosAutoBackupSetupChooseFolder => 'Scegli cartella';

  @override
  String get iosBackupWirelessDataNote =>
      'Dopo aver scelto una cartella, iOS potrebbe chiederti se consentire i dati wireless. Il sistema lo mostra quando accede alla cartella; il backup viene scritto solo nella cartella che hai scelto e questo passaggio non richiede una connessione di rete.';

  @override
  String get settingsBannerIosNotConfigured =>
      'Il backup automatico iOS non è attivo. Prima devi selezionare una cartella fuori dalla sandbox dell’app o attivare il backup sul cloud.';

  @override
  String get settingsBannerAndroidDefault =>
      'Se non configuri una cartella, il backup automatico viene scritto in “PasswordVault Backups” nella cartella Download di sistema, che resta anche dopo la disinstallazione. Va perso se il telefono viene smarrito o ripristinato alle impostazioni di fabbrica, quindi copia ogni tanto i file di backup su un computer o un cloud.';

  @override
  String get settingsBannerIosCloudOnly =>
      'Su iOS, il backup automatico locale richiede di selezionare una cartella esterna tramite l’app File. Al momento è attivo solo il backup sul cloud; valuta di selezionare anche una cartella esterna come secondo livello di protezione.';

  @override
  String get settingsBannerDefault =>
      'Se non configuri una cartella, il backup viene scritto nella posizione predefinita. Ti consigliamo di attivare anche il backup sul cloud o di scegliere una cartella fuori dall’app.';

  @override
  String get settingsBannerSandboxWarning =>
      '⚠ La cartella di backup attuale è nella sandbox dell’app. Disinstallando o reinstallando l’app, tutti i backup verranno eliminati. Passa a una cartella fuori dalla sandbox o attiva il backup sul cloud.';

  @override
  String get settingsBackupDirDetailNotConfigured => 'Non configurata';

  @override
  String get settingsBackupDirDetailNoLocalFolder =>
      'Nessuna cartella locale selezionata';

  @override
  String get settingsBackupDirDetailDefault => 'Predefinita';

  @override
  String get settingsBackupDirDetailLoading => 'Caricamento…';

  @override
  String get settingsICloudUploaded => 'L’ultimo backup è su iCloud';

  @override
  String get settingsICloudUploading =>
      'Salvato su questo dispositivo, in attesa di caricamento';

  @override
  String get settingsICloudQuotaExceeded =>
      'iCloud è pieno. Ultimo backup non caricato';

  @override
  String get settingsICloudUploadFailed =>
      'Impossibile caricare l’ultimo backup';

  @override
  String get settingsICloudBackupMissing =>
      'Ultimo backup mancante. Esegui il backup ora';

  @override
  String get settingsICloudBackup => 'Backup su iCloud Drive';

  @override
  String get settingsICloudUnavailableHint =>
      'Non disponibile. Attiva iCloud Drive nelle Impostazioni di iOS, poi torna qui';

  @override
  String get settingsICloudUnavailable =>
      'iCloud non è disponibile. Assicurati di aver eseguito l’accesso a iCloud e di aver attivato iCloud Drive. Se continua a non funzionare, questa build non ha accesso a iCloud: usa invece una cartella di backup.';

  @override
  String get settingsICloudEnabled => 'Backup su iCloud Drive attivato';

  @override
  String get settingsICloudDisabledIosWarning =>
      'Backup su iCloud Drive disattivato. Il backup automatico iOS è ora in pausa';

  @override
  String get settingsICloudDisabled => 'Backup su iCloud Drive disattivato';

  @override
  String get settingsGDriveSignInCanceled => 'Accesso a Google non completato';

  @override
  String get settingsGDrivePermissionNeeded =>
      'Accesso a Drive non concesso. Riprova e seleziona la casella Google Drive nella pagina di Google';

  @override
  String get settingsGDrivePermissionMissing =>
      'Nessun accesso a Drive. Tocca per consentirlo di nuovo';

  @override
  String get settingsGDriveQuotaExceeded =>
      'Google Drive è pieno. Ultimo backup non caricato';

  @override
  String get settingsGDriveOffline =>
      'Impossibile raggiungere Google. Controlla la connessione';

  @override
  String get settingsGDriveUploadFailed =>
      'L’ultima richiesta a Google Drive non è riuscita. Tocca “Esegui backup ora” per riprovare';

  @override
  String get settingsGDriveDisabledIosWarning =>
      'Backup su Google Drive disattivato. Il backup automatico iOS è ora in pausa';

  @override
  String get settingsGDriveBackup => 'Backup su Google Drive';

  @override
  String get settingsGDriveConnected => 'Connesso';

  @override
  String get settingsGDriveSignInRequired => 'Accesso a Google necessario';

  @override
  String get settingsGDriveSignInFailed =>
      'Accesso a Google non riuscito. Riprova';

  @override
  String get settingsGDriveEnabled => 'Backup su Google Drive attivato';

  @override
  String get settingsGDriveDisabled => 'Backup su Google Drive disattivato';

  @override
  String get settingsExportEncryptedBackup => 'Esporta backup crittografato';

  @override
  String get settingsImportBackup => 'Importa da file .pvbak';

  @override
  String get settingsExportBackupHint =>
      'Protetto dalla tua password principale attuale';

  @override
  String get settingsImportBackupHint =>
      'Serve la password principale in uso al momento del backup';

  @override
  String get settingsImportBitwarden => 'Importa da CSV di Bitwarden';

  @override
  String get settingsExportCsv => 'Esporta come CSV';

  @override
  String get settingsExportCsvTitle => 'Esporta CSV in chiaro';

  @override
  String get settingsExportCsvContent =>
      'Il file CSV conterrà tutte le password in chiaro (inclusi nome utente, password e chiave TOTP).\n\nFallo solo in un ambiente sicuro. Elimina il file subito dopo l’esportazione e non trasmetterlo tramite canali non sicuri.';

  @override
  String get settingsExportCsvConfirm => 'Esporta';

  @override
  String get settingsExportSubject => 'Esportazione CSV di Keystow';

  @override
  String get settingsExportJson => 'Esporta come JSON';

  @override
  String get settingsExportJsonSubtitle =>
      'Include carte e identità; può essere reimportato';

  @override
  String get settingsExportJsonContent =>
      'Il file JSON conterrà ogni elemento in chiaro: nomi utente, password, chiavi TOTP, numeri e codici di sicurezza delle carte, identità e note.\n\nFallo solo in un ambiente sicuro. Elimina il file subito dopo l’esportazione e non trasmetterlo tramite canali non sicuri.';

  @override
  String get settingsExportJsonNotIncluded =>
      'Gli elementi nel Cestino e le icone personalizzate non sono inclusi. Per trasferire tutto su un nuovo dispositivo, usa un backup crittografato.';

  @override
  String get settingsExportJsonSubject => 'Esportazione JSON di Keystow';

  @override
  String settingsExportFailed(String error) {
    return 'Esportazione non riuscita: $error';
  }

  @override
  String get settingsImportModeTitle => 'Scegli la modalità di importazione';

  @override
  String get settingsImportModeContent =>
      'Ripristina sovrascrivendo: gli elementi del backup sovrascrivono i dati esistenti; gli elementi presenti solo nella cassaforte attuale vengono mantenuti.\n\nUnisci aggiungendo: vengono importati solo gli elementi non ancora presenti nella cassaforte; quelli esistenti vengono saltati.';

  @override
  String get settingsImportModeAppend => 'Unisci aggiungendo';

  @override
  String get settingsImportModeOverwrite => 'Ripristina sovrascrivendo';

  @override
  String get settingsImportPasswordTitle =>
      'Inserisci la password principale del backup';

  @override
  String get settingsImportPasswordLabel => 'Password principale';

  @override
  String get settingsImportOk => 'OK';

  @override
  String get settingsImportReadFileFailed => 'Impossibile leggere il file';

  @override
  String get settingsImportUnlockFirst => 'Prima sblocca la cassaforte';

  @override
  String get settingsImportProgress => 'Importazione…';

  @override
  String settingsImportProgressCount(int current, int total) {
    return '$current / $total elementi';
  }

  @override
  String get settingsImportAnalyzing => 'Analisi del file…';

  @override
  String settingsImportBitwardenFailed(String error) {
    return 'Importazione non riuscita: $error';
  }

  @override
  String settingsImportSuccess(
      int added, String replaced, String skipped, String errors) {
    return 'Backup ripristinato: $added aggiunti$replaced$skipped$errors';
  }

  @override
  String settingsImportSuccessReplaced(int n) {
    return ', $n sovrascritti';
  }

  @override
  String settingsImportSuccessSkipped(int n) {
    return ', $n saltati';
  }

  @override
  String settingsImportSuccessErrors(int n) {
    return ', $n non riusciti';
  }

  @override
  String settingsImportBitwardenSuccess(
      int imported, String skipped, String errors) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported elementi importati$skipped$errors',
      one: '1 elemento importato$skipped$errors',
    );
    return '$_temp0';
  }

  @override
  String get settingsVersionTitle => 'Versione';

  @override
  String vaultDetailTimeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min fa',
      one: '1 min fa',
    );
    return '$_temp0';
  }

  @override
  String vaultDetailTimeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ore fa',
      one: '1 ora fa',
    );
    return '$_temp0';
  }

  @override
  String routerLoadFailed(String error) {
    return 'Caricamento non riuscito: $error';
  }

  @override
  String get routerItemNotFound => 'L’elemento non esiste o è stato eliminato';

  @override
  String routerPageNotFound(String error) {
    return 'Pagina non trovata: $error';
  }

  @override
  String get brandCatPopular => 'Popolari';

  @override
  String get brandCatCnSocial => 'Social e messaggi (Cina)';

  @override
  String get brandCatCnShopping => 'Shopping e servizi (Cina)';

  @override
  String get brandCatCnFinance => 'Finanza (Cina)';

  @override
  String get brandCatGlobalTech => 'Tecnologia globale';

  @override
  String get brandCatGlobalSocial => 'Messaggistica globale';

  @override
  String get brandCatGlobalFinance => 'Finanza globale';

  @override
  String get brandCatGlobalShopping => 'Shopping globale';

  @override
  String get brandCatGlobalMedia => 'Streaming e notizie';

  @override
  String get brandCatTravel => 'Viaggi';

  @override
  String get brandCatFood => 'Cibo e consegne';

  @override
  String get brandCatCloud => 'Cloud';

  @override
  String get brandCatEmail => 'Email';

  @override
  String get brandCatGaming => 'Giochi';

  @override
  String get brandCatSecurity => 'Sicurezza e strumenti';

  @override
  String get vaultErrorSetupFailed =>
      'Inizializzazione della cassaforte non riuscita, riprova';

  @override
  String get vaultErrorUnlockUnknown =>
      'Errore della cassaforte, riprova più tardi';

  @override
  String get vaultErrorBiometricFailed =>
      'Sblocco biometrico non riuscito, usa la password principale';

  @override
  String get vaultEditDraftRestored =>
      'Ripristinate le modifiche non salvate prima del blocco della cassaforte';

  @override
  String get vaultErrorBiometricNeedsPassword =>
      'Questo aggiornamento richiede un unico sblocco con la password principale. Dopo, lo sblocco biometrico funzionerà di nuovo.';

  @override
  String get vaultErrorOldPasswordWrong => 'La password attuale non è corretta';

  @override
  String get vaultErrorSaveNewMasterFailed =>
      'Impossibile salvare la nuova password principale';

  @override
  String get vaultErrorChangeMasterRollbackFailed =>
      'Modifica della password principale non riuscita e ripristino dello stato precedente incompleto: controlla subito i dati';

  @override
  String get vaultErrorChangeMasterRolledBack =>
      'Modifica della password principale non riuscita, i dati sono stati riportati allo stato precedente';

  @override
  String get vaultErrorBackupCorrupted =>
      'Il file di backup è danneggiato o non è un backup supportato';

  @override
  String get authLockBiometricReason =>
      'Verifica la tua identità per sbloccare la cassaforte';

  @override
  String get settingsExportShareSubject => 'Backup di Keystow';

  @override
  String get vaultDetailOpenUrlFailed => 'Impossibile aprire questo link';

  @override
  String get vaultEditLabelUrl => 'URL';

  @override
  String get vaultEditLabelTotp => 'TOTP';

  @override
  String get vaultEditLabelCvv => 'CVV';

  @override
  String get vaultTotpUnsupportedCode =>
      'Questo codice QR non è supportato. Scansiona un codice TOTP di autenticazione a due fattori.';

  @override
  String get catNameRequired => 'Inserisci un nome per la categoria';

  @override
  String get catNameDuplicate => 'Esiste già una categoria con questo nome';

  @override
  String catDeleteFailed(String error) {
    return 'Eliminazione non riuscita: $error';
  }

  @override
  String settingsBannerLastBackupFailed(String targets) {
    return '⚠ L’ultimo backup non è riuscito ($targets), quindi le modifiche recenti potrebbero non essere incluse in nessun backup. Controlla il permesso della cartella di backup o la connessione al cloud, poi tocca “Esegui backup ora” per riprovare.';
  }

  @override
  String get settingsExportCsvNotIncluded =>
      'Carte, identità ed elementi nel Cestino non sono inclusi, perché il formato CSV di Bitwarden non li supporta.';

  @override
  String get settingsBackupDirInsideApp =>
      'Non puoi usare la cartella dell’app: i backup lì vengono eliminati quando l’app viene disinstallata. Scegli iCloud Drive o un’altra cartella in Sul mio iPhone.';

  @override
  String settingsImportInterrupted(int imported, int total) {
    return 'L’importazione è stata interrotta dal blocco automatico: importati $imported su $total righe. Importa di nuovo lo stesso file per completarla; gli elementi già importati verranno saltati.';
  }

  @override
  String get settingsImportBackupInterrupted =>
      'Il ripristino è stato interrotto dal blocco automatico e non è stato completato. Importa di nuovo.';

  @override
  String get vaultEditAddCustomField => 'Aggiungi campo personalizzato';

  @override
  String get vaultEditCustomFieldNameHint => 'Nome campo';

  @override
  String get vaultEditCustomFieldValueHint => 'Valore';

  @override
  String get vaultEditExpMonthInvalid =>
      'Il mese di scadenza deve essere tra 1 e 12';

  @override
  String get vaultEditExpYearInvalid =>
      'L’anno di scadenza deve avere 2 o 4 cifre';

  @override
  String get vaultEditKeyboardNext => 'Avanti';

  @override
  String get vaultEditKeyboardDone => 'Fine';

  @override
  String get settingsRebindBiometricsDone =>
      'Lo sblocco biometrico è stato configurato di nuovo';

  @override
  String get bioPromptTitle => 'Verifica la tua identità';

  @override
  String get bioPromptHint => 'Verifica i tuoi dati biometrici';

  @override
  String get bioNotRecognized => 'Non riconosciuto. Riprova.';

  @override
  String get bioSuccess => 'Verificato';

  @override
  String get bioRequiredTitle => 'Biometria necessaria';

  @override
  String get bioScreenLockRequiredTitle => 'Blocco schermo necessario';

  @override
  String get bioScreenLockSetupDescription =>
      'Imposta prima un blocco schermo nelle impostazioni di sistema.';

  @override
  String get bioGoToSettings => 'Vai alle impostazioni';

  @override
  String get bioGoToSettingsDescription =>
      'Su questo dispositivo non sono registrati dati biometrici. Aggiungili nelle impostazioni di sistema.';

  @override
  String get bioLockedOut =>
      'La biometria è stata bloccata dopo troppi tentativi non riusciti. Blocca il dispositivo e sbloccalo con il codice per usarla di nuovo.';

  @override
  String get commonErrorGeneric => 'Si è verificato un problema. Riprova.';

  @override
  String get vaultErrorBackupWrongPassword => 'Password del backup errata';

  @override
  String get vaultErrorBackupNewerVersion =>
      'Questo backup è stato creato da una versione più recente dell’app. Aggiorna prima l’app.';

  @override
  String get lockForgotPasswordLink => 'Password principale dimenticata?';

  @override
  String get lockForgotTitle => 'Hai dimenticato la password principale';

  @override
  String get lockForgotNoRecoveryTitle =>
      'La password principale non può essere recuperata';

  @override
  String get lockForgotNoRecoveryBody =>
      'Solo tu conosci la tua password principale. L’app non la memorizza né la carica, e lo sviluppatore non può vederla né reimpostarla. Senza di essa, la cassaforte su questo dispositivo non può essere aperta.';

  @override
  String get lockForgotRestoreTitle =>
      'Puoi cancellare i dati e ripristinare da un backup';

  @override
  String get lockForgotRestoreBody =>
      'Se hai fatto un backup, cancella i dati su questo dispositivo (disinstalla e reinstalla l’app; su Android puoi anche cancellare i dati dell’app nelle impostazioni di sistema), crea una nuova cassaforte, poi ripristina dal backup. Tutto ciò che su questo dispositivo non era incluso in un backup andrà perso.';

  @override
  String get lockForgotBackupTitle =>
      'Per ripristinare un backup serve la password principale con cui è stato creato';

  @override
  String get lockForgotBackupBody =>
      'Un backup è crittografato con la password principale in uso al momento della sua creazione, e ti serve quella password per ripristinarlo. Se il backup è stato creato con la password che hai dimenticato, non potrà essere ripristinato nemmeno lui.';

  @override
  String get lockForgotBack => 'Torna allo sblocco';

  @override
  String get lockShowPassword => 'Mostra password';

  @override
  String get lockHidePassword => 'Nascondi password';

  @override
  String get setupNoRecoveryTitle => 'Ricorda la tua password principale';

  @override
  String get setupNoRecoveryBody =>
      'La password principale non può essere recuperata né reimpostata. Se la dimentichi, non potrai aprire né la cassaforte né i backup crittografati con essa. Scrivila e conservala in un luogo sicuro.';

  @override
  String get setupWeakTitle => 'Questa password principale è debole';

  @override
  String get setupWeakBody =>
      'Questa password principale è facile da indovinare: chiunque ottenga il tuo dispositivo o un file di backup può provare password offline tutte le volte che vuole. Usa 12 o più caratteri mescolando maiuscole e minuscole, numeri e simboli, oppure alcune parole casuali.';

  @override
  String get setupWeakUseAnyway => 'Usa comunque';

  @override
  String get setupWeakChange => 'Cambiala';

  @override
  String get setupHaveBackup => 'Hai un backup? Ripristinalo';

  @override
  String get appErrorTitle => 'Qualcosa è andato storto';

  @override
  String get appErrorBody =>
      'Questa parte della schermata non può essere mostrata. Torna indietro e riprova; se succede ancora, riavvia l’app.';

  @override
  String get settingsLastBackupLocal => 'Ultimo backup locale';

  @override
  String get settingsLastBackupICloud => 'Ultimo backup su iCloud';

  @override
  String get settingsLastBackupGDrive => 'Ultimo backup su Google Drive';

  @override
  String get settingsLastBackupNever => 'Mai';

  @override
  String get settingsBackupLocalFailed =>
      'Backup locale non riuscito. Controlla i permessi della cartella di backup.';

  @override
  String get settingsBackupICloudFailed =>
      'Backup su iCloud non riuscito. Controlla l’accesso a iCloud e lo spazio disponibile.';

  @override
  String get settingsBackupGDriveFailed =>
      'Backup su Google Drive non riuscito. Il motivo è indicato nella riga Google Drive delle Impostazioni.';

  @override
  String get settingsBackupTargetLocal => 'locale';

  @override
  String get settingsBackupTargetSeparator => ', ';

  @override
  String get settingsBackupUpToDate =>
      'Nulla è cambiato dall’ultimo backup. È aggiornato.';

  @override
  String get settingsBackupInProgress => 'Backup in corso…';

  @override
  String get settingsGDriveSessionExpired =>
      'Disconnesso. Tocca per accedere di nuovo';

  @override
  String get settingsGDriveChecking => 'Verifica in corso…';

  @override
  String settingsBackupAfterSetup(String setting, String result) {
    return '$setting. $result';
  }

  @override
  String restoreBackupInfo(String time, int count) {
    return 'Backup del $time\n$count elementi';
  }

  @override
  String restoreBackupInfoTrash(int n) {
    return ' ($n nel Cestino)';
  }

  @override
  String get restoreBackupTimeUnknown => 'data sconosciuta';

  @override
  String get restoreWrongPasswordRetry =>
      'Password errata. Inserisci la password principale in uso quando è stato creato questo backup.';

  @override
  String restoreFailedTitlesTitle(int n) {
    return 'Elementi non ripristinati: $n';
  }

  @override
  String restoreFailedTitlesMore(int n) {
    return '…e altri $n';
  }

  @override
  String get restoreTitle => 'Ripristina da backup';

  @override
  String get restoreIntro =>
      'Scegli un backup da ripristinare. Ti servirà la password principale in uso quando è stato creato il backup.';

  @override
  String get restoreNoVaultTitle => 'Crea prima una cassaforte';

  @override
  String get restoreNoVaultBody =>
      'Per ripristinare serve una cassaforte in cui farlo. Imposta prima una password principale, poi vai in Impostazioni › Ripristina da backup e scegli il tuo backup.\n\nDurante il ripristino inserirai la password principale in uso quando è stato creato il backup. La nuova cassaforte può usare la stessa password principale o una nuova.';

  @override
  String get restoreNoVaultAction => 'Imposta password principale';

  @override
  String get restoreSectionLocal => 'Cartella di backup';

  @override
  String get restoreSectionICloud => 'iCloud Drive';

  @override
  String get restoreEmpty => 'Nessun backup trovato';

  @override
  String get restoreEmptyReinstallHint =>
      'Se hai reinstallato l’app, i backup precedenti sono ancora su questo telefono: è Android che non permette all’app di elencarli. Tocca “Scegli un altro file di backup…” qui sotto e seleziona il file più recente in Download › PasswordVault Backups.';

  @override
  String get restoreLoadFailed => 'Impossibile caricare i backup';

  @override
  String get restoreSignInRequired =>
      'Accedi di nuovo a Google Drive per vedere i backup';

  @override
  String get restoreGoogleSignIn =>
      'Accedi a Google per vedere i backup su Drive';

  @override
  String get restoreTapToSignIn => 'Tocca per accedere';

  @override
  String get restoreTapToRetry => 'Tocca per riprovare';

  @override
  String get restoreICloudEmptyHint =>
      'Su un telefono nuovo o inizializzato, iCloud potrebbe impiegare un po’ a mostrarli. Tocca per controllare di nuovo';

  @override
  String get restoreThisVault => 'Questa cassaforte';

  @override
  String get restoreOtherVault => 'Un’altra cassaforte';

  @override
  String get restorePickFile => 'Scegli un altro file di backup…';

  @override
  String get restoreReadFailed => 'Impossibile leggere questo backup';

  @override
  String get settingsRestoreFromBackup => 'Ripristina da backup';

  @override
  String get settingsTimeoutImmediate => 'Subito';

  @override
  String get settingsBiometricUnlock => 'Sblocco biometrico';

  @override
  String get settingsBiometricEnabled => 'Sblocco biometrico attivato';

  @override
  String get settingsBiometricDisabled => 'Sblocco biometrico disattivato';

  @override
  String get settingsAllowScreenshots => 'Consenti istantanee dello schermo';

  @override
  String get settingsAllowScreenshotsDetail =>
      'Se disattivato, l’app non può essere catturata in istantanee dello schermo o registrazioni schermo';

  @override
  String get settingsAutofill => 'Inserimento automatico';

  @override
  String get settingsAutofillOn => 'Attivo';

  @override
  String get settingsAutofillOff => 'Disattivato';

  @override
  String get settingsAutofillCopyCode => 'Copia codice di verifica';

  @override
  String get settingsAutofillCopyCodeDetail =>
      'Copia il codice attuale del login quando la password viene inserita automaticamente';

  @override
  String get settingsAutofillDialogTitle => 'Inserimento automatico password';

  @override
  String get settingsAutofillStatusOn =>
      'Questa app è il tuo servizio di compilazione automatica.';

  @override
  String get settingsAutofillStatusOff =>
      'Questa app non è ancora il tuo servizio di compilazione automatica. Sceglila nelle impostazioni di sistema.';

  @override
  String get settingsAutofillRequirements =>
      'Prima di usarla:\n1. Attiva qui nelle Impostazioni lo sblocco biometrico: lo userai per confermare prima di ogni compilazione.\n2. Per un’app (non un sito web), aggiungi all’elemento il suo indirizzo nella forma androidapp://nome pacchetto, ad esempio androidapp://com.example.app.\n3. In Chrome, apri Impostazioni › Servizi di compilazione automatica e scegli “Compilazione automatica tramite un altro servizio”.\n\nQuando una pagina indica il campo del codice di verifica, Keystow può compilare anche il codice.';

  @override
  String get settingsAutofillStatusOnIos =>
      'Keystow è attivo in Inserimento automatico e password.';

  @override
  String get settingsAutofillStatusOffIos =>
      'Non ancora attivo. Vai in Impostazioni › Generali › Inserimento automatico e password e attiva Keystow.';

  @override
  String get settingsAutofillRequirementsIos =>
      'Come si usa: in un modulo di accesso in Safari o in un’altra app, tocca il suggerimento sopra la tastiera, oppure tocca Password e scegli Keystow, poi sblocca con Face ID o con la password principale.\nAggiungi l’indirizzo del sito web a un login perché compaia come suggerimento per quel sito.\nSu iOS 18 o versioni successive, Keystow può inserire anche i codici di verifica dei login che ne hanno uno.';

  @override
  String get settingsAutofillOpenSettings => 'Apri impostazioni di sistema';

  @override
  String get settingsExportBackupNote =>
      'Questo backup è protetto con la tua password principale attuale. Ti servirà quella password per ripristinarlo, anche se in futuro cambi la password principale.';

  @override
  String get settingsExportBackupContinue => 'Esporta';

  @override
  String get settingsChangePwdSuccessOldBackups =>
      'Password principale aggiornata. Per ripristinare i backup creati prima di adesso serve ancora la vecchia password.';

  @override
  String get settingsImportCsv => 'Importa da un altro gestore di password';

  @override
  String get settingsImportCsvSources =>
      'Esportazioni da Bitwarden, 1Password, KeePass, LastPass, Enpass, Chrome, Safari e altri';

  @override
  String get settingsImportCsvUnrecognized =>
      'File non riconosciuto. Formati supportati: Bitwarden (CSV o JSON, incluso JSON protetto da password); 1Password (.1pux o CSV); KeePass / KeePassXC (.kdbx, XML o CSV); Enpass (JSON); Dashlane (lo zip esportato o i suoi file CSV); ed esportazioni CSV da LastPass, Proton Pass, NordPass, RoboForm, Chrome, Edge, Firefox e Safari.';

  @override
  String get settingsImportEncryptedFile =>
      'Questa esportazione di Bitwarden è crittografata con la chiave del tuo account e può essere aperta solo da quell’account Bitwarden. Esporta di nuovo da Bitwarden in formato .json, oppure .json crittografato con una password del file.';

  @override
  String get settingsImportFilePasswordBitwarden =>
      'Inserisci la password del file esportato';

  @override
  String get settingsImportFilePasswordKeePass =>
      'Inserisci la password principale di KeePass';

  @override
  String get settingsImportFilePasswordLabel => 'Password del file';

  @override
  String get settingsImportFileWrongPassword => 'Password errata. Riprova.';

  @override
  String get settingsImportKeePassWrongPassword =>
      'Password principale o file chiave errati. Riprova.';

  @override
  String get settingsImportKeyFile => 'File chiave';

  @override
  String get settingsImportKeyFileNone => 'Nessuno (facoltativo)';

  @override
  String get settingsImportKeyFileChoose => 'Scegli';

  @override
  String get settingsImportKeyFileRemove => 'Non usare un file chiave';

  @override
  String settingsImportUnsupportedFile(String detail) {
    return 'Questo file usa una versione o un metodo di crittografia non ancora supportati ($detail). Esportalo in XML o CSV dall’app originale e importa quel file.';
  }

  @override
  String get settingsBackupDirNotWritable =>
      'Impossibile scrivere in questa cartella. Scegline un’altra.';

  @override
  String get settingsIosStopLocalBackup =>
      'Interrompi il backup in questa cartella';

  @override
  String get settingsIosStopLocalBackupTitle =>
      'Interrompere il backup locale?';

  @override
  String get settingsIosStopLocalBackupContent =>
      'I backup automatici non verranno più scritti in questa cartella. I file di backup già presenti vengono mantenuti.';

  @override
  String get settingsIosStopLocalBackupNoCloud =>
      'Il backup su iCloud è disattivato, quindi i backup automatici si fermeranno finché non li configuri di nuovo.';

  @override
  String get settingsIosStopLocalBackupConfirm => 'Interrompi';

  @override
  String get settingsLicenses => 'Licenze open source';

  @override
  String get settingsFeedback => 'Feedback';

  @override
  String get settingsPrivacyPolicy => 'Informativa sulla privacy';

  @override
  String get settingsComingSoon => 'Prossimamente';

  @override
  String get settingsOpenLinkFailed => 'Impossibile aprire il link';

  @override
  String get vaultDetailSectionPasswordHistory => 'Cronologia password';

  @override
  String vaultDetailPasswordHistoryShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostra $count password precedenti',
      one: 'Mostra 1 password precedente',
    );
    return '$_temp0';
  }

  @override
  String get vaultDetailPasswordHistoryHide => 'Nascondi password precedenti';

  @override
  String vaultDetailPasswordHistoryEntry(String date) {
    return 'Sostituita: $date';
  }

  @override
  String get vaultListQuickCopyCopyTotpCode => 'Copia codice di verifica';

  @override
  String get vaultListQuickCopyLabelTotpCode => 'Codice di verifica';

  @override
  String get vaultListEmptyRestoreHint => 'Hai un backup? Ripristinalo';

  @override
  String vaultHealthReusedGroup(int count) {
    return '$count elementi usano questa password';
  }

  @override
  String get vaultTotpPermissionDeniedTitle =>
      'L’accesso alla fotocamera è disattivato';

  @override
  String get vaultTotpPermissionDeniedBody =>
      'Per la scansione serve la fotocamera. Consenti l’accesso alla fotocamera per questa app nelle impostazioni di sistema, oppure inserisci la chiave a mano.';

  @override
  String get vaultTotpCameraErrorTitle => 'Fotocamera non disponibile';

  @override
  String get vaultTotpCameraErrorBody =>
      'Impossibile avviare la fotocamera. Puoi inserire la chiave a mano.';

  @override
  String get vaultTotpOpenSettings => 'Apri Impostazioni';

  @override
  String get vaultTotpOpenSettingsFailed =>
      'Impossibile aprire le impostazioni di sistema. Attiva l’accesso alla fotocamera per questa app nelle impostazioni di sistema.';

  @override
  String get vaultA11yShow => 'Mostra';

  @override
  String get vaultA11yHide => 'Nascondi';

  @override
  String get vaultA11yOpenUrl => 'Apri sito web';

  @override
  String get vaultA11yFavorite => 'Aggiungi ai Preferiti';

  @override
  String get vaultA11yUnfavorite => 'Rimuovi dai Preferiti';

  @override
  String get vaultA11ySearch => 'Cerca';

  @override
  String get vaultA11yLock => 'Blocca cassaforte';

  @override
  String get vaultA11yBack => 'Indietro';

  @override
  String get vaultA11yGeneratePassword => 'Genera password';

  @override
  String get vaultA11yNewItem => 'Nuovo elemento';

  @override
  String get vaultA11yScanQr => 'Scansiona codice QR';

  @override
  String get vaultA11yRemove => 'Rimuovi';

  @override
  String get catA11yReorder => 'Trascina per riordinare';

  @override
  String vaultListBackupFailingBanner(int count) {
    return 'Il backup non è riuscito $count volte di seguito. Tocca per controllare.';
  }

  @override
  String vaultListSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cerca in $count elementi',
      one: 'Cerca in 1 elemento',
      zero: 'Cerca',
    );
    return '$_temp0';
  }

  @override
  String get vaultListFilterFavorites => 'Preferiti';

  @override
  String vaultListHealthWeak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count password deboli',
      one: '1 password debole',
    );
    return '$_temp0';
  }

  @override
  String vaultListHealthReused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gruppi di password riutilizzate',
      one: '1 gruppo di password riutilizzate',
    );
    return '$_temp0';
  }

  @override
  String get vaultListRecentlyUsed => 'Usati di recente';

  @override
  String vaultA11yCopyPasswordOf(String title) {
    return 'Copia la password di $title';
  }

  @override
  String get vaultA11ySort => 'Ordina';

  @override
  String get vaultA11yRefresh => 'Aggiorna';

  @override
  String get vaultDetailTotpCode => 'Codice di verifica';

  @override
  String get settingsSectionVault => 'Cassaforte';

  @override
  String get settingsSectionBackupSync => 'Backup e sincronizzazione';

  @override
  String get settingsBackupLocalGroup => 'Su questo dispositivo';

  @override
  String get settingsBackupCloudGroup => 'Cloud';

  @override
  String get settingsDataTransfer => 'Importa ed esporta';

  @override
  String get genA11yHistory => 'Cronologia generazioni';

  @override
  String get settingsAppearance => 'Aspetto';

  @override
  String get appearanceTitle => 'Aspetto';

  @override
  String get themeModeSystem => 'Come il sistema';

  @override
  String get themeModeLight => 'Chiaro';

  @override
  String get themeModeDark => 'Scuro';

  @override
  String get navDevices => 'Devices';
}
