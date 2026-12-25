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
      'Varsayılan klasöre dönüldü. iOS otomatik yedeklemesinin yeniden yapılandırılması gerekiyor';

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
  String get lockForgotRestoreTitle =>
      'Verileri silip bir yedekten geri yükleyebilirsiniz';

  @override
  String get lockForgotRestoreBody =>
      'Yedek aldıysanız bu aygıttaki verileri silin (uygulamayı silip yeniden yükleyin; Android\'de uygulamanın verilerini sistem ayarlarından da temizleyebilirsiniz), yeni bir kasa oluşturun ve ardından yedekten geri yükleyin. Bu aygıtta yedeklenmemiş her şey kaybolur.';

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
  String get restoreNoVaultBody =>
      'Geri yükleme için içine geri yüklenecek bir kasa gerekir. Önce bir ana parola belirleyin, ardından Ayarlar › Yedekten geri yükle bölümüne gidip yedeğinizi seçin.\n\nGeri yükleme sırasında, yedek oluşturulurken kullanılan ana parolayı girersiniz. Yeni kasa aynı ana parolayı veya yeni bir parolayı kullanabilir.';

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
      'iCloud yedeklemesi kapalı; bu yüzden otomatik yedeklemeler siz yeniden ayarlayana kadar duracak.';

  @override
  String get settingsIosStopLocalBackupConfirm => 'Durdur';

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
  String get navDevices => 'Devices';
}
