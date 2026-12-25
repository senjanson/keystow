// ignore_for_file: text_direction_code_point_in_literal

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonConfirm => 'Confirmer';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonDone => 'OK';

  @override
  String get commonCopy => 'Copier';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get commonNotNow => 'Pas maintenant';

  @override
  String snackCopyFailed(String error) {
    return 'Échec de la copie : $error';
  }

  @override
  String get navVault => 'Coffre-fort';

  @override
  String get navGenerator => 'Générateur';

  @override
  String get navSettings => 'Réglages';

  @override
  String get localeSystem => 'Comme le système';

  @override
  String get localeChooseDialogTitle => 'Choisir la langue';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsSectionGeneral => 'Général';

  @override
  String get settingsSectionSecurity => 'Sécurité';

  @override
  String get settingsSectionData => 'Données';

  @override
  String get settingsSectionAbout => 'À propos';

  @override
  String get settingsLanguageTitle => 'Langue';

  @override
  String get authSetupTitle => 'Définir le mot de passe principal';

  @override
  String get authSetupHelp =>
      'Ce mot de passe déverrouille l’intégralité de votre coffre-fort. Il ne peut pas être récupéré.';

  @override
  String get authSetupMasterPasswordLabel => 'Mot de passe principal';

  @override
  String get authSetupConfirmPasswordLabel => 'Confirmer le mot de passe';

  @override
  String get authSetupPasswordTooShort =>
      'Le mot de passe doit comporter au moins 8 caractères';

  @override
  String get authSetupPasswordRequired => 'Veuillez saisir un mot de passe';

  @override
  String get authSetupPasswordMismatch =>
      'Les mots de passe ne correspondent pas';

  @override
  String get authSetupStrengthLabel => 'Robustesse';

  @override
  String get authSetupStrengthUnknown => 'Non saisi';

  @override
  String get authSetupStrengthWeak => 'Faible';

  @override
  String get authSetupStrengthFair => 'Moyen';

  @override
  String get authSetupStrengthStrong => 'Fort';

  @override
  String get authSetupStrengthVeryStrong => 'Très fort';

  @override
  String get authSetupBiometricUnlock => 'Déverrouillage biométrique';

  @override
  String get authSetupBiometricReason =>
      'Confirmez votre identité pour activer le déverrouillage biométrique';

  @override
  String get authSetupBiometricSkipped =>
      'Vérification biométrique annulée ; le déverrouillage biométrique n’est pas activé.';

  @override
  String get authSetupCreateButton => 'Créer le coffre-fort';

  @override
  String get authLockSubtitle => 'Saisissez le mot de passe principal';

  @override
  String get authLockPasswordHint => 'Mot de passe principal';

  @override
  String get authLockWrongPassword =>
      'Mot de passe incorrect, veuillez réessayer';

  @override
  String authLockWrongPasswordCount(int count) {
    return 'Mot de passe incorrect (échecs : $count)';
  }

  @override
  String authLockThrottled(String wait) {
    return 'Trop de tentatives incorrectes. Réessayez dans $wait';
  }

  @override
  String authLockWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count secondes',
      one: '$count seconde',
    );
    return '$_temp0';
  }

  @override
  String authLockWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '$count minute',
    );
    return '$_temp0';
  }

  @override
  String get authLockUnlockButton => 'Déverrouiller';

  @override
  String get authLockFaceId => 'Face ID';

  @override
  String get authLockTouchId => 'Touch ID';

  @override
  String get vaultListTitle => 'Coffre-fort';

  @override
  String vaultListItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '$count élément',
    );
    return '$_temp0';
  }

  @override
  String get vaultListSortGrouped => 'Groupé';

  @override
  String get vaultListSortAlphabetical => 'A → Z';

  @override
  String get vaultListSortRecentlyUsed => 'Récents';

  @override
  String get vaultListSortAddedTime => 'Nouveaux';

  @override
  String get vaultListSortSheetTitle => 'Trier';

  @override
  String get vaultListSortLabelGrouped => 'Groupé';

  @override
  String get vaultListSortLabelAlphabetical => 'Alphabétique';

  @override
  String get vaultListSortLabelRecentlyUsed => 'Utilisés récemment';

  @override
  String get vaultListSortLabelNewest => 'Plus récents d’abord';

  @override
  String get vaultListFilterAll => 'Tous';

  @override
  String get vaultListOverflowCategories => 'Catégories';

  @override
  String get vaultListOverflowTrash => 'Corbeille';

  @override
  String get vaultListSearchHint => 'Rechercher titre, nom, URL…';

  @override
  String get vaultListSearchEmpty =>
      'Saisissez du texte pour lancer la recherche';

  @override
  String get vaultListSearchNoResult => 'Aucun élément correspondant';

  @override
  String vaultListSearchError(String error) {
    return 'Échec de la recherche : $error';
  }

  @override
  String get vaultListSectionFavorites => 'Favoris';

  @override
  String get vaultListSectionOther => 'Autres';

  @override
  String vaultListErrorLoading(String error) {
    return 'Erreur : $error';
  }

  @override
  String get vaultListTrashDialogTitle => 'Placer dans la corbeille';

  @override
  String vaultListTrashDialogContent(String title) {
    return '« $title » sera placé dans la corbeille. Vous pourrez l’y restaurer ou le supprimer définitivement.';
  }

  @override
  String get vaultListTrashConfirm => 'Placer dans la corbeille';

  @override
  String vaultListQuickCopyCopied(String label) {
    return 'Copié : $label (effacé dans 30 s)';
  }

  @override
  String vaultListQuickCopyLoadError(String error) {
    return 'Échec du chargement : $error';
  }

  @override
  String get vaultListQuickCopyNoData => 'Impossible de charger les données';

  @override
  String get vaultListQuickCopyNoFields =>
      'Aucun champ à copier rapidement pour ce type d’élément';

  @override
  String get vaultListQuickCopyCopyUsername => 'Copier le nom d’utilisateur';

  @override
  String get vaultListQuickCopyCopyPassword => 'Copier le mot de passe';

  @override
  String get vaultListQuickCopyCopyTotpSecret => 'Copier la clé TOTP';

  @override
  String get vaultListQuickCopyCopyCardNumber => 'Copier le numéro de carte';

  @override
  String get vaultListQuickCopyCopyCvv => 'Copier le CVV';

  @override
  String get vaultListQuickCopyLabelUsername => 'nom d’utilisateur';

  @override
  String get vaultListQuickCopyLabelPassword => 'mot de passe';

  @override
  String get vaultListQuickCopyLabelTotpSecret => 'clé TOTP';

  @override
  String get vaultListQuickCopyLabelCardNumber => 'numéro de carte';

  @override
  String get vaultListQuickCopyLabelCvv => 'CVV';

  @override
  String get vaultListEmptyTitle => 'Aucun élément';

  @override
  String get vaultListEmptySubtitle =>
      'Touchez + pour ajouter votre premier élément';

  @override
  String get vaultListDbIntegrityTitle =>
      'Échec du contrôle d’intégrité de la base de données';

  @override
  String get vaultListDbIntegrityContent =>
      'La base de données est peut-être endommagée.\n\nNous vous recommandons de restaurer une sauvegarde immédiatement ou de contacter le développeur pour obtenir de l’aide.';

  @override
  String get vaultListDbIntegrityIgnore => 'Ignorer';

  @override
  String get vaultListDbIntegrityRestore => 'Restaurer une sauvegarde';

  @override
  String get vaultListIosBackupTitle => 'Configurer la sauvegarde automatique';

  @override
  String get vaultListIosBackupContent =>
      'Pour éviter toute perte de données si l’app plante ou est supprimée, nous vous recommandons vivement d’activer dès maintenant la sauvegarde automatique : choisissez un dossier dans l’app Fichiers (de préférence dans iCloud Drive ou chez un autre service cloud), et des sauvegardes chiffrées y seront écrites automatiquement.\n\nVous pourrez modifier ce choix plus tard dans les réglages.';

  @override
  String get vaultListIosBackupLater => 'Plus tard';

  @override
  String get vaultListIosBackupIcloud => 'Activer iCloud';

  @override
  String get vaultListIosBackupChooseDir => 'Choisir un dossier';

  @override
  String get vaultListIosIcloudUnavailable =>
      'iCloud n’est pas disponible sur cet appareil. Choisissez plutôt un dossier externe.';

  @override
  String get vaultListIosIcloudSignIn =>
      'iCloud n’est pas disponible. Vérifiez que vous êtes connecté à iCloud et qu’iCloud Drive est activé. Si cela échoue encore, cette version n’a pas accès à iCloud ; choisissez plutôt un dossier.';

  @override
  String get vaultListIosIcloudEnabled => 'Sauvegarde iCloud Drive activée';

  @override
  String get vaultListIosNoDirSelected =>
      'Aucun dossier sélectionné. Un rappel s’affichera au prochain lancement.';

  @override
  String vaultListIosDirEnabled(String dir) {
    return 'Sauvegarde automatique activée : $dir';
  }

  @override
  String get vaultEditNavCancel => 'Annuler';

  @override
  String get vaultEditNavSave => 'Enregistrer';

  @override
  String get vaultEditNavTitleNew => 'Nouvel élément';

  @override
  String get vaultEditNavTitleEdit => 'Modifier';

  @override
  String get vaultEditDiscardTitle => 'Abandonner les modifications ?';

  @override
  String get vaultEditDiscardContent =>
      'Vous avez des modifications non enregistrées.\nL’abandon est irréversible.';

  @override
  String get vaultEditDiscardKeepEditing => 'Continuer à modifier';

  @override
  String get vaultEditDiscardConfirm => 'Abandonner';

  @override
  String vaultEditSaveFailed(String error) {
    return 'Échec de l’enregistrement : $error';
  }

  @override
  String get vaultEditFieldTitle => 'Titre';

  @override
  String get vaultEditFieldTitleHint => 'p. ex. GitHub';

  @override
  String get vaultEditFieldTitleRequired => 'Veuillez saisir un titre';

  @override
  String get vaultEditTypeLogin => 'Identifiant';

  @override
  String get vaultEditTypeCard => 'Carte';

  @override
  String get vaultEditTypeIdentity => 'Identité';

  @override
  String get vaultEditTypeNote => 'Note';

  @override
  String get vaultEditSectionCredentials => 'Identifiants';

  @override
  String get vaultEditSectionNotes => 'Notes';

  @override
  String get vaultEditSectionCard => 'Carte';

  @override
  String get vaultEditSectionIdentity => 'Identité';

  @override
  String get vaultEditSectionAddress => 'Adresse';

  @override
  String get vaultEditSectionNoteContent => 'Note';

  @override
  String get vaultEditSectionOrganise => 'Organisation';

  @override
  String get vaultEditFieldUsername => 'Nom d’utilisateur';

  @override
  String get vaultEditFieldPassword => 'Mot de passe';

  @override
  String get vaultEditFieldTotp => 'TOTP';

  @override
  String get vaultEditFieldNote => 'Note';

  @override
  String get vaultEditFieldCardholder => 'Titulaire';

  @override
  String get vaultEditFieldCardNumber => 'Numéro';

  @override
  String get vaultEditFieldCardBrand => 'Marque';

  @override
  String get vaultEditFieldExpMonth => 'Mois d’expiration';

  @override
  String get vaultEditFieldExpYear => 'Année d’expiration';

  @override
  String get vaultEditFieldCvv => 'CVV';

  @override
  String get vaultEditFieldFirstName => 'Prénom';

  @override
  String get vaultEditFieldLastName => 'Nom';

  @override
  String get vaultEditFieldEmail => 'E-mail';

  @override
  String get vaultEditFieldPhone => 'Téléphone';

  @override
  String get vaultEditFieldAddress => 'Adresse';

  @override
  String get vaultEditHintOptional => 'Facultatif';

  @override
  String get vaultEditHintCardholderName => 'Nom sur la carte';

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
  String get vaultEditHintSecureNote => 'Saisissez votre note chiffrée ici…';

  @override
  String get vaultEditNoteRequired => 'Veuillez saisir un contenu';

  @override
  String get vaultEditPasswordHintAutoGenerate =>
      'Touchez le bouton pour générer';

  @override
  String get vaultEditTotpHint => 'Scannez un QR code ou saisissez la clé';

  @override
  String get vaultEditNotesHint => 'Ajouter des notes…';

  @override
  String get vaultEditAddUrl => 'Ajouter une URL';

  @override
  String get vaultEditFieldCategory => 'Catégorie';

  @override
  String get vaultEditFieldFavorite => 'Favori';

  @override
  String get vaultEditCategoryNone => 'Aucune';

  @override
  String get vaultEditCategoryPickerTitle => 'Choisir une catégorie';

  @override
  String get vaultEditCategoryPickerNone => 'Aucune';

  @override
  String vaultDetailLoadError(String error) {
    return 'Échec du chargement : $error';
  }

  @override
  String get vaultDetailNotFound => 'Élément introuvable';

  @override
  String get vaultDetailSectionCustom => 'Personnalisé';

  @override
  String get vaultDetailSectionHistory => 'Historique';

  @override
  String get vaultDetailFieldWebsite => 'Site web';

  @override
  String get vaultDetailFieldExpiry => 'Expiration';

  @override
  String get vaultDetailFieldName => 'Nom';

  @override
  String get vaultDetailFieldContent => 'Contenu';

  @override
  String get vaultDetailTotpInvalidKey => 'Clé non valide';

  @override
  String vaultDetailCopiedAutoClear(String label) {
    return 'Copié : $label (effacé dans 30 s)';
  }

  @override
  String get vaultDetailHistoryLastUsed => 'Dernière utilisation';

  @override
  String get vaultDetailHistoryModified => 'Modifié';

  @override
  String get vaultDetailHistoryCreated => 'Créé';

  @override
  String get vaultDetailTimeJustNow => 'à l’instant';

  @override
  String get vaultDetailMoreTooltip => 'Plus';

  @override
  String get vaultTrashTitle => 'Corbeille';

  @override
  String get vaultTrashEmpty => 'Vider';

  @override
  String get vaultTrashBannerText =>
      'Les éléments sont supprimés automatiquement après 30 jours.';

  @override
  String get vaultTrashEmptyTitle => 'La corbeille est vide';

  @override
  String vaultTrashDaysLeft(int days) {
    return 'Encore $days j';
  }

  @override
  String get vaultTrashMenuRestore => 'Restaurer';

  @override
  String get vaultTrashMenuDelete => 'Supprimer définitivement';

  @override
  String get vaultTrashMenuTooltip => 'Actions';

  @override
  String get vaultTrashConfirmEmptyTitle => 'Vider la corbeille';

  @override
  String get vaultTrashConfirmEmptyContent =>
      'Tous les éléments de la corbeille seront supprimés définitivement et ne pourront pas être récupérés.';

  @override
  String get vaultTrashConfirmEmptyAction => 'Vider';

  @override
  String get vaultTrashConfirmDeleteTitle => 'Supprimer définitivement';

  @override
  String vaultTrashConfirmDeleteContent(String title) {
    return '« $title » sera supprimé définitivement et ne pourra pas être récupéré.';
  }

  @override
  String vaultTrashRestoredSnack(String title) {
    return '« $title » restauré';
  }

  @override
  String vaultTrashDeletedSnack(String title) {
    return '« $title » supprimé définitivement';
  }

  @override
  String vaultTrashLoadError(String error) {
    return 'Échec du chargement : $error';
  }

  @override
  String get vaultHealthTitle => 'Santé des mots de passe';

  @override
  String vaultHealthScanError(String error) {
    return 'Échec de l’analyse : $error';
  }

  @override
  String get vaultHealthScanning => 'Analyse du coffre-fort…';

  @override
  String get vaultHealthHeadlineAllClear => 'Tout va bien';

  @override
  String get vaultHealthHeadlineGood => 'Bien, mais…';

  @override
  String get vaultHealthHeadlineNeedsAttention => 'À vérifier';

  @override
  String get vaultHealthScoreOf100 => 'SUR 100';

  @override
  String vaultHealthIssuesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '$count élément',
    );
    return '$_temp0';
  }

  @override
  String vaultHealthNeedsAttentionDetail(int issues, int total) {
    return 'Éléments à vérifier : $issues sur $total.';
  }

  @override
  String get vaultHealthStatWeak => 'Faibles';

  @override
  String get vaultHealthStatReused => 'Réutilisés';

  @override
  String get vaultHealthKindWeak => 'Faible';

  @override
  String get vaultHealthKindReused => 'Réutilisé';

  @override
  String get vaultHealthKindUnreadable => 'Illisible';

  @override
  String get vaultHealthAllClearTitle => 'Tout va bien';

  @override
  String get vaultHealthAllClearSubtitle =>
      'Aucun mot de passe faible ou réutilisé';

  @override
  String get vaultTotpNavCancel => 'Annuler';

  @override
  String get vaultTotpTitle => 'Scanner un QR code';

  @override
  String get vaultTotpFrameHint => 'Placez le code dans le cadre';

  @override
  String get vaultTotpEnterManually => 'Saisir la clé manuellement';

  @override
  String get vaultIconTitle => 'Choisir une icône';

  @override
  String get vaultIconSearchHint => 'Rechercher';

  @override
  String get vaultIconTabBrands => 'Marques';

  @override
  String get vaultIconTabUpload => 'Importer';

  @override
  String get vaultIconCurrentLabel => 'Actuelle';

  @override
  String get vaultIconPickFromGallery => 'Choisir dans la photothèque';

  @override
  String get vaultIconAutoCrop => 'Recadrée automatiquement en carré';

  @override
  String get vaultIconSelectButton => 'Choisir une photo';

  @override
  String vaultIconUploadError(String error) {
    return 'Échec du traitement de l’image : $error';
  }

  @override
  String get vaultIconResetToAuto => 'Rétablir l’icône automatique';

  @override
  String get vaultIconNoMatch => 'Aucune marque correspondante';

  @override
  String get vaultIconCropTitle => 'Recadrer l’icône';

  @override
  String get catTitle => 'Catégories';

  @override
  String catCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count catégories',
      one: '$count catégorie',
    );
    return '$_temp0';
  }

  @override
  String catItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '$count élément',
    );
    return '$_temp0';
  }

  @override
  String get catEmptyTitle => 'Aucune catégorie';

  @override
  String get catEmptyAddFirst => 'Ajouter une première catégorie';

  @override
  String get catDialogTitleNew => 'Nouvelle catégorie';

  @override
  String get catDialogTitleEdit => 'Modifier la catégorie';

  @override
  String get catFieldNameLabel => 'Nom de la catégorie';

  @override
  String get catFieldNameHint => 'p. ex. Travail';

  @override
  String get catSectionIcon => 'Icône';

  @override
  String get catSectionColor => 'Couleur';

  @override
  String get catDeleteTitle => 'Supprimer la catégorie';

  @override
  String catDeleteContent(String name) {
    return 'Supprimer la catégorie « $name » ? Les éléments de cette catégorie n’auront plus de catégorie.';
  }

  @override
  String get genTitle => 'Générateur';

  @override
  String get genCopiedSnack => 'Copié · effacé dans 30 s';

  @override
  String get genGeneratedLabel => 'Généré';

  @override
  String genWordCount(int count) {
    return '$count mots';
  }

  @override
  String genEntropyHint(int chars, int bits) {
    return '$chars caractères · entropie $bits bits';
  }

  @override
  String get genStrengthLabel => 'Robustesse';

  @override
  String get genModeRandom => 'Aléatoire';

  @override
  String get genModePassphrase => 'Phrase secrète';

  @override
  String get genModePassword => 'Mot de passe';

  @override
  String get genModePin => 'PIN';

  @override
  String get genLength => 'Longueur';

  @override
  String get genWords => 'Mots';

  @override
  String get genUppercase => 'Majuscules';

  @override
  String get genLowercase => 'Minuscules';

  @override
  String get genDigits => 'Chiffres';

  @override
  String get genSymbols => 'Symboles';

  @override
  String get genSeparatorLabel => 'Séparateur';

  @override
  String get genSepHyphen => 'Trait d’union';

  @override
  String get genSepUnderscore => 'Tiret bas';

  @override
  String get genSepDot => 'Point';

  @override
  String get genSepSpace => 'Espace';

  @override
  String genHistoryTitle(int count) {
    return 'Récents · $count';
  }

  @override
  String get genClearHistory => 'Effacer l’historique';

  @override
  String get genUsePassword => 'Utiliser';

  @override
  String get genUseTooltip => 'Utiliser ce mot de passe';

  @override
  String get genSheetTitle => 'Générer un mot de passe';

  @override
  String get settingsAutoLockPickerTitle => 'VERROUILLAGE AUTOMATIQUE';

  @override
  String get settingsTimeout30s => '30 secondes';

  @override
  String get settingsTimeout1m => '1 minute';

  @override
  String get settingsTimeout5m => '5 minutes';

  @override
  String get settingsTimeout15m => '15 minutes';

  @override
  String get settingsTimeoutNever => 'Jamais';

  @override
  String get settingsAutoLock => 'Verrouillage automatique';

  @override
  String get settingsHealthReport => 'Rapport de santé';

  @override
  String get settingsChangeMasterPassword =>
      'Changer le mot de passe principal';

  @override
  String get settingsRebindBiometrics => 'Réassocier la biométrie';

  @override
  String get settingsChangePwdTitle => 'Changer le mot de passe principal';

  @override
  String get settingsChangePwdCurrentLabel => 'Mot de passe actuel';

  @override
  String get settingsChangePwdCurrentRequired =>
      'Veuillez saisir le mot de passe actuel';

  @override
  String get settingsChangePwdNewLabel => 'Nouveau mot de passe';

  @override
  String get settingsChangePwdConfirmLabel =>
      'Confirmer le nouveau mot de passe';

  @override
  String get settingsChangePwdInputHint => 'Saisissez le mot de passe';

  @override
  String get settingsChangePwdSuccess => 'Mot de passe principal modifié';

  @override
  String get settingsBackupFolder => 'Dossier de sauvegarde';

  @override
  String get settingsBackupNow => 'Sauvegarder maintenant';

  @override
  String get settingsResetToDefaultFolder => 'Rétablir le dossier par défaut';

  @override
  String get settingsCompleteIosSetup => 'Terminer la configuration iOS';

  @override
  String get settingsBackupNowUnlockFirst =>
      'Veuillez d’abord déverrouiller le coffre-fort';

  @override
  String get settingsBackupSuccess => 'Sauvegarde terminée';

  @override
  String get settingsBackupFailed =>
      'Échec de la sauvegarde. Vérifiez les autorisations du dossier ou la connexion au cloud';

  @override
  String get settingsAutoBackupDirSet =>
      'Dossier de sauvegarde défini. Sauvegarde automatique iOS activée';

  @override
  String get settingsAutoBackupDirSetGeneric => 'Dossier de sauvegarde défini';

  @override
  String get settingsPickFolderDialogTitle =>
      'Sélectionner le dossier de sauvegarde';

  @override
  String get settingsBackupDirCleared =>
      'Dossier par défaut rétabli. La sauvegarde automatique iOS doit être reconfigurée';

  @override
  String get settingsBackupDirClearedGeneric =>
      'Dossier de sauvegarde par défaut rétabli';

  @override
  String get settingsSandboxWarningTitle =>
      'Attention : ce dossier se trouve dans la sandbox de l’app';

  @override
  String get settingsSandboxWarningContent =>
      'Le dossier sélectionné se trouve dans la sandbox de cette app. Désinstaller ou réinstaller l’app supprimera définitivement tous les fichiers de sauvegarde.\n\nChoisissez un dossier en dehors de l’app, par exemple :\n• macOS : ~/Documents, un disque externe, iCloud Drive\n• Android : Téléchargements, Documents ou un dossier public sur une carte SD\n• iOS : utilisez l’app Fichiers pour choisir un dossier dans iCloud Drive ou en dehors de l’app\n\nUtiliser ce dossier quand même ?';

  @override
  String get settingsSandboxWarningUseAnyway => 'Utiliser quand même';

  @override
  String get settingsIosAutoBackupSetupTitle =>
      'Activer la sauvegarde automatique iOS';

  @override
  String get settingsIosAutoBackupSetupContent =>
      'Pour éviter que le système vide le dossier Documents par défaut lors de la désinstallation ou de la réinstallation de l’app, la sauvegarde automatique iOS doit être configurée une fois.\n\nChoisissez l’une des options suivantes :\n1. Sélectionner un dossier en dehors de la sandbox de l’app (iCloud Drive recommandé)\n2. Activer la sauvegarde dans le cloud iCloud Drive';

  @override
  String get settingsIosAutoBackupSetupEnableIcloud => 'Activer iCloud';

  @override
  String get settingsIosAutoBackupSetupChooseFolder => 'Choisir un dossier';

  @override
  String get iosBackupWirelessDataNote =>
      'Après le choix d’un dossier, iOS peut vous demander s’il faut autoriser les données sans fil. Le système affiche cette demande lors de l’accès au dossier ; la sauvegarde n’est écrite que dans le dossier choisi, et cette étape ne nécessite aucune connexion réseau.';

  @override
  String get settingsBannerIosNotConfigured =>
      'La sauvegarde automatique iOS n’est pas activée. Vous devez d’abord sélectionner un dossier en dehors de la sandbox de l’app ou activer la sauvegarde dans le cloud.';

  @override
  String get settingsBannerAndroidDefault =>
      'Si aucun dossier n’est configuré, la sauvegarde automatique écrit dans « PasswordVault Backups » dans le dossier Téléchargements du système, qui est conservé après la désinstallation. Il est perdu si le téléphone est perdu ou rétabli aux paramètres d’usine : copiez donc régulièrement les fichiers de sauvegarde sur un ordinateur ou un stockage cloud.';

  @override
  String get settingsBannerIosCloudOnly =>
      'Sur iOS, la sauvegarde automatique locale nécessite de sélectionner un dossier externe via l’app Fichiers. Seule la sauvegarde dans le cloud est activée pour l’instant ; pensez à sélectionner aussi un dossier externe comme seconde protection.';

  @override
  String get settingsBannerDefault =>
      'Si aucun dossier n’est configuré, la sauvegarde est écrite à l’emplacement par défaut. Nous vous recommandons d’activer aussi la sauvegarde dans le cloud ou de choisir un dossier en dehors de l’app.';

  @override
  String get settingsBannerSandboxWarning =>
      '⚠ Le dossier de sauvegarde actuel se trouve dans la sandbox de l’app. Désinstaller ou réinstaller l’app supprimera toutes les sauvegardes. Passez à un dossier en dehors de la sandbox ou activez la sauvegarde dans le cloud.';

  @override
  String get settingsBackupDirDetailNotConfigured => 'Non configuré';

  @override
  String get settingsBackupDirDetailNoLocalFolder =>
      'Aucun dossier local sélectionné';

  @override
  String get settingsBackupDirDetailDefault => 'Par défaut';

  @override
  String get settingsBackupDirDetailLoading => 'Chargement…';

  @override
  String get settingsICloudUploaded => 'La dernière sauvegarde est dans iCloud';

  @override
  String get settingsICloudUploading =>
      'Enregistrée sur cet appareil, en attente d’envoi';

  @override
  String get settingsICloudQuotaExceeded =>
      'iCloud est plein. La dernière sauvegarde n’a pas été envoyée';

  @override
  String get settingsICloudUploadFailed =>
      'La dernière sauvegarde n’a pas pu être envoyée';

  @override
  String get settingsICloudBackupMissing =>
      'La dernière sauvegarde est introuvable. Sauvegardez maintenant';

  @override
  String get settingsICloudBackup => 'Sauvegarde iCloud Drive';

  @override
  String get settingsICloudUnavailableHint =>
      'Indisponible. Activez iCloud Drive dans les réglages d’iOS, puis revenez';

  @override
  String get settingsICloudUnavailable =>
      'iCloud n’est pas disponible. Vérifiez que vous êtes connecté à iCloud et qu’iCloud Drive est activé. Si cela échoue encore, cette version n’a pas accès à iCloud ; utilisez plutôt un dossier de sauvegarde.';

  @override
  String get settingsICloudEnabled => 'Sauvegarde iCloud Drive activée';

  @override
  String get settingsICloudDisabledIosWarning =>
      'Sauvegarde iCloud Drive désactivée. La sauvegarde automatique iOS est maintenant suspendue';

  @override
  String get settingsICloudDisabled => 'Sauvegarde iCloud Drive désactivée';

  @override
  String get settingsGDriveSignInCanceled =>
      'La connexion à Google n’a pas abouti';

  @override
  String get settingsGDrivePermissionNeeded =>
      'L’accès à Drive n’a pas été accordé. Réessayez et cochez la case Google Drive sur la page de Google';

  @override
  String get settingsGDrivePermissionMissing =>
      'Pas d’accès à Drive. Touchez pour l’autoriser à nouveau';

  @override
  String get settingsGDriveQuotaExceeded =>
      'Google Drive est plein. La dernière sauvegarde n’a pas été envoyée';

  @override
  String get settingsGDriveOffline =>
      'Impossible de joindre Google. Vérifiez votre connexion réseau';

  @override
  String get settingsGDriveUploadFailed =>
      'La dernière requête Google Drive a échoué. Touchez « Sauvegarder maintenant » pour réessayer';

  @override
  String get settingsGDriveDisabledIosWarning =>
      'Sauvegarde Google Drive désactivée. La sauvegarde automatique iOS est maintenant suspendue';

  @override
  String get settingsGDriveBackup => 'Sauvegarde Google Drive';

  @override
  String get settingsGDriveConnected => 'Connecté';

  @override
  String get settingsGDriveSignInRequired => 'Connexion à Google requise';

  @override
  String get settingsGDriveSignInFailed =>
      'Échec de la connexion à Google. Veuillez réessayer';

  @override
  String get settingsGDriveEnabled => 'Sauvegarde Google Drive activée';

  @override
  String get settingsGDriveDisabled => 'Sauvegarde Google Drive désactivée';

  @override
  String get settingsExportEncryptedBackup =>
      'Exporter une sauvegarde chiffrée';

  @override
  String get settingsImportBackup => 'Importer un fichier .pvbak';

  @override
  String get settingsExportBackupHint =>
      'Protégée par votre mot de passe principal actuel';

  @override
  String get settingsImportBackupHint =>
      'Saisissez le mot de passe principal utilisé à l’époque';

  @override
  String get settingsImportBitwarden => 'Importer un CSV Bitwarden';

  @override
  String get settingsExportCsv => 'Exporter en CSV';

  @override
  String get settingsExportCsvTitle => 'Exporter un CSV en clair';

  @override
  String get settingsExportCsvContent =>
      'Le fichier CSV contiendra tous les mots de passe en clair (y compris nom d’utilisateur, mot de passe et clé TOTP).\n\nNe le faites que dans un environnement sûr. Supprimez le fichier rapidement après l’export et ne le transmettez pas par des canaux non sécurisés.';

  @override
  String get settingsExportCsvConfirm => 'Exporter';

  @override
  String get settingsExportSubject => 'Export CSV Keystow';

  @override
  String get settingsExportJson => 'Exporter en JSON';

  @override
  String get settingsExportJsonSubtitle =>
      'Inclut les cartes et les identités ; peut être réimporté';

  @override
  String get settingsExportJsonContent =>
      'Le fichier JSON contiendra chaque élément en clair : noms d’utilisateur, mots de passe, clés TOTP, numéros de carte et codes de sécurité, identités et notes.\n\nNe le faites que dans un environnement sûr. Supprimez le fichier rapidement après l’export et ne le transmettez pas par des canaux non sécurisés.';

  @override
  String get settingsExportJsonNotIncluded =>
      'Les éléments de la corbeille et les icônes personnalisées ne sont pas inclus. Pour tout transférer vers un nouvel appareil, utilisez une sauvegarde chiffrée.';

  @override
  String get settingsExportJsonSubject => 'Export JSON Keystow';

  @override
  String settingsExportFailed(String error) {
    return 'Échec de l’export : $error';
  }

  @override
  String get settingsImportModeTitle => 'Choisir le mode d’importation';

  @override
  String get settingsImportModeContent =>
      'Restaurer en écrasant : les éléments de la sauvegarde écrasent les données existantes ; les éléments présents uniquement dans le coffre-fort actuel sont conservés.\n\nFusionner en ajoutant : seuls les éléments absents du coffre-fort sont importés ; les éléments existants sont ignorés.';

  @override
  String get settingsImportModeAppend => 'Fusionner en ajoutant';

  @override
  String get settingsImportModeOverwrite => 'Restaurer en écrasant';

  @override
  String get settingsImportPasswordTitle =>
      'Saisir le mot de passe principal de la sauvegarde';

  @override
  String get settingsImportPasswordLabel => 'Mot de passe principal';

  @override
  String get settingsImportOk => 'OK';

  @override
  String get settingsImportReadFileFailed => 'Impossible de lire le fichier';

  @override
  String get settingsImportUnlockFirst =>
      'Veuillez d’abord déverrouiller le coffre-fort';

  @override
  String get settingsImportProgress => 'Importation…';

  @override
  String settingsImportProgressCount(int current, int total) {
    return '$current / $total éléments';
  }

  @override
  String get settingsImportAnalyzing => 'Analyse du fichier…';

  @override
  String settingsImportBitwardenFailed(String error) {
    return 'Échec de l’importation : $error';
  }

  @override
  String settingsImportSuccess(
      int added, String replaced, String skipped, String errors) {
    return 'Sauvegarde restaurée. Ajoutés : $added$replaced$skipped$errors';
  }

  @override
  String settingsImportSuccessReplaced(int n) {
    return ', écrasés : $n';
  }

  @override
  String settingsImportSuccessSkipped(int n) {
    return ', ignorés : $n';
  }

  @override
  String settingsImportSuccessErrors(int n) {
    return ', échecs : $n';
  }

  @override
  String settingsImportBitwardenSuccess(
      int imported, String skipped, String errors) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported éléments importés$skipped$errors',
      one: '$imported élément importé$skipped$errors',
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
      other: 'il y a $count min',
      one: 'il y a $count min',
    );
    return '$_temp0';
  }

  @override
  String vaultDetailTimeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count h',
      one: 'il y a $count h',
    );
    return '$_temp0';
  }

  @override
  String routerLoadFailed(String error) {
    return 'Échec du chargement : $error';
  }

  @override
  String get routerItemNotFound => 'L’élément n’existe pas ou a été supprimé';

  @override
  String routerPageNotFound(String error) {
    return 'Page introuvable : $error';
  }

  @override
  String get brandCatPopular => 'Populaires';

  @override
  String get brandCatCnSocial => 'Réseaux sociaux et messagerie (Chine)';

  @override
  String get brandCatCnShopping => 'Achats et vie quotidienne (Chine)';

  @override
  String get brandCatCnFinance => 'Finance (Chine)';

  @override
  String get brandCatGlobalTech => 'Tech internationale';

  @override
  String get brandCatGlobalSocial => 'Messagerie internationale';

  @override
  String get brandCatGlobalFinance => 'Finance internationale';

  @override
  String get brandCatGlobalShopping => 'Achats internationaux';

  @override
  String get brandCatGlobalMedia => 'Streaming et actualités';

  @override
  String get brandCatTravel => 'Voyage';

  @override
  String get brandCatFood => 'Restauration et livraison';

  @override
  String get brandCatCloud => 'Cloud';

  @override
  String get brandCatEmail => 'E-mail';

  @override
  String get brandCatGaming => 'Jeux vidéo';

  @override
  String get brandCatSecurity => 'Sécurité et outils';

  @override
  String get vaultErrorSetupFailed =>
      'Impossible d’initialiser le coffre-fort, veuillez réessayer';

  @override
  String get vaultErrorUnlockUnknown =>
      'Erreur du coffre-fort, veuillez réessayer plus tard';

  @override
  String get vaultErrorBiometricFailed =>
      'Échec du déverrouillage biométrique, veuillez utiliser le mot de passe principal';

  @override
  String get vaultEditDraftRestored =>
      'Les modifications non enregistrées avant le verrouillage du coffre-fort ont été restaurées';

  @override
  String get vaultErrorBiometricNeedsPassword =>
      'Cette mise à jour nécessite un déverrouillage avec votre mot de passe principal. Le déverrouillage biométrique fonctionnera de nouveau ensuite.';

  @override
  String get vaultErrorOldPasswordWrong =>
      'Le mot de passe actuel est incorrect';

  @override
  String get vaultErrorSaveNewMasterFailed =>
      'Impossible d’enregistrer le nouveau mot de passe principal';

  @override
  String get vaultErrorChangeMasterRollbackFailed =>
      'Échec du changement de mot de passe principal et annulation incomplète, vérifiez vos données immédiatement';

  @override
  String get vaultErrorChangeMasterRolledBack =>
      'Échec du changement de mot de passe principal, les données ont été rétablies dans leur état précédent';

  @override
  String get vaultErrorBackupCorrupted =>
      'Le fichier de sauvegarde est endommagé ou n’est pas une sauvegarde prise en charge';

  @override
  String get authLockBiometricReason =>
      'Confirmez votre identité pour déverrouiller le coffre-fort';

  @override
  String get settingsExportShareSubject => 'Sauvegarde Keystow';

  @override
  String get vaultDetailOpenUrlFailed => 'Impossible d’ouvrir ce lien';

  @override
  String get vaultEditLabelUrl => 'URL';

  @override
  String get vaultEditLabelTotp => 'TOTP';

  @override
  String get vaultEditLabelCvv => 'CVV';

  @override
  String get vaultTotpUnsupportedCode =>
      'Ce QR code n’est pas pris en charge. Scannez un code TOTP d’identification à deux facteurs.';

  @override
  String get catNameRequired => 'Saisissez un nom de catégorie';

  @override
  String get catNameDuplicate => 'Une catégorie portant ce nom existe déjà';

  @override
  String catDeleteFailed(String error) {
    return 'Échec de la suppression : $error';
  }

  @override
  String settingsBannerLastBackupFailed(String targets) {
    return '⚠ La dernière sauvegarde a échoué ($targets) : les modifications récentes ne sont peut-être pas sauvegardées. Vérifiez l’autorisation du dossier de sauvegarde ou la connexion au cloud, puis touchez « Sauvegarder maintenant » pour réessayer.';
  }

  @override
  String get settingsExportCsvNotIncluded =>
      'Les cartes, les identités et les éléments de la corbeille ne sont pas inclus, car le format CSV de Bitwarden ne les prend pas en charge.';

  @override
  String get settingsBackupDirInsideApp =>
      'Vous ne pouvez pas utiliser le dossier propre à l’app : les sauvegardes qui s’y trouvent sont supprimées lors de la désinstallation de l’app. Choisissez iCloud Drive ou un autre dossier dans Sur mon iPhone.';

  @override
  String settingsImportInterrupted(int imported, int total) {
    return 'L’importation a été interrompue par le verrouillage automatique (lignes importées : $imported sur $total). Importez de nouveau le même fichier pour terminer ; les éléments déjà importés seront ignorés.';
  }

  @override
  String get settingsImportBackupInterrupted =>
      'La restauration a été interrompue par le verrouillage automatique et n’est pas terminée. Veuillez importer de nouveau.';

  @override
  String get vaultEditAddCustomField => 'Ajouter un champ personnalisé';

  @override
  String get vaultEditCustomFieldNameHint => 'Nom du champ';

  @override
  String get vaultEditCustomFieldValueHint => 'Valeur';

  @override
  String get vaultEditExpMonthInvalid =>
      'Le mois d’expiration doit être compris entre 1 et 12';

  @override
  String get vaultEditExpYearInvalid =>
      'L’année d’expiration doit comporter 2 ou 4 chiffres';

  @override
  String get vaultEditKeyboardNext => 'Suivant';

  @override
  String get vaultEditKeyboardDone => 'OK';

  @override
  String get settingsRebindBiometricsDone =>
      'Le déverrouillage biométrique a été reconfiguré';

  @override
  String get bioPromptTitle => 'Confirmez votre identité';

  @override
  String get bioPromptHint => 'Vérifiez vos données biométriques';

  @override
  String get bioNotRecognized => 'Non reconnu. Réessayez.';

  @override
  String get bioSuccess => 'Vérifié';

  @override
  String get bioRequiredTitle => 'Biométrie requise';

  @override
  String get bioScreenLockRequiredTitle => 'Verrouillage de l’écran requis';

  @override
  String get bioScreenLockSetupDescription =>
      'Configurez d’abord un verrouillage de l’écran dans les paramètres du système.';

  @override
  String get bioGoToSettings => 'Ouvrir les paramètres';

  @override
  String get bioGoToSettingsDescription =>
      'Aucune donnée biométrique n’est enregistrée sur cet appareil. Ajoutez-en dans les paramètres du système.';

  @override
  String get bioLockedOut =>
      'La biométrie est verrouillée après trop de tentatives. Verrouillez l’appareil, puis déverrouillez-le avec son code pour l’utiliser à nouveau.';

  @override
  String get commonErrorGeneric =>
      'Un problème est survenu. Veuillez réessayer.';

  @override
  String get vaultErrorBackupWrongPassword =>
      'Mot de passe de sauvegarde incorrect';

  @override
  String get vaultErrorBackupNewerVersion =>
      'Cette sauvegarde a été créée par une version plus récente de l’app. Mettez d’abord l’app à jour.';

  @override
  String get lockForgotPasswordLink => 'Mot de passe principal oublié ?';

  @override
  String get lockForgotTitle => 'Vous avez oublié votre mot de passe principal';

  @override
  String get lockForgotNoRecoveryTitle =>
      'Votre mot de passe principal ne peut pas être récupéré';

  @override
  String get lockForgotNoRecoveryBody =>
      'Vous seul connaissez votre mot de passe principal. L’app ne le stocke pas et ne l’envoie nulle part, et le développeur ne peut ni le voir ni le réinitialiser. Sans lui, le coffre-fort de cet appareil ne peut pas être ouvert.';

  @override
  String get lockForgotRestoreTitle =>
      'Vous pouvez effacer les données et restaurer une sauvegarde';

  @override
  String get lockForgotRestoreBody =>
      'Si vous avez fait une sauvegarde, effacez les données de cet appareil (désinstallez puis réinstallez l’app ; sur Android, vous pouvez aussi effacer les données de l’app dans les paramètres du système), créez un nouveau coffre-fort, puis restaurez la sauvegarde. Tout ce qui n’a pas été sauvegardé sur cet appareil sera perdu.';

  @override
  String get lockForgotBackupTitle =>
      'Restaurer une sauvegarde nécessite le mot de passe principal avec lequel elle a été créée';

  @override
  String get lockForgotBackupBody =>
      'Une sauvegarde est chiffrée avec le mot de passe principal utilisé au moment de sa création, et ce mot de passe est nécessaire pour la restaurer. Si la sauvegarde a été créée avec le mot de passe que vous avez oublié, elle ne peut pas non plus être restaurée.';

  @override
  String get lockForgotBack => 'Retour au déverrouillage';

  @override
  String get lockShowPassword => 'Afficher le mot de passe';

  @override
  String get lockHidePassword => 'Masquer le mot de passe';

  @override
  String get setupNoRecoveryTitle => 'Retenez votre mot de passe principal';

  @override
  String get setupNoRecoveryBody =>
      'Votre mot de passe principal ne peut être ni récupéré ni réinitialisé. Si vous l’oubliez, ni votre coffre-fort ni les sauvegardes chiffrées avec lui ne pourront être ouverts. Notez-le et conservez-le en lieu sûr.';

  @override
  String get setupWeakTitle => 'Ce mot de passe principal est faible';

  @override
  String get setupWeakBody =>
      'Ce mot de passe principal est facile à deviner : toute personne qui obtient votre appareil ou un fichier de sauvegarde peut essayer des mots de passe hors ligne autant de fois qu’elle le souhaite. Utilisez au moins 12 caractères mêlant majuscules, minuscules, chiffres et symboles, ou quelques mots aléatoires.';

  @override
  String get setupWeakUseAnyway => 'Utiliser quand même';

  @override
  String get setupWeakChange => 'Le modifier';

  @override
  String get setupHaveBackup => 'Vous avez une sauvegarde ? Restaurez-la';

  @override
  String get appErrorTitle => 'Un problème est survenu ici';

  @override
  String get appErrorBody =>
      'Cette partie de l’écran n’a pas pu s’afficher. Revenez en arrière et réessayez ; si le problème persiste, redémarrez l’app.';

  @override
  String get settingsLastBackupLocal => 'Dernière sauvegarde locale';

  @override
  String get settingsLastBackupICloud => 'Dernière sauvegarde iCloud';

  @override
  String get settingsLastBackupGDrive => 'Dernière sauvegarde Google Drive';

  @override
  String get settingsLastBackupNever => 'Jamais';

  @override
  String get settingsBackupLocalFailed =>
      'Échec de la sauvegarde locale. Vérifiez les autorisations du dossier de sauvegarde.';

  @override
  String get settingsBackupICloudFailed =>
      'Échec de la sauvegarde iCloud. Vérifiez votre connexion à iCloud et votre espace de stockage.';

  @override
  String get settingsBackupGDriveFailed =>
      'Échec de la sauvegarde Google Drive. Consultez la ligne Google Drive dans les réglages pour en connaître la raison.';

  @override
  String get settingsBackupTargetLocal => 'locale';

  @override
  String get settingsBackupTargetSeparator => ', ';

  @override
  String get settingsBackupUpToDate =>
      'Rien n’a changé depuis la dernière sauvegarde. Elle est à jour.';

  @override
  String get settingsBackupInProgress => 'Sauvegarde en cours…';

  @override
  String get settingsGDriveSessionExpired =>
      'Déconnecté. Touchez pour vous reconnecter';

  @override
  String get settingsGDriveChecking => 'Vérification…';

  @override
  String settingsBackupAfterSetup(String setting, String result) {
    return '$setting. $result';
  }

  @override
  String restoreBackupInfo(String time, int count) {
    return 'Sauvegarde : $time\nÉléments : $count';
  }

  @override
  String restoreBackupInfoTrash(int n) {
    return ' (dans la corbeille : $n)';
  }

  @override
  String get restoreBackupTimeUnknown => 'date inconnue';

  @override
  String get restoreWrongPasswordRetry =>
      'Mot de passe incorrect. Saisissez le mot de passe principal utilisé lors de la création de cette sauvegarde.';

  @override
  String restoreFailedTitlesTitle(int n) {
    return 'Éléments non restaurés : $n';
  }

  @override
  String restoreFailedTitlesMore(int n) {
    return '… et $n de plus';
  }

  @override
  String get restoreTitle => 'Restaurer une sauvegarde';

  @override
  String get restoreIntro =>
      'Choisissez une sauvegarde à restaurer. Vous aurez besoin du mot de passe principal utilisé lors de la création de la sauvegarde.';

  @override
  String get restoreNoVaultTitle => 'Créez d’abord un coffre-fort';

  @override
  String get restoreNoVaultBody =>
      'La restauration nécessite un coffre-fort dans lequel restaurer. Définissez d’abord un mot de passe principal, puis allez dans Réglages › Restaurer une sauvegarde et choisissez votre sauvegarde.\n\nLors de la restauration, vous saisirez le mot de passe principal utilisé lors de la création de la sauvegarde. Le nouveau coffre-fort peut utiliser le même mot de passe principal ou un nouveau.';

  @override
  String get restoreNoVaultAction => 'Définir le mot de passe principal';

  @override
  String get restoreSectionLocal => 'Dossier de sauvegarde';

  @override
  String get restoreSectionICloud => 'iCloud Drive';

  @override
  String get restoreEmpty => 'Aucune sauvegarde trouvée';

  @override
  String get restoreEmptyReinstallHint =>
      'Si vous avez réinstallé l’app, vos anciennes sauvegardes sont toujours sur ce téléphone — Android ne permet simplement pas à l’app de les lister. Touchez « Choisir un autre fichier de sauvegarde… » ci-dessous et sélectionnez le fichier le plus récent dans Téléchargements › PasswordVault Backups.';

  @override
  String get restoreLoadFailed => 'Impossible de charger les sauvegardes';

  @override
  String get restoreSignInRequired =>
      'Reconnectez-vous à Google Drive pour voir les sauvegardes';

  @override
  String get restoreGoogleSignIn =>
      'Connectez-vous à Google pour voir les sauvegardes dans Drive';

  @override
  String get restoreTapToSignIn => 'Touchez pour vous connecter';

  @override
  String get restoreTapToRetry => 'Touchez pour réessayer';

  @override
  String get restoreICloudEmptyHint =>
      'Sur un téléphone neuf ou réinitialisé, iCloud peut mettre un moment à les afficher. Touchez pour vérifier à nouveau';

  @override
  String get restoreThisVault => 'Ce coffre-fort';

  @override
  String get restoreOtherVault => 'Un autre coffre-fort';

  @override
  String get restorePickFile => 'Choisir un autre fichier de sauvegarde…';

  @override
  String get restoreReadFailed => 'Impossible de lire cette sauvegarde';

  @override
  String get settingsRestoreFromBackup => 'Restaurer une sauvegarde';

  @override
  String get settingsTimeoutImmediate => 'Immédiatement';

  @override
  String get settingsBiometricUnlock => 'Déverrouillage biométrique';

  @override
  String get settingsBiometricEnabled => 'Déverrouillage biométrique activé';

  @override
  String get settingsBiometricDisabled =>
      'Déverrouillage biométrique désactivé';

  @override
  String get settingsAllowScreenshots => 'Autoriser les captures d’écran';

  @override
  String get settingsAllowScreenshotsDetail =>
      'Si cette option est désactivée, l’app ne peut pas apparaître dans les captures d’écran ni dans les enregistrements de l’écran';

  @override
  String get settingsAutofill => 'Remplissage automatique';

  @override
  String get settingsAutofillOn => 'Activé';

  @override
  String get settingsAutofillOff => 'Désactivé';

  @override
  String get settingsAutofillCopyCode => 'Copier le code de validation';

  @override
  String get settingsAutofillCopyCodeDetail =>
      'Copie le code actuel de l’identifiant quand le remplissage automatique insère son mot de passe';

  @override
  String get settingsAutofillDialogTitle =>
      'Remplissage automatique des mots de passe';

  @override
  String get settingsAutofillStatusOn =>
      'Cette app est votre service de saisie automatique.';

  @override
  String get settingsAutofillStatusOff =>
      'Cette app n’est pas encore votre service de saisie automatique. Choisissez-la dans les paramètres du système.';

  @override
  String get settingsAutofillRequirements =>
      'Avant de l’utiliser :\n1. Activez ici, dans les réglages, le déverrouillage biométrique — il vous sera demandé avant tout remplissage.\n2. Pour une app (pas un site web), ajoutez son adresse à l’élément sous la forme androidapp://nom du package, par exemple androidapp://com.example.app.\n3. Dans Chrome, ouvrez Paramètres › Services de saisie automatique et choisissez « Saisie automatique avec un autre service ».\n\nLorsqu’une page signale son champ de code de validation, Keystow peut aussi remplir le code.';

  @override
  String get settingsAutofillStatusOnIos =>
      'Keystow est activé dans Remplissage automatique et mots de passe.';

  @override
  String get settingsAutofillStatusOffIos =>
      'Pas encore activé. Accédez à Réglages › Général › Remplissage automatique et mots de passe, puis activez Keystow.';

  @override
  String get settingsAutofillRequirementsIos =>
      'Utilisation : dans un formulaire de connexion de Safari ou d’une autre app, touchez la suggestion au-dessus du clavier, ou touchez Mots de passe et choisissez Keystow, puis déverrouillez avec Face ID ou votre mot de passe principal.\nAjoutez l’adresse du site web à un identifiant pour qu’il apparaisse en suggestion sur ce site.\nSous iOS 18 ou version ultérieure, Keystow peut aussi remplir les codes de validation des identifiants qui en ont un.';

  @override
  String get settingsAutofillOpenSettings => 'Ouvrir les paramètres du système';

  @override
  String get settingsExportBackupNote =>
      'Cette sauvegarde est protégée par votre mot de passe principal actuel. Ce mot de passe sera nécessaire pour la restaurer — même si vous changez votre mot de passe principal plus tard.';

  @override
  String get settingsExportBackupContinue => 'Exporter';

  @override
  String get settingsChangePwdSuccessOldBackups =>
      'Mot de passe principal modifié. Les sauvegardes créées jusqu’à présent nécessitent toujours l’ancien mot de passe pour être restaurées.';

  @override
  String get settingsImportCsv =>
      'Importer depuis un autre gestionnaire de mots de passe';

  @override
  String get settingsImportCsvSources =>
      'Exports de Bitwarden, 1Password, KeePass, LastPass, Enpass, Chrome, Safari et d’autres';

  @override
  String get settingsImportCsvUnrecognized =>
      'Ce fichier n’est pas reconnu. Formats pris en charge : Bitwarden (CSV ou JSON, y compris JSON protégé par mot de passe) ; 1Password (.1pux ou CSV) ; KeePass / KeePassXC (.kdbx, XML ou CSV) ; Enpass (JSON) ; Dashlane (le zip exporté ou ses fichiers CSV) ; et les exports CSV de LastPass, Proton Pass, NordPass, RoboForm, Chrome, Edge, Firefox et Safari.';

  @override
  String get settingsImportEncryptedFile =>
      'Cet export Bitwarden est chiffré avec la clé de votre compte et ne peut être ouvert que par ce compte Bitwarden. Exportez de nouveau depuis Bitwarden au format .json, ou en .json chiffré avec un mot de passe de fichier.';

  @override
  String get settingsImportFilePasswordBitwarden =>
      'Saisissez le mot de passe du fichier d’export';

  @override
  String get settingsImportFilePasswordKeePass =>
      'Saisissez le mot de passe principal KeePass';

  @override
  String get settingsImportFilePasswordLabel => 'Mot de passe du fichier';

  @override
  String get settingsImportFileWrongPassword =>
      'Mot de passe incorrect. Veuillez réessayer.';

  @override
  String get settingsImportKeePassWrongPassword =>
      'Mot de passe principal ou fichier clé incorrect. Veuillez réessayer.';

  @override
  String get settingsImportKeyFile => 'Fichier clé';

  @override
  String get settingsImportKeyFileNone => 'Aucun (facultatif)';

  @override
  String get settingsImportKeyFileChoose => 'Choisir';

  @override
  String get settingsImportKeyFileRemove => 'Ne pas utiliser de fichier clé';

  @override
  String settingsImportUnsupportedFile(String detail) {
    return 'Ce fichier utilise une version ou une méthode de chiffrement qui n’est pas encore prise en charge ($detail). Exportez-le en XML ou CSV depuis l’app d’origine et importez ce fichier à la place.';
  }

  @override
  String get settingsBackupDirNotWritable =>
      'Impossible d’écrire dans ce dossier. Choisissez-en un autre.';

  @override
  String get settingsIosStopLocalBackup =>
      'Ne plus sauvegarder dans ce dossier';

  @override
  String get settingsIosStopLocalBackupTitle =>
      'Arrêter la sauvegarde locale ?';

  @override
  String get settingsIosStopLocalBackupContent =>
      'Les sauvegardes automatiques ne seront plus écrites dans ce dossier. Les fichiers de sauvegarde qui s’y trouvent déjà sont conservés.';

  @override
  String get settingsIosStopLocalBackupNoCloud =>
      'La sauvegarde iCloud est désactivée : les sauvegardes automatiques s’arrêteront donc jusqu’à ce que vous les configuriez à nouveau.';

  @override
  String get settingsIosStopLocalBackupConfirm => 'Arrêter';

  @override
  String get settingsLicenses => 'Licences open source';

  @override
  String get settingsFeedback => 'Commentaires';

  @override
  String get settingsPrivacyPolicy => 'Politique de confidentialité';

  @override
  String get settingsComingSoon => 'Bientôt disponible';

  @override
  String get settingsOpenLinkFailed => 'Impossible d’ouvrir le lien';

  @override
  String get vaultDetailSectionPasswordHistory =>
      'Historique des mots de passe';

  @override
  String vaultDetailPasswordHistoryShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afficher $count anciens mots de passe',
      one: 'Afficher $count ancien mot de passe',
    );
    return '$_temp0';
  }

  @override
  String get vaultDetailPasswordHistoryHide =>
      'Masquer les anciens mots de passe';

  @override
  String vaultDetailPasswordHistoryEntry(String date) {
    return 'Remplacé : $date';
  }

  @override
  String get vaultListQuickCopyCopyTotpCode => 'Copier le code de validation';

  @override
  String get vaultListQuickCopyLabelTotpCode => 'Code de validation';

  @override
  String get vaultListEmptyRestoreHint =>
      'Vous avez une sauvegarde ? Restaurez-la';

  @override
  String vaultHealthReusedGroup(int count) {
    return '$count éléments partagent ce mot de passe';
  }

  @override
  String get vaultTotpPermissionDeniedTitle =>
      'L’accès à l’appareil photo est désactivé';

  @override
  String get vaultTotpPermissionDeniedBody =>
      'La numérisation nécessite l’appareil photo. Autorisez l’accès à l’appareil photo pour cette app dans les paramètres du système, ou saisissez la clé manuellement.';

  @override
  String get vaultTotpCameraErrorTitle => 'Appareil photo indisponible';

  @override
  String get vaultTotpCameraErrorBody =>
      'L’appareil photo n’a pas pu démarrer. Vous pouvez saisir la clé manuellement.';

  @override
  String get vaultTotpOpenSettings => 'Ouvrir les réglages';

  @override
  String get vaultTotpOpenSettingsFailed =>
      'Impossible d’ouvrir les paramètres du système. Activez-y l’accès à l’appareil photo pour cette app.';

  @override
  String get vaultA11yShow => 'Afficher';

  @override
  String get vaultA11yHide => 'Masquer';

  @override
  String get vaultA11yOpenUrl => 'Ouvrir le site web';

  @override
  String get vaultA11yFavorite => 'Ajouter aux favoris';

  @override
  String get vaultA11yUnfavorite => 'Retirer des favoris';

  @override
  String get vaultA11ySearch => 'Rechercher';

  @override
  String get vaultA11yLock => 'Verrouiller le coffre-fort';

  @override
  String get vaultA11yBack => 'Retour';

  @override
  String get vaultA11yGeneratePassword => 'Générer un mot de passe';

  @override
  String get vaultA11yNewItem => 'Nouvel élément';

  @override
  String get vaultA11yScanQr => 'Scanner un QR code';

  @override
  String get vaultA11yRemove => 'Retirer';

  @override
  String get catA11yReorder => 'Faire glisser pour réorganiser';

  @override
  String vaultListBackupFailingBanner(int count) {
    return 'La sauvegarde a échoué $count fois de suite. Touchez pour vérifier.';
  }

  @override
  String vaultListSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recherche ($count éléments)',
      one: 'Recherche ($count élément)',
      zero: 'Rechercher',
    );
    return '$_temp0';
  }

  @override
  String get vaultListFilterFavorites => 'Favoris';

  @override
  String vaultListHealthWeak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mots de passe faibles',
      one: '$count mot de passe faible',
    );
    return '$_temp0';
  }

  @override
  String vaultListHealthReused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count groupes de mots de passe réutilisés',
      one: '$count groupe de mots de passe réutilisés',
    );
    return '$_temp0';
  }

  @override
  String get vaultListRecentlyUsed => 'Utilisés récemment';

  @override
  String vaultA11yCopyPasswordOf(String title) {
    return 'Copier le mot de passe de $title';
  }

  @override
  String get vaultA11ySort => 'Trier';

  @override
  String get vaultA11yRefresh => 'Actualiser';

  @override
  String get vaultDetailTotpCode => 'Code de validation';

  @override
  String get settingsSectionVault => 'Coffre-fort';

  @override
  String get settingsSectionBackupSync => 'Sauvegarde et synchronisation';

  @override
  String get settingsBackupLocalGroup => 'Sur cet appareil';

  @override
  String get settingsBackupCloudGroup => 'Cloud';

  @override
  String get settingsDataTransfer => 'Importer et exporter';

  @override
  String get genA11yHistory => 'Historique de génération';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get appearanceTitle => 'Apparence';

  @override
  String get themeModeSystem => 'Comme le système';

  @override
  String get themeModeLight => 'Clair';

  @override
  String get themeModeDark => 'Sombre';

  @override
  String get navDevices => 'Devices';
}
