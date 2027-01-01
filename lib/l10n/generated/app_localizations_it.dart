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
  String get vaultDraftLossTitle => 'Hai modifiche non salvate';

  @override
  String get vaultDraftLossContent =>
      'Stavi modificando un elemento prima del blocco e non è stato salvato.\nSblocca per continuare a modificare. Se esci ora, le modifiche andranno perse.';

  @override
  String get vaultDraftLossStay => 'Non uscire';

  @override
  String get vaultDraftLossQuit => 'Esci comunque';

  @override
  String get vaultEditLeftoverTitle => 'Alcuni contenuti non verranno salvati';

  @override
  String get vaultEditLeftoverBody =>
      'Dopo il cambio di tipo non c’è posto per questi contenuti, che non verranno salvati:';

  @override
  String get vaultEditLeftoverSave => 'Salva comunque';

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
      'Backup in questa cartella interrotto. I backup automatici riprenderanno solo dopo una nuova configurazione';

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
  String settingsImportLostPasskeys(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Le passkey di $n elementi non sono state importate. Conserva la vecchia cassaforte, altrimenti potresti non riuscire più ad accedere a quegli account.',
      one:
          'La passkey di 1 elemento non è stata importata. Conserva la vecchia cassaforte, altrimenti potresti non riuscire più ad accedere a quell’account.',
    );
    return '$_temp0';
  }

  @override
  String settingsImportLostAttachments(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n elementi hanno allegati i cui file non sono stati importati. Conserva i file originali.',
      one:
          '1 elemento ha allegati i cui file non sono stati importati. Conserva i file originali.',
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
  String get vaultEditCustomFieldHide => 'Nascondi nei dettagli';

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
  String lockForgotBiometricBody(String item) {
    return 'Se il volto o l’impronta sbloccano ancora Keystow, sbloccalo prima, poi scegli “$item” nelle impostazioni. Potrai importare quel file in una nuova cassaforte. Non usare un backup crittografato: richiede la password principale che hai dimenticato.';
  }

  @override
  String get lockForgotRestoreTitle =>
      'Puoi cancellare i dati e ripristinare da un backup';

  @override
  String get lockForgotRestoreBody =>
      'Se hai fatto un backup, cancella i dati su questo dispositivo (disinstalla e reinstalla l’app; su Android puoi anche cancellare i dati dell’app nelle impostazioni di sistema), crea una nuova cassaforte, poi ripristina dal backup. Tutto ciò che su questo dispositivo non era incluso in un backup andrà perso.';

  @override
  String get lockForgotRestoreIosBody =>
      'Se il backup si trova nella cartella Keystow dell’app File, prima spostalo altrove. Disinstallando l’app viene eliminata anche quella cartella.';

  @override
  String get lockForgotDesktopTitle =>
      'Puoi creare una nuova cassaforte e ripristinare da un backup';

  @override
  String get lockForgotDesktopBody =>
      'Su questo computer, disinstallare l’app non cancella i tuoi dati. Se hai fatto un backup, esci completamente da Keystow, poi rinomina la cartella qui sotto e conservala. Non eliminarla. Riapri Keystow, crea una nuova cassaforte, poi ripristina dal backup. Ciò che non era incluso in un backup resta nella cartella rinominata, nel caso ricordassi la password principale.';

  @override
  String get lockForgotDesktopFolder => 'Cartella dei dati';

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
  String get restoreICloudSignIn => 'Accedi prima a iCloud';

  @override
  String get restoreICloudSignInHint =>
      'Accedi a iCloud e attiva iCloud Drive nelle Impostazioni di iOS, poi torna qui';

  @override
  String get restoreSwitchAccountTitle =>
      'Eseguire d’ora in poi il backup su questo account?';

  @override
  String restoreSwitchAccountContent(String email) {
    return '$email non è l’account usato dai backup automatici. Se scegli “Solo per ripristinare”, verrà disconnesso quando esci da questa pagina. I backup automatici restano sull’account precedente e riprenderanno solo quando accedi di nuovo a quell’account nelle impostazioni.';
  }

  @override
  String get restoreSwitchAccountKeep => 'Solo per ripristinare';

  @override
  String get restoreSwitchAccountUse => 'Backup su questo account';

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
  String get settingsBiometricWeakFace =>
      'Il riconoscimento del volto di questo telefono ha un livello di sicurezza basso e non può essere usato per lo sblocco né per il riempimento automatico. Aggiungi un’impronta nelle impostazioni di sistema.';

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
  String get settingsBackupInAppFolderTitle =>
      'Il backup è nella cartella Keystow';

  @override
  String get settingsBackupInAppFolderContent =>
      'Disinstallando l’app viene eliminata anche questa cartella. Sposta il backup altrove nell’app File.';

  @override
  String get settingsBackupInAppFolderOk => 'OK';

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
      'Il backup sul cloud è disattivato, quindi i backup automatici si fermeranno finché non li configuri di nuovo.';

  @override
  String get settingsIosStopLocalBackupConfirm => 'Interrompi';

  @override
  String get settingsIosLocalBackupStopped =>
      'Backup in questa cartella interrotto. Il backup sul cloud continua';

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
  String syncJoin(String a, String b) {
    return '$a, $b';
  }

  @override
  String get syncNameSeparator => ', ';

  @override
  String syncTimeToday(String time) {
    return 'oggi $time';
  }

  @override
  String syncTimeYesterday(String time) {
    return 'ieri $time';
  }

  @override
  String get syncedJustNow => 'sincronizzato adesso';

  @override
  String get syncLinkOffline => 'Non è su questa rete';

  @override
  String get syncLinkConnecting => 'Connessione in corso';

  @override
  String get syncLinkConnected => 'Connesso';

  @override
  String get syncLinkPeerLocked => 'Bloccato';

  @override
  String get syncLinkPeerTooOld => 'Keystow da aggiornare';

  @override
  String get syncLinkSelfTooOld => 'Aggiorna Keystow su questo dispositivo';

  @override
  String get syncLinkSyncing => 'Sincronizzazione';

  @override
  String syncHintPeerLocked(String name) {
    return '$name è bloccato. La sincronizzazione riprenderà dopo lo sblocco.';
  }

  @override
  String syncHintPeerTooOld(String name) {
    return '$name: aggiorna Keystow all’ultima versione su quel dispositivo.';
  }

  @override
  String get syncHintSelfTooOld =>
      'Aggiorna Keystow all’ultima versione su questo dispositivo.';

  @override
  String syncHintOffline(String name) {
    return 'Impossibile trovare $name. I due dispositivi devono essere sulla stessa rete Wi-Fi.';
  }

  @override
  String get syncUnnamedDevice => 'L’altro dispositivo';

  @override
  String get syncErrBadCodeTitle => 'Non è un codice di abbinamento';

  @override
  String get syncErrBadCodeBody =>
      'Scansiona il codice QR mostrato da Keystow sull’altro dispositivo.';

  @override
  String get syncErrExpiredTitle => 'Il codice QR è scaduto';

  @override
  String get syncErrExpiredBody =>
      'I codici QR valgono 2 minuti e si possono usare una sola volta. Generane uno nuovo sull’altro dispositivo e scansionalo.';

  @override
  String syncErrUnreachableTitle(String name) {
    return '$name non è raggiungibile';
  }

  @override
  String get syncErrUnreachableBody =>
      'I due dispositivi devono essere sulla stessa rete Wi-Fi. Le reti ospiti spesso isolano i dispositivi: prova con un’altra rete.';

  @override
  String get syncErrRejectedTitle => 'Abbinamento annullato';

  @override
  String syncErrRejectedBody(String name) {
    return '$name non ha confermato oppure la verifica dell’identità non è riuscita. Nessun dato è stato trasmesso.';
  }

  @override
  String get syncErrNotMergedTitle => 'Unione non eseguita';

  @override
  String syncErrNotMergedBody(String name) {
    return '$name ha annullato oppure la connessione si è interrotta. I dati trasmessi per l’anteprima non sono stati salvati e nessuna delle due casseforti è stata modificata.';
  }

  @override
  String get syncErrPeerTooOldTitle =>
      'Keystow non è aggiornato sull’altro dispositivo';

  @override
  String get syncErrSelfTooOldTitle =>
      'Keystow non è aggiornato su questo dispositivo';

  @override
  String get syncErrNoPermissionTitle => 'Nessun accesso alla rete locale';

  @override
  String get syncErrNoPermissionBody =>
      'Serve a Keystow per trovare gli altri tuoi dispositivi sulla stessa rete Wi-Fi. Attivalo nelle impostazioni di sistema.';

  @override
  String get syncErrFailedTitle => 'Abbinamento non completato';

  @override
  String get syncErrFailedBody =>
      'Si è verificato un problema. La cassaforte non è stata modificata. Riprova.';

  @override
  String get syncSendTooLong => 'Testo troppo lungo, massimo 100 KB';

  @override
  String get syncSendEmpty => 'Nessun testo negli appunti';

  @override
  String get syncSendOffline => 'Non inviato, l’altro dispositivo è offline';

  @override
  String get syncTitle => 'Dispositivi e sincronizzazione';

  @override
  String get syncNow => 'Sincronizza ora';

  @override
  String get syncNowFailed => 'Sincronizzazione non riuscita. Riprova';

  @override
  String get syncNowDone => 'Sincronizzato';

  @override
  String get syncOtherDevices => 'Altri dispositivi';

  @override
  String get syncPairedDevices => 'Dispositivi abbinati';

  @override
  String get syncClipboard => 'Appunti';

  @override
  String syncClipboardOnWith(String names) {
    return 'Attivo, con $names';
  }

  @override
  String get syncClipboardOnNone => 'Attivo, nessun dispositivo selezionato';

  @override
  String get syncClipboardOff => 'Non attivo';

  @override
  String get syncHowTitle => 'Come funziona';

  @override
  String get syncHowBody =>
      'Collega i due dispositivi alla stessa rete Wi-Fi, poi apri e sblocca Keystow su entrambi. Si sincronizzeranno automaticamente. I dati sono crittografati e inviati direttamente, mai attraverso un server.';

  @override
  String get syncScanToPair => 'Scansiona per abbinare';

  @override
  String get syncShowMyCode => 'Mostra il codice QR di questo telefono';

  @override
  String syncConflictsBanner(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n elementi modificati su entrambi i dispositivi',
      one: '1 elemento modificato su entrambi i dispositivi',
    );
    return '$_temp0';
  }

  @override
  String get syncEmptyTitle => 'Sincronizza con il computer';

  @override
  String get syncEmptyBody =>
      'La cassaforte e gli appunti si sincronizzano direttamente sulla stessa rete Wi-Fi. I dati sono crittografati e non passano mai da un server.';

  @override
  String get syncEmptyStep1 => 'Installa Keystow sul computer';

  @override
  String get syncEmptyStep1Body =>
      'Il computer e il telefono devono essere sulla stessa rete Wi-Fi';

  @override
  String get syncEmptyStep2Body => 'Sul computer appare un codice QR';

  @override
  String get syncEmptyStep3 => 'Scansionalo con questo telefono';

  @override
  String get syncEmptyStep3Body => 'Puoi abbinare così anche un altro telefono';

  @override
  String get syncUndoTitle => 'Annulla la prima unione';

  @override
  String get syncUndoConfirm => 'Annulla unione';

  @override
  String get syncUndoDone =>
      'Unione annullata. La cassaforte è tornata com’era prima';

  @override
  String get syncPausedTitle => 'La sincronizzazione è in pausa';

  @override
  String get syncPausedBody =>
      'Hai appena ripristinato la cassaforte da un backup. Scegli se modificare anche gli altri dispositivi.';

  @override
  String get syncPausedPush => 'Aggiorna anche gli altri dispositivi';

  @override
  String get syncPausedPushConfirm => 'Aggiorna';

  @override
  String get syncPausedOnlyHere => 'Ripristina solo questo dispositivo';

  @override
  String get syncPausedOnlyHereBody =>
      'Tutti gli abbinamenti verranno annullati e gli altri dispositivi resteranno come sono. Per sincronizzare di nuovo, dovrai ripetere l’abbinamento.';

  @override
  String get syncPausedOnlyHereConfirm => 'Annulla abbinamenti';

  @override
  String get syncProblemUnavailable =>
      'La sincronizzazione non è disponibile al momento. Chiudi Keystow e riaprilo. Se non basta, riavvia il dispositivo.';

  @override
  String get syncOpenSettings => 'Apri Impostazioni';

  @override
  String get syncOpenSettingsFailed =>
      'Impossibile aprire le impostazioni di sistema. Aprile tu e cerca Keystow';

  @override
  String get syncDeviceTitle => 'Dispositivo';

  @override
  String get syncConnect => 'Connetti';

  @override
  String get syncRename => 'Nome';

  @override
  String get syncRenameTitle => 'Rinomina';

  @override
  String get syncRenameNote =>
      'Cambia solo il nome che vedi su questo dispositivo.';

  @override
  String get syncVaultSwitch => 'Sincronizza cassaforte';

  @override
  String get syncVaultSwitchBody => 'Elementi, categorie, icone e Cestino';

  @override
  String get syncClipboardSwitch => 'Sincronizza appunti';

  @override
  String get syncClipboardSwitchBody =>
      'Invia e ricevi testo mentre Keystow è aperto';

  @override
  String get syncLastSync => 'Ultima sincronizzazione';

  @override
  String get syncLastSyncNever => 'Non ancora sincronizzato';

  @override
  String syncLastSyncCounts(int received, int sent) {
    return 'Modifiche ricevute: $received, inviate: $sent';
  }

  @override
  String get syncPairedAt => 'Abbinato';

  @override
  String syncPairedOn(String date) {
    return 'Abbinato il $date';
  }

  @override
  String syncNamePaired(String name, String date) {
    return '$name (abbinato il $date)';
  }

  @override
  String get syncPairedAtBody =>
      'Connessione crittografata, l’identità del dispositivo viene verificata ogni volta';

  @override
  String get syncRemoveNote =>
      'Dopo la rimozione la sincronizzazione si interrompe. I dati già presenti su quel dispositivo non vengono eliminati.';

  @override
  String get syncRemove => 'Rimuovi dispositivo';

  @override
  String syncRemoveTitle(String name) {
    return 'Rimuovere $name?';
  }

  @override
  String get syncRemoveConfirm => 'Rimuovi';

  @override
  String get syncTroubleLink => 'Non si connette?';

  @override
  String syncedAt(String time) {
    return 'sincronizzato: $time';
  }

  @override
  String syncedAgo(String time) {
    return 'sincronizzato $time';
  }

  @override
  String get syncScanTitle => 'Scansiona codice';

  @override
  String get syncScanHint =>
      'Inquadra il codice QR mostrato da Keystow sull’altro dispositivo';

  @override
  String get syncScanCameraDenied =>
      'Per la scansione serve la fotocamera. Consenti a Keystow di usarla nelle impostazioni di sistema.';

  @override
  String get syncScanCameraError =>
      'Impossibile avviare la fotocamera. In alternativa, mostra un codice QR su questo telefono e scansionalo con l’altro.';

  @override
  String get syncTorch => 'Torcia';

  @override
  String get syncPairTitle => 'Abbina';

  @override
  String get syncPairConnecting => 'Connessione in corso';

  @override
  String syncPairConnectingTo(String name) {
    return 'Connessione a $name';
  }

  @override
  String get syncPairKeepOpen =>
      'Non chiudere Keystow su nessuno dei due dispositivi.';

  @override
  String get syncPairTargetComputer => 'Computer da abbinare';

  @override
  String get syncPairTargetPhone => 'Telefono da abbinare';

  @override
  String get syncPairAfter => 'Dopo l’abbinamento';

  @override
  String get syncPairMergeTitle =>
      'Le casseforti dei due dispositivi verranno unite';

  @override
  String get syncPairMergeBody =>
      'In seguito, le modifiche si sincronizzano con tutti i dispositivi abbinati';

  @override
  String get syncPairMasterTitle =>
      'Ognuno mantiene la propria password principale';

  @override
  String get syncPairMasterBody =>
      'Cambiarla su un dispositivo non influisce sull’altro';

  @override
  String get syncPairSecureTitle => 'Trasmissione sempre crittografata';

  @override
  String get syncPairSecureBody =>
      'Gli altri sulla stessa rete Wi-Fi non possono vedere nulla';

  @override
  String get syncPairSameCode =>
      'L’altro dispositivo deve mostrare lo stesso numero';

  @override
  String get syncPairConfirmFace => 'Conferma con Face ID';

  @override
  String get syncPairConfirmTouch => 'Conferma con Touch ID';

  @override
  String get syncPairConfirmBiometric => 'Verifica l’identità e abbina';

  @override
  String get syncPairConfirmPassword => 'Conferma con password principale';

  @override
  String syncPairReason(String name) {
    return 'Verifica la tua identità per sincronizzare la cassaforte con $name';
  }

  @override
  String get syncPairNotVerified =>
      'Identità non verificata, nessun abbinamento effettuato';

  @override
  String get syncPairCodeTitle => 'I numeri coincidono?';

  @override
  String syncPairCodeBody(String name) {
    return 'Anche $name mostra 6 cifre. Continua solo se coincidono.';
  }

  @override
  String get syncPairCodeSame => 'Coincidono, conferma';

  @override
  String get syncPairCodeDifferent => 'Non coincidono';

  @override
  String syncPairWaiting(String name) {
    return 'In attesa di $name';
  }

  @override
  String get syncPairWaitingBody => 'Conferma sull’altro dispositivo.';

  @override
  String get syncMerging => 'Unione in corso';

  @override
  String syncMergingBody(String name) {
    return 'Unione della cassaforte con quella di $name in corso. Ci vorrà poco. Non chiudere Keystow.';
  }

  @override
  String syncDoneTitle(String name) {
    return 'Abbinato con $name';
  }

  @override
  String get syncDoneBody =>
      'D’ora in poi si sincronizzeranno automaticamente quando saranno sulla stessa rete Wi-Fi con Keystow aperto. Per 7 giorni puoi annullare questa unione in “Dispositivi e sincronizzazione”.';

  @override
  String get syncPairRescan => 'Scansiona di nuovo';

  @override
  String get syncPairNewCode => 'Nuovo codice QR';

  @override
  String get syncShowCodeTitle => 'Scansiona con l’altro telefono';

  @override
  String get syncShowCodeBody =>
      'Sull’altro telefono apri Keystow, vai in “Dispositivi e sincronizzazione” e tocca “Scansiona per abbinare”.';

  @override
  String syncShowCodeLeft(String time) {
    return 'Scade tra $time, utilizzabile una sola volta';
  }

  @override
  String get syncShowCodeA11y => 'Codice QR di abbinamento';

  @override
  String get syncMergeTitle => 'Unisci le casseforti';

  @override
  String syncMergeSummary(int local, String name, int remote, int total) {
    return 'Elementi: $local sul telefono, $remote su $name. Dopo l’unione saranno $total su entrambi.';
  }

  @override
  String get syncMergeGainPhone => 'Nuovi sul telefono';

  @override
  String get syncMergeGainComputer => 'Nuovi sul computer';

  @override
  String get syncMergeGainPeer => 'Nuovi sull’altro dispositivo';

  @override
  String get syncMergeSame => 'Uguali, verranno uniti';

  @override
  String get syncMergeSimilar => 'Possibili duplicati';

  @override
  String syncMergeSimilarCount(int n) {
    return '$n, tutti conservati';
  }

  @override
  String get syncMergeRemoved => 'Eliminati su un dispositivo';

  @override
  String get syncMergeRemovedBody =>
      'Gli elementi eliminati finiscono nel cestino di entrambi i dispositivi. Puoi ripristinarli per 30 giorni.';

  @override
  String get syncMergeRemovedPhone => 'Eliminato su questo telefono';

  @override
  String get syncMergeRemovedComputer => 'Eliminato su questo computer';

  @override
  String syncMergeRemovedPeer(String name) {
    return 'Eliminato su $name';
  }

  @override
  String get syncMergeKeep => 'Mantieni';

  @override
  String get syncMergeDiffPassword => 'password diversa';

  @override
  String get syncMergeDiffWebsite => 'sito web diverso';

  @override
  String get syncMergeDiffUsername => 'nome utente diverso';

  @override
  String get syncMergeSnapshot =>
      'Prima dell’unione, ogni dispositivo salva un’istantanea. Puoi annullare l’unione per 7 giorni.';

  @override
  String get syncMergeStart => 'Unisci';

  @override
  String get syncMergeLater => 'Non ora';

  @override
  String get syncClipToComputer => 'Invia al computer';

  @override
  String get syncClipToPhone => 'Invia al telefono';

  @override
  String get syncClipToDevices => 'Invia ad altri dispositivi';

  @override
  String get syncClipToHint =>
      'Poi incolla direttamente sull’altro dispositivo. Si cancella dopo 30 secondi';

  @override
  String get syncClipToComputerHint =>
      'Poi incolla direttamente sul computer. Si cancella dopo 30 secondi';

  @override
  String get syncClipAllDevices => 'Tutti i dispositivi online';

  @override
  String get syncClipPick => 'Invia a';

  @override
  String get syncClipPasteSend => 'Incolla e invia';

  @override
  String get syncClipRecent => 'Recenti';

  @override
  String get syncClipRecentNote => 'Cancellati al blocco';

  @override
  String get syncClipRecentEmpty => 'Ancora niente qui';

  @override
  String get syncClipClear => 'Cancella cronologia';

  @override
  String get syncClipThisPhone => 'Questo telefono';

  @override
  String get syncClipCopied => 'Copiato';

  @override
  String get syncClipLimit =>
      'Puoi inviare e ricevere solo mentre Keystow è aperto. È un limite del sistema del telefono.';

  @override
  String get syncClipSwitch => 'Sincronizzazione appunti';

  @override
  String get syncClipOffTitle => 'Trasferisci testo tra computer e telefono';

  @override
  String get syncClipOffBody =>
      'Il testo che copi sul computer arriva sul telefono quando Keystow è aperto. Toccalo per copiarlo. Sul telefono tocca “Incolla e invia”, poi incolla direttamente sul computer.';

  @override
  String get syncClipOffPrivacy =>
      'Trasmissione crittografata, solo tra i dispositivi abbinati, mai attraverso un server. I contenuti che altri gestori di password contrassegnano come nascosti non vengono inviati automaticamente.';

  @override
  String get syncClipChoose => 'Sincronizza con';

  @override
  String get syncClipNoPeer =>
      'Per inviare e ricevere testo, prima abbina un dispositivo.';

  @override
  String get syncSendTitle => 'Invia a un altro dispositivo';

  @override
  String get syncSendBody =>
      'Incolla direttamente sull’altro dispositivo. Si cancella automaticamente dopo 30 secondi.';

  @override
  String get syncSendPassword => 'Password';

  @override
  String get syncSendCode => 'Codice di verifica';

  @override
  String get syncSendUsername => 'Nome utente';

  @override
  String get syncSend => 'Invia';

  @override
  String syncSendTo(String name) {
    return 'Invia a $name';
  }

  @override
  String syncSendDone(String name) {
    return 'Inviato a $name, si cancella tra 30 secondi';
  }

  @override
  String get syncSendNothing =>
      'Questo elemento non ha password, codice di verifica o nome utente da inviare.';

  @override
  String get syncSendNoPeer => 'Ancora nessun dispositivo abbinato.';

  @override
  String get syncClose => 'Chiudi';

  @override
  String get syncTroubleComputer => 'Computer non raggiungibile';

  @override
  String get syncTroublePhone => 'Telefono non raggiungibile';

  @override
  String syncTroubleNotFound(String name) {
    return 'Impossibile trovare $name';
  }

  @override
  String get syncTroubleSteps => 'Controlla questi punti in ordine:';

  @override
  String get syncTroubleWifi => 'Usa la stessa rete Wi-Fi';

  @override
  String get syncTroubleWifiBody =>
      'Le reti ospiti spesso isolano i dispositivi';

  @override
  String get syncTroubleOpenComputer => 'Apri e sblocca Keystow sul computer';

  @override
  String get syncTroubleOpenComputerBody => 'In stop non può connettersi';

  @override
  String get syncTroubleOpenPhone =>
      'Apri e sblocca Keystow sull’altro telefono';

  @override
  String get syncTroubleOpenPhoneBody =>
      'Se passi a un’altra app, si disconnette';

  @override
  String get syncTroublePermission => 'Consenti l’accesso alla rete locale';

  @override
  String get syncTroublePermissionBody =>
      'Nelle impostazioni di sistema, trova Keystow e attivalo';

  @override
  String get syncTroubleRetry => 'Cerca di nuovo';

  @override
  String get syncTroubleManualComputer => 'Inserisci l’indirizzo del computer';

  @override
  String get syncTroubleManualPhone => 'Inserisci l’indirizzo del telefono';

  @override
  String syncTroubleStillNot(String name) {
    return '$name ancora non trovato';
  }

  @override
  String syncTroubleFound(String name) {
    return 'Connesso a $name';
  }

  @override
  String get syncAddressLabel => 'Indirizzo';

  @override
  String get syncAddressHint => 'Ad esempio 192.168.1.8';

  @override
  String get syncAddressBody =>
      'Lo trovi nelle impostazioni di rete dell’altro dispositivo.';

  @override
  String get syncAddressInvalid =>
      'Indirizzo non valido. Usa il formato 192.168.1.8 o 192.168.1.8:51234';

  @override
  String get syncAddressFailed =>
      'Impossibile connettersi a questo indirizzo. Controllalo e riprova';

  @override
  String get syncDesktopAdd => 'Aggiungi';

  @override
  String get syncDesktopIntro =>
      'Sincronizzazione diretta nella rete locale, senza passare da un server.';

  @override
  String get syncDesktopThisComputer => 'Questo computer';

  @override
  String get syncDesktopPaired => 'Abbinato';

  @override
  String get syncDesktopNearby => 'Computer nelle vicinanze';

  @override
  String get syncDesktopNotPaired => 'Non ancora abbinato';

  @override
  String syncDesktopItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n elementi',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String syncDesktopClipOn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Attivo, con $n dispositivi',
      one: 'Attivo, con 1 dispositivo',
    );
    return '$_temp0';
  }

  @override
  String get syncDesktopClipHintPhone =>
      'Il testo copiato qui arriva sul telefono quando Keystow è aperto';

  @override
  String get syncDesktopClipHintComputer =>
      'Copia su un computer e incolla direttamente sull’altro';

  @override
  String get syncDesktopClipNeedsMain =>
      'Funziona solo dopo aver attivato “Sincronizzazione appunti” a sinistra';

  @override
  String get syncDesktopSelfNameNote =>
      'È il nome che vedono gli altri tuoi dispositivi.';

  @override
  String get syncDesktopTroubleComputer =>
      'Apri e sblocca Keystow sull’altro computer';

  @override
  String get syncDesktopTroublePhone => 'Apri e sblocca Keystow sul telefono';

  @override
  String get syncDesktopAddPhone => 'Aggiungi un telefono';

  @override
  String get syncDesktopAddPhoneSub => 'Scansiona con Keystow sul telefono';

  @override
  String get syncDesktopStep1 => 'Apri Keystow sul telefono';

  @override
  String get syncDesktopStep2 =>
      'Vai in “Impostazioni” e scegli “Dispositivi e sincronizzazione”';

  @override
  String get syncDesktopStep3 =>
      'Tocca “Scansiona per abbinare” e inquadra il codice QR';

  @override
  String syncDesktopCodeLeft(String time) {
    return 'Il codice QR scade tra $time e può essere usato una sola volta.';
  }

  @override
  String get syncDesktopCodeExpired => 'Il codice QR è scaduto';

  @override
  String get syncDesktopNewCode => 'Nuovo codice';

  @override
  String syncDesktopPairWith(String name) {
    return 'Abbina con $name';
  }

  @override
  String get syncDesktopPairWithSub =>
      'Continua solo se i due computer mostrano lo stesso numero';

  @override
  String syncDesktopPairCheck(String name, String different) {
    return 'Guarda lo schermo di $name. Se i numeri sono diversi, un altro dispositivo si sta spacciando per quello: fai clic su “$different”.';
  }

  @override
  String get syncDesktopSameTouch => 'Coincidono, conferma con Touch ID';

  @override
  String get syncDesktopSamePassword =>
      'Coincidono, inserisci la password principale';

  @override
  String syncDesktopMergeSummary(
      int local, String name, int remote, int total) {
    return 'Elementi: $local su questo computer, $remote su $name. Dopo l’unione saranno $total su entrambi.';
  }

  @override
  String get syncDesktopMergeGainSelf => 'Nuovi su questo computer';

  @override
  String get syncDesktopDoneBody =>
      'D’ora in poi si sincronizzeranno automaticamente quando saranno sulla stessa rete Wi-Fi con Keystow aperto e sbloccato. Per 7 giorni puoi annullare questa unione in “Dispositivi”.';

  @override
  String get syncDesktopRetry => 'Riprova';

  @override
  String get syncDesktopClipSub =>
      'Copia su un dispositivo e incolla su un altro';

  @override
  String get syncDesktopClipMainHint =>
      'Automatico tra computer; sul telefono, con Keystow aperto';

  @override
  String get syncDesktopClipSkip => 'Ignora i contenuti nascosti';

  @override
  String get syncDesktopClipSkipHint =>
      'Ignora solo i contenuti contrassegnati come nascosti. Alcuni gestori di password non li contrassegnano, quindi le password copiate da lì vengono comunque inviate.';

  @override
  String get syncDesktopClipFooter =>
      'Solo testo. La cronologia resta solo in memoria, con un massimo di 20 voci.';

  @override
  String get syncDesktopClipBlocked =>
      'Il sistema impedisce a Keystow di leggere gli appunti';

  @override
  String get syncDesktopClipBlockedBody =>
      'In “Impostazioni di Sistema › Privacy e sicurezza › Incolla da altre app”, imposta Keystow su “Consenti”.';

  @override
  String syncDesktopClipNoDevice(String toggle) {
    return 'Nessun dispositivo la usa ancora. Scegli un dispositivo abbinato e attiva “$toggle”.';
  }

  @override
  String get syncDesktopOpenSettings => 'Apri Impostazioni di Sistema';

  @override
  String get syncDesktopConflictTitle => 'Modificati su entrambi';

  @override
  String get syncDesktopConflictSub => 'Modificato su entrambi i dispositivi';

  @override
  String get syncDesktopConflictSubLong =>
      'Questo elemento è stato modificato su entrambi i dispositivi mentre erano disconnessi';

  @override
  String get syncDesktopConflictIntro =>
      'Per ora viene usata la versione più recente. Sono mostrate solo le differenze:';

  @override
  String syncDesktopConflictCurrent(String time) {
    return '$time, in uso';
  }

  @override
  String get syncDesktopConflictKeep => 'Continua con questa';

  @override
  String get syncDesktopConflictUse => 'Usa questa';

  @override
  String get syncDesktopConflictBoth => 'Conserva entrambe';

  @override
  String get syncDesktopConflictNotePassword =>
      'La password che non scegli resta nella cronologia password e non va persa.';

  @override
  String syncDesktopConflictNoteOther(String both) {
    return 'La versione che non scegli non verrà conservata. Se le vuoi tutte e due, scegli “$both”.';
  }

  @override
  String get syncDesktopConflictEmpty => 'Vuoto';

  @override
  String get syncDesktopConflictDone => 'Tutto risolto';

  @override
  String get syncDesktopConflictDoneBody =>
      'Nessun elemento è stato modificato su entrambi i dispositivi.';

  @override
  String get syncDesktopConflictOtherField => 'Altri contenuti';

  @override
  String get shellMenuAbout => 'Informazioni su Keystow';

  @override
  String get shellMenuSettings => 'Impostazioni…';

  @override
  String get shellMenuServices => 'Servizi';

  @override
  String get shellMenuHide => 'Nascondi Keystow';

  @override
  String get shellMenuHideOthers => 'Nascondi altre';

  @override
  String get shellMenuShowAll => 'Mostra tutte';

  @override
  String get shellMenuQuit => 'Esci da Keystow';

  @override
  String get shellMenuFile => 'File';

  @override
  String get shellMenuLock => 'Blocca cassaforte';

  @override
  String get shellMenuCloseWindow => 'Chiudi finestra';

  @override
  String get shellMenuEdit => 'Modifica';

  @override
  String get shellMenuUndo => 'Annulla';

  @override
  String get shellMenuRedo => 'Ripristina';

  @override
  String get shellMenuCut => 'Taglia';

  @override
  String get shellMenuCopy => 'Copia';

  @override
  String get shellMenuPaste => 'Incolla';

  @override
  String get shellMenuSelectAll => 'Seleziona tutto';

  @override
  String get shellMenuFind => 'Trova';

  @override
  String get shellMenuView => 'Vista';

  @override
  String get shellMenuFullScreen => 'Modalità a tutto schermo';

  @override
  String get shellMenuWindow => 'Finestra';

  @override
  String get shellMenuMinimize => 'Contrai';

  @override
  String get shellMenuZoom => 'Ridimensiona';

  @override
  String get shellMenuBringAllToFront => 'Porta tutto in primo piano';

  @override
  String get shellOpenMain => 'Apri finestra principale';

  @override
  String shellHotkeyHint(String keys) {
    return '$keys per aprire';
  }

  @override
  String get shellOpenItem => 'Apri';

  @override
  String get shellLocked => 'La cassaforte è bloccata';

  @override
  String get shellUnlockTouchId => 'Sblocca con Touch ID';

  @override
  String get shellPasswordOr => 'Oppure inserisci la password principale';

  @override
  String get shellSetup =>
      'Non c’è ancora una cassaforte. Creane una nella finestra principale.';

  @override
  String get shellEmpty => 'Ancora nessun elemento';

  @override
  String shellCopied(String label) {
    return 'Copiato: $label. Si cancella tra 30 secondi.';
  }

  @override
  String shellMissing(String label) {
    return 'Assente in questo elemento: $label';
  }

  @override
  String shellSynced(String name) {
    return '$name sincronizzato';
  }

  @override
  String get desktopSyncOk => 'Aggiornato';

  @override
  String get desktopSyncBusy => 'In corso';

  @override
  String get desktopSyncAttention => 'Da gestire';

  @override
  String get desktopSyncOffline => 'Offline';

  @override
  String get desktopSendButton => 'Invia a dispositivo';

  @override
  String get desktopTotpFromImage => 'Leggi immagine';

  @override
  String get desktopTotpNoCode =>
      'Nessun codice QR di verifica trovato in questa immagine';

  @override
  String get desktopClipboardA11y => 'Appunti';

  @override
  String desktopClipboardOnlineA11y(String name) {
    return 'Appunti, connesso a $name';
  }

  @override
  String get syncDesktopConflictKeepShort => 'Mantieni';

  @override
  String get syncDesktopConflictIconDiff => 'Diversa dall’altra versione';

  @override
  String syncUndoUntil(String date) {
    return 'Scadenza: $date';
  }

  @override
  String get desktopEntryHint =>
      'Lo usi già sul telefono? Sincronizza direttamente da lì.';

  @override
  String get desktopEntryFromDevice => 'Sincronizza da un altro dispositivo';

  @override
  String get desktopEntryNew => 'Crea una cassaforte';

  @override
  String get desktopSetupForSync =>
      'Prima imposta una password principale per questo computer. Può essere diversa da quella del telefono.';

  @override
  String get desktopUnlockTouchId => 'Sblocca con Touch ID';

  @override
  String get desktopOrMasterPassword =>
      'Oppure inserisci la password principale';

  @override
  String get desktopLockSyncNote =>
      'La sincronizzazione della cassaforte si interrompe durante il blocco e si rimette in pari dopo lo sblocco.';

  @override
  String get desktopGenNewItem => 'Crea elemento';

  @override
  String desktopGenAnother(String key) {
    return 'Genera un’altra ($key)';
  }

  @override
  String get desktopSectionBackup => 'Backup';

  @override
  String get desktopOnlyHere =>
      'Riguarda solo questo computer, non viene sincronizzato';

  @override
  String get desktopWindow => 'Finestra';

  @override
  String get desktopOpenAtLogin => 'Apri al login';

  @override
  String get desktopOpenAtLoginDetail =>
      'Resta solo nella barra dei menu, senza aprire finestre';

  @override
  String get desktopMenuBar => 'Mostra nella barra dei menu';

  @override
  String get desktopMenuBarDetail =>
      'Se disattivato, chiudendo la finestra si esce dall’app e si interrompono anche gli appunti e la sincronizzazione';

  @override
  String get desktopHotkey => 'Scorciatoia da tastiera della finestra rapida';

  @override
  String get desktopHotkeyDetail => 'Funziona in qualsiasi app';

  @override
  String get desktopHotkeyTaken =>
      'Questa scorciatoia è già usata da un’altra app. Scegline una diversa.';

  @override
  String get desktopHotkeyNone => 'Non impostata';

  @override
  String get desktopHotkeyPress =>
      'Premi la nuova scorciatoia. Deve includere ⌘, ⌥ o ⌃.';

  @override
  String get desktopHotkeyClear => 'Nessuna scorciatoia';

  @override
  String get desktopCloseAfterCopy => 'Chiudi la finestra rapida dopo la copia';

  @override
  String get desktopAutoLockDetail =>
      'Si blocca dopo questo periodo di inattività';

  @override
  String get desktopSleepLock =>
      'Blocca quando il computer va in stop o si blocca';

  @override
  String get desktopSleepLockDetail => 'Sempre attivo, non si può disattivare';

  @override
  String get desktopTouchIdUnlock => 'Sblocco con Touch ID';

  @override
  String get desktopChangePwdDetail =>
      'Non cambia la password principale degli altri dispositivi';

  @override
  String get desktopScreenCaptureDetail =>
      'Se disattivato, le finestre di Keystow non appaiono nelle istantanee dello schermo né nelle registrazioni schermo';

  @override
  String get desktopClipClear => 'Cancella automaticamente gli appunti';

  @override
  String get desktopClipClearDetail =>
      'Dopo aver copiato una password o un codice di verifica';

  @override
  String get desktopBackupNote =>
      'La sincronizzazione non sostituisce un backup. Gli elementi eliminati spariscono anche dagli altri dispositivi; con un backup puoi recuperarli.';

  @override
  String get desktopBackupChange => 'Cambia';

  @override
  String desktopBackedUpAt(String time) {
    return 'Backup: $time';
  }

  @override
  String get desktopCropHint =>
      'Trascina per spostare. Scorri o pizzica per ridimensionare.';

  @override
  String desktopBackedUpAgo(String time) {
    return 'Backup: $time';
  }

  @override
  String get syncDesktopScannedSub => 'Ha appena scansionato il codice QR';

  @override
  String syncDesktopScannedBody(String name) {
    return 'Continua solo se “$name” è un tuo dispositivo. Se non hai scansionato tu il codice, fai clic su “Annulla”.';
  }

  @override
  String get syncDesktopPairAfter =>
      'Dopo la conferma, le casseforti dei due dispositivi verranno unite. Le password principali restano invariate.';

  @override
  String get syncEmptyStep2 => 'Apri “Dispositivi” e fai clic su “Aggiungi”';

  @override
  String get syncUndoConfirmBody =>
      'La cassaforte su questo dispositivo tornerà com’era prima dell’unione e gli elementi provenienti dall’altro dispositivo verranno rimossi. Gli elementi che hai aggiunto o modificato qui dopo l’unione verranno conservati.\n\nTutti gli abbinamenti di questo dispositivo verranno annullati. L’altro dispositivo non cambia: lì devi annullare l’unione separatamente.';

  @override
  String get syncPausedPushBody =>
      'Il contenuto degli altri dispositivi verrà sostituito da quello ripristinato. Se hanno modifiche non ancora sincronizzate, verranno conservate entrambe le versioni e potrai scegliere.';

  @override
  String get navDevices => 'Dispositivi';

  @override
  String get shellTotpFromClipboard => 'Leggi immagine dagli appunti';

  @override
  String get shellClipboardNoImage => 'Nessuna immagine negli appunti';

  @override
  String get desktopTotpHint => 'Scansiona o inserisci';

  @override
  String get restoreNoVaultBody =>
      'Per ripristinare serve una cassaforte in cui farlo. Imposta prima una password principale, poi scegli il tuo backup.\n\nDurante il ripristino inserirai la password principale in uso quando è stato creato il backup. La nuova cassaforte può usare la stessa password principale o una nuova.';

  @override
  String settingsImportSuccessInTrash(int n) {
    return ' ($n nel cestino)';
  }

  @override
  String get syncErrKeyringTitle => 'Portachiavi di sistema non accessibile';

  @override
  String get syncErrKeyringBody =>
      'Keystow conserva la chiave di abbinamento nel portachiavi di sistema (GNOME Keyring o KWallet). Sbloccalo, o installane uno se il sistema non lo ha, poi riprova. La cassaforte non è stata modificata.';

  @override
  String get syncTroubleFirewall => 'Consenti Keystow nel firewall';

  @override
  String get syncTroubleFirewallBody =>
      'Il firewall di questo computer potrebbe bloccare le connessioni';

  @override
  String get vaultErrorAlreadyExists =>
      'Su questo dispositivo c’è già una cassaforte. Inserisci la sua password principale';

  @override
  String get vaultErrorBiometricsChanged =>
      'Le impronte o i volti registrati su questo dispositivo sono cambiati, quindi lo sblocco biometrico è stato disattivato. Sblocca con la password principale, poi riattivalo nelle impostazioni';

  @override
  String get syncDesktopClipWaylandHint =>
      'Il testo copiato su questo computer viene inviato solo quando torni a Keystow. Il testo ricevuto viene inserito automaticamente negli appunti.';

  @override
  String get settingsImportUntitled => 'Senza titolo';

  @override
  String get settingsBannerBackupDirLost =>
      '⚠ Impossibile aprire la cartella di backup: le modifiche recenti non vengono salvate nel backup. Se si trova su un disco esterno, collegalo. Altrimenti scegli di nuovo la cartella di backup.';

  @override
  String syncSendOffHere(String name, String toggle) {
    return 'Non inviato. Su questo dispositivo scegli $name e attiva “$toggle”. Deve essere attivo anche sull’altro.';
  }

  @override
  String syncSendOffThere(String name, String toggle) {
    return 'Non inviato. “$toggle” è disattivato su $name oppure lo schermo è bloccato. In Keystow su $name, scegli questo dispositivo e attiva “$toggle”.';
  }

  @override
  String syncSendPeerLocked(String name) {
    return 'Non inviato, $name è bloccato. Sbloccalo e invia di nuovo.';
  }

  @override
  String syncSendPartly(String names, String toggle) {
    return 'Non inviato a: $names. Controlla che siano online e che “$toggle” sia attivo.';
  }

  @override
  String get syncMergeDiffOther => 'altri dettagli diversi';

  @override
  String get syncConflictChanged =>
      'Questo elemento è appena cambiato di nuovo. Controlla il nuovo contenuto, poi scegli.';
}
