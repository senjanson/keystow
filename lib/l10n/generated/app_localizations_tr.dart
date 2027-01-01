// ignore_for_file: text_direction_code_point_in_literal

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get commonSave => 'Kaydet';

  @override
  String get commonCancel => 'Vazgeç';

  @override
  String get commonConfirm => 'Onayla';

  @override
  String get commonDelete => 'Sil';

  @override
  String get commonDone => 'Bitti';

  @override
  String get commonCopy => 'Kopyala';

  @override
  String get commonEdit => 'Düzenle';

  @override
  String get commonNotNow => 'Şimdi değil';

  @override
  String snackCopyFailed(String error) {
    return 'Kopyalanamadı: $error';
  }

  @override
  String get navVault => 'Kasa';

  @override
  String get navGenerator => 'Oluşturucu';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get localeSystem => 'Sistemle aynı';

  @override
  String get localeChooseDialogTitle => 'Dil seçin';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsSectionGeneral => 'Genel';

  @override
  String get settingsSectionSecurity => 'Güvenlik';

  @override
  String get settingsSectionData => 'Veriler';

  @override
  String get settingsSectionAbout => 'Hakkında';

  @override
  String get settingsLanguageTitle => 'Dil';

  @override
  String get authSetupTitle => 'Ana parolayı belirleyin';

  @override
  String get authSetupHelp =>
      'Bu parola kasanızın tamamının kilidini açar. Kurtarılamaz.';

  @override
  String get authSetupMasterPasswordLabel => 'Ana parola';

  @override
  String get authSetupConfirmPasswordLabel => 'Parolayı onaylayın';

  @override
  String get authSetupPasswordTooShort => 'Parola en az 8 karakter olmalıdır';

  @override
  String get authSetupPasswordRequired => 'Lütfen bir parola girin';

  @override
  String get authSetupPasswordMismatch => 'Parolalar eşleşmiyor';

  @override
  String get authSetupStrengthLabel => 'Güç';

  @override
  String get authSetupStrengthUnknown => 'Girilmedi';

  @override
  String get authSetupStrengthWeak => 'Zayıf';

  @override
  String get authSetupStrengthFair => 'Orta';

  @override
  String get authSetupStrengthStrong => 'Güçlü';

  @override
  String get authSetupStrengthVeryStrong => 'Çok güçlü';

  @override
  String get authSetupBiometricUnlock => 'Biyometrik kilit açma';

  @override
  String get authSetupBiometricReason =>
      'Biyometrik kilit açmayı etkinleştirmek için kimliğinizi doğrulayın';

  @override
  String get authSetupBiometricSkipped =>
      'Biyometrik doğrulama iptal edildi; biyometrik kilit açma etkinleştirilmedi.';

  @override
  String get authSetupCreateButton => 'Kasa oluştur';

  @override
  String get authLockSubtitle => 'Ana parolayı girin';

  @override
  String get authLockPasswordHint => 'Ana parola';

  @override
  String get authLockWrongPassword => 'Yanlış parola, lütfen tekrar deneyin';

  @override
  String authLockWrongPasswordCount(int count) {
    return 'Yanlış parola ($count başarısız deneme)';
  }

  @override
  String authLockThrottled(String wait) {
    return 'Çok fazla yanlış deneme. $wait sonra tekrar deneyin';
  }

  @override
  String authLockWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saniye',
    );
    return '$_temp0';
  }

  @override
  String authLockWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dakika',
    );
    return '$_temp0';
  }

  @override
  String get authLockUnlockButton => 'Kilidi aç';

  @override
  String get authLockFaceId => 'Face ID';

  @override
  String get authLockTouchId => 'Touch ID';

  @override
  String get vaultListTitle => 'Kasa';

  @override
  String vaultListItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öğe',
    );
    return '$_temp0';
  }

  @override
  String get vaultListSortGrouped => 'Gruplu';

  @override
  String get vaultListSortAlphabetical => 'A → Z';

  @override
  String get vaultListSortRecentlyUsed => 'Son kullanılan';

  @override
  String get vaultListSortAddedTime => 'En yeni';

  @override
  String get vaultListSortSheetTitle => 'Sırala';

  @override
  String get vaultListSortLabelGrouped => 'Gruplu';

  @override
  String get vaultListSortLabelAlphabetical => 'Alfabetik';

  @override
  String get vaultListSortLabelRecentlyUsed => 'Son kullanılanlar';

  @override
  String get vaultListSortLabelNewest => 'Önce en yeniler';

  @override
  String get vaultListFilterAll => 'Tümü';

  @override
  String get vaultListOverflowCategories => 'Kategoriler';

  @override
  String get vaultListOverflowTrash => 'Çöp Kutusu';

  @override
  String get vaultListSearchHint => 'Başlık, kullanıcı adı, URL ara…';

  @override
  String get vaultListSearchEmpty => 'Aramak için yazmaya başlayın';

  @override
  String get vaultListSearchNoResult => 'Eşleşen öğe bulunamadı';

  @override
  String vaultListSearchError(String error) {
    return 'Arama başarısız oldu: $error';
  }

  @override
  String get vaultListSectionFavorites => 'Favoriler';

  @override
  String get vaultListSectionOther => 'Diğer';

  @override
  String vaultListErrorLoading(String error) {
    return 'Hata: $error';
  }

  @override
  String get vaultListTrashDialogTitle => 'Çöp Kutusu\'na taşı';

  @override
  String vaultListTrashDialogContent(String title) {
    return '“$title” Çöp Kutusu\'na taşınacak. Orada geri yükleyebilir veya kalıcı olarak silebilirsiniz.';
  }

  @override
  String get vaultListTrashConfirm => 'Çöp Kutusu\'na taşı';

  @override
  String vaultListQuickCopyCopied(String label) {
    return '$label kopyalandı (30 sn sonra silinir)';
  }

  @override
  String vaultListQuickCopyLoadError(String error) {
    return 'Yüklenemedi: $error';
  }

  @override
  String get vaultListQuickCopyNoData => 'Veriler yüklenemedi';

  @override
  String get vaultListQuickCopyNoFields =>
      'Bu öğe türünde hızlı kopyalanacak alan yok';

  @override
  String get vaultListQuickCopyCopyUsername => 'Kullanıcı adını kopyala';

  @override
  String get vaultListQuickCopyCopyPassword => 'Parolayı kopyala';

  @override
  String get vaultListQuickCopyCopyTotpSecret => 'TOTP anahtarını kopyala';

  @override
  String get vaultListQuickCopyCopyCardNumber => 'Kart numarasını kopyala';

  @override
  String get vaultListQuickCopyCopyCvv => 'CVV\'yi kopyala';

  @override
  String get vaultListQuickCopyLabelUsername => 'Kullanıcı adı';

  @override
  String get vaultListQuickCopyLabelPassword => 'Parola';

  @override
  String get vaultListQuickCopyLabelTotpSecret => 'TOTP anahtarı';

  @override
  String get vaultListQuickCopyLabelCardNumber => 'Kart numarası';

  @override
  String get vaultListQuickCopyLabelCvv => 'CVV';

  @override
  String get vaultListEmptyTitle => 'Henüz öğe yok';

  @override
  String get vaultListEmptySubtitle =>
      'İlk öğenizi eklemek için + simgesine dokunun';

  @override
  String get vaultListDbIntegrityTitle =>
      'Veritabanı bütünlük denetimi başarısız oldu';

  @override
  String get vaultListDbIntegrityContent =>
      'Veritabanı bozulmuş olabilir.\n\nHemen bir yedekten geri yüklemeniz veya yardım için geliştiriciyle iletişime geçmeniz önerilir.';

  @override
  String get vaultListDbIntegrityIgnore => 'Yok say';

  @override
  String get vaultListDbIntegrityRestore => 'Yedeği geri yükle';

  @override
  String get vaultListIosBackupTitle => 'Otomatik yedeklemeyi yapılandırın';

  @override
  String get vaultListIosBackupContent =>
      'Uygulama çökerse veya silinirse veri kaybını önlemek için otomatik yedeklemeyi şimdi açmanız önemle önerilir: Dosyalar uygulamasında bir klasör seçin (iCloud Drive\'da veya üçüncü taraf bir bulut hizmetinde bir klasör önerilir); şifreli yedekler otomatik olarak oraya yazılır.\n\nBunu daha sonra Ayarlar\'dan değiştirebilirsiniz.';

  @override
  String get vaultListIosBackupLater => 'Daha sonra';

  @override
  String get vaultListIosBackupIcloud => 'iCloud\'u aç';

  @override
  String get vaultListIosBackupChooseDir => 'Klasör seç';

  @override
  String get vaultListIosIcloudUnavailable =>
      'Bu aygıtta iCloud kullanılamıyor. Lütfen bunun yerine harici bir klasör seçin.';

  @override
  String get vaultListIosIcloudSignIn =>
      'iCloud kullanılamıyor. iCloud\'a giriş yaptığınızdan ve iCloud Drive\'ın açık olduğundan emin olun. Hâlâ çalışmıyorsa bu derlemenin iCloud erişimi yoktur; bunun yerine bir klasör seçin.';

  @override
  String get vaultListIosIcloudEnabled => 'iCloud Drive yedeklemesi açıldı';

  @override
  String get vaultListIosNoDirSelected =>
      'Klasör seçilmedi. Bir sonraki açılışta size yeniden hatırlatılacak.';

  @override
  String vaultListIosDirEnabled(String dir) {
    return 'Otomatik yedekleme açıldı: $dir';
  }

  @override
  String get vaultEditNavCancel => 'Vazgeç';

  @override
  String get vaultEditNavSave => 'Kaydet';

  @override
  String get vaultEditNavTitleNew => 'Yeni öğe';

  @override
  String get vaultEditNavTitleEdit => 'Düzenle';

  @override
  String get vaultEditDiscardTitle => 'Değişiklikler atılsın mı?';

  @override
  String get vaultEditDiscardContent =>
      'Kaydedilmemiş değişiklikleriniz var.\nAtılan değişiklikler geri alınamaz.';

  @override
  String get vaultEditDiscardKeepEditing => 'Düzenlemeye devam et';

  @override
  String get vaultEditDiscardConfirm => 'Değişiklikleri at';

  @override
  String get vaultDraftLossTitle => 'Kaydedilmemiş değişiklikleriniz var';

  @override
  String get vaultDraftLossContent =>
      'Kilitlenmeden önce bir öğeyi düzenliyordunuz ve kaydedilmedi.\nDüzenlemeye devam etmek için kilidi açın. Şimdi çıkarsanız değişiklikler kaybolur.';

  @override
  String get vaultDraftLossStay => 'Çıkma';

  @override
  String get vaultDraftLossQuit => 'Yine de çık';

  @override
  String get vaultEditLeftoverTitle => 'Bazı içerikler kaydedilmeyecek';

  @override
  String get vaultEditLeftoverBody =>
      'Tür değiştiği için bu içeriklerin yeri kalmadı; kaydedilmeyecekler:';

  @override
  String get vaultEditLeftoverSave => 'Yine de kaydet';

  @override
  String vaultEditSaveFailed(String error) {
    return 'Kaydedilemedi: $error';
  }

  @override
  String get vaultEditFieldTitle => 'Başlık';

  @override
  String get vaultEditFieldTitleHint => 'örn. GitHub';

  @override
  String get vaultEditFieldTitleRequired => 'Lütfen bir başlık girin';

  @override
  String get vaultEditTypeLogin => 'Giriş';

  @override
  String get vaultEditTypeCard => 'Kart';

  @override
  String get vaultEditTypeIdentity => 'Kimlik';

  @override
  String get vaultEditTypeNote => 'Not';

  @override
  String get vaultEditSectionCredentials => 'Kimlik bilgileri';

  @override
  String get vaultEditSectionNotes => 'Notlar';

  @override
  String get vaultEditSectionCard => 'Kart';

  @override
  String get vaultEditSectionIdentity => 'Kimlik';

  @override
  String get vaultEditSectionAddress => 'Adres';

  @override
  String get vaultEditSectionNoteContent => 'Not';

  @override
  String get vaultEditSectionOrganise => 'Organize et';

  @override
  String get vaultEditFieldUsername => 'Kullanıcı adı';

  @override
  String get vaultEditFieldPassword => 'Parola';

  @override
  String get vaultEditFieldTotp => 'TOTP';

  @override
  String get vaultEditFieldNote => 'Not';

  @override
  String get vaultEditFieldCardholder => 'Kart sahibi';

  @override
  String get vaultEditFieldCardNumber => 'Numara';

  @override
  String get vaultEditFieldCardBrand => 'Marka';

  @override
  String get vaultEditFieldExpMonth => 'Son kullanma ayı';

  @override
  String get vaultEditFieldExpYear => 'Son kullanma yılı';

  @override
  String get vaultEditFieldCvv => 'CVV';

  @override
  String get vaultEditFieldFirstName => 'Ad';

  @override
  String get vaultEditFieldLastName => 'Soyadı';

  @override
  String get vaultEditFieldEmail => 'E-posta';

  @override
  String get vaultEditFieldPhone => 'Telefon';

  @override
  String get vaultEditFieldAddress => 'Adres';

  @override
  String get vaultEditHintOptional => 'İsteğe bağlı';

  @override
  String get vaultEditHintCardholderName => 'Kart üzerindeki ad';

  @override
  String get vaultEditHintCardNumber => '0000 0000 0000 0000';

  @override
  String get vaultEditHintCardBrand => 'Visa / Mastercard…';

  @override
  String get vaultEditHintExpMonth => 'AA';

  @override
  String get vaultEditHintExpYear => 'YYYY';

  @override
  String get vaultEditHintCvv => '•••';

  @override
  String get vaultEditHintSecureNote => 'Şifreli notunuzu buraya girin…';

  @override
  String get vaultEditNoteRequired => 'Lütfen içerik girin';

  @override
  String get vaultEditPasswordHintAutoGenerate =>
      'Oluşturmak için düğmeye dokunun';

  @override
  String get vaultEditTotpHint => 'QR kodu tarayın veya elle girin';

  @override
  String get vaultEditNotesHint => 'Not ekleyin…';

  @override
  String get vaultEditAddUrl => 'URL ekle';

  @override
  String get vaultEditFieldCategory => 'Kategori';

  @override
  String get vaultEditFieldFavorite => 'Favori';

  @override
  String get vaultEditCategoryNone => 'Yok';

  @override
  String get vaultEditCategoryPickerTitle => 'Kategori seçin';

  @override
  String get vaultEditCategoryPickerNone => 'Yok';

  @override
  String vaultDetailLoadError(String error) {
    return 'Yüklenemedi: $error';
  }

  @override
  String get vaultDetailNotFound => 'Öğe bulunamadı';

  @override
  String get vaultDetailSectionCustom => 'Özel';

  @override
  String get vaultDetailSectionHistory => 'Geçmiş';

  @override
  String get vaultDetailFieldWebsite => 'Web sitesi';

  @override
  String get vaultDetailFieldExpiry => 'Son kullanma';

  @override
  String get vaultDetailFieldName => 'Ad';

  @override
  String get vaultDetailFieldContent => 'İçerik';

  @override
  String get vaultDetailTotpInvalidKey => 'Geçersiz anahtar';

  @override
  String vaultDetailCopiedAutoClear(String label) {
    return '$label kopyalandı (30 sn sonra silinir)';
  }

  @override
  String get vaultDetailHistoryLastUsed => 'Son kullanım';

  @override
  String get vaultDetailHistoryModified => 'Değiştirilme';

  @override
  String get vaultDetailHistoryCreated => 'Oluşturulma';

  @override
  String get vaultDetailTimeJustNow => 'şimdi';

  @override
  String get vaultDetailMoreTooltip => 'Daha fazla';

  @override
  String get vaultTrashTitle => 'Çöp Kutusu';

  @override
  String get vaultTrashEmpty => 'Boşalt';

  @override
  String get vaultTrashBannerText =>
      'Öğeler 30 gün sonra otomatik olarak silinir.';

  @override
  String get vaultTrashEmptyTitle => 'Çöp Kutusu boş';

  @override
  String vaultTrashDaysLeft(int days) {
    return '$days gün kaldı';
  }

  @override
  String get vaultTrashMenuRestore => 'Geri yükle';

  @override
  String get vaultTrashMenuDelete => 'Kalıcı olarak sil';

  @override
  String get vaultTrashMenuTooltip => 'İşlemler';

  @override
  String get vaultTrashConfirmEmptyTitle => 'Çöp Kutusu\'nu boşalt';

  @override
  String get vaultTrashConfirmEmptyContent =>
      'Çöp Kutusu\'ndaki tüm öğeler kalıcı olarak silinecek ve kurtarılamayacak.';

  @override
  String get vaultTrashConfirmEmptyAction => 'Boşalt';

  @override
  String get vaultTrashConfirmDeleteTitle => 'Kalıcı olarak sil';

  @override
  String vaultTrashConfirmDeleteContent(String title) {
    return '“$title” kalıcı olarak silinecek ve kurtarılamayacak.';
  }

  @override
  String vaultTrashRestoredSnack(String title) {
    return '“$title” geri yüklendi';
  }

  @override
  String vaultTrashDeletedSnack(String title) {
    return '“$title” kalıcı olarak silindi';
  }

  @override
  String vaultTrashLoadError(String error) {
    return 'Yüklenemedi: $error';
  }

  @override
  String get vaultHealthTitle => 'Parola sağlığı';

  @override
  String vaultHealthScanError(String error) {
    return 'Tarama başarısız oldu: $error';
  }

  @override
  String get vaultHealthScanning => 'Kasa taranıyor…';

  @override
  String get vaultHealthHeadlineAllClear => 'Her şey yolunda';

  @override
  String get vaultHealthHeadlineGood => 'İyi, ama…';

  @override
  String get vaultHealthHeadlineNeedsAttention => 'Dikkat gerekiyor';

  @override
  String get vaultHealthScoreOf100 => '100 ÜZERİNDEN';

  @override
  String vaultHealthIssuesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öğe',
    );
    return '$_temp0';
  }

  @override
  String vaultHealthNeedsAttentionDetail(int issues, int total) {
    return '$total öğeden $issues tanesi dikkat gerektiriyor.';
  }

  @override
  String get vaultHealthStatWeak => 'Zayıf';

  @override
  String get vaultHealthStatReused => 'Tekrar kullanılan';

  @override
  String get vaultHealthKindWeak => 'Zayıf';

  @override
  String get vaultHealthKindReused => 'Tekrar kullanılan';

  @override
  String get vaultHealthKindUnreadable => 'Okunamıyor';

  @override
  String get vaultHealthAllClearTitle => 'Her şey yolunda';

  @override
  String get vaultHealthAllClearSubtitle =>
      'Zayıf veya tekrar kullanılan parola bulunamadı';

  @override
  String get vaultTotpNavCancel => 'Vazgeç';

  @override
  String get vaultTotpTitle => 'QR tara';

  @override
  String get vaultTotpFrameHint => 'Kodu çerçevenin içine yerleştirin';

  @override
  String get vaultTotpEnterManually => 'Anahtarı elle girin';

  @override
  String get vaultIconTitle => 'Simge seçin';

  @override
  String get vaultIconSearchHint => 'Ara';

  @override
  String get vaultIconTabBrands => 'Markalar';

  @override
  String get vaultIconTabUpload => 'Yükle';

  @override
  String get vaultIconCurrentLabel => 'Geçerli';

  @override
  String get vaultIconPickFromGallery => 'Fotoğraf arşivinden seçin';

  @override
  String get vaultIconAutoCrop => 'Otomatik olarak kare kırpılır';

  @override
  String get vaultIconSelectButton => 'Fotoğraf seç';

  @override
  String vaultIconUploadError(String error) {
    return 'Görüntü işlenemedi: $error';
  }

  @override
  String get vaultIconResetToAuto => 'Otomatik simgeye dön';

  @override
  String get vaultIconNoMatch => 'Eşleşen marka bulunamadı';

  @override
  String get vaultIconCropTitle => 'Simgeyi kırp';

  @override
  String get catTitle => 'Kategoriler';

  @override
  String catCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kategori',
    );
    return '$_temp0';
  }

  @override
  String catItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öğe',
    );
    return '$_temp0';
  }

  @override
  String get catEmptyTitle => 'Henüz kategori yok';

  @override
  String get catEmptyAddFirst => 'İlk kategoriyi ekleyin';

  @override
  String get catDialogTitleNew => 'Yeni kategori';

  @override
  String get catDialogTitleEdit => 'Kategoriyi düzenle';

  @override
  String get catFieldNameLabel => 'Kategori adı';

  @override
  String get catFieldNameHint => 'örn. İş';

  @override
  String get catSectionIcon => 'Simge';

  @override
  String get catSectionColor => 'Renk';

  @override
  String get catDeleteTitle => 'Kategoriyi sil';

  @override
  String catDeleteContent(String name) {
    return '“$name” kategorisi silinsin mi? Bu kategorideki öğeler kategorisiz kalacak.';
  }

  @override
  String get genTitle => 'Oluşturucu';

  @override
  String get genCopiedSnack => 'Kopyalandı · 30 sn sonra silinir';

  @override
  String get genGeneratedLabel => 'Oluşturuldu';

  @override
  String genWordCount(int count) {
    return '$count kelime';
  }

  @override
  String genEntropyHint(int chars, int bits) {
    return '$chars karakter · $bits bit entropi';
  }

  @override
  String get genStrengthLabel => 'Güç';

  @override
  String get genModeRandom => 'Rastgele';

  @override
  String get genModePassphrase => 'Parola öbeği';

  @override
  String get genModePassword => 'Parola';

  @override
  String get genModePin => 'PIN';

  @override
  String get genLength => 'Uzunluk';

  @override
  String get genWords => 'Kelime';

  @override
  String get genUppercase => 'Büyük harf';

  @override
  String get genLowercase => 'Küçük harf';

  @override
  String get genDigits => 'Rakam';

  @override
  String get genSymbols => 'Sembol';

  @override
  String get genSeparatorLabel => 'Ayırıcı';

  @override
  String get genSepHyphen => 'Kısa çizgi';

  @override
  String get genSepUnderscore => 'Alt çizgi';

  @override
  String get genSepDot => 'Nokta';

  @override
  String get genSepSpace => 'Boşluk';

  @override
  String genHistoryTitle(int count) {
    return 'Son oluşturulanlar · $count';
  }

  @override
  String get genClearHistory => 'Geçmişi temizle';

  @override
  String get genUsePassword => 'Kullan';

  @override
  String get genUseTooltip => 'Bu parolayı kullan';

  @override
  String get genSheetTitle => 'Parola oluştur';

  @override
  String get settingsAutoLockPickerTitle => 'OTOMATİK KİLİT';

  @override
  String get settingsTimeout30s => '30 saniye';

  @override
  String get settingsTimeout1m => '1 dakika';

  @override
  String get settingsTimeout5m => '5 dakika';

  @override
  String get settingsTimeout15m => '15 dakika';

  @override
  String get settingsTimeoutNever => 'Asla';

  @override
  String get settingsAutoLock => 'Otomatik kilit';

  @override
  String get settingsHealthReport => 'Sağlık raporu';

  @override
  String get settingsChangeMasterPassword => 'Ana parolayı değiştir';

  @override
  String get settingsRebindBiometrics => 'Biyometriyi yeniden ayarla';

  @override
  String get settingsChangePwdTitle => 'Ana parolayı değiştir';

  @override
  String get settingsChangePwdCurrentLabel => 'Geçerli parola';

  @override
  String get settingsChangePwdCurrentRequired =>
      'Lütfen geçerli parolayı girin';

  @override
  String get settingsChangePwdNewLabel => 'Yeni parola';

  @override
  String get settingsChangePwdConfirmLabel => 'Yeni parolayı onaylayın';

  @override
  String get settingsChangePwdInputHint => 'Parolayı girin';

  @override
  String get settingsChangePwdSuccess => 'Ana parola güncellendi';

  @override
  String get settingsBackupFolder => 'Yedekleme klasörü';

  @override
  String get settingsBackupNow => 'Şimdi yedekle';

  @override
  String get settingsResetToDefaultFolder => 'Varsayılan klasöre sıfırla';

  @override
  String get settingsCompleteIosSetup => 'iOS kurulumunu tamamla';

  @override
  String get settingsBackupNowUnlockFirst =>
      'Lütfen önce kasanın kilidini açın';

  @override
  String get settingsBackupSuccess => 'Yedekleme tamamlandı';

  @override
  String get settingsBackupFailed =>
      'Yedekleme başarısız oldu. Klasör izinlerini veya bulut bağlantısını kontrol edin';

  @override
  String get settingsAutoBackupDirSet =>
      'Yedekleme klasörü ayarlandı. iOS otomatik yedeklemesi açıldı';

  @override
  String get settingsAutoBackupDirSetGeneric => 'Yedekleme klasörü ayarlandı';

  @override
  String get settingsPickFolderDialogTitle => 'Yedekleme klasörünü seçin';

  @override
  String get settingsBackupDirCleared =>
      'Bu klasöre yedekleme durduruldu. Otomatik yedeklemeler yeniden ayarlanana kadar çalışmaz';

  @override
  String get settingsBackupDirClearedGeneric =>
      'Varsayılan yedekleme klasörüne dönüldü';

  @override
  String get settingsSandboxWarningTitle =>
      'Uyarı: Klasör uygulamanın korumalı alanında';

  @override
  String get settingsSandboxWarningContent =>
      'Seçtiğiniz klasör bu uygulamanın korumalı alanında bulunuyor. Uygulamayı silmek veya yeniden yüklemek tüm yedekleme dosyalarını kalıcı olarak siler.\n\nLütfen uygulamanın dışında bir klasör seçin, örneğin:\n• macOS: ~/Documents, harici disk, iCloud Drive\n• Android: İndirilenler, Documents veya SD karttaki ortak bir klasör\n• iOS: Dosyalar uygulamasıyla iCloud Drive\'da veya uygulamanın dışında bir klasör seçin\n\nBu klasör yine de kullanılsın mı?';

  @override
  String get settingsSandboxWarningUseAnyway => 'Yine de kullan';

  @override
  String get settingsIosAutoBackupSetupTitle =>
      'iOS otomatik yedeklemesini açın';

  @override
  String get settingsIosAutoBackupSetupContent =>
      'Uygulama silindiğinde veya yeniden yüklendiğinde varsayılan Belgeler klasörünün sistem tarafından temizlenmesini önlemek için iOS otomatik yedeklemesi tek seferlik bir kurulum gerektirir.\n\nAşağıdakilerden birini seçin:\n1. Uygulamanın korumalı alanı dışında bir klasör seçin (iCloud Drive önerilir)\n2. iCloud Drive bulut yedeklemesini açın';

  @override
  String get settingsIosAutoBackupSetupEnableIcloud => 'iCloud\'u aç';

  @override
  String get settingsIosAutoBackupSetupChooseFolder => 'Klasör seç';

  @override
  String get iosBackupWirelessDataNote =>
      'Bir klasör seçtikten sonra iOS, kablosuz veriye izin verip vermeyeceğinizi sorabilir. Sistem bunu klasöre erişildiğinde gösterir; yedek yalnızca seçtiğiniz klasöre yazılır ve bu adım ağ bağlantısı gerektirmez.';

  @override
  String get settingsBannerIosNotConfigured =>
      'iOS otomatik yedeklemesi açık değil. Önce uygulamanın korumalı alanı dışında bir klasör seçmeli veya bulut yedeklemesini açmalısınız.';

  @override
  String get settingsBannerAndroidDefault =>
      'Klasör yapılandırılmadığında otomatik yedekleme, sistemin İndirilenler klasöründeki “PasswordVault Backups” klasörüne yazılır; bu klasör uygulama silindikten sonra da korunur. Telefon kaybolursa veya fabrika ayarlarına sıfırlanırsa yedek de kaybolur; bu yüzden yedekleme dosyalarını zaman zaman bir bilgisayara veya bulut depolamaya kopyalayın.';

  @override
  String get settingsBannerIosCloudOnly =>
      'iOS\'ta yerel otomatik yedekleme için Dosyalar uygulamasıyla harici bir klasör seçmeniz gerekir. Şu anda yalnızca bulut yedeklemesi açık; ikinci bir güvence katmanı olarak harici bir klasör de seçmeyi düşünün.';

  @override
  String get settingsBannerDefault =>
      'Klasör yapılandırılmadığında yedekleme varsayılan konuma yazılır. Bulut yedeklemesini de açmanız veya uygulamanın dışında bir klasör seçmeniz önerilir.';

  @override
  String get settingsBannerSandboxWarning =>
      '⚠ Geçerli yedekleme klasörü uygulamanın korumalı alanında. Uygulamayı silmek veya yeniden yüklemek tüm yedekleri siler. Lütfen korumalı alanın dışındaki bir klasöre geçin veya bulut yedeklemesini açın.';

  @override
  String get settingsBackupDirDetailNotConfigured => 'Yapılandırılmadı';

  @override
  String get settingsBackupDirDetailNoLocalFolder => 'Yerel klasör seçilmedi';

  @override
  String get settingsBackupDirDetailDefault => 'Varsayılan';

  @override
  String get settingsBackupDirDetailLoading => 'Yükleniyor…';

  @override
  String get settingsICloudUploaded => 'Son yedek iCloud\'da';

  @override
  String get settingsICloudUploading =>
      'Bu aygıta kaydedildi, yüklenmeyi bekliyor';

  @override
  String get settingsICloudQuotaExceeded => 'iCloud dolu. Son yedek yüklenmedi';

  @override
  String get settingsICloudUploadFailed => 'Son yedek yüklenemedi';

  @override
  String get settingsICloudBackupMissing => 'Son yedek eksik. Şimdi yedekleyin';

  @override
  String get settingsICloudBackup => 'iCloud Drive yedeklemesi';

  @override
  String get settingsICloudUnavailableHint =>
      'Kullanılamıyor. iOS Ayarlar\'ında iCloud Drive\'ı açın, sonra buraya dönün';

  @override
  String get settingsICloudUnavailable =>
      'iCloud kullanılamıyor. iCloud\'a giriş yaptığınızdan ve iCloud Drive\'ın açık olduğundan emin olun. Hâlâ çalışmıyorsa bu derlemenin iCloud erişimi yoktur; bunun yerine bir yedekleme klasörü kullanın.';

  @override
  String get settingsICloudEnabled => 'iCloud Drive yedeklemesi açıldı';

  @override
  String get settingsICloudDisabledIosWarning =>
      'iCloud Drive yedeklemesi kapatıldı. iOS otomatik yedeklemesi şimdi duraklatıldı';

  @override
  String get settingsICloudDisabled => 'iCloud Drive yedeklemesi kapatıldı';

  @override
  String get settingsGDriveSignInCanceled => 'Google ile giriş tamamlanmadı';

  @override
  String get settingsGDrivePermissionNeeded =>
      'Drive erişimi verilmedi. Tekrar deneyin ve Google\'ın sayfasında Google Drive kutusunu işaretleyin';

  @override
  String get settingsGDrivePermissionMissing =>
      'Drive erişimi yok. Yeniden izin vermek için dokunun';

  @override
  String get settingsGDriveQuotaExceeded =>
      'Google Drive dolu. Son yedek yüklenmedi';

  @override
  String get settingsGDriveOffline =>
      'Google\'a ulaşılamıyor. Ağ bağlantınızı kontrol edin';

  @override
  String get settingsGDriveUploadFailed =>
      'Son Google Drive isteği başarısız oldu. Yeniden denemek için “Şimdi yedekle”ye dokunun';

  @override
  String get settingsGDriveDisabledIosWarning =>
      'Google Drive yedeklemesi kapatıldı. iOS otomatik yedeklemesi şimdi duraklatıldı';

  @override
  String get settingsGDriveBackup => 'Google Drive yedeklemesi';

  @override
  String get settingsGDriveConnected => 'Bağlı';

  @override
  String get settingsGDriveSignInRequired =>
      'Google\'a giriş yapmanız gerekiyor';

  @override
  String get settingsGDriveSignInFailed =>
      'Google ile giriş başarısız oldu. Lütfen tekrar deneyin';

  @override
  String get settingsGDriveEnabled => 'Google Drive yedeklemesi açıldı';

  @override
  String get settingsGDriveDisabled => 'Google Drive yedeklemesi kapatıldı';

  @override
  String get settingsExportEncryptedBackup => 'Şifreli yedeği dışa aktar';

  @override
  String get settingsImportBackup => '.pvbak dosyasından içe aktar';

  @override
  String get settingsExportBackupHint => 'Geçerli ana parolanızla korunur';

  @override
  String get settingsImportBackupHint =>
      'Yedeğin alındığı sırada kullanılan ana parolayı girin';

  @override
  String get settingsImportBitwarden => 'Bitwarden CSV\'den içe aktar';

  @override
  String get settingsExportCsv => 'CSV olarak dışa aktar';

  @override
  String get settingsExportCsvTitle => 'Düz metin CSV olarak dışa aktar';

  @override
  String get settingsExportCsvContent =>
      'CSV dosyası tüm parolaları düz metin olarak içerecek (kullanıcı adı, parola ve TOTP anahtarı dahil).\n\nBunu yalnızca güvenli bir ortamda yapın. Dışa aktardıktan sonra dosyayı hemen silin ve güvenli olmayan kanallar üzerinden göndermeyin.';

  @override
  String get settingsExportCsvConfirm => 'Dışa aktar';

  @override
  String get settingsExportSubject => 'Keystow CSV dışa aktarımı';

  @override
  String get settingsExportJson => 'JSON olarak dışa aktar';

  @override
  String get settingsExportJsonSubtitle =>
      'Kartları ve kimlikleri içerir; yeniden içe aktarılabilir';

  @override
  String get settingsExportJsonContent =>
      'JSON dosyası her öğeyi düz metin olarak içerecek: kullanıcı adları, parolalar, TOTP anahtarları, kart numaraları ve güvenlik kodları, kimlikler ve notlar.\n\nBunu yalnızca güvenli bir ortamda yapın. Dışa aktardıktan sonra dosyayı hemen silin ve güvenli olmayan kanallar üzerinden göndermeyin.';

  @override
  String get settingsExportJsonNotIncluded =>
      'Çöp Kutusu\'ndaki öğeler ve özel simgeler dahil edilmez. Her şeyi yeni bir aygıta taşımak için şifreli yedek kullanın.';

  @override
  String get settingsExportJsonSubject => 'Keystow JSON dışa aktarımı';

  @override
  String settingsExportFailed(String error) {
    return 'Dışa aktarılamadı: $error';
  }

  @override
  String get settingsImportModeTitle => 'İçe aktarma yöntemini seçin';

  @override
  String get settingsImportModeContent =>
      'Üzerine yazarak geri yükle: Yedekteki öğeler mevcut verilerin üzerine yazılır; yalnızca geçerli kasada bulunan öğeler korunur.\n\nEkleyerek birleştir: Yalnızca kasada henüz bulunmayan öğeler içe aktarılır; mevcut öğeler atlanır.';

  @override
  String get settingsImportModeAppend => 'Ekleyerek birleştir';

  @override
  String get settingsImportModeOverwrite => 'Üzerine yazarak geri yükle';

  @override
  String get settingsImportPasswordTitle => 'Yedeğin ana parolasını girin';

  @override
  String get settingsImportPasswordLabel => 'Ana parola';

  @override
  String get settingsImportOk => 'Tamam';

  @override
  String get settingsImportReadFileFailed => 'Dosya okunamıyor';

  @override
  String get settingsImportUnlockFirst => 'Lütfen önce kasanın kilidini açın';

  @override
  String get settingsImportProgress => 'İçe aktarılıyor…';

  @override
  String settingsImportProgressCount(int current, int total) {
    return '$current / $total öğe';
  }

  @override
  String get settingsImportAnalyzing => 'Dosya analiz ediliyor…';

  @override
  String settingsImportBitwardenFailed(String error) {
    return 'İçe aktarılamadı: $error';
  }

  @override
  String settingsImportSuccess(
      int added, String replaced, String skipped, String errors) {
    return 'Yedek geri yüklendi: $added eklendi$replaced$skipped$errors';
  }

  @override
  String settingsImportSuccessReplaced(int n) {
    return ', $n üzerine yazıldı';
  }

  @override
  String settingsImportSuccessSkipped(int n) {
    return ', $n atlandı';
  }

  @override
  String settingsImportSuccessErrors(int n) {
    return ', $n başarısız';
  }

  @override
  String settingsImportBitwardenSuccess(
      int imported, String skipped, String errors) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported öğe içe aktarıldı$skipped$errors',
    );
    return '$_temp0';
  }

  @override
  String settingsImportLostPasskeys(int n) {
    return '$n öğenin geçiş anahtarı içe aktarılmadı. Eski kasanızı saklayın; aksi halde bu hesaplara giriş yapamayabilirsiniz.';
  }

  @override
  String settingsImportLostAttachments(int n) {
    return '$n öğede ek var, ancak dosyaları içe aktarılmadı. Özgün dosyaları saklayın.';
  }

  @override
  String get settingsVersionTitle => 'Sürüm';

  @override
  String vaultDetailTimeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dk önce',
    );
    return '$_temp0';
  }

  @override
  String vaultDetailTimeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sa önce',
    );
    return '$_temp0';
  }

  @override
  String routerLoadFailed(String error) {
    return 'Yüklenemedi: $error';
  }

  @override
  String get routerItemNotFound => 'Öğe yok veya silinmiş';

  @override
  String routerPageNotFound(String error) {
    return 'Sayfa bulunamadı: $error';
  }

  @override
  String get brandCatPopular => 'Popüler';

  @override
  String get brandCatCnSocial => 'Sosyal ve mesajlaşma (Çin)';

  @override
  String get brandCatCnShopping => 'Alışveriş ve yaşam (Çin)';

  @override
  String get brandCatCnFinance => 'Finans (Çin)';

  @override
  String get brandCatGlobalTech => 'Küresel teknoloji';

  @override
  String get brandCatGlobalSocial => 'Küresel mesajlaşma';

  @override
  String get brandCatGlobalFinance => 'Küresel finans';

  @override
  String get brandCatGlobalShopping => 'Küresel alışveriş';

  @override
  String get brandCatGlobalMedia => 'Yayın ve haberler';

  @override
  String get brandCatTravel => 'Seyahat';

  @override
  String get brandCatFood => 'Yemek ve teslimat';

  @override
  String get brandCatCloud => 'Bulut';

  @override
  String get brandCatEmail => 'E-posta';

  @override
  String get brandCatGaming => 'Oyun';

  @override
  String get brandCatSecurity => 'Güvenlik ve araçlar';

  @override
  String get vaultErrorSetupFailed =>
      'Kasa başlatılamadı, lütfen tekrar deneyin';

  @override
  String get vaultErrorUnlockUnknown =>
      'Kasa hatası, lütfen daha sonra tekrar deneyin';

  @override
  String get vaultErrorBiometricFailed =>
      'Biyometrik kilit açma başarısız oldu, lütfen ana parolayı kullanın';

  @override
  String get vaultEditDraftRestored =>
      'Kasa kilitlenmeden önce kaydetmediğiniz düzenlemeler geri yüklendi';

  @override
  String get vaultErrorBiometricNeedsPassword =>
      'Bu güncelleme için ana parolanızla bir kez kilit açmanız gerekiyor. Ardından biyometrik kilit açma yeniden çalışacak.';

  @override
  String get vaultErrorOldPasswordWrong => 'Geçerli parola yanlış';

  @override
  String get vaultErrorSaveNewMasterFailed => 'Yeni ana parola kaydedilemedi';

  @override
  String get vaultErrorChangeMasterRollbackFailed =>
      'Ana parola değiştirilemedi ve geri alma tamamlanamadı, lütfen verilerinizi hemen kontrol edin';

  @override
  String get vaultErrorChangeMasterRolledBack =>
      'Ana parola değiştirilemedi, veriler önceki durumuna geri alındı';

  @override
  String get vaultErrorBackupCorrupted =>
      'Yedek dosyası bozuk veya desteklenen bir yedek değil';

  @override
  String get authLockBiometricReason =>
      'Kasanın kilidini açmak için kimliğinizi doğrulayın';

  @override
  String get settingsExportShareSubject => 'Keystow yedeği';

  @override
  String get vaultDetailOpenUrlFailed => 'Bu bağlantı açılamadı';

  @override
  String get vaultEditLabelUrl => 'URL';

  @override
  String get vaultEditLabelTotp => 'TOTP';

  @override
  String get vaultEditLabelCvv => 'CVV';

  @override
  String get vaultTotpUnsupportedCode =>
      'Bu QR kodu desteklenmiyor. İki faktörlü kimlik doğrulama için bir TOTP kodu tarayın.';

  @override
  String get catNameRequired => 'Bir kategori adı girin';

  @override
  String get catNameDuplicate => 'Bu adda bir kategori zaten var';

  @override
  String catDeleteFailed(String error) {
    return 'Silinemedi: $error';
  }

  @override
  String settingsBannerLastBackupFailed(String targets) {
    return '⚠ Son yedekleme başarısız oldu ($targets); bu yüzden son değişiklikler yedeklenmemiş olabilir. Yedekleme klasörü iznini veya bulut bağlantısını kontrol edin, ardından yeniden denemek için “Şimdi yedekle”ye dokunun.';
  }

  @override
  String get settingsExportCsvNotIncluded =>
      'Kartlar, kimlikler ve Çöp Kutusu\'ndaki öğeler dahil edilmez, çünkü Bitwarden CSV biçimi bunları desteklemez.';

  @override
  String get settingsBackupDirInsideApp =>
      'Uygulamanın kendi klasörünü kullanamazsınız: Uygulama silindiğinde oradaki yedekler de silinir. iCloud Drive\'ı veya iPhone\'umda altındaki başka bir klasörü seçin.';

  @override
  String settingsImportInterrupted(int imported, int total) {
    return 'İçe aktarma otomatik kilit nedeniyle yarıda kesildi: $total satırdan $imported tanesi içe aktarıldı. Tamamlamak için aynı dosyayı yeniden içe aktarın; zaten içe aktarılan öğeler atlanır.';
  }

  @override
  String get settingsImportBackupInterrupted =>
      'Geri yükleme otomatik kilit nedeniyle yarıda kesildi ve tamamlanmadı. Lütfen yeniden içe aktarın.';

  @override
  String get vaultEditAddCustomField => 'Özel alan ekle';

  @override
  String get vaultEditCustomFieldNameHint => 'Alan adı';

  @override
  String get vaultEditCustomFieldValueHint => 'Değer';

  @override
  String get vaultEditCustomFieldHide => 'Ayrıntılarda gizle';

  @override
  String get vaultEditExpMonthInvalid =>
      'Son kullanma ayı 1 ile 12 arasında olmalıdır';

  @override
  String get vaultEditExpYearInvalid =>
      'Son kullanma yılı 2 veya 4 basamaklı olmalıdır';

  @override
  String get vaultEditKeyboardNext => 'Sonraki';

  @override
  String get vaultEditKeyboardDone => 'Bitti';

  @override
  String get settingsRebindBiometricsDone =>
      'Biyometrik kilit açma yeniden ayarlandı';

  @override
  String get bioPromptTitle => 'Kimliğinizi doğrulayın';

  @override
  String get bioPromptHint => 'Biyometrik verilerinizi doğrulayın';

  @override
  String get bioNotRecognized => 'Tanınmadı. Tekrar deneyin.';

  @override
  String get bioSuccess => 'Doğrulandı';

  @override
  String get bioRequiredTitle => 'Biyometri gerekli';

  @override
  String get bioScreenLockRequiredTitle => 'Ekran kilidi gerekli';

  @override
  String get bioScreenLockSetupDescription =>
      'Önce sistem ayarlarından bir ekran kilidi ayarlayın.';

  @override
  String get bioGoToSettings => 'Ayarlara git';

  @override
  String get bioGoToSettingsDescription =>
      'Bu aygıtta kayıtlı biyometrik veri yok. Sistem ayarlarından ekleyin.';

  @override
  String get bioLockedOut =>
      'Çok fazla başarısız deneme nedeniyle biyometri kilitlendi. Yeniden kullanmak için aygıtı kilitleyip parolasıyla açın.';

  @override
  String get commonErrorGeneric => 'Bir sorun oluştu. Lütfen tekrar deneyin.';

  @override
  String get vaultErrorBackupWrongPassword => 'Yanlış yedek parolası';

  @override
  String get vaultErrorBackupNewerVersion =>
      'Bu yedek, uygulamanın daha yeni bir sürümüyle oluşturulmuş. Önce uygulamayı güncelleyin.';

  @override
  String get lockForgotPasswordLink => 'Ana parolanızı mı unuttunuz?';

  @override
  String get lockForgotTitle => 'Ana parolanızı unuttunuz';

  @override
  String get lockForgotNoRecoveryTitle => 'Ana parolanız kurtarılamaz';

  @override
  String get lockForgotNoRecoveryBody =>
      'Ana parolanızı yalnızca siz bilirsiniz. Uygulama onu saklamaz ve yüklemez; geliştirici de onu göremez ve sıfırlayamaz. O olmadan bu aygıttaki kasa açılamaz.';

  @override
  String lockForgotBiometricBody(String item) {
    return 'Yüzünüz veya parmak iziniz Keystow\'un kilidini hâlâ açıyorsa önce kilidi açın, ardından Ayarlar\'da “$item” seçeneğini belirleyin. Bu dosyayı yeni bir kasaya aktarabilirsiniz. Şifreli yedek kullanmayın: unuttuğunuz ana parolayı gerektirir.';
  }

  @override
  String get lockForgotRestoreTitle =>
      'Verileri silip bir yedekten geri yükleyebilirsiniz';

  @override
  String get lockForgotRestoreBody =>
      'Yedek aldıysanız bu aygıttaki verileri silin (uygulamayı silip yeniden yükleyin; Android\'de uygulamanın verilerini sistem ayarlarından da temizleyebilirsiniz), yeni bir kasa oluşturun ve ardından yedekten geri yükleyin. Bu aygıtta yedeklenmemiş her şey kaybolur.';

  @override
  String get lockForgotRestoreIosBody =>
      'Yedeğiniz Dosyalar uygulamasındaki Keystow klasöründeyse önce başka bir yere taşıyın. Uygulamayı silmek bu klasörü de siler.';

  @override
  String get lockForgotDesktopTitle =>
      'Yeni bir kasa oluşturup yedekten geri yükleyebilirsiniz';

  @override
  String get lockForgotDesktopBody =>
      'Bu bilgisayarda uygulamayı kaldırmak verilerinizi silmez. Yedek aldıysanız Keystow\'dan tamamen çıkın, aşağıdaki klasörün adını değiştirip saklayın. Klasörü silmeyin. Keystow\'u yeniden açın, yeni bir kasa oluşturun ve ardından yedekten geri yükleyin. Yedeklenmemiş her şey, ana parolayı hatırlamanız ihtimaline karşı adı değiştirilen klasörde kalır.';

  @override
  String get lockForgotDesktopFolder => 'Veri klasörü';

  @override
  String get lockForgotBackupTitle =>
      'Bir yedeği geri yüklemek için oluşturulduğu sıradaki ana parola gerekir';

  @override
  String get lockForgotBackupBody =>
      'Yedek, oluşturulduğu sırada kullanılan ana parolayla şifrelenir ve geri yüklemek için o parola gerekir. Yedek, unuttuğunuz parolayla oluşturulduysa o da geri yüklenemez.';

  @override
  String get lockForgotBack => 'Kilit açmaya dön';

  @override
  String get lockShowPassword => 'Parolayı göster';

  @override
  String get lockHidePassword => 'Parolayı gizle';

  @override
  String get setupNoRecoveryTitle => 'Ana parolanızı unutmayın';

  @override
  String get setupNoRecoveryBody =>
      'Ana parolanız kurtarılamaz ve sıfırlanamaz. Unutursanız ne kasanız ne de onunla şifrelenmiş yedekler açılabilir. Bir yere yazın ve güvenli bir yerde saklayın.';

  @override
  String get setupWeakTitle => 'Bu ana parola zayıf';

  @override
  String get setupWeakBody =>
      'Bu ana parolanın tahmin edilmesi kolay: Aygıtınızı veya bir yedek dosyasını ele geçiren herkes çevrimdışı olarak istediği kadar parola deneyebilir. Büyük ve küçük harf, rakam ve sembol karıştıran 12 veya daha fazla karakter ya da birkaç rastgele kelime kullanın.';

  @override
  String get setupWeakUseAnyway => 'Yine de kullan';

  @override
  String get setupWeakChange => 'Değiştir';

  @override
  String get setupHaveBackup => 'Yedeğiniz mi var? Geri yükleyin';

  @override
  String get appErrorTitle => 'Burada bir sorun oluştu';

  @override
  String get appErrorBody =>
      'Ekranın bu bölümü gösterilemedi. Geri dönüp tekrar deneyin; bu durum devam ederse uygulamayı yeniden başlatın.';

  @override
  String get settingsLastBackupLocal => 'Son yerel yedekleme';

  @override
  String get settingsLastBackupICloud => 'Son iCloud yedeklemesi';

  @override
  String get settingsLastBackupGDrive => 'Son Google Drive yedeklemesi';

  @override
  String get settingsLastBackupNever => 'Hiç';

  @override
  String get settingsBackupLocalFailed =>
      'Yerel yedekleme başarısız oldu. Yedekleme klasörünün izinlerini kontrol edin.';

  @override
  String get settingsBackupICloudFailed =>
      'iCloud yedeklemesi başarısız oldu. iCloud girişinizi ve depolama alanınızı kontrol edin.';

  @override
  String get settingsBackupGDriveFailed =>
      'Google Drive yedeklemesi başarısız oldu. Nedeni için Ayarlar\'daki Google Drive satırına bakın.';

  @override
  String get settingsBackupTargetLocal => 'yerel';

  @override
  String get settingsBackupTargetSeparator => ', ';

  @override
  String get settingsBackupUpToDate =>
      'Son yedeklemeden bu yana hiçbir şey değişmedi. Yedek güncel.';

  @override
  String get settingsBackupInProgress => 'Yedekleniyor…';

  @override
  String get settingsGDriveSessionExpired =>
      'Oturum kapandı. Yeniden giriş yapmak için dokunun';

  @override
  String get settingsGDriveChecking => 'Denetleniyor…';

  @override
  String settingsBackupAfterSetup(String setting, String result) {
    return '$setting. $result';
  }

  @override
  String restoreBackupInfo(String time, int count) {
    return 'Yedek tarihi: $time\n$count öğe';
  }

  @override
  String restoreBackupInfoTrash(int n) {
    return ' (Çöp Kutusu\'nda $n)';
  }

  @override
  String get restoreBackupTimeUnknown => 'bilinmeyen zaman';

  @override
  String get restoreWrongPasswordRetry =>
      'Yanlış parola. Bu yedek oluşturulurken kullanılan ana parolayı girin.';

  @override
  String restoreFailedTitlesTitle(int n) {
    return '$n öğe geri yüklenemedi';
  }

  @override
  String restoreFailedTitlesMore(int n) {
    return '…ve $n öğe daha';
  }

  @override
  String get restoreTitle => 'Yedekten geri yükle';

  @override
  String get restoreIntro =>
      'Geri yüklenecek bir yedek seçin. Yedek oluşturulurken kullanılan ana parola gerekecek.';

  @override
  String get restoreNoVaultTitle => 'Önce bir kasa oluşturun';

  @override
  String get restoreNoVaultAction => 'Ana parolayı belirle';

  @override
  String get restoreSectionLocal => 'Yedekleme klasörü';

  @override
  String get restoreSectionICloud => 'iCloud Drive';

  @override
  String get restoreEmpty => 'Yedek bulunamadı';

  @override
  String get restoreEmptyReinstallHint =>
      'Uygulamayı yeniden yüklediyseniz önceki yedekleriniz hâlâ bu telefonda; yalnızca Android uygulamanın onları listelemesine izin vermiyor. Aşağıdaki “Başka bir yedek dosyası seç…” seçeneğine dokunun ve İndirilenler › PasswordVault Backups içindeki en yeni dosyayı seçin.';

  @override
  String get restoreLoadFailed => 'Yedekler yüklenemedi';

  @override
  String get restoreSignInRequired =>
      'Yedekleri görmek için Google Drive\'a yeniden giriş yapın';

  @override
  String get restoreGoogleSignIn =>
      'Drive\'daki yedekleri görmek için Google\'a giriş yapın';

  @override
  String get restoreTapToSignIn => 'Giriş yapmak için dokunun';

  @override
  String get restoreTapToRetry => 'Tekrar denemek için dokunun';

  @override
  String get restoreICloudEmptyHint =>
      'Yeni veya sıfırlanmış bir telefonda iCloud\'un bunları göstermesi biraz zaman alabilir. Yeniden kontrol etmek için dokunun';

  @override
  String get restoreICloudSignIn => 'Önce iCloud\'a giriş yapın';

  @override
  String get restoreICloudSignInHint =>
      'iOS Ayarlar\'ında iCloud\'a giriş yapıp iCloud Drive\'ı açın, sonra buraya dönün';

  @override
  String get restoreSwitchAccountTitle =>
      'Bundan sonra bu hesaba yedeklensin mi?';

  @override
  String restoreSwitchAccountContent(String email) {
    return '$email, otomatik yedeklemelerinizin kullandığı hesap değil. “Yalnızca geri yükle” seçeneğini seçerseniz bu sayfadan ayrıldığınızda hesaptan çıkış yapılır. Otomatik yedeklemeler önceki hesapta kalır ve ancak ayarlarda o hesaba yeniden giriş yaptığınızda devam eder.';
  }

  @override
  String get restoreSwitchAccountKeep => 'Yalnızca geri yükle';

  @override
  String get restoreSwitchAccountUse => 'Bu hesaba yedekle';

  @override
  String get restoreThisVault => 'Bu kasa';

  @override
  String get restoreOtherVault => 'Başka bir kasa';

  @override
  String get restorePickFile => 'Başka bir yedek dosyası seç…';

  @override
  String get restoreReadFailed => 'Bu yedek okunamadı';

  @override
  String get settingsRestoreFromBackup => 'Yedekten geri yükle';

  @override
  String get settingsTimeoutImmediate => 'Hemen';

  @override
  String get settingsBiometricUnlock => 'Biyometrik kilit açma';

  @override
  String get settingsBiometricEnabled => 'Biyometrik kilit açma açıldı';

  @override
  String get settingsBiometricDisabled => 'Biyometrik kilit açma kapatıldı';

  @override
  String get settingsBiometricWeakFace =>
      'Bu telefondaki yüz tanımanın güvenlik düzeyi düşük olduğundan kilit açma ve otomatik doldurma için kullanılamaz. Sistem ayarlarından parmak izi ekleyin.';

  @override
  String get settingsAllowScreenshots => 'Ekran görüntüsüne izin ver';

  @override
  String get settingsAllowScreenshotsDetail =>
      'Kapalıyken uygulamanın ekran görüntüsü veya ekran kaydı alınamaz';

  @override
  String get settingsAutofill => 'Otomatik Doldurma';

  @override
  String get settingsAutofillOn => 'Açık';

  @override
  String get settingsAutofillOff => 'Kapalı';

  @override
  String get settingsAutofillCopyCode => 'Doğrulama kodunu kopyala';

  @override
  String get settingsAutofillCopyCodeDetail =>
      'Otomatik Doldurma parolayı doldurduğunda girişin geçerli kodunu kopyalar';

  @override
  String get settingsAutofillDialogTitle => 'Parolaları otomatik doldur';

  @override
  String get settingsAutofillStatusOn =>
      'Bu uygulama otomatik doldurma hizmetiniz.';

  @override
  String get settingsAutofillStatusOff =>
      'Bu uygulama henüz otomatik doldurma hizmetiniz değil. Sistem ayarlarından seçin.';

  @override
  String get settingsAutofillRequirements =>
      'Çalışması için:\n1. Burada, Ayarlar\'da biyometrik kilit açmayı açın; herhangi bir şey doldurulmadan önce onunla onay vereceksiniz.\n2. Bir uygulama için (web sitesi değil), adresini öğeye androidapp://paket adı biçiminde ekleyin, örneğin androidapp://com.example.app.\n3. Chrome\'da Ayarlar › Otomatik doldurma hizmetleri\'ni açın ve “Başka bir hizmet kullanarak otomatik doldur”u seçin.\n\nBir sayfa doğrulama kodu alanını belirttiğinde Keystow kodu da doldurabilir.';

  @override
  String get settingsAutofillStatusOnIos =>
      'Keystow, Otomatik Doldurma ve Parolalar\'da açık.';

  @override
  String get settingsAutofillStatusOffIos =>
      'Henüz açılmadı. Ayarlar › Genel › Otomatik Doldurma ve Parolalar\'a gidin ve Keystow\'u açın.';

  @override
  String get settingsAutofillRequirementsIos =>
      'Nasıl kullanılır: Safari\'deki veya başka bir uygulamadaki giriş formunda klavyenin üstündeki öneriye dokunun ya da Parolalar\'a dokunup Keystow\'u seçin, ardından Face ID veya ana parolanızla kilidi açın.\nBir girişe web sitesi adresini ekleyin; böylece o site için öneri olarak görünür.\niOS 18 veya sonraki sürümlerde Keystow, kodu olan girişler için doğrulama kodlarını da doldurabilir.';

  @override
  String get settingsAutofillOpenSettings => 'Sistem ayarlarını aç';

  @override
  String get settingsExportBackupNote =>
      'Bu yedek, geçerli ana parolanızla korunur. Geri yüklemek için bu parola gerekecek; daha sonra ana parolanızı değiştirseniz bile.';

  @override
  String get settingsExportBackupContinue => 'Dışa aktar';

  @override
  String get settingsBackupInAppFolderTitle => 'Yedeğiniz Keystow klasöründe';

  @override
  String get settingsBackupInAppFolderContent =>
      'Uygulamayı silmek bu klasörü de siler. Yedeği Dosyalar uygulamasında başka bir yere taşıyın.';

  @override
  String get settingsBackupInAppFolderOk => 'Tamam';

  @override
  String get settingsChangePwdSuccessOldBackups =>
      'Ana parola güncellendi. Şu andan önce oluşturulan yedekleri geri yüklemek için hâlâ eski parola gerekir.';

  @override
  String get settingsImportCsv => 'Başka bir parola yöneticisinden içe aktar';

  @override
  String get settingsImportCsvSources =>
      'Bitwarden, 1Password, KeePass, LastPass, Enpass, Chrome, Safari ve diğerlerinden dışa aktarılan dosyalar';

  @override
  String get settingsImportCsvUnrecognized =>
      'Bu dosya tanınmadı. Desteklenenler: Bitwarden (CSV veya JSON, parola korumalı JSON dahil); 1Password (.1pux veya CSV); KeePass / KeePassXC (.kdbx, XML veya CSV); Enpass (JSON); Dashlane (dışa aktarılan zip veya içindeki CSV dosyaları); ayrıca LastPass, Proton Pass, NordPass, RoboForm, Chrome, Edge, Firefox ve Safari\'den CSV dışa aktarımları.';

  @override
  String get settingsImportEncryptedFile =>
      'Bu Bitwarden dışa aktarımı hesap anahtarınızla şifrelenmiştir ve yalnızca o Bitwarden hesabı tarafından açılabilir. Bitwarden\'dan .json olarak veya dosya parolalı şifreli .json olarak yeniden dışa aktarın.';

  @override
  String get settingsImportFilePasswordBitwarden =>
      'Dışa aktarma dosyasının parolasını girin';

  @override
  String get settingsImportFilePasswordKeePass =>
      'KeePass ana parolasını girin';

  @override
  String get settingsImportFilePasswordLabel => 'Dosya parolası';

  @override
  String get settingsImportFileWrongPassword =>
      'Yanlış parola. Lütfen tekrar deneyin.';

  @override
  String get settingsImportKeePassWrongPassword =>
      'Yanlış ana parola veya anahtar dosyası. Lütfen tekrar deneyin.';

  @override
  String get settingsImportKeyFile => 'Anahtar dosyası';

  @override
  String get settingsImportKeyFileNone => 'Yok (isteğe bağlı)';

  @override
  String get settingsImportKeyFileChoose => 'Seç';

  @override
  String get settingsImportKeyFileRemove => 'Anahtar dosyası kullanma';

  @override
  String settingsImportUnsupportedFile(String detail) {
    return 'Bu dosya henüz desteklenmeyen bir sürüm veya şifreleme yöntemi kullanıyor ($detail). Orijinal uygulamadan XML veya CSV olarak dışa aktarıp onu içe aktarın.';
  }

  @override
  String get settingsBackupDirNotWritable =>
      'Bu klasöre yazılamıyor. Başka bir klasör seçin.';

  @override
  String get settingsIosStopLocalBackup => 'Bu klasöre yedeklemeyi durdur';

  @override
  String get settingsIosStopLocalBackupTitle =>
      'Yerel yedekleme durdurulsun mu?';

  @override
  String get settingsIosStopLocalBackupContent =>
      'Otomatik yedekler artık bu klasöre yazılmayacak. Orada zaten bulunan yedekleme dosyaları korunur.';

  @override
  String get settingsIosStopLocalBackupNoCloud =>
      'Bulut yedeklemesi kapalı; bu yüzden otomatik yedeklemeler siz yeniden ayarlayana kadar duracak.';

  @override
  String get settingsIosStopLocalBackupConfirm => 'Durdur';

  @override
  String get settingsIosLocalBackupStopped =>
      'Bu klasöre yedekleme durduruldu. Bulut yedeklemesi devam ediyor';

  @override
  String get settingsLicenses => 'Açık kaynak lisansları';

  @override
  String get settingsFeedback => 'Geri bildirim';

  @override
  String get settingsPrivacyPolicy => 'Gizlilik politikası';

  @override
  String get settingsComingSoon => 'Çok yakında';

  @override
  String get settingsOpenLinkFailed => 'Bağlantı açılamadı';

  @override
  String get vaultDetailSectionPasswordHistory => 'Parola geçmişi';

  @override
  String vaultDetailPasswordHistoryShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count önceki parolayı göster',
    );
    return '$_temp0';
  }

  @override
  String get vaultDetailPasswordHistoryHide => 'Önceki parolaları gizle';

  @override
  String vaultDetailPasswordHistoryEntry(String date) {
    return 'Değiştirilme: $date';
  }

  @override
  String get vaultListQuickCopyCopyTotpCode => 'Doğrulama kodunu kopyala';

  @override
  String get vaultListQuickCopyLabelTotpCode => 'Doğrulama kodu';

  @override
  String get vaultListEmptyRestoreHint => 'Yedeğiniz mi var? Geri yükleyin';

  @override
  String vaultHealthReusedGroup(int count) {
    return '$count öğe bu parolayı paylaşıyor';
  }

  @override
  String get vaultTotpPermissionDeniedTitle => 'Kamera erişimi kapalı';

  @override
  String get vaultTotpPermissionDeniedBody =>
      'Tarama için kamera gerekiyor. Sistem ayarlarından bu uygulamaya kamera erişimi izni verin veya anahtarı elle girin.';

  @override
  String get vaultTotpCameraErrorTitle => 'Kamera kullanılamıyor';

  @override
  String get vaultTotpCameraErrorBody =>
      'Kamera başlatılamadı. Anahtarı elle girebilirsiniz.';

  @override
  String get vaultTotpOpenSettings => 'Ayarları aç';

  @override
  String get vaultTotpOpenSettingsFailed =>
      'Sistem ayarları açılamadı. Sistem ayarlarından bu uygulama için kamera erişimini açın.';

  @override
  String get vaultA11yShow => 'Göster';

  @override
  String get vaultA11yHide => 'Gizle';

  @override
  String get vaultA11yOpenUrl => 'Web sitesini aç';

  @override
  String get vaultA11yFavorite => 'Favorilere ekle';

  @override
  String get vaultA11yUnfavorite => 'Favorilerden kaldır';

  @override
  String get vaultA11ySearch => 'Ara';

  @override
  String get vaultA11yLock => 'Kasayı kilitle';

  @override
  String get vaultA11yBack => 'Geri';

  @override
  String get vaultA11yGeneratePassword => 'Parola oluştur';

  @override
  String get vaultA11yNewItem => 'Yeni öğe';

  @override
  String get vaultA11yScanQr => 'QR kodu tara';

  @override
  String get vaultA11yRemove => 'Kaldır';

  @override
  String get catA11yReorder => 'Yeniden sıralamak için sürükleyin';

  @override
  String vaultListBackupFailingBanner(int count) {
    return 'Yedekleme art arda $count kez başarısız oldu. Kontrol etmek için dokunun.';
  }

  @override
  String vaultListSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öğede ara',
      zero: 'Ara',
    );
    return '$_temp0';
  }

  @override
  String get vaultListFilterFavorites => 'Favoriler';

  @override
  String vaultListHealthWeak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zayıf parola',
    );
    return '$_temp0';
  }

  @override
  String vaultListHealthReused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grup tekrar kullanılan parola',
    );
    return '$_temp0';
  }

  @override
  String get vaultListRecentlyUsed => 'Son kullanılanlar';

  @override
  String vaultA11yCopyPasswordOf(String title) {
    return '$title için parolayı kopyala';
  }

  @override
  String get vaultA11ySort => 'Sırala';

  @override
  String get vaultA11yRefresh => 'Yenile';

  @override
  String get vaultDetailTotpCode => 'Doğrulama kodu';

  @override
  String get settingsSectionVault => 'Kasa';

  @override
  String get settingsSectionBackupSync => 'Yedekleme ve eşzamanlama';

  @override
  String get settingsBackupLocalGroup => 'Bu aygıtta';

  @override
  String get settingsBackupCloudGroup => 'Bulut';

  @override
  String get settingsDataTransfer => 'İçe ve dışa aktarma';

  @override
  String get genA11yHistory => 'Oluşturma geçmişi';

  @override
  String get settingsAppearance => 'Görünüm';

  @override
  String get appearanceTitle => 'Görünüm';

  @override
  String get themeModeSystem => 'Sistemle aynı';

  @override
  String get themeModeLight => 'Açık';

  @override
  String get themeModeDark => 'Koyu';

  @override
  String syncJoin(String a, String b) {
    return '$a, $b';
  }

  @override
  String get syncNameSeparator => ', ';

  @override
  String syncTimeToday(String time) {
    return 'bugün $time';
  }

  @override
  String syncTimeYesterday(String time) {
    return 'dün $time';
  }

  @override
  String get syncedJustNow => 'az önce eşzamanlandı';

  @override
  String get syncLinkOffline => 'Bu ağda değil';

  @override
  String get syncLinkConnecting => 'Bağlanıyor';

  @override
  String get syncLinkConnected => 'Bağlı';

  @override
  String get syncLinkPeerLocked => 'Diğer aygıt kilitli';

  @override
  String get syncLinkPeerTooOld => 'Diğer aygıtta Keystow güncellenmeli';

  @override
  String get syncLinkSelfTooOld => 'Bu aygıtta Keystow güncellenmeli';

  @override
  String get syncLinkSyncing => 'Eşzamanlanıyor';

  @override
  String syncHintPeerLocked(String name) {
    return '$name kilitli. Kilidi açılınca eşzamanlama devam eder.';
  }

  @override
  String syncHintPeerTooOld(String name) {
    return 'Şu aygıtta Keystow\'u en son sürüme güncelleyin: $name.';
  }

  @override
  String get syncHintSelfTooOld =>
      'Bu aygıtta Keystow\'u en son sürüme güncelleyin.';

  @override
  String syncHintOffline(String name) {
    return '$name bulunamıyor. İki aygıt da aynı Wi-Fi ağında olmalıdır.';
  }

  @override
  String get syncUnnamedDevice => 'diğer aygıt';

  @override
  String get syncErrBadCodeTitle => 'Bu bir eşleme kodu değil';

  @override
  String get syncErrBadCodeBody =>
      'Diğer aygıtta Keystow\'da gösterilen QR kodunu tarayın.';

  @override
  String get syncErrExpiredTitle => 'QR kodunun süresi doldu';

  @override
  String get syncErrExpiredBody =>
      'QR kodu 2 dakika geçerlidir ve yalnızca bir kez kullanılabilir. Diğer aygıtta yeni bir kod alıp tekrar tarayın.';

  @override
  String syncErrUnreachableTitle(String name) {
    return 'Ulaşılamıyor: $name';
  }

  @override
  String get syncErrUnreachableBody =>
      'İki aygıt da aynı Wi-Fi ağında olmalıdır. Konuk ağları genellikle aygıtların birbirine bağlanmasını engeller; başka bir ağ deneyin.';

  @override
  String get syncErrRejectedTitle => 'Eşleme iptal edildi';

  @override
  String syncErrRejectedBody(String name) {
    return '$name onaylamadı veya kimlik doğrulama başarısız oldu. Hiçbir veri gönderilmedi.';
  }

  @override
  String get syncErrNotMergedTitle => 'Birleştirilmedi';

  @override
  String syncErrNotMergedBody(String name) {
    return '$name iptal etti veya bağlantı kesildi. Önizleme için gönderilen veriler kaydedilmedi ve iki kasa da değiştirilmedi.';
  }

  @override
  String get syncErrPeerTooOldTitle => 'Diğer aygıttaki sürüm çok eski';

  @override
  String get syncErrSelfTooOldTitle => 'Bu aygıttaki sürüm çok eski';

  @override
  String get syncErrNoPermissionTitle => '“Yerel Ağ” izni yok';

  @override
  String get syncErrNoPermissionBody =>
      'Keystow, aynı Wi-Fi ağındaki diğer aygıtlarınızı bulmak için bunu kullanır. Sistem ayarlarından açın.';

  @override
  String get syncErrFailedTitle => 'Eşleme tamamlanmadı';

  @override
  String get syncErrFailedBody =>
      'Bir sorun oluştu. Kasanız değiştirilmedi. Lütfen tekrar deneyin.';

  @override
  String get syncSendTooLong => 'Metin çok uzun. Sınır 100 KB';

  @override
  String get syncSendEmpty => 'Panoda metin yok';

  @override
  String get syncSendOffline => 'Gönderilemedi. Diğer aygıt çevrimdışı';

  @override
  String get syncTitle => 'Aygıtlar ve eşzamanlama';

  @override
  String get syncNow => 'Şimdi eşzamanla';

  @override
  String get syncNowFailed => 'Eşzamanlama tamamlanmadı. Tekrar deneyin';

  @override
  String get syncNowDone => 'Eşzamanlandı';

  @override
  String get syncOtherDevices => 'Diğer aygıtlar';

  @override
  String get syncPairedDevices => 'Eşlenmiş aygıtlar';

  @override
  String get syncClipboard => 'Pano';

  @override
  String syncClipboardOnWith(String names) {
    return 'Açık, $names ile';
  }

  @override
  String get syncClipboardOnNone => 'Açık, aygıt seçilmedi';

  @override
  String get syncClipboardOff => 'Kapalı';

  @override
  String get syncHowTitle => 'Nasıl çalışır?';

  @override
  String get syncHowBody =>
      'İki aygıtı da aynı Wi-Fi ağına bağlayın, ikisinde de Keystow\'u açın ve kilidini açın. Otomatik olarak eşzamanlanırlar. Veriler şifrelenip doğrudan gönderilir, hiçbir zaman bir sunucudan geçmez.';

  @override
  String get syncScanToPair => 'Aygıt eşlemek için tara';

  @override
  String get syncShowMyCode => 'Bu telefonun kodunu göster';

  @override
  String syncConflictsBanner(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n öğe iki aygıtta da değiştirildi',
    );
    return '$_temp0';
  }

  @override
  String get syncEmptyTitle => 'Bilgisayarınızla eşzamanlayın';

  @override
  String get syncEmptyBody =>
      'Kasanız ve panonuz aynı Wi-Fi ağı üzerinden doğrudan eşzamanlanır. Veriler şifrelenip doğrudan aktarılır, hiçbir zaman bir sunucudan geçmez.';

  @override
  String get syncEmptyStep1 => 'Bilgisayarınıza Keystow\'u yükleyin';

  @override
  String get syncEmptyStep1Body =>
      'Bilgisayar ve telefon aynı Wi-Fi ağında olmalıdır';

  @override
  String get syncEmptyStep2Body => 'Bilgisayarda bir QR kodu görünür';

  @override
  String get syncEmptyStep3 => 'Bu telefonla tarayın';

  @override
  String get syncEmptyStep3Body =>
      'Başka bir telefonla da aynı şekilde eşleyebilirsiniz';

  @override
  String get syncUndoTitle => 'İlk birleştirmeyi geri al';

  @override
  String get syncUndoConfirm => 'Birleştirmeyi geri al';

  @override
  String get syncUndoDone =>
      'Geri alındı. Kasanız birleştirmeden önceki hâline döndü';

  @override
  String get syncPausedTitle => 'Eşzamanlama duraklatıldı';

  @override
  String get syncPausedBody =>
      'Kasanızı az önce bir yedekten geri yüklediniz. Diğer aygıtlarınızın da buna uyup uymayacağını seçin.';

  @override
  String get syncPausedPush =>
      'Diğer aygıtları da geri yüklenen içerikle güncelle';

  @override
  String get syncPausedPushConfirm => 'Güncelle';

  @override
  String get syncPausedOnlyHere => 'Yalnızca bu aygıtı geri yükle';

  @override
  String get syncPausedOnlyHereBody =>
      'Tüm aygıtların eşlemesi kaldırılır ve diğer aygıtlar olduğu gibi kalır. Tekrar eşzamanlamak için yeniden eşlemeniz gerekir.';

  @override
  String get syncPausedOnlyHereConfirm => 'Eşlemeyi kaldır';

  @override
  String get syncProblemUnavailable =>
      'Şu anda eşzamanlama yapılamıyor. Keystow\'dan çıkıp yeniden açın. İşe yaramazsa aygıtı yeniden başlatın.';

  @override
  String get syncOpenSettings => 'Ayarları aç';

  @override
  String get syncOpenSettingsFailed =>
      'Sistem ayarları açılamadı. Kendiniz açıp Keystow\'u bulun';

  @override
  String get syncDeviceTitle => 'Aygıt';

  @override
  String get syncConnect => 'Bağlan';

  @override
  String get syncRename => 'Ad';

  @override
  String get syncRenameTitle => 'Adını değiştir';

  @override
  String get syncRenameNote => 'Yalnızca bu aygıtta gördüğünüz ad değişir.';

  @override
  String get syncVaultSwitch => 'Kasayı eşzamanla';

  @override
  String get syncVaultSwitchBody =>
      'Öğeler, kategoriler, simgeler ve Çöp Kutusu';

  @override
  String get syncClipboardSwitch => 'Panoyu eşzamanla';

  @override
  String get syncClipboardSwitchBody =>
      'Keystow açıkken karşılıklı metin gönderip alın';

  @override
  String get syncLastSync => 'Son eşzamanlama';

  @override
  String get syncLastSyncNever => 'Henüz eşzamanlanmadı';

  @override
  String syncLastSyncCounts(int received, int sent) {
    return '$received değişiklik alındı, $sent değişiklik gönderildi';
  }

  @override
  String get syncPairedAt => 'Eşleme tarihi';

  @override
  String syncPairedOn(String date) {
    return 'Eşleme: $date';
  }

  @override
  String syncNamePaired(String name, String date) {
    return '$name (eşleme: $date)';
  }

  @override
  String get syncPairedAtBody =>
      'Bağlantı şifrelidir ve aygıtın kimliği her seferinde kontrol edilir';

  @override
  String get syncRemoveNote =>
      'Kaldırınca eşzamanlama durur. O aygıta daha önce eşzamanlanmış veriler silinmez.';

  @override
  String get syncRemove => 'Aygıtı kaldır';

  @override
  String syncRemoveTitle(String name) {
    return '$name kaldırılsın mı?';
  }

  @override
  String get syncRemoveConfirm => 'Kaldır';

  @override
  String get syncTroubleLink => 'Bağlanamıyor musunuz?';

  @override
  String syncedAt(String time) {
    return '$time eşzamanlandı';
  }

  @override
  String syncedAgo(String time) {
    return '$time eşzamanlandı';
  }

  @override
  String get syncScanTitle => 'Eşlemek için tara';

  @override
  String get syncScanHint =>
      'Diğer aygıtta Keystow\'da gösterilen QR koduna doğrultun';

  @override
  String get syncScanCameraDenied =>
      'Tarama için kamera gerekiyor. Sistem ayarlarından Keystow\'un kamerayı kullanmasına izin verin.';

  @override
  String get syncScanCameraError =>
      'Kamera başlatılamadı. Bunun yerine bu telefonda bir QR kodu gösterip diğer telefonla tarayabilirsiniz.';

  @override
  String get syncTorch => 'El feneri';

  @override
  String get syncPairTitle => 'Eşle';

  @override
  String get syncPairConnecting => 'Bağlanıyor';

  @override
  String syncPairConnectingTo(String name) {
    return '$name aygıtına bağlanılıyor';
  }

  @override
  String get syncPairKeepOpen => 'Keystow\'u iki aygıtta da açık tutun.';

  @override
  String get syncPairTargetComputer => 'Eşlenecek bilgisayar';

  @override
  String get syncPairTargetPhone => 'Eşlenecek telefon';

  @override
  String get syncPairAfter => 'Eşledikten sonra';

  @override
  String get syncPairMergeTitle => 'İki aygıtın kasası birleştirilir';

  @override
  String get syncPairMergeBody =>
      'Sonraki değişiklikler eşlenmiş tüm aygıtlara eşzamanlanır';

  @override
  String get syncPairMasterTitle => 'Her aygıt kendi ana parolasını kullanır';

  @override
  String get syncPairMasterBody =>
      'Birinde ana parolayı değiştirmek diğerini etkilemez';

  @override
  String get syncPairSecureTitle => 'Aktarım her zaman şifreli';

  @override
  String get syncPairSecureBody =>
      'Aynı Wi-Fi ağındaki diğer kişiler hiçbir şey göremez';

  @override
  String get syncPairSameCode => 'Diğer aygıtta da aynı sayı görünmelidir';

  @override
  String get syncPairConfirmFace => 'Face ID ile onayla';

  @override
  String get syncPairConfirmTouch => 'Touch ID ile onayla';

  @override
  String get syncPairConfirmBiometric => 'Kimliği doğrula ve eşle';

  @override
  String get syncPairConfirmPassword => 'Ana parolayla onayla';

  @override
  String syncPairReason(String name) {
    return 'Kasanızı $name ile eşzamanlamak için kimliğinizi doğrulayın';
  }

  @override
  String get syncPairNotVerified =>
      'Kimlik doğrulanamadı, bu yüzden eşleme yapılmadı';

  @override
  String get syncPairCodeTitle => 'Sayılar eşleşiyor mu?';

  @override
  String syncPairCodeBody(String name) {
    return '$name aygıtında da 6 rakam gösteriliyor. Yalnızca aynıysa devam edin.';
  }

  @override
  String get syncPairCodeSame => 'Eşleşiyor, eşlemeyi onayla';

  @override
  String get syncPairCodeDifferent => 'Eşleşmiyor';

  @override
  String syncPairWaiting(String name) {
    return '$name bekleniyor';
  }

  @override
  String get syncPairWaitingBody => 'O aygıtta onaylayın.';

  @override
  String get syncMerging => 'Birleştiriliyor';

  @override
  String syncMergingBody(String name) {
    return 'Kasanız $name ile birleştiriliyor. Uzun sürmez. Keystow\'u kapatmayın.';
  }

  @override
  String syncDoneTitle(String name) {
    return '$name ile eşlendi';
  }

  @override
  String get syncDoneBody =>
      'Bundan sonra ikisinde de aynı Wi-Fi ağında Keystow açıkken otomatik olarak eşzamanlanır. Bu birleştirmeyi 7 gün içinde “Aygıtlar ve eşzamanlama” bölümünden geri alabilirsiniz.';

  @override
  String get syncPairRescan => 'Yeniden tara';

  @override
  String get syncPairNewCode => 'Yeni kod al';

  @override
  String get syncShowCodeTitle => 'Diğer telefonunuzla tarayın';

  @override
  String get syncShowCodeBody =>
      'Diğer telefonda Keystow\'u açın, “Aygıtlar ve eşzamanlama”ya gidin ve “Aygıt eşlemek için tara”ya dokunun.';

  @override
  String syncShowCodeLeft(String time) {
    return 'Kalan süre: $time. Yalnızca bir kez kullanılabilir';
  }

  @override
  String get syncShowCodeA11y => 'Eşleme QR kodu';

  @override
  String get syncMergeTitle => 'Kasaları birleştir';

  @override
  String syncMergeSummary(int local, String name, int remote, int total) {
    return 'Bu telefonda $local öğe, $name aygıtında $remote öğe var. Birleştirdikten sonra ikisinde de $total öğe olur.';
  }

  @override
  String get syncMergeGainPhone => 'Telefonda yeni';

  @override
  String get syncMergeGainComputer => 'Bilgisayarda yeni';

  @override
  String get syncMergeGainPeer => 'Diğer aygıtta yeni';

  @override
  String get syncMergeSame => 'Aynı, birleştirilir';

  @override
  String get syncMergeSimilar => 'Olası yinelenenler';

  @override
  String syncMergeSimilarCount(int n) {
    return '$n öğe, hepsi tutulur';
  }

  @override
  String get syncMergeRemoved => 'Bir aygıtta silinenler';

  @override
  String get syncMergeRemovedBody =>
      'Sildiğiniz öğeler iki aygıtta da çöp kutusuna taşınır. 30 gün içinde geri yükleyebilirsiniz.';

  @override
  String get syncMergeRemovedPhone => 'Bu telefonda silindi';

  @override
  String get syncMergeRemovedComputer => 'Bu bilgisayarda silindi';

  @override
  String syncMergeRemovedPeer(String name) {
    return '$name üzerinde silindi';
  }

  @override
  String get syncMergeKeep => 'Tut';

  @override
  String get syncMergeDiffPassword => 'parola farklı';

  @override
  String get syncMergeDiffWebsite => 'web sitesi farklı';

  @override
  String get syncMergeDiffUsername => 'kullanıcı adı farklı';

  @override
  String get syncMergeSnapshot =>
      'Birleştirmeden önce iki aygıt da birer anlık görüntü kaydeder. 7 gün içinde geri alabilirsiniz.';

  @override
  String get syncMergeStart => 'Birleştirmeyi başlat';

  @override
  String get syncMergeLater => 'Şimdi değil';

  @override
  String get syncClipToComputer => 'Bilgisayara gönder';

  @override
  String get syncClipToPhone => 'Telefona gönder';

  @override
  String get syncClipToDevices => 'Diğer aygıtlara gönder';

  @override
  String get syncClipToHint =>
      'Ardından o aygıtta yapıştırın. 30 saniye sonra silinir';

  @override
  String get syncClipToComputerHint =>
      'Ardından bilgisayarda yapıştırın. 30 saniye sonra silinir';

  @override
  String get syncClipAllDevices => 'Tüm çevrimiçi aygıtlar';

  @override
  String get syncClipPick => 'Alıcı aygıt';

  @override
  String get syncClipPasteSend => 'Yapıştır ve gönder';

  @override
  String get syncClipRecent => 'Son metinler';

  @override
  String get syncClipRecentNote => 'Kilitlenince temizlenir';

  @override
  String get syncClipRecentEmpty => 'Henüz kayıt yok';

  @override
  String get syncClipClear => 'Geçmişi temizle';

  @override
  String get syncClipThisPhone => 'Bu telefon';

  @override
  String get syncClipCopied => 'Kopyalandı';

  @override
  String get syncClipLimit =>
      'Yalnızca Keystow açıkken çalışır. Bu, telefon sistemlerinin bir sınırlamasıdır.';

  @override
  String get syncClipSwitch => 'Pano eşzamanlama';

  @override
  String get syncClipOffTitle => 'Bilgisayar ve telefon arasında metin aktarın';

  @override
  String get syncClipOffBody =>
      'Bilgisayarda kopyaladığınız metin, telefonda Keystow açıkken gelir. Kopyalamak için dokunun. Telefonda “Yapıştır ve gönder”e dokunun, ardından bilgisayarda yapıştırın.';

  @override
  String get syncClipOffPrivacy =>
      'Yalnızca eşlenmiş aygıtlar arasında şifreli olarak aktarılır, hiçbir zaman bir sunucudan geçmez. Diğer parola yöneticilerinin gizli olarak işaretlediği içerik otomatik olarak gönderilmez.';

  @override
  String get syncClipChoose => 'Eşzamanlanacak aygıtlar';

  @override
  String get syncClipNoPeer =>
      'Metin gönderip almak için önce bir aygıt eşleyin.';

  @override
  String get syncSendTitle => 'Başka bir aygıta gönder';

  @override
  String get syncSendBody =>
      'Diğer aygıtta hemen yapıştırılabilir. 30 saniye sonra otomatik olarak silinir.';

  @override
  String get syncSendPassword => 'Parola';

  @override
  String get syncSendCode => 'Doğrulama kodu';

  @override
  String get syncSendUsername => 'Kullanıcı adı';

  @override
  String get syncSend => 'Gönder';

  @override
  String syncSendTo(String name) {
    return 'Gönder: $name';
  }

  @override
  String syncSendDone(String name) {
    return 'Gönderildi: $name. 30 saniye sonra silinir';
  }

  @override
  String get syncSendNothing =>
      'Bu öğede gönderilecek parola, doğrulama kodu veya kullanıcı adı yok.';

  @override
  String get syncSendNoPeer => 'Henüz eşlenmiş aygıt yok.';

  @override
  String get syncClose => 'Kapat';

  @override
  String get syncTroubleComputer => 'Bilgisayara ulaşılamıyor';

  @override
  String get syncTroublePhone => 'Telefona ulaşılamıyor';

  @override
  String syncTroubleNotFound(String name) {
    return '$name bulunamıyor';
  }

  @override
  String get syncTroubleSteps => 'Şunları sırayla kontrol edin:';

  @override
  String get syncTroubleWifi => 'Aynı Wi-Fi ağını kullanın';

  @override
  String get syncTroubleWifiBody =>
      'Konuk ağları genellikle aygıtların birbirine bağlanmasını engeller';

  @override
  String get syncTroubleOpenComputer =>
      'Bilgisayarda Keystow\'u açın ve kilidini açın';

  @override
  String get syncTroubleOpenComputerBody =>
      'Bilgisayar uykudayken bağlanılamaz';

  @override
  String get syncTroubleOpenPhone =>
      'Diğer telefonda Keystow\'u açın ve kilidini açın';

  @override
  String get syncTroubleOpenPhoneBody =>
      'Başka bir uygulamaya geçince bağlantı kesilir';

  @override
  String get syncTroublePermission => 'Yerel ağ erişimine izin verin';

  @override
  String get syncTroublePermissionBody =>
      'Sistem ayarlarında Keystow\'u bulup açın';

  @override
  String get syncTroubleRetry => 'Yeniden ara';

  @override
  String get syncTroubleManualComputer => 'Bilgisayarın adresini girin';

  @override
  String get syncTroubleManualPhone => 'Telefonun adresini girin';

  @override
  String syncTroubleStillNot(String name) {
    return '$name hâlâ bulunamıyor';
  }

  @override
  String syncTroubleFound(String name) {
    return '$name aygıtına bağlanıldı';
  }

  @override
  String get syncAddressLabel => 'Adres';

  @override
  String get syncAddressHint => 'Örneğin 192.168.1.8';

  @override
  String get syncAddressBody =>
      'Adresi o aygıtın ağ ayarlarında bulabilirsiniz.';

  @override
  String get syncAddressInvalid =>
      'Geçerli bir adres değil. 192.168.1.8 veya 192.168.1.8:51234 biçimini kullanın';

  @override
  String get syncAddressFailed =>
      'Bu adrese bağlanılamadı. Adresi kontrol edip tekrar deneyin';

  @override
  String get syncDesktopAdd => 'Ekle';

  @override
  String get syncDesktopIntro =>
      'Yerel ağınız üzerinden doğrudan eşzamanlanır, arada sunucu yoktur.';

  @override
  String get syncDesktopThisComputer => 'Bu bilgisayar';

  @override
  String get syncDesktopPaired => 'Eşlenmiş';

  @override
  String get syncDesktopNearby => 'Yakındaki bilgisayarlar';

  @override
  String get syncDesktopNotPaired => 'Henüz eşlenmedi';

  @override
  String syncDesktopItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n öğe',
    );
    return '$_temp0';
  }

  @override
  String syncDesktopClipOn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Açık, $n aygıtla',
    );
    return '$_temp0';
  }

  @override
  String get syncDesktopClipHintPhone =>
      'Burada kopyalanan metin, telefonda Keystow açıkken telefona ulaşır';

  @override
  String get syncDesktopClipHintComputer =>
      'Bir bilgisayarda kopyalayın, diğerinde yapıştırın';

  @override
  String get syncDesktopClipNeedsMain =>
      'Soldaki “Pano eşzamanlama” açıldıktan sonra geçerli olur';

  @override
  String get syncDesktopSelfNameNote => 'Diğer aygıtlarınız bu adı görür.';

  @override
  String get syncDesktopTroubleComputer =>
      'Diğer bilgisayarda Keystow\'u açın ve kilidini açın';

  @override
  String get syncDesktopTroublePhone =>
      'Telefonda Keystow\'u açın ve kilidini açın';

  @override
  String get syncDesktopAddPhone => 'Telefon ekle';

  @override
  String get syncDesktopAddPhoneSub => 'Telefonunuzdaki Keystow ile tarayın';

  @override
  String get syncDesktopStep1 => 'Telefonunuzda Keystow\'u açın';

  @override
  String get syncDesktopStep2 =>
      '“Ayarlar”a gidip “Aygıtlar ve eşzamanlama”yı seçin';

  @override
  String get syncDesktopStep3 =>
      '“Aygıt eşlemek için tara”ya dokunun, ardından QR koduna doğrultun';

  @override
  String syncDesktopCodeLeft(String time) {
    return 'QR kodunun kalan süresi: $time. Yalnızca bir kez kullanılabilir.';
  }

  @override
  String get syncDesktopCodeExpired => 'QR kodunun süresi doldu';

  @override
  String get syncDesktopNewCode => 'Yeni kod';

  @override
  String syncDesktopPairWith(String name) {
    return '$name ile eşle';
  }

  @override
  String get syncDesktopPairWithSub =>
      'Yalnızca iki bilgisayarda da aynı sayı görünüyorsa devam edin';

  @override
  String syncDesktopPairCheck(String name, String different) {
    return '$name aygıtının ekranına bakın. Sayılar farklıysa başka bir aygıt onun yerine geçmeye çalışıyordur. “$different” seçeneğine tıklayın.';
  }

  @override
  String get syncDesktopSameTouch => 'Eşleşiyor, Touch ID ile onayla';

  @override
  String get syncDesktopSamePassword => 'Eşleşiyor, ana parolayla onayla';

  @override
  String syncDesktopMergeSummary(
      int local, String name, int remote, int total) {
    return 'Bu bilgisayarda $local öğe, $name aygıtında $remote öğe var. Birleştirdikten sonra ikisinde de $total öğe olur.';
  }

  @override
  String get syncDesktopMergeGainSelf => 'Bu bilgisayarda yeni';

  @override
  String get syncDesktopDoneBody =>
      'Bundan sonra ikisi de aynı Wi-Fi ağındayken, Keystow açık ve kilidi açılmış durumdaysa otomatik olarak eşzamanlanır. Bu birleştirmeyi 7 gün içinde “Aygıtlar” bölümünden geri alabilirsiniz.';

  @override
  String get syncDesktopRetry => 'Yeniden dene';

  @override
  String get syncDesktopClipSub =>
      'Bir aygıtta kopyalayın, diğerinde yapıştırın';

  @override
  String get syncDesktopClipMainHint =>
      'Bilgisayarlar arasında otomatik; telefonlarda Keystow açıkken';

  @override
  String get syncDesktopClipSkip => 'Gizli içeriği atla';

  @override
  String get syncDesktopClipSkipHint =>
      'Yalnızca gizli olarak işaretlenen içerik atlanır. Bazı parola yöneticileri içeriği işaretlemez; onlardan kopyalanan parolalar yine de gönderilir.';

  @override
  String get syncDesktopClipFooter =>
      'Yalnızca metin eşzamanlanır. Geçmiş yalnızca bellekte tutulur, en fazla 20 kayıt.';

  @override
  String get syncDesktopClipBlocked =>
      'Sistem, Keystow\'un panoyu okumasını engelliyor';

  @override
  String get syncDesktopClipBlockedBody =>
      'Sistem Ayarları › Gizlilik ve Güvenlik › Diğer Uygulamalardan Yapıştır bölümünde Keystow\'u “İzin Ver” olarak ayarlayın.';

  @override
  String syncDesktopClipNoDevice(String toggle) {
    return 'Henüz kullanan aygıt yok. Eşlenmiş bir aygıt seçip “$toggle” seçeneğini açın.';
  }

  @override
  String get syncDesktopOpenSettings => 'Sistem Ayarları\'nı aç';

  @override
  String get syncDesktopConflictTitle => 'İkisinde de değişti';

  @override
  String get syncDesktopConflictSub => 'İki aygıtta da değiştirildi';

  @override
  String get syncDesktopConflictSubLong =>
      'Bağlantı kesikken bu öğe iki aygıtta da değiştirildi';

  @override
  String get syncDesktopConflictIntro =>
      'Şimdilik daha sonraki sürüm kullanılıyor. Yalnızca farklar gösterilir:';

  @override
  String syncDesktopConflictCurrent(String time) {
    return '$time, kullanımda';
  }

  @override
  String get syncDesktopConflictKeep => 'Bunu kullanmaya devam et';

  @override
  String get syncDesktopConflictUse => 'Bunu kullan';

  @override
  String get syncDesktopConflictBoth => 'Her ikisini de tut';

  @override
  String get syncDesktopConflictNotePassword =>
      'Seçmediğiniz parola, parola geçmişinde saklanır.';

  @override
  String syncDesktopConflictNoteOther(String both) {
    return 'Seçmediğiniz sürüm silinir. İkisini de istiyorsanız “$both” seçeneğini kullanın.';
  }

  @override
  String get syncDesktopConflictEmpty => 'Boş';

  @override
  String get syncDesktopConflictDone => 'Hepsi tamamlandı';

  @override
  String get syncDesktopConflictDoneBody =>
      'İki aygıtta da değiştirilmiş öğe yok.';

  @override
  String get syncDesktopConflictOtherField => 'Diğer içerik';

  @override
  String get shellMenuAbout => 'Keystow Hakkında';

  @override
  String get shellMenuSettings => 'Ayarlar…';

  @override
  String get shellMenuServices => 'Servisler';

  @override
  String get shellMenuHide => 'Keystow\'u Gizle';

  @override
  String get shellMenuHideOthers => 'Diğerlerini Gizle';

  @override
  String get shellMenuShowAll => 'Tümünü Göster';

  @override
  String get shellMenuQuit => 'Keystow\'dan Çık';

  @override
  String get shellMenuFile => 'Dosya';

  @override
  String get shellMenuLock => 'Kasayı Kilitle';

  @override
  String get shellMenuCloseWindow => 'Pencereyi Kapat';

  @override
  String get shellMenuEdit => 'Düzen';

  @override
  String get shellMenuUndo => 'Geri Al';

  @override
  String get shellMenuRedo => 'Yinele';

  @override
  String get shellMenuCut => 'Kes';

  @override
  String get shellMenuCopy => 'Kopyala';

  @override
  String get shellMenuPaste => 'Yapıştır';

  @override
  String get shellMenuSelectAll => 'Tümünü Seç';

  @override
  String get shellMenuFind => 'Bul';

  @override
  String get shellMenuView => 'Görüntü';

  @override
  String get shellMenuFullScreen => 'Tam Ekrana Geç/Çık';

  @override
  String get shellMenuWindow => 'Pencere';

  @override
  String get shellMenuMinimize => 'Simge Durumuna Küçült';

  @override
  String get shellMenuZoom => 'Büyüt/Küçült';

  @override
  String get shellMenuBringAllToFront => 'Tümünü Öne Getir';

  @override
  String get shellOpenMain => 'Ana pencereyi aç';

  @override
  String shellHotkeyHint(String keys) {
    return 'Açmak için $keys';
  }

  @override
  String get shellOpenItem => 'Aç';

  @override
  String get shellLocked => 'Kasa kilitli';

  @override
  String get shellUnlockTouchId => 'Touch ID ile kilidi aç';

  @override
  String get shellPasswordOr => 'Veya ana parolayı girin';

  @override
  String get shellSetup => 'Henüz kasa yok. Ana pencerede bir tane oluşturun.';

  @override
  String get shellEmpty => 'Henüz öğe yok';

  @override
  String shellCopied(String label) {
    return '$label kopyalandı. 30 saniye sonra silinir.';
  }

  @override
  String shellMissing(String label) {
    return 'Bu öğede yok: $label';
  }

  @override
  String shellSynced(String name) {
    return '$name eşzamanlandı';
  }

  @override
  String get desktopSyncOk => 'Eşzamanlandı';

  @override
  String get desktopSyncBusy => 'Eşzamanlanıyor';

  @override
  String get desktopSyncAttention => 'İşlem gerekli';

  @override
  String get desktopSyncOffline => 'Bağlı değil';

  @override
  String get desktopSendButton => 'Aygıta gönder';

  @override
  String get desktopTotpFromImage => 'Resimden oku';

  @override
  String get desktopTotpNoCode =>
      'Bu resimde doğrulama kodu için QR kodu bulunamadı';

  @override
  String get desktopClipboardA11y => 'Pano';

  @override
  String desktopClipboardOnlineA11y(String name) {
    return 'Pano, $name aygıtına bağlı';
  }

  @override
  String get syncDesktopConflictKeepShort => 'Bunu tut';

  @override
  String get syncDesktopConflictIconDiff => 'Diğerinden farklı';

  @override
  String syncUndoUntil(String date) {
    return '$date tarihine kadar geri alınabilir';
  }

  @override
  String get desktopEntryHint =>
      'Telefonunuzda zaten kullanıyor musunuz? Doğrudan oradan eşzamanlayın.';

  @override
  String get desktopEntryFromDevice => 'Başka bir aygıttan eşzamanla';

  @override
  String get desktopEntryNew => 'Yeni kasa oluştur';

  @override
  String get desktopSetupForSync =>
      'Önce bu bilgisayar için bir ana parola belirleyin. Telefonunuzdakinden farklı olabilir.';

  @override
  String get desktopUnlockTouchId => 'Touch ID ile kilidi aç';

  @override
  String get desktopOrMasterPassword => 'Veya ana parolayı girin';

  @override
  String get desktopLockSyncNote =>
      'Kilitliyken kasa eşzamanlaması duraklar, kilidi açtığınızda otomatik olarak tamamlanır.';

  @override
  String get desktopGenNewItem => 'Bununla yeni öğe oluştur';

  @override
  String desktopGenAnother(String key) {
    return 'Başka oluştur ($key)';
  }

  @override
  String get desktopSectionBackup => 'Yedekleme';

  @override
  String get desktopOnlyHere =>
      'Yalnızca bu bilgisayarı etkiler. Eşzamanlanmaz.';

  @override
  String get desktopWindow => 'Pencere';

  @override
  String get desktopOpenAtLogin => 'Oturum açıldığında aç';

  @override
  String get desktopOpenAtLoginDetail =>
      'Pencere açmadan menü çubuğunda çalışır';

  @override
  String get desktopMenuBar => 'Menü çubuğunda göster';

  @override
  String get desktopMenuBarDetail =>
      'Kapalıyken pencereyi kapatmak uygulamadan çıkar; pano ve kasa eşzamanlaması da durur';

  @override
  String get desktopHotkey => 'Hızlı panel kestirmesi';

  @override
  String get desktopHotkeyDetail => 'Her uygulamada çalışır';

  @override
  String get desktopHotkeyTaken =>
      'Bu kestirmeyi başka bir uygulama kullanıyor. Farklı bir kestirme seçin.';

  @override
  String get desktopHotkeyNone => 'Ayarlanmamış';

  @override
  String get desktopHotkeyPress =>
      'Yeni kestirmeye basın. ⌘, ⌥ veya ⌃ içermelidir.';

  @override
  String get desktopHotkeyClear => 'Kestirme yok';

  @override
  String get desktopCloseAfterCopy => 'Kopyaladıktan sonra hızlı paneli kapat';

  @override
  String get desktopAutoLockDetail =>
      'Bu süre boyunca işlem yapılmazsa kilitlenir';

  @override
  String get desktopSleepLock =>
      'Bilgisayar uyuduğunda veya kilitlendiğinde kilitle';

  @override
  String get desktopSleepLockDetail => 'Her zaman açık, kapatılamaz';

  @override
  String get desktopTouchIdUnlock => 'Touch ID ile kilit açma';

  @override
  String get desktopChangePwdDetail =>
      'Diğer aygıtlar kendi ana parolasını korur';

  @override
  String get desktopScreenCaptureDetail =>
      'Kapalıyken Keystow pencereleri ekran görüntülerinde veya ekran kayıtlarında görünmez';

  @override
  String get desktopClipClear => 'Panoyu otomatik temizle';

  @override
  String get desktopClipClearDetail =>
      'Parola veya doğrulama kodu kopyalandıktan sonra';

  @override
  String get desktopBackupNote =>
      'Eşzamanlama yedeklemenin yerini tutmaz. Silinen öğeler diğer aygıtlarınızdan da kaybolur; yedek onları geri getirebilir.';

  @override
  String get desktopBackupChange => 'Değiştir';

  @override
  String desktopBackedUpAt(String time) {
    return '$time yedeklendi';
  }

  @override
  String get desktopCropHint =>
      'Taşımak için sürükleyin. Büyütüp küçültmek için kaydırın veya iki parmağınızı kullanın.';

  @override
  String desktopBackedUpAgo(String time) {
    return '$time yedeklendi';
  }

  @override
  String get syncDesktopScannedSub => 'QR kodunu az önce taradı';

  @override
  String syncDesktopScannedBody(String name) {
    return 'Yalnızca “$name” sizin aygıtınızsa devam edin. Kodu siz taramadıysanız “Vazgeç”e tıklayın.';
  }

  @override
  String get syncDesktopPairAfter =>
      'Onayladıktan sonra iki aygıtın kasası birleştirilir. Her aygıt kendi ana parolasını korur.';

  @override
  String get syncEmptyStep2 => '“Aygıtlar”ı açıp “Ekle”ye tıklayın';

  @override
  String get syncUndoConfirmBody =>
      'Bu aygıttaki kasa birleştirmeden önceki hâline döner ve diğer aygıttan gelen öğeler kaldırılır. Birleştirmeden sonra burada eklediğiniz veya değiştirdiğiniz öğeler korunur.\n\nBu aygıtın tüm eşlemeleri kaldırılır. Diğer aygıt etkilenmez; orada ayrıca geri almanız gerekir.';

  @override
  String get syncPausedPushBody =>
      'Diğer aygıtlarınızdaki içerik, geri yüklediğiniz içerikle değiştirilir. Orada henüz eşzamanlanmamış değişiklikler varsa seçim yapabilmeniz için iki sürüm de tutulur.';

  @override
  String get navDevices => 'Aygıtlar';

  @override
  String get shellTotpFromClipboard => 'Panodaki resmi oku';

  @override
  String get shellClipboardNoImage => 'Panoda resim yok';

  @override
  String get desktopTotpHint => 'Tarayın veya girin';

  @override
  String get restoreNoVaultBody =>
      'Geri yükleme için içine geri yüklenecek bir kasa gerekir. Önce bir ana parola belirleyin, ardından yedeğinizi seçin.\n\nGeri yükleme sırasında, yedek oluşturulurken kullanılan ana parolayı girersiniz. Yeni kasa aynı ana parolayı veya yeni bir parolayı kullanabilir.';

  @override
  String settingsImportSuccessInTrash(int n) {
    return ' ($n tanesi Çöp Kutusu’nda)';
  }

  @override
  String get syncErrKeyringTitle => 'Sistem anahtarlığı kullanılamıyor';

  @override
  String get syncErrKeyringBody =>
      'Keystow, eşleme anahtarını sistem anahtarlığında (GNOME Keyring veya KWallet) saklar. Anahtarlığın kilidini açın veya sisteminizde yoksa bir tane yükleyin, sonra tekrar deneyin. Kasanız değiştirilmedi.';

  @override
  String get syncTroubleFirewall => 'Güvenlik duvarında Keystow\'a izin verin';

  @override
  String get syncTroubleFirewallBody =>
      'Bu bilgisayarın güvenlik duvarı bağlantıları engelliyor olabilir';

  @override
  String get vaultErrorAlreadyExists =>
      'Bu aygıtta zaten bir kasa var. O kasanın ana parolasını girin';

  @override
  String get vaultErrorBiometricsChanged =>
      'Bu aygıtta kayıtlı parmak izleri veya yüzler değiştiği için biyometrik kilit açma kapatıldı. Ana parolanızla kilidi açın, ardından Ayarlar’dan yeniden etkinleştirin';

  @override
  String get syncDesktopClipWaylandHint =>
      'Bu bilgisayarda kopyalanan metin, ancak Keystow’a geri döndüğünüzde gönderilir. Alınan metin otomatik olarak panoya eklenir.';

  @override
  String get settingsImportUntitled => 'Adsız';

  @override
  String get settingsBannerBackupDirLost =>
      '⚠ Yedekleme klasörü açılamıyor, bu yüzden son değişiklikler yedeklenmiyor. Klasör harici bir diskteyse diski bağlayın. Değilse yedekleme klasörünü yeniden seçin.';

  @override
  String syncSendOffHere(String name, String toggle) {
    return 'Gönderilemedi. Bu aygıtta $name aygıtını seçip “$toggle” seçeneğini açın. Diğer aygıtta da açık olmalı.';
  }

  @override
  String syncSendOffThere(String name, String toggle) {
    return 'Gönderilemedi. $name aygıtında “$toggle” kapalı veya ekran kilitli. $name aygıtındaki Keystow’da bu aygıtı seçip “$toggle” seçeneğini açın.';
  }

  @override
  String syncSendPeerLocked(String name) {
    return 'Gönderilemedi. $name kilitli. Kilidini açıp yeniden gönderin.';
  }

  @override
  String syncSendPartly(String names, String toggle) {
    return 'Gönderilemeyen aygıtlar: $names. Çevrimiçi olduklarını ve “$toggle” seçeneğinin açık olduğunu denetleyin.';
  }

  @override
  String get syncMergeDiffOther => 'diğer bilgiler farklı';

  @override
  String get syncConflictChanged =>
      'Bu öğe az önce yeniden değişti. Yeni içeriğe bakıp seçin.';
}
