// ignore_for_file: text_direction_code_point_in_literal

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonConfirm => 'تأكيد';

  @override
  String get commonDelete => 'حذف';

  @override
  String get commonDone => 'تم';

  @override
  String get commonCopy => 'نسخ';

  @override
  String get commonEdit => 'تعديل';

  @override
  String get commonNotNow => 'ليس الآن';

  @override
  String snackCopyFailed(String error) {
    return 'تعذّر النسخ: $error';
  }

  @override
  String get navVault => 'الخزنة';

  @override
  String get navGenerator => 'المولّد';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get localeSystem => 'حسب النظام';

  @override
  String get localeChooseDialogTitle => 'اختيار اللغة';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsSectionGeneral => 'عام';

  @override
  String get settingsSectionSecurity => 'الأمان';

  @override
  String get settingsSectionData => 'البيانات';

  @override
  String get settingsSectionAbout => 'حول';

  @override
  String get settingsLanguageTitle => 'اللغة';

  @override
  String get authSetupTitle => 'تعيين كلمة المرور الرئيسية';

  @override
  String get authSetupHelp =>
      'تفتح كلمة المرور هذه قفل خزنتك بالكامل. لا يمكن استرجاعها.';

  @override
  String get authSetupMasterPasswordLabel => 'كلمة المرور الرئيسية';

  @override
  String get authSetupConfirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get authSetupPasswordTooShort => 'يجب ألا تقل كلمة المرور عن 8 أحرف';

  @override
  String get authSetupPasswordRequired => 'يُرجى إدخال كلمة المرور';

  @override
  String get authSetupPasswordMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get authSetupStrengthLabel => 'القوة';

  @override
  String get authSetupStrengthUnknown => 'لم تُدخل بعد';

  @override
  String get authSetupStrengthWeak => 'ضعيفة';

  @override
  String get authSetupStrengthFair => 'متوسطة';

  @override
  String get authSetupStrengthStrong => 'قوية';

  @override
  String get authSetupStrengthVeryStrong => 'قوية جدًا';

  @override
  String get authSetupBiometricUnlock => 'فتح القفل بالقياسات الحيوية';

  @override
  String get authSetupBiometricReason =>
      'تحقّق من هويتك لتفعيل فتح القفل بالقياسات الحيوية';

  @override
  String get authSetupBiometricSkipped =>
      'أُلغي التحقق بالقياسات الحيوية، ولم يُفعَّل فتح القفل بالقياسات الحيوية.';

  @override
  String get authSetupCreateButton => 'إنشاء الخزنة';

  @override
  String get authLockSubtitle => 'أدخل كلمة المرور الرئيسية';

  @override
  String get authLockPasswordHint => 'كلمة المرور الرئيسية';

  @override
  String get authLockWrongPassword => 'كلمة المرور غير صحيحة، حاول مرة أخرى';

  @override
  String authLockWrongPasswordCount(int count) {
    return 'كلمة المرور غير صحيحة (عدد المحاولات الفاشلة: $count)';
  }

  @override
  String authLockThrottled(String wait) {
    return 'محاولات خاطئة كثيرة جدًا. حاول مرة أخرى بعد $wait';
  }

  @override
  String authLockWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ثانية',
      many: '$count ثانية',
      few: '$count ثوانٍ',
      two: 'ثانيتين',
      one: 'ثانية واحدة',
      zero: '0 ثانية',
    );
    return '$_temp0';
  }

  @override
  String authLockWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة',
      many: '$count دقيقة',
      few: '$count دقائق',
      two: 'دقيقتين',
      one: 'دقيقة واحدة',
      zero: '0 دقيقة',
    );
    return '$_temp0';
  }

  @override
  String get authLockUnlockButton => 'فتح القفل';

  @override
  String get authLockFaceId => 'Face ID';

  @override
  String get authLockTouchId => 'Touch ID';

  @override
  String get vaultListTitle => 'الخزنة';

  @override
  String vaultListItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر',
      many: '$count عنصرًا',
      few: '$count عناصر',
      two: 'عنصران',
      one: 'عنصر واحد',
      zero: 'لا توجد عناصر',
    );
    return '$_temp0';
  }

  @override
  String get vaultListSortGrouped => 'مجمّعة';

  @override
  String get vaultListSortAlphabetical => 'A → Z';

  @override
  String get vaultListSortRecentlyUsed => 'الأحدث استخدامًا';

  @override
  String get vaultListSortAddedTime => 'الأحدث';

  @override
  String get vaultListSortSheetTitle => 'الترتيب';

  @override
  String get vaultListSortLabelGrouped => 'مجمّعة';

  @override
  String get vaultListSortLabelAlphabetical => 'أبجديًا';

  @override
  String get vaultListSortLabelRecentlyUsed => 'المستخدمة مؤخرًا';

  @override
  String get vaultListSortLabelNewest => 'الأحدث أولًا';

  @override
  String get vaultListFilterAll => 'الكل';

  @override
  String get vaultListOverflowCategories => 'الفئات';

  @override
  String get vaultListOverflowTrash => 'سلة المهملات';

  @override
  String get vaultListSearchHint => 'ابحث بالعنوان أو الاسم أو URL…';

  @override
  String get vaultListSearchEmpty => 'اكتب لبدء البحث';

  @override
  String get vaultListSearchNoResult => 'لم يُعثر على عناصر مطابقة';

  @override
  String vaultListSearchError(String error) {
    return 'تعذّر البحث: $error';
  }

  @override
  String get vaultListSectionFavorites => 'المفضلة';

  @override
  String get vaultListSectionOther => 'أخرى';

  @override
  String vaultListErrorLoading(String error) {
    return 'خطأ: $error';
  }

  @override
  String get vaultListTrashDialogTitle => 'نقل إلى سلة المهملات';

  @override
  String vaultListTrashDialogContent(String title) {
    return 'سيُنقل «$title» إلى سلة المهملات. يمكنك استعادته أو حذفه نهائيًا من هناك.';
  }

  @override
  String get vaultListTrashConfirm => 'نقل إلى سلة المهملات';

  @override
  String vaultListQuickCopyCopied(String label) {
    return 'تم نسخ $label (يُمسح بعد 30 ث)';
  }

  @override
  String vaultListQuickCopyLoadError(String error) {
    return 'تعذّر التحميل: $error';
  }

  @override
  String get vaultListQuickCopyNoData => 'تعذّر تحميل البيانات';

  @override
  String get vaultListQuickCopyNoFields =>
      'لا توجد حقول للنسخ السريع في هذا النوع من العناصر';

  @override
  String get vaultListQuickCopyCopyUsername => 'نسخ اسم المستخدم';

  @override
  String get vaultListQuickCopyCopyPassword => 'نسخ كلمة المرور';

  @override
  String get vaultListQuickCopyCopyTotpSecret => 'نسخ مفتاح TOTP';

  @override
  String get vaultListQuickCopyCopyCardNumber => 'نسخ رقم البطاقة';

  @override
  String get vaultListQuickCopyCopyCvv => 'نسخ CVV';

  @override
  String get vaultListQuickCopyLabelUsername => 'اسم المستخدم';

  @override
  String get vaultListQuickCopyLabelPassword => 'كلمة المرور';

  @override
  String get vaultListQuickCopyLabelTotpSecret => 'مفتاح TOTP';

  @override
  String get vaultListQuickCopyLabelCardNumber => 'رقم البطاقة';

  @override
  String get vaultListQuickCopyLabelCvv => 'CVV';

  @override
  String get vaultListEmptyTitle => 'لا توجد عناصر بعد';

  @override
  String get vaultListEmptySubtitle => 'اضغط على + لإضافة أول عنصر';

  @override
  String get vaultListDbIntegrityTitle => 'فشل التحقق من سلامة قاعدة البيانات';

  @override
  String get vaultListDbIntegrityContent =>
      'قد تكون قاعدة البيانات تالفة.\n\nيُنصح بالاستعادة من نسخة احتياطية فورًا، أو التواصل مع المطوّر للمساعدة.';

  @override
  String get vaultListDbIntegrityIgnore => 'تجاهل';

  @override
  String get vaultListDbIntegrityRestore => 'استعادة نسخة احتياطية';

  @override
  String get vaultListIosBackupTitle => 'إعداد النسخ الاحتياطي التلقائي';

  @override
  String get vaultListIosBackupContent =>
      'لتجنّب فقدان البيانات إذا تعطّل التطبيق أو حُذف، ننصحك بشدة بتفعيل النسخ الاحتياطي التلقائي الآن: اختر مجلدًا في تطبيق «الملفات» (يُفضَّل مجلد في iCloud Drive أو في خدمة سحابية أخرى)، وستُكتب النسخ الاحتياطية المشفّرة فيه تلقائيًا.\n\nيمكنك تغيير ذلك لاحقًا في الإعدادات.';

  @override
  String get vaultListIosBackupLater => 'لاحقًا';

  @override
  String get vaultListIosBackupIcloud => 'تفعيل iCloud';

  @override
  String get vaultListIosBackupChooseDir => 'اختيار مجلد';

  @override
  String get vaultListIosIcloudUnavailable =>
      'iCloud غير متاح على هذا الجهاز. يُرجى اختيار مجلد خارجي بدلًا منه.';

  @override
  String get vaultListIosIcloudSignIn =>
      'iCloud غير متاح. تأكّد من تسجيل الدخول إلى iCloud وتشغيل iCloud Drive. إذا استمر الفشل، فهذا الإصدار لا يملك صلاحية الوصول إلى iCloud؛ اختر مجلدًا بدلًا من ذلك.';

  @override
  String get vaultListIosIcloudEnabled =>
      'تم تفعيل النسخ الاحتياطي إلى iCloud Drive';

  @override
  String get vaultListIosNoDirSelected =>
      'لم يُختر أي مجلد. سنذكّرك عند التشغيل التالي.';

  @override
  String vaultListIosDirEnabled(String dir) {
    return 'تم تفعيل النسخ الاحتياطي التلقائي: $dir';
  }

  @override
  String get vaultEditNavCancel => 'إلغاء';

  @override
  String get vaultEditNavSave => 'حفظ';

  @override
  String get vaultEditNavTitleNew => 'عنصر جديد';

  @override
  String get vaultEditNavTitleEdit => 'تعديل';

  @override
  String get vaultEditDiscardTitle => 'تجاهل التغييرات؟';

  @override
  String get vaultEditDiscardContent =>
      'لديك تغييرات غير محفوظة.\nلا يمكن التراجع عن تجاهلها.';

  @override
  String get vaultEditDiscardKeepEditing => 'متابعة التعديل';

  @override
  String get vaultEditDiscardConfirm => 'تجاهل';

  @override
  String get vaultDraftLossTitle => 'لديك تغييرات غير محفوظة';

  @override
  String get vaultDraftLossContent =>
      'كنت تعدّل عنصرًا قبل القفل ولم يُحفظ.\nافتح القفل لمتابعة التعديل. إذا أنهيت التطبيق الآن فستضيع التغييرات.';

  @override
  String get vaultDraftLossStay => 'عدم الإنهاء';

  @override
  String get vaultDraftLossQuit => 'الإنهاء على أي حال';

  @override
  String get vaultEditLeftoverTitle => 'بعض المحتوى لن يُحفظ';

  @override
  String get vaultEditLeftoverBody =>
      'بعد تغيير النوع لا يوجد مكان لهذا المحتوى، ولن يُحفظ:';

  @override
  String get vaultEditLeftoverSave => 'حفظ على أي حال';

  @override
  String vaultEditSaveFailed(String error) {
    return 'تعذّر الحفظ: $error';
  }

  @override
  String get vaultEditFieldTitle => 'العنوان';

  @override
  String get vaultEditFieldTitleHint => 'مثل GitHub';

  @override
  String get vaultEditFieldTitleRequired => 'يُرجى إدخال عنوان';

  @override
  String get vaultEditTypeLogin => 'تسجيل دخول';

  @override
  String get vaultEditTypeCard => 'بطاقة';

  @override
  String get vaultEditTypeIdentity => 'الهوية';

  @override
  String get vaultEditTypeNote => 'ملاحظة';

  @override
  String get vaultEditSectionCredentials => 'بيانات الدخول';

  @override
  String get vaultEditSectionNotes => 'الملاحظات';

  @override
  String get vaultEditSectionCard => 'البطاقة';

  @override
  String get vaultEditSectionIdentity => 'الهوية';

  @override
  String get vaultEditSectionAddress => 'العنوان البريدي';

  @override
  String get vaultEditSectionNoteContent => 'الملاحظة';

  @override
  String get vaultEditSectionOrganise => 'التنظيم';

  @override
  String get vaultEditFieldUsername => 'اسم المستخدم';

  @override
  String get vaultEditFieldPassword => 'كلمة المرور';

  @override
  String get vaultEditFieldTotp => 'TOTP';

  @override
  String get vaultEditFieldNote => 'ملاحظة';

  @override
  String get vaultEditFieldCardholder => 'حامل البطاقة';

  @override
  String get vaultEditFieldCardNumber => 'الرقم';

  @override
  String get vaultEditFieldCardBrand => 'العلامة التجارية';

  @override
  String get vaultEditFieldExpMonth => 'شهر الانتهاء';

  @override
  String get vaultEditFieldExpYear => 'سنة الانتهاء';

  @override
  String get vaultEditFieldCvv => 'CVV';

  @override
  String get vaultEditFieldFirstName => 'الاسم الأول';

  @override
  String get vaultEditFieldLastName => 'اسم العائلة';

  @override
  String get vaultEditFieldEmail => 'البريد الإلكتروني';

  @override
  String get vaultEditFieldPhone => 'الهاتف';

  @override
  String get vaultEditFieldAddress => 'العنوان البريدي';

  @override
  String get vaultEditHintOptional => 'اختياري';

  @override
  String get vaultEditHintCardholderName => 'الاسم على البطاقة';

  @override
  String get vaultEditHintCardNumber => '0000 0000 0000 0000';

  @override
  String get vaultEditHintCardBrand => 'Visa / Mastercard…';

  @override
  String get vaultEditHintExpMonth => 'MM';

  @override
  String get vaultEditHintExpYear => 'YYYY';

  @override
  String get vaultEditHintCvv => '•••';

  @override
  String get vaultEditHintSecureNote => 'أدخل الملاحظة المشفّرة هنا…';

  @override
  String get vaultEditNoteRequired => 'يُرجى إدخال المحتوى';

  @override
  String get vaultEditPasswordHintAutoGenerate => 'اضغط على الزر للتوليد';

  @override
  String get vaultEditTotpHint => 'امسح رمز QR أو أدخل المفتاح يدويًا';

  @override
  String get vaultEditNotesHint => 'أضف ملاحظات…';

  @override
  String get vaultEditAddUrl => 'إضافة URL';

  @override
  String get vaultEditFieldCategory => 'الفئة';

  @override
  String get vaultEditFieldFavorite => 'المفضلة';

  @override
  String get vaultEditCategoryNone => 'بلا';

  @override
  String get vaultEditCategoryPickerTitle => 'اختيار فئة';

  @override
  String get vaultEditCategoryPickerNone => 'بلا';

  @override
  String vaultDetailLoadError(String error) {
    return 'تعذّر التحميل: $error';
  }

  @override
  String get vaultDetailNotFound => 'لم يُعثر على العنصر';

  @override
  String get vaultDetailSectionCustom => 'مخصص';

  @override
  String get vaultDetailSectionHistory => 'السجل';

  @override
  String get vaultDetailFieldWebsite => 'موقع الويب';

  @override
  String get vaultDetailFieldExpiry => 'تاريخ الانتهاء';

  @override
  String get vaultDetailFieldName => 'الاسم';

  @override
  String get vaultDetailFieldContent => 'المحتوى';

  @override
  String get vaultDetailTotpInvalidKey => 'مفتاح غير صالح';

  @override
  String vaultDetailCopiedAutoClear(String label) {
    return 'تم نسخ $label (يُمسح بعد 30 ث)';
  }

  @override
  String get vaultDetailHistoryLastUsed => 'آخر استخدام';

  @override
  String get vaultDetailHistoryModified => 'آخر تعديل';

  @override
  String get vaultDetailHistoryCreated => 'تاريخ الإنشاء';

  @override
  String get vaultDetailTimeJustNow => 'الآن';

  @override
  String get vaultDetailMoreTooltip => 'المزيد';

  @override
  String get vaultTrashTitle => 'سلة المهملات';

  @override
  String get vaultTrashEmpty => 'إفراغ';

  @override
  String get vaultTrashBannerText => 'تُحذف العناصر تلقائيًا بعد 30 يومًا.';

  @override
  String get vaultTrashEmptyTitle => 'سلة المهملات فارغة';

  @override
  String vaultTrashDaysLeft(int days) {
    return 'الأيام المتبقية: $days';
  }

  @override
  String get vaultTrashMenuRestore => 'استعادة';

  @override
  String get vaultTrashMenuDelete => 'حذف نهائيًا';

  @override
  String get vaultTrashMenuTooltip => 'الإجراءات';

  @override
  String get vaultTrashConfirmEmptyTitle => 'إفراغ سلة المهملات';

  @override
  String get vaultTrashConfirmEmptyContent =>
      'ستُحذف كل العناصر في سلة المهملات نهائيًا ولا يمكن استرجاعها.';

  @override
  String get vaultTrashConfirmEmptyAction => 'إفراغ';

  @override
  String get vaultTrashConfirmDeleteTitle => 'حذف نهائيًا';

  @override
  String vaultTrashConfirmDeleteContent(String title) {
    return 'سيُحذف «$title» نهائيًا ولا يمكن استرجاعه.';
  }

  @override
  String vaultTrashRestoredSnack(String title) {
    return 'تمت استعادة «$title»';
  }

  @override
  String vaultTrashDeletedSnack(String title) {
    return 'تم حذف «$title» نهائيًا';
  }

  @override
  String vaultTrashLoadError(String error) {
    return 'تعذّر التحميل: $error';
  }

  @override
  String get vaultHealthTitle => 'سلامة كلمات المرور';

  @override
  String vaultHealthScanError(String error) {
    return 'تعذّر الفحص: $error';
  }

  @override
  String get vaultHealthScanning => 'جارٍ فحص الخزنة…';

  @override
  String get vaultHealthHeadlineAllClear => 'كل شيء سليم';

  @override
  String get vaultHealthHeadlineGood => 'جيد، لكن…';

  @override
  String get vaultHealthHeadlineNeedsAttention => 'يحتاج إلى انتباه';

  @override
  String get vaultHealthScoreOf100 => 'من 100';

  @override
  String vaultHealthIssuesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر',
      many: '$count عنصرًا',
      few: '$count عناصر',
      two: 'عنصران',
      one: 'عنصر واحد',
      zero: 'لا توجد عناصر',
    );
    return '$_temp0';
  }

  @override
  String vaultHealthNeedsAttentionDetail(int issues, int total) {
    return '$issues من أصل $total من العناصر تحتاج إلى انتباه.';
  }

  @override
  String get vaultHealthStatWeak => 'ضعيفة';

  @override
  String get vaultHealthStatReused => 'مُعاد استخدامها';

  @override
  String get vaultHealthKindWeak => 'ضعيفة';

  @override
  String get vaultHealthKindReused => 'مُعاد استخدامها';

  @override
  String get vaultHealthKindUnreadable => 'غير قابلة للقراءة';

  @override
  String get vaultHealthAllClearTitle => 'كل شيء سليم';

  @override
  String get vaultHealthAllClearSubtitle =>
      'لم يُعثر على كلمات مرور ضعيفة أو مُعاد استخدامها';

  @override
  String get vaultTotpNavCancel => 'إلغاء';

  @override
  String get vaultTotpTitle => 'مسح رمز QR';

  @override
  String get vaultTotpFrameHint => 'ضع الرمز داخل الإطار';

  @override
  String get vaultTotpEnterManually => 'إدخال المفتاح يدويًا';

  @override
  String get vaultIconTitle => 'اختيار أيقونة';

  @override
  String get vaultIconSearchHint => 'بحث';

  @override
  String get vaultIconTabBrands => 'العلامات التجارية';

  @override
  String get vaultIconTabUpload => 'رفع';

  @override
  String get vaultIconCurrentLabel => 'الحالية';

  @override
  String get vaultIconPickFromGallery => 'اختيار من مكتبة الصور';

  @override
  String get vaultIconAutoCrop => 'تُقصّ تلقائيًا إلى مربع';

  @override
  String get vaultIconSelectButton => 'اختيار صورة';

  @override
  String vaultIconUploadError(String error) {
    return 'تعذّرت معالجة الصورة: $error';
  }

  @override
  String get vaultIconResetToAuto => 'إعادة التعيين إلى تلقائي';

  @override
  String get vaultIconNoMatch => 'لم يُعثر على علامات تجارية مطابقة';

  @override
  String get vaultIconCropTitle => 'قصّ الأيقونة';

  @override
  String get catTitle => 'الفئات';

  @override
  String catCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فئة',
      many: '$count فئة',
      few: '$count فئات',
      two: 'فئتان',
      one: 'فئة واحدة',
      zero: 'لا توجد فئات',
    );
    return '$_temp0';
  }

  @override
  String catItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر',
      many: '$count عنصرًا',
      few: '$count عناصر',
      two: 'عنصران',
      one: 'عنصر واحد',
      zero: 'لا توجد عناصر',
    );
    return '$_temp0';
  }

  @override
  String get catEmptyTitle => 'لا توجد فئات بعد';

  @override
  String get catEmptyAddFirst => 'إضافة أول فئة';

  @override
  String get catDialogTitleNew => 'فئة جديدة';

  @override
  String get catDialogTitleEdit => 'تعديل الفئة';

  @override
  String get catFieldNameLabel => 'اسم الفئة';

  @override
  String get catFieldNameHint => 'مثل العمل';

  @override
  String get catSectionIcon => 'الأيقونة';

  @override
  String get catSectionColor => 'اللون';

  @override
  String get catDeleteTitle => 'حذف الفئة';

  @override
  String catDeleteContent(String name) {
    return 'حذف الفئة «$name»؟ ستصبح العناصر الموجودة فيها بلا فئة.';
  }

  @override
  String get genTitle => 'المولّد';

  @override
  String get genCopiedSnack => 'تم النسخ · يُمسح بعد 30 ث';

  @override
  String get genGeneratedLabel => 'الناتج';

  @override
  String genWordCount(int count) {
    return 'عدد الكلمات: $count';
  }

  @override
  String genEntropyHint(int chars, int bits) {
    return 'عدد الأحرف: $chars · الإنتروبيا $bits بت';
  }

  @override
  String get genStrengthLabel => 'القوة';

  @override
  String get genModeRandom => 'عشوائية';

  @override
  String get genModePassphrase => 'عبارة مرور';

  @override
  String get genModePassword => 'كلمة مرور';

  @override
  String get genModePin => 'PIN';

  @override
  String get genLength => 'الطول';

  @override
  String get genWords => 'الكلمات';

  @override
  String get genUppercase => 'أحرف كبيرة';

  @override
  String get genLowercase => 'أحرف صغيرة';

  @override
  String get genDigits => 'أرقام';

  @override
  String get genSymbols => 'رموز';

  @override
  String get genSeparatorLabel => 'الفاصل';

  @override
  String get genSepHyphen => 'شرطة';

  @override
  String get genSepUnderscore => 'شرطة سفلية';

  @override
  String get genSepDot => 'نقطة';

  @override
  String get genSepSpace => 'مسافة';

  @override
  String genHistoryTitle(int count) {
    return 'الأخيرة · $count';
  }

  @override
  String get genClearHistory => 'مسح السجل';

  @override
  String get genUsePassword => 'استخدام';

  @override
  String get genUseTooltip => 'استخدام كلمة المرور هذه';

  @override
  String get genSheetTitle => 'توليد كلمة مرور';

  @override
  String get settingsAutoLockPickerTitle => 'القفل التلقائي';

  @override
  String get settingsTimeout30s => '30 ثانية';

  @override
  String get settingsTimeout1m => 'دقيقة واحدة';

  @override
  String get settingsTimeout5m => '5 دقائق';

  @override
  String get settingsTimeout15m => '15 دقيقة';

  @override
  String get settingsTimeoutNever => 'أبدًا';

  @override
  String get settingsAutoLock => 'القفل التلقائي';

  @override
  String get settingsHealthReport => 'تقرير السلامة';

  @override
  String get settingsChangeMasterPassword => 'تغيير كلمة المرور الرئيسية';

  @override
  String get settingsRebindBiometrics => 'إعادة ربط القياسات الحيوية';

  @override
  String get settingsChangePwdTitle => 'تغيير كلمة المرور الرئيسية';

  @override
  String get settingsChangePwdCurrentLabel => 'كلمة المرور الحالية';

  @override
  String get settingsChangePwdCurrentRequired =>
      'يُرجى إدخال كلمة المرور الحالية';

  @override
  String get settingsChangePwdNewLabel => 'كلمة المرور الجديدة';

  @override
  String get settingsChangePwdConfirmLabel => 'تأكيد كلمة المرور الجديدة';

  @override
  String get settingsChangePwdInputHint => 'أدخل كلمة المرور';

  @override
  String get settingsChangePwdSuccess => 'تم تحديث كلمة المرور الرئيسية';

  @override
  String get settingsBackupFolder => 'مجلد النسخ الاحتياطي';

  @override
  String get settingsBackupNow => 'نسخ احتياطي الآن';

  @override
  String get settingsResetToDefaultFolder =>
      'إعادة التعيين إلى المجلد الافتراضي';

  @override
  String get settingsCompleteIosSetup => 'إكمال إعداد iOS';

  @override
  String get settingsBackupNowUnlockFirst => 'يُرجى فتح قفل الخزنة أولًا';

  @override
  String get settingsBackupSuccess => 'اكتمل النسخ الاحتياطي';

  @override
  String get settingsBackupFailed =>
      'فشل النسخ الاحتياطي. تحقّق من أذونات المجلد أو الاتصال بالسحابة';

  @override
  String get settingsAutoBackupDirSet =>
      'تم تعيين مجلد النسخ الاحتياطي. تم تفعيل النسخ الاحتياطي التلقائي في iOS';

  @override
  String get settingsAutoBackupDirSetGeneric => 'تم تعيين مجلد النسخ الاحتياطي';

  @override
  String get settingsPickFolderDialogTitle => 'اختيار مجلد النسخ الاحتياطي';

  @override
  String get settingsBackupDirCleared =>
      'توقف النسخ الاحتياطي إلى هذا المجلد. لن تستأنف النسخ الاحتياطية التلقائية إلا بعد إعدادها من جديد';

  @override
  String get settingsBackupDirClearedGeneric =>
      'تمت العودة إلى مجلد النسخ الاحتياطي الافتراضي';

  @override
  String get settingsSandboxWarningTitle =>
      'تحذير: المجلد داخل البيئة المعزولة للتطبيق';

  @override
  String get settingsSandboxWarningContent =>
      'المجلد الذي اخترته موجود داخل البيئة المعزولة لهذا التطبيق. عند إلغاء تثبيت التطبيق أو إعادة تثبيته، ستُحذف كل ملفات النسخ الاحتياطي نهائيًا.\n\nيُرجى اختيار مجلد خارج التطبيق، مثل:\n• macOS: ‏~/Documents، أو قرص خارجي، أو iCloud Drive\n• Android: التنزيلات، أو Documents، أو مجلد عام على بطاقة SD\n• iOS: استخدم تطبيق «الملفات» لاختيار مجلد في iCloud Drive أو خارج التطبيق\n\nهل تريد استخدام هذا المجلد رغم ذلك؟';

  @override
  String get settingsSandboxWarningUseAnyway => 'استخدام رغم ذلك';

  @override
  String get settingsIosAutoBackupSetupTitle =>
      'تفعيل النسخ الاحتياطي التلقائي في iOS';

  @override
  String get settingsIosAutoBackupSetupContent =>
      'حتى لا يمسح النظام مجلد Documents الافتراضي عند إلغاء تثبيت التطبيق أو إعادة تثبيته، يحتاج النسخ الاحتياطي التلقائي في iOS إلى إعداد لمرة واحدة.\n\nاختر أحد الخيارين:\n1. اختيار مجلد خارج البيئة المعزولة للتطبيق (يُنصح بـ iCloud Drive)\n2. تفعيل النسخ الاحتياطي السحابي إلى iCloud Drive';

  @override
  String get settingsIosAutoBackupSetupEnableIcloud => 'تفعيل iCloud';

  @override
  String get settingsIosAutoBackupSetupChooseFolder => 'اختيار مجلد';

  @override
  String get iosBackupWirelessDataNote =>
      'بعد اختيار المجلد، قد يسألك iOS عمّا إذا كنت تسمح باستخدام البيانات اللاسلكية. يعرض النظام هذا السؤال عند الوصول إلى المجلد؛ تُكتب النسخة الاحتياطية في المجلد الذي اخترته فقط، ولا تحتاج هذه الخطوة إلى اتصال بالشبكة.';

  @override
  String get settingsBannerIosNotConfigured =>
      'النسخ الاحتياطي التلقائي في iOS غير مفعّل. يجب أولًا اختيار مجلد خارج البيئة المعزولة للتطبيق أو تفعيل النسخ الاحتياطي السحابي.';

  @override
  String get settingsBannerAndroidDefault =>
      'إذا لم تحدّد مجلدًا، يكتب النسخ الاحتياطي التلقائي في «PasswordVault Backups» داخل مجلد «التنزيلات» في النظام، ويبقى بعد إلغاء تثبيت التطبيق. لكنه يضيع إذا فُقد الهاتف أو أُعيد ضبطه على إعدادات المصنع، لذا انسخ ملفات النسخ الاحتياطي إلى حاسوب أو تخزين سحابي من حين لآخر.';

  @override
  String get settingsBannerIosCloudOnly =>
      'في iOS، يتطلب النسخ الاحتياطي التلقائي المحلي اختيار مجلد خارجي عبر تطبيق «الملفات». النسخ الاحتياطي السحابي وحده مفعّل حاليًا؛ ننصحك باختيار مجلد خارجي أيضًا كطبقة حماية ثانية.';

  @override
  String get settingsBannerDefault =>
      'إذا لم تحدّد مجلدًا، يُكتب النسخ الاحتياطي في الموقع الافتراضي. يُنصح أيضًا بتفعيل النسخ الاحتياطي السحابي أو اختيار مجلد خارج التطبيق.';

  @override
  String get settingsBannerSandboxWarning =>
      '⚠ مجلد النسخ الاحتياطي الحالي داخل البيئة المعزولة للتطبيق. إلغاء تثبيت التطبيق أو إعادة تثبيته سيحذف كل النسخ الاحتياطية. يُرجى الانتقال إلى مجلد خارج البيئة المعزولة أو تفعيل النسخ الاحتياطي السحابي.';

  @override
  String get settingsBackupDirDetailNotConfigured => 'غير مُعَدّ';

  @override
  String get settingsBackupDirDetailNoLocalFolder => 'لم يُختر مجلد محلي';

  @override
  String get settingsBackupDirDetailDefault => 'افتراضي';

  @override
  String get settingsBackupDirDetailLoading => 'جارٍ التحميل…';

  @override
  String get settingsICloudUploaded => 'أحدث نسخة احتياطية موجودة في iCloud';

  @override
  String get settingsICloudUploading => 'محفوظة على هذا الجهاز، بانتظار الرفع';

  @override
  String get settingsICloudQuotaExceeded =>
      'مساحة iCloud ممتلئة. لم تُرفع أحدث نسخة احتياطية';

  @override
  String get settingsICloudUploadFailed => 'تعذّر رفع أحدث نسخة احتياطية';

  @override
  String get settingsICloudBackupMissing =>
      'أحدث نسخة احتياطية مفقودة. اضغط على «نسخ احتياطي الآن»';

  @override
  String get settingsICloudBackup => 'النسخ الاحتياطي إلى iCloud Drive';

  @override
  String get settingsICloudUnavailableHint =>
      'غير متاح. شغّل iCloud Drive في إعدادات iOS، ثم عُد إلى هنا';

  @override
  String get settingsICloudUnavailable =>
      'iCloud غير متاح. تأكّد من تسجيل الدخول إلى iCloud وتشغيل iCloud Drive. إذا استمر الفشل، فهذا الإصدار لا يملك صلاحية الوصول إلى iCloud؛ استخدم مجلد نسخ احتياطي بدلًا من ذلك.';

  @override
  String get settingsICloudEnabled =>
      'تم تفعيل النسخ الاحتياطي إلى iCloud Drive';

  @override
  String get settingsICloudDisabledIosWarning =>
      'تم إيقاف النسخ الاحتياطي إلى iCloud Drive. النسخ الاحتياطي التلقائي في iOS متوقف مؤقتًا الآن';

  @override
  String get settingsICloudDisabled =>
      'تم إيقاف النسخ الاحتياطي إلى iCloud Drive';

  @override
  String get settingsGDriveSignInCanceled => 'لم يكتمل تسجيل الدخول إلى Google';

  @override
  String get settingsGDrivePermissionNeeded =>
      'لم يُمنح الوصول إلى Google Drive. حاول مرة أخرى وحدّد خانة Google Drive في صفحة Google';

  @override
  String get settingsGDrivePermissionMissing =>
      'لا يوجد وصول إلى Google Drive. اضغط للسماح مرة أخرى';

  @override
  String get settingsGDriveQuotaExceeded =>
      'مساحة Google Drive ممتلئة. لم تُرفع أحدث نسخة احتياطية';

  @override
  String get settingsGDriveOffline =>
      'تعذّر الوصول إلى Google. تحقّق من اتصالك بالشبكة';

  @override
  String get settingsGDriveUploadFailed =>
      'فشل آخر طلب إلى Google Drive. اضغط على «نسخ احتياطي الآن» لإعادة المحاولة';

  @override
  String get settingsGDriveDisabledIosWarning =>
      'تم إيقاف النسخ الاحتياطي إلى Google Drive. النسخ الاحتياطي التلقائي في iOS متوقف مؤقتًا الآن';

  @override
  String get settingsGDriveBackup => 'النسخ الاحتياطي إلى Google Drive';

  @override
  String get settingsGDriveConnected => 'متصل';

  @override
  String get settingsGDriveSignInRequired => 'يلزم تسجيل الدخول إلى Google';

  @override
  String get settingsGDriveSignInFailed =>
      'فشل تسجيل الدخول إلى Google. يُرجى المحاولة مرة أخرى';

  @override
  String get settingsGDriveEnabled =>
      'تم تفعيل النسخ الاحتياطي إلى Google Drive';

  @override
  String get settingsGDriveDisabled =>
      'تم إيقاف النسخ الاحتياطي إلى Google Drive';

  @override
  String get settingsExportEncryptedBackup => 'تصدير نسخة احتياطية مشفّرة';

  @override
  String get settingsImportBackup => 'استيراد من ملف ‎.pvbak';

  @override
  String get settingsExportBackupHint => 'محمية بكلمة المرور الرئيسية الحالية';

  @override
  String get settingsImportBackupHint =>
      'أدخل كلمة المرور الرئيسية التي كانت مستخدمة وقت إنشائها';

  @override
  String get settingsImportBitwarden => 'استيراد من Bitwarden CSV';

  @override
  String get settingsExportCsv => 'تصدير بصيغة CSV';

  @override
  String get settingsExportCsvTitle => 'تصدير CSV بنص عادي';

  @override
  String get settingsExportCsvContent =>
      'سيحتوي ملف CSV على كل كلمات المرور بنص عادي (بما في ذلك اسم المستخدم وكلمة المرور ومفتاح TOTP).\n\nلا تفعل ذلك إلا في بيئة آمنة. احذف الملف فور التصدير ولا ترسله عبر قنوات غير آمنة.';

  @override
  String get settingsExportCsvConfirm => 'تصدير';

  @override
  String get settingsExportSubject => 'تصدير Keystow بصيغة CSV';

  @override
  String get settingsExportJson => 'تصدير بصيغة JSON';

  @override
  String get settingsExportJsonSubtitle =>
      'يشمل البطاقات والهويات؛ ويمكن استيراده مجددًا';

  @override
  String get settingsExportJsonContent =>
      'سيحتوي ملف JSON على كل عنصر بنص عادي: أسماء المستخدمين، وكلمات المرور، ومفاتيح TOTP، وأرقام البطاقات ورموز الأمان، والهويات، والملاحظات.\n\nلا تفعل ذلك إلا في بيئة آمنة. احذف الملف فور التصدير ولا ترسله عبر قنوات غير آمنة.';

  @override
  String get settingsExportJsonNotIncluded =>
      'لا يشمل التصدير العناصر الموجودة في سلة المهملات ولا الأيقونات المخصصة. لنقل كل شيء إلى جهاز جديد، استخدم نسخة احتياطية مشفّرة.';

  @override
  String get settingsExportJsonSubject => 'تصدير Keystow بصيغة JSON';

  @override
  String settingsExportFailed(String error) {
    return 'تعذّر التصدير: $error';
  }

  @override
  String get settingsImportModeTitle => 'اختيار طريقة الاستيراد';

  @override
  String get settingsImportModeContent =>
      'استعادة مع الاستبدال: تستبدل عناصر النسخة الاحتياطية البيانات الموجودة؛ وتبقى العناصر الموجودة في الخزنة الحالية فقط.\n\nدمج بالإضافة: تُستورد فقط العناصر غير الموجودة في الخزنة؛ ويتم تخطي العناصر الموجودة.';

  @override
  String get settingsImportModeAppend => 'دمج بالإضافة';

  @override
  String get settingsImportModeOverwrite => 'استعادة مع الاستبدال';

  @override
  String get settingsImportPasswordTitle =>
      'أدخل كلمة المرور الرئيسية للنسخة الاحتياطية';

  @override
  String get settingsImportPasswordLabel => 'كلمة المرور الرئيسية';

  @override
  String get settingsImportOk => 'حسنًا';

  @override
  String get settingsImportReadFileFailed => 'تعذّرت قراءة الملف';

  @override
  String get settingsImportUnlockFirst => 'يُرجى فتح قفل الخزنة أولًا';

  @override
  String get settingsImportProgress => 'جارٍ الاستيراد…';

  @override
  String settingsImportProgressCount(int current, int total) {
    return '$current / $total عنصر';
  }

  @override
  String get settingsImportAnalyzing => 'جارٍ تحليل الملف…';

  @override
  String settingsImportBitwardenFailed(String error) {
    return 'تعذّر الاستيراد: $error';
  }

  @override
  String settingsImportSuccess(
      int added, String replaced, String skipped, String errors) {
    return 'تمت استعادة النسخة الاحتياطية: إضافة $added$replaced$skipped$errors';
  }

  @override
  String settingsImportSuccessReplaced(int n) {
    return '، استبدال $n';
  }

  @override
  String settingsImportSuccessSkipped(int n) {
    return '، تخطي $n';
  }

  @override
  String settingsImportSuccessErrors(int n) {
    return '، فشل $n';
  }

  @override
  String settingsImportBitwardenSuccess(
      int imported, String skipped, String errors) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: 'تم استيراد $imported عنصر$skipped$errors',
      many: 'تم استيراد $imported عنصرًا$skipped$errors',
      few: 'تم استيراد $imported عناصر$skipped$errors',
      two: 'تم استيراد عنصرين$skipped$errors',
      one: 'تم استيراد عنصر واحد$skipped$errors',
      zero: 'لم يُستورد أي عنصر$skipped$errors',
    );
    return '$_temp0';
  }

  @override
  String settingsImportLostPasskeys(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'لم تُستورد مفاتيح المرور لـ $n عنصر. احتفظ بخزنتك القديمة، وإلا فقد لا تتمكن من تسجيل الدخول إلى هذه الحسابات.',
      many:
          'لم تُستورد مفاتيح المرور لـ $n عنصرًا. احتفظ بخزنتك القديمة، وإلا فقد لا تتمكن من تسجيل الدخول إلى هذه الحسابات.',
      few:
          'لم تُستورد مفاتيح المرور لـ $n عناصر. احتفظ بخزنتك القديمة، وإلا فقد لا تتمكن من تسجيل الدخول إلى هذه الحسابات.',
      two:
          'لم تُستورد مفاتيح المرور لعنصرين. احتفظ بخزنتك القديمة، وإلا فقد لا تتمكن من تسجيل الدخول إلى هذين الحسابين.',
      one:
          'لم يُستورد مفتاح المرور لعنصر واحد. احتفظ بخزنتك القديمة، وإلا فقد لا تتمكن من تسجيل الدخول إلى ذلك الحساب.',
      zero: 'لم يُفقد أي مفتاح مرور',
    );
    return '$_temp0';
  }

  @override
  String settingsImportLostAttachments(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'يحتوي $n عنصر على مرفقات لم تُستورد ملفاتها. احتفظ بالملفات الأصلية.',
      many:
          'يحتوي $n عنصرًا على مرفقات لم تُستورد ملفاتها. احتفظ بالملفات الأصلية.',
      few:
          'تحتوي $n عناصر على مرفقات لم تُستورد ملفاتها. احتفظ بالملفات الأصلية.',
      two:
          'يحتوي عنصران على مرفقات لم تُستورد ملفاتها. احتفظ بالملفات الأصلية.',
      one:
          'يحتوي عنصر واحد على مرفقات لم تُستورد ملفاتها. احتفظ بالملفات الأصلية.',
      zero: 'لا توجد مرفقات',
    );
    return '$_temp0';
  }

  @override
  String get settingsVersionTitle => 'الإصدار';

  @override
  String vaultDetailTimeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count دقيقة',
      many: 'منذ $count دقيقة',
      few: 'منذ $count دقائق',
      two: 'منذ دقيقتين',
      one: 'منذ دقيقة',
      zero: 'الآن',
    );
    return '$_temp0';
  }

  @override
  String vaultDetailTimeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count ساعة',
      many: 'منذ $count ساعة',
      few: 'منذ $count ساعات',
      two: 'منذ ساعتين',
      one: 'منذ ساعة',
      zero: 'منذ أقل من ساعة',
    );
    return '$_temp0';
  }

  @override
  String routerLoadFailed(String error) {
    return 'تعذّر التحميل: $error';
  }

  @override
  String get routerItemNotFound => 'العنصر غير موجود أو تم حذفه';

  @override
  String routerPageNotFound(String error) {
    return 'الصفحة غير موجودة: $error';
  }

  @override
  String get brandCatPopular => 'الأكثر شيوعًا';

  @override
  String get brandCatCnSocial => 'التواصل والمراسلة (الصين)';

  @override
  String get brandCatCnShopping => 'التسوق ونمط الحياة (الصين)';

  @override
  String get brandCatCnFinance => 'المال (الصين)';

  @override
  String get brandCatGlobalTech => 'التقنية العالمية';

  @override
  String get brandCatGlobalSocial => 'المراسلة العالمية';

  @override
  String get brandCatGlobalFinance => 'المال العالمي';

  @override
  String get brandCatGlobalShopping => 'التسوق العالمي';

  @override
  String get brandCatGlobalMedia => 'البث والأخبار';

  @override
  String get brandCatTravel => 'السفر';

  @override
  String get brandCatFood => 'الطعام والتوصيل';

  @override
  String get brandCatCloud => 'السحابة';

  @override
  String get brandCatEmail => 'البريد الإلكتروني';

  @override
  String get brandCatGaming => 'الألعاب';

  @override
  String get brandCatSecurity => 'الأمان والأدوات';

  @override
  String get vaultErrorSetupFailed =>
      'تعذّرت تهيئة الخزنة، يُرجى المحاولة مرة أخرى';

  @override
  String get vaultErrorUnlockUnknown =>
      'حدث خطأ في الخزنة، يُرجى المحاولة لاحقًا';

  @override
  String get vaultErrorBiometricFailed =>
      'فشل فتح القفل بالقياسات الحيوية، يُرجى استخدام كلمة المرور الرئيسية';

  @override
  String get vaultEditDraftRestored =>
      'تمت استعادة التعديلات التي لم تحفظها قبل قفل الخزنة';

  @override
  String get vaultErrorBiometricNeedsPassword =>
      'يتطلب هذا التحديث فتح القفل مرة واحدة بكلمة المرور الرئيسية. بعد ذلك سيعمل فتح القفل بالقياسات الحيوية من جديد.';

  @override
  String get vaultErrorOldPasswordWrong => 'كلمة المرور الحالية غير صحيحة';

  @override
  String get vaultErrorSaveNewMasterFailed =>
      'تعذّر حفظ كلمة المرور الرئيسية الجديدة';

  @override
  String get vaultErrorChangeMasterRollbackFailed =>
      'فشل تغيير كلمة المرور الرئيسية ولم يكتمل التراجع عن التغييرات، يُرجى التحقق من البيانات فورًا';

  @override
  String get vaultErrorChangeMasterRolledBack =>
      'فشل تغيير كلمة المرور الرئيسية، وتم التراجع عن التغييرات في البيانات';

  @override
  String get vaultErrorBackupCorrupted =>
      'ملف النسخة الاحتياطية تالف أو ليس نسخة احتياطية مدعومة';

  @override
  String get authLockBiometricReason => 'تحقّق من هويتك لفتح قفل الخزنة';

  @override
  String get settingsExportShareSubject => 'نسخة Keystow الاحتياطية';

  @override
  String get vaultDetailOpenUrlFailed => 'تعذّر فتح هذا الرابط';

  @override
  String get vaultEditLabelUrl => 'URL';

  @override
  String get vaultEditLabelTotp => 'TOTP';

  @override
  String get vaultEditLabelCvv => 'CVV';

  @override
  String get vaultTotpUnsupportedCode =>
      'رمز QR هذا غير مدعوم. امسح رمز TOTP للمصادقة الثنائية.';

  @override
  String get catNameRequired => 'أدخل اسم الفئة';

  @override
  String get catNameDuplicate => 'توجد فئة بهذا الاسم بالفعل';

  @override
  String catDeleteFailed(String error) {
    return 'تعذّر الحذف: $error';
  }

  @override
  String settingsBannerLastBackupFailed(String targets) {
    return '⚠ فشل آخر نسخ احتياطي ($targets)، لذا قد لا تكون التغييرات الأخيرة منسوخة احتياطيًا. تحقّق من أذونات مجلد النسخ الاحتياطي أو الاتصال بالسحابة، ثم اضغط على «نسخ احتياطي الآن» لإعادة المحاولة.';
  }

  @override
  String get settingsExportCsvNotIncluded =>
      'لا يشمل التصدير البطاقات والهويات والعناصر الموجودة في سلة المهملات، لأن صيغة Bitwarden CSV لا تدعمها.';

  @override
  String get settingsBackupDirInsideApp =>
      'لا يمكنك استخدام مجلد التطبيق نفسه: تُحذف النسخ الاحتياطية الموجودة فيه عند إلغاء تثبيت التطبيق. اختر iCloud Drive أو مجلدًا آخر ضمن «على الـ iPhone».';

  @override
  String settingsImportInterrupted(int imported, int total) {
    return 'أوقف القفل التلقائي الاستيراد: تم استيراد $imported من أصل $total صف. استورد الملف نفسه مرة أخرى للإكمال؛ وسيتم تخطي العناصر التي استُوردت بالفعل.';
  }

  @override
  String get settingsImportBackupInterrupted =>
      'أوقف القفل التلقائي الاستعادة ولم تكتمل. يُرجى الاستيراد مرة أخرى.';

  @override
  String get vaultEditAddCustomField => 'إضافة حقل مخصص';

  @override
  String get vaultEditCustomFieldNameHint => 'اسم الحقل';

  @override
  String get vaultEditCustomFieldValueHint => 'القيمة';

  @override
  String get vaultEditCustomFieldHide => 'إخفاء في صفحة التفاصيل';

  @override
  String get vaultEditExpMonthInvalid => 'يجب أن يكون شهر الانتهاء بين 1 و12';

  @override
  String get vaultEditExpYearInvalid =>
      'يجب أن تتكون سنة الانتهاء من رقمين أو 4 أرقام';

  @override
  String get vaultEditKeyboardNext => 'التالي';

  @override
  String get vaultEditKeyboardDone => 'تم';

  @override
  String get settingsRebindBiometricsDone =>
      'تم إعداد فتح القفل بالقياسات الحيوية من جديد';

  @override
  String get bioPromptTitle => 'تحقّق من هويتك';

  @override
  String get bioPromptHint => 'تحقّق باستخدام القياسات الحيوية';

  @override
  String get bioNotRecognized => 'لم يتم التعرّف. حاول مرة أخرى.';

  @override
  String get bioSuccess => 'تم التحقق';

  @override
  String get bioRequiredTitle => 'القياسات الحيوية مطلوبة';

  @override
  String get bioScreenLockRequiredTitle => 'قفل الشاشة مطلوب';

  @override
  String get bioScreenLockSetupDescription =>
      'اضبط قفل الشاشة في إعدادات النظام أولًا.';

  @override
  String get bioGoToSettings => 'الانتقال إلى الإعدادات';

  @override
  String get bioGoToSettingsDescription =>
      'لا توجد قياسات حيوية مسجّلة على هذا الجهاز. أضفها في إعدادات النظام.';

  @override
  String get bioLockedOut =>
      'تم قفل القياسات الحيوية بعد محاولات فاشلة كثيرة. اقفل الجهاز ثم افتحه برمز الدخول لاستخدامها مرة أخرى.';

  @override
  String get commonErrorGeneric => 'حدث خطأ ما. يُرجى المحاولة مرة أخرى.';

  @override
  String get vaultErrorBackupWrongPassword =>
      'كلمة مرور النسخة الاحتياطية غير صحيحة';

  @override
  String get vaultErrorBackupNewerVersion =>
      'أُنشئت هذه النسخة الاحتياطية بإصدار أحدث من التطبيق. حدّث التطبيق أولًا.';

  @override
  String get lockForgotPasswordLink => 'هل نسيت كلمة المرور الرئيسية؟';

  @override
  String get lockForgotTitle => 'نسيت كلمة المرور الرئيسية';

  @override
  String get lockForgotNoRecoveryTitle =>
      'لا يمكن استرجاع كلمة المرور الرئيسية';

  @override
  String get lockForgotNoRecoveryBody =>
      'أنت وحدك تعرف كلمة المرور الرئيسية. لا يخزّنها التطبيق ولا يرفعها، ولا يستطيع المطوّر رؤيتها أو إعادة تعيينها. وبدونها لا يمكن فتح الخزنة على هذا الجهاز.';

  @override
  String lockForgotBiometricBody(String item) {
    return 'إذا كان وجهك أو بصمتك لا يزال يفتح قفل Keystow، فافتح القفل أولًا ثم اختر «$item» في الإعدادات. يمكنك استيراد هذا الملف إلى خزنة جديدة. لا تستخدم نسخة احتياطية مشفّرة، فهي تحتاج إلى كلمة المرور الرئيسية التي نسيتها.';
  }

  @override
  String get lockForgotRestoreTitle =>
      'يمكنك مسح البيانات والاستعادة من نسخة احتياطية';

  @override
  String get lockForgotRestoreBody =>
      'إذا كنت قد أنشأت نسخة احتياطية، فامسح البيانات على هذا الجهاز (ألغِ تثبيت التطبيق وأعد تثبيته؛ وفي Android يمكنك أيضًا مسح بيانات التطبيق من إعدادات النظام)، ثم أنشئ خزنة جديدة واستعد النسخة الاحتياطية. أي شيء على هذا الجهاز لم يُنسخ احتياطيًا سيضيع.';

  @override
  String get lockForgotRestoreIosBody =>
      'إذا كانت النسخة الاحتياطية في مجلد Keystow داخل تطبيق «الملفات»، فانقلها أولًا إلى مكان آخر. إلغاء تثبيت التطبيق يحذف هذا المجلد أيضًا.';

  @override
  String get lockForgotDesktopTitle =>
      'يمكنك إنشاء خزنة جديدة والاستعادة من نسخة احتياطية';

  @override
  String get lockForgotDesktopBody =>
      'على هذا الكمبيوتر، لا يؤدي إلغاء تثبيت التطبيق إلى مسح بياناتك. إذا كنت قد أنشأت نسخة احتياطية، فأنهِ Keystow تمامًا، ثم غيّر اسم المجلد أدناه واحتفظ به. لا تحذفه. افتح Keystow من جديد وأنشئ خزنة جديدة ثم استعد النسخة الاحتياطية. يبقى كل ما لم يُنسخ احتياطيًا في المجلد الذي غيّرت اسمه، فقد تتذكر كلمة المرور الرئيسية لاحقًا.';

  @override
  String get lockForgotDesktopFolder => 'مجلد البيانات';

  @override
  String get lockForgotBackupTitle =>
      'استعادة النسخة الاحتياطية تتطلب كلمة المرور الرئيسية التي أُنشئت بها';

  @override
  String get lockForgotBackupBody =>
      'تُشفَّر النسخة الاحتياطية بكلمة المرور الرئيسية التي كانت مستخدمة عند إنشائها، وتحتاج إلى تلك الكلمة لاستعادتها. إذا أُنشئت النسخة الاحتياطية بكلمة المرور التي نسيتها، فلا يمكن استعادتها أيضًا.';

  @override
  String get lockForgotBack => 'العودة إلى فتح القفل';

  @override
  String get lockShowPassword => 'إظهار كلمة المرور';

  @override
  String get lockHidePassword => 'إخفاء كلمة المرور';

  @override
  String get setupNoRecoveryTitle => 'تذكّر كلمة المرور الرئيسية';

  @override
  String get setupNoRecoveryBody =>
      'لا يمكن استرجاع كلمة المرور الرئيسية ولا إعادة تعيينها. إذا نسيتها، فلن يمكن فتح خزنتك ولا النسخ الاحتياطية المشفّرة بها. اكتبها واحفظها في مكان آمن.';

  @override
  String get setupWeakTitle => 'كلمة المرور الرئيسية هذه ضعيفة';

  @override
  String get setupWeakBody =>
      'كلمة المرور الرئيسية هذه سهلة التخمين: أي شخص يحصل على جهازك أو على ملف نسخة احتياطية يمكنه تجربة كلمات المرور دون اتصال بالإنترنت عددًا غير محدود من المرات. استخدم 12 حرفًا أو أكثر تمزج بين الأحرف الكبيرة والصغيرة والأرقام والرموز، أو بضع كلمات عشوائية.';

  @override
  String get setupWeakUseAnyway => 'استخدام رغم ذلك';

  @override
  String get setupWeakChange => 'تغييرها';

  @override
  String get setupHaveBackup => 'لديك نسخة احتياطية؟ استعدها';

  @override
  String get appErrorTitle => 'حدث خطأ هنا';

  @override
  String get appErrorBody =>
      'تعذّر عرض هذا الجزء من الشاشة. ارجع وحاول مرة أخرى؛ وإذا تكرر ذلك، فأعد تشغيل التطبيق.';

  @override
  String get settingsLastBackupLocal => 'آخر نسخة احتياطية محلية';

  @override
  String get settingsLastBackupICloud => 'آخر نسخة احتياطية على iCloud';

  @override
  String get settingsLastBackupGDrive => 'آخر نسخة احتياطية على Google Drive';

  @override
  String get settingsLastBackupNever => 'أبدًا';

  @override
  String get settingsBackupLocalFailed =>
      'فشل النسخ الاحتياطي المحلي. تحقّق من أذونات مجلد النسخ الاحتياطي.';

  @override
  String get settingsBackupICloudFailed =>
      'فشل النسخ الاحتياطي إلى iCloud. تحقّق من تسجيل الدخول إلى iCloud ومن مساحة التخزين.';

  @override
  String get settingsBackupGDriveFailed =>
      'فشل النسخ الاحتياطي إلى Google Drive. راجع صف Google Drive في الإعدادات لمعرفة السبب.';

  @override
  String get settingsBackupTargetLocal => 'محلي';

  @override
  String get settingsBackupTargetSeparator => '، ';

  @override
  String get settingsBackupUpToDate =>
      'لم يتغيّر شيء منذ آخر نسخة احتياطية. إنها محدّثة.';

  @override
  String get settingsBackupInProgress => 'جارٍ النسخ الاحتياطي…';

  @override
  String get settingsGDriveSessionExpired =>
      'تم تسجيل الخروج. اضغط لتسجيل الدخول مجددًا';

  @override
  String get settingsGDriveChecking => 'جارٍ التحقق…';

  @override
  String settingsBackupAfterSetup(String setting, String result) {
    return '$setting. $result';
  }

  @override
  String restoreBackupInfo(String time, int count) {
    return 'نسخة احتياطية من $time\nعدد العناصر: $count';
  }

  @override
  String restoreBackupInfoTrash(int n) {
    return ' ($n في سلة المهملات)';
  }

  @override
  String get restoreBackupTimeUnknown => 'وقت غير معروف';

  @override
  String get restoreWrongPasswordRetry =>
      'كلمة المرور غير صحيحة. أدخل كلمة المرور الرئيسية التي كانت مستخدمة عند إنشاء هذه النسخة الاحتياطية.';

  @override
  String restoreFailedTitlesTitle(int n) {
    return 'تعذّرت استعادة $n من العناصر';
  }

  @override
  String restoreFailedTitlesMore(int n) {
    return '…و$n غيرها';
  }

  @override
  String get restoreTitle => 'الاستعادة من نسخة احتياطية';

  @override
  String get restoreIntro =>
      'اختر نسخة احتياطية لاستعادتها. ستحتاج إلى كلمة المرور الرئيسية التي كانت مستخدمة عند إنشاء النسخة الاحتياطية.';

  @override
  String get restoreNoVaultTitle => 'أنشئ خزنة أولًا';

  @override
  String get restoreNoVaultAction => 'تعيين كلمة المرور الرئيسية';

  @override
  String get restoreSectionLocal => 'مجلد النسخ الاحتياطي';

  @override
  String get restoreSectionICloud => 'iCloud Drive';

  @override
  String get restoreEmpty => 'لم يُعثر على نسخ احتياطية';

  @override
  String get restoreEmptyReinstallHint =>
      'إذا أعدت تثبيت التطبيق، فنسخك الاحتياطية السابقة ما زالت على هذا الهاتف، لكن Android لا يسمح للتطبيق بعرضها. اضغط على «اختيار ملف نسخة احتياطية آخر…» أدناه واختر أحدث ملف في «التنزيلات › PasswordVault Backups».';

  @override
  String get restoreLoadFailed => 'تعذّر تحميل النسخ الاحتياطية';

  @override
  String get restoreSignInRequired =>
      'سجّل الدخول إلى Google Drive مرة أخرى لرؤية النسخ الاحتياطية';

  @override
  String get restoreGoogleSignIn =>
      'سجّل الدخول إلى Google لرؤية النسخ الاحتياطية في Google Drive';

  @override
  String get restoreTapToSignIn => 'اضغط لتسجيل الدخول';

  @override
  String get restoreTapToRetry => 'اضغط لإعادة المحاولة';

  @override
  String get restoreICloudEmptyHint =>
      'على هاتف جديد أو أُعيد ضبطه، قد يستغرق ظهورها في iCloud بعض الوقت. اضغط للتحقق مرة أخرى';

  @override
  String get restoreICloudSignIn => 'سجّل الدخول إلى iCloud أولًا';

  @override
  String get restoreICloudSignInHint =>
      'سجّل الدخول إلى iCloud وشغّل iCloud Drive في إعدادات iOS، ثم عُد إلى هنا';

  @override
  String get restoreSwitchAccountTitle =>
      'هل تريد النسخ الاحتياطي إلى هذا الحساب من الآن فصاعدًا؟';

  @override
  String restoreSwitchAccountContent(String email) {
    return '$email ليس الحساب الذي تستخدمه نسخك الاحتياطية التلقائية. إذا اخترت «للاستعادة فقط»، فسيُسجَّل الخروج منه عند مغادرة هذه الصفحة. تبقى النسخ الاحتياطية التلقائية في الحساب السابق ولن تستأنف إلا بعد أن تسجّل الدخول إليه من جديد في الإعدادات.';
  }

  @override
  String get restoreSwitchAccountKeep => 'للاستعادة فقط';

  @override
  String get restoreSwitchAccountUse => 'النسخ إلى هذا الحساب';

  @override
  String get restoreThisVault => 'هذه الخزنة';

  @override
  String get restoreOtherVault => 'خزنة أخرى';

  @override
  String get restorePickFile => 'اختيار ملف نسخة احتياطية آخر…';

  @override
  String get restoreReadFailed => 'تعذّرت قراءة هذه النسخة الاحتياطية';

  @override
  String get settingsRestoreFromBackup => 'الاستعادة من نسخة احتياطية';

  @override
  String get settingsTimeoutImmediate => 'فورًا';

  @override
  String get settingsBiometricUnlock => 'فتح القفل بالقياسات الحيوية';

  @override
  String get settingsBiometricEnabled => 'تم تشغيل فتح القفل بالقياسات الحيوية';

  @override
  String get settingsBiometricDisabled =>
      'تم إيقاف فتح القفل بالقياسات الحيوية';

  @override
  String get settingsBiometricWeakFace =>
      'مستوى أمان التعرّف على الوجه في هذا الهاتف منخفض، لذا لا يمكن استخدامه لفتح القفل أو الملء التلقائي. أضف بصمة إصبع في إعدادات النظام.';

  @override
  String get settingsAllowScreenshots => 'السماح بلقطات الشاشة';

  @override
  String get settingsAllowScreenshotsDetail =>
      'عند الإيقاف، لا يمكن التقاط التطبيق في لقطات الشاشة أو تسجيلات الشاشة';

  @override
  String get settingsAutofill => 'الملء التلقائي';

  @override
  String get settingsAutofillOn => 'مفعّل';

  @override
  String get settingsAutofillOff => 'غير مفعّل';

  @override
  String get settingsAutofillCopyCode => 'نسخ رمز التحقق';

  @override
  String get settingsAutofillCopyCodeDetail =>
      'ينسخ الرمز الحالي لتسجيل الدخول عندما يملأ الملء التلقائي كلمة مروره';

  @override
  String get settingsAutofillDialogTitle => 'الملء التلقائي لكلمات المرور';

  @override
  String get settingsAutofillStatusOn =>
      'هذا التطبيق هو خدمة الملء التلقائي لديك.';

  @override
  String get settingsAutofillStatusOff =>
      'هذا التطبيق ليس خدمة الملء التلقائي لديك بعد. اختره في إعدادات النظام.';

  @override
  String get settingsAutofillRequirements =>
      'قبل أن يعمل:\n1. شغّل فتح القفل بالقياسات الحيوية هنا في الإعدادات — ستؤكّد به قبل ملء أي شيء.\n2. لتطبيق (وليس لموقع ويب)، أضف عنوانه إلى العنصر بصيغة ⁦androidapp://اسم الحزمة⁩، مثل ⁦androidapp://com.example.app⁩.\n3. في Chrome، افتح «الإعدادات › خدمات الملء التلقائي» واختر «الملء التلقائي باستخدام خدمة أخرى».\n\nعندما تحدّد الصفحة حقل رمز التحقق، يمكن لـ Keystow ملء الرمز أيضًا.';

  @override
  String get settingsAutofillStatusOnIos =>
      'Keystow مفعّل في «الملء التلقائي وكلمات السر».';

  @override
  String get settingsAutofillStatusOffIos =>
      'غير مفعّل بعد. انتقل إلى «الإعدادات › عام › الملء التلقائي وكلمات السر» وشغّل Keystow.';

  @override
  String get settingsAutofillRequirementsIos =>
      'طريقة الاستخدام: في نموذج تسجيل الدخول في Safari أو في تطبيق آخر، اضغط على الاقتراح فوق لوحة المفاتيح، أو اضغط على «كلمات السر» واختر Keystow، ثم افتح القفل بـ Face ID أو بكلمة المرور الرئيسية.\nأضف عنوان موقع الويب إلى تسجيل الدخول ليظهر كاقتراح لذلك الموقع.\nفي iOS 18 أو أحدث، يمكن لـ Keystow أيضًا ملء رموز التحقق لتسجيلات الدخول التي تحتوي على رمز.';

  @override
  String get settingsAutofillOpenSettings => 'فتح إعدادات النظام';

  @override
  String get settingsExportBackupNote =>
      'هذه النسخة الاحتياطية محمية بكلمة المرور الرئيسية الحالية. ستحتاج إلى هذه الكلمة لاستعادتها — حتى لو غيّرت كلمة المرور الرئيسية لاحقًا.';

  @override
  String get settingsExportBackupContinue => 'تصدير';

  @override
  String get settingsBackupInAppFolderTitle =>
      'نسختك الاحتياطية في مجلد Keystow';

  @override
  String get settingsBackupInAppFolderContent =>
      'إلغاء تثبيت التطبيق يحذف هذا المجلد أيضًا. انقل النسخة الاحتياطية إلى مكان آخر في تطبيق «الملفات».';

  @override
  String get settingsBackupInAppFolderOk => 'حسنًا';

  @override
  String get settingsChangePwdSuccessOldBackups =>
      'تم تحديث كلمة المرور الرئيسية. النسخ الاحتياطية التي أُنشئت قبل الآن ما زالت تحتاج إلى كلمة المرور القديمة لاستعادتها.';

  @override
  String get settingsImportCsv => 'استيراد من مدير كلمات مرور آخر';

  @override
  String get settingsImportCsvSources =>
      'ملفات مُصدَّرة من Bitwarden و1Password وKeePass وLastPass وEnpass وChrome وSafari وغيرها';

  @override
  String get settingsImportCsvUnrecognized =>
      'لم يُتعرّف على هذا الملف. الصيغ المدعومة: Bitwarden (CSV أو JSON، بما في ذلك JSON المحمي بكلمة مرور)؛ 1Password (‏.1pux أو CSV)؛ KeePass / KeePassXC (‏.kdbx أو XML أو CSV)؛ Enpass (JSON)؛ Dashlane (ملف zip المُصدَّر أو ملفات CSV داخله)؛ وملفات CSV المُصدَّرة من LastPass وProton Pass وNordPass وRoboForm وChrome وEdge وFirefox وSafari.';

  @override
  String get settingsImportEncryptedFile =>
      'ملف التصدير هذا من Bitwarden مشفّر بمفتاح حسابك ولا يمكن فتحه إلا بحساب Bitwarden ذاك. صدّر مرة أخرى من Bitwarden بصيغة ‎.json، أو بصيغة ‎.json مشفّرة بكلمة مرور للملف.';

  @override
  String get settingsImportFilePasswordBitwarden =>
      'أدخل كلمة مرور ملف التصدير';

  @override
  String get settingsImportFilePasswordKeePass =>
      'أدخل كلمة المرور الرئيسية لـ KeePass';

  @override
  String get settingsImportFilePasswordLabel => 'كلمة مرور الملف';

  @override
  String get settingsImportFileWrongPassword =>
      'كلمة المرور غير صحيحة. يُرجى المحاولة مرة أخرى.';

  @override
  String get settingsImportKeePassWrongPassword =>
      'كلمة المرور الرئيسية أو ملف المفتاح غير صحيح. يُرجى المحاولة مرة أخرى.';

  @override
  String get settingsImportKeyFile => 'ملف المفتاح';

  @override
  String get settingsImportKeyFileNone => 'بلا (اختياري)';

  @override
  String get settingsImportKeyFileChoose => 'اختيار';

  @override
  String get settingsImportKeyFileRemove => 'عدم استخدام ملف مفتاح';

  @override
  String settingsImportUnsupportedFile(String detail) {
    return 'يستخدم هذا الملف إصدارًا أو طريقة تشفير غير مدعومة بعد ($detail). صدّره بصيغة XML أو CSV من التطبيق الأصلي واستورد ذلك الملف بدلًا منه.';
  }

  @override
  String get settingsBackupDirNotWritable =>
      'تتعذّر الكتابة في هذا المجلد. اختر مجلدًا آخر.';

  @override
  String get settingsIosStopLocalBackup =>
      'إيقاف النسخ الاحتياطي إلى هذا المجلد';

  @override
  String get settingsIosStopLocalBackupTitle => 'إيقاف النسخ الاحتياطي المحلي؟';

  @override
  String get settingsIosStopLocalBackupContent =>
      'لن تُكتب النسخ الاحتياطية التلقائية في هذا المجلد بعد الآن. وستبقى ملفات النسخ الاحتياطي الموجودة فيه.';

  @override
  String get settingsIosStopLocalBackupNoCloud =>
      'النسخ الاحتياطي السحابي متوقف، لذا ستتوقف النسخ الاحتياطية التلقائية إلى أن تعيد إعدادها.';

  @override
  String get settingsIosStopLocalBackupConfirm => 'إيقاف';

  @override
  String get settingsIosLocalBackupStopped =>
      'توقف النسخ الاحتياطي إلى هذا المجلد. يستمر النسخ الاحتياطي السحابي';

  @override
  String get settingsLicenses => 'تراخيص المصادر المفتوحة';

  @override
  String get settingsFeedback => 'الملاحظات';

  @override
  String get settingsPrivacyPolicy => 'سياسة الخصوصية';

  @override
  String get settingsComingSoon => 'قريبًا';

  @override
  String get settingsOpenLinkFailed => 'تعذّر فتح الرابط';

  @override
  String get vaultDetailSectionPasswordHistory => 'سجل كلمات المرور';

  @override
  String vaultDetailPasswordHistoryShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عرض $count كلمة مرور سابقة',
      many: 'عرض $count كلمة مرور سابقة',
      few: 'عرض $count كلمات مرور سابقة',
      two: 'عرض كلمتي مرور سابقتين',
      one: 'عرض كلمة مرور سابقة واحدة',
      zero: 'لا توجد كلمات مرور سابقة',
    );
    return '$_temp0';
  }

  @override
  String get vaultDetailPasswordHistoryHide => 'إخفاء كلمات المرور السابقة';

  @override
  String vaultDetailPasswordHistoryEntry(String date) {
    return 'استُبدلت في $date';
  }

  @override
  String get vaultListQuickCopyCopyTotpCode => 'نسخ رمز التحقق';

  @override
  String get vaultListQuickCopyLabelTotpCode => 'رمز التحقق';

  @override
  String get vaultListEmptyRestoreHint => 'لديك نسخة احتياطية؟ استعدها';

  @override
  String vaultHealthReusedGroup(int count) {
    return 'عدد العناصر التي تشترك في كلمة المرور هذه: $count';
  }

  @override
  String get vaultTotpPermissionDeniedTitle => 'الوصول إلى الكاميرا متوقف';

  @override
  String get vaultTotpPermissionDeniedBody =>
      'يحتاج المسح إلى الكاميرا. اسمح لهذا التطبيق بالوصول إلى الكاميرا في إعدادات النظام، أو أدخل المفتاح يدويًا.';

  @override
  String get vaultTotpCameraErrorTitle => 'الكاميرا غير متاحة';

  @override
  String get vaultTotpCameraErrorBody =>
      'تعذّر تشغيل الكاميرا. يمكنك إدخال المفتاح يدويًا.';

  @override
  String get vaultTotpOpenSettings => 'فتح الإعدادات';

  @override
  String get vaultTotpOpenSettingsFailed =>
      'تعذّر فتح إعدادات النظام. شغّل الوصول إلى الكاميرا لهذا التطبيق في إعدادات النظام.';

  @override
  String get vaultA11yShow => 'إظهار';

  @override
  String get vaultA11yHide => 'إخفاء';

  @override
  String get vaultA11yOpenUrl => 'فتح موقع الويب';

  @override
  String get vaultA11yFavorite => 'إضافة إلى المفضلة';

  @override
  String get vaultA11yUnfavorite => 'إزالة من المفضلة';

  @override
  String get vaultA11ySearch => 'بحث';

  @override
  String get vaultA11yLock => 'قفل الخزنة';

  @override
  String get vaultA11yBack => 'رجوع';

  @override
  String get vaultA11yGeneratePassword => 'توليد كلمة مرور';

  @override
  String get vaultA11yNewItem => 'عنصر جديد';

  @override
  String get vaultA11yScanQr => 'مسح رمز QR';

  @override
  String get vaultA11yRemove => 'إزالة';

  @override
  String get catA11yReorder => 'اسحب لإعادة الترتيب';

  @override
  String vaultListBackupFailingBanner(int count) {
    return 'فشل النسخ الاحتياطي عدة مرات متتالية (العدد: $count). اضغط للتحقق.';
  }

  @override
  String vaultListSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'البحث في $count عنصر',
      many: 'البحث في $count عنصرًا',
      few: 'البحث في $count عناصر',
      two: 'البحث في عنصرين',
      one: 'البحث في عنصر واحد',
      zero: 'بحث',
    );
    return '$_temp0';
  }

  @override
  String get vaultListFilterFavorites => 'المفضلة';

  @override
  String vaultListHealthWeak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كلمة مرور ضعيفة',
      many: '$count كلمة مرور ضعيفة',
      few: '$count كلمات مرور ضعيفة',
      two: 'كلمتا مرور ضعيفتان',
      one: 'كلمة مرور ضعيفة واحدة',
      zero: 'لا توجد كلمات مرور ضعيفة',
    );
    return '$_temp0';
  }

  @override
  String vaultListHealthReused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مجموعة من كلمات المرور المُعاد استخدامها',
      many: '$count مجموعة من كلمات المرور المُعاد استخدامها',
      few: '$count مجموعات من كلمات المرور المُعاد استخدامها',
      two: 'مجموعتان من كلمات المرور المُعاد استخدامها',
      one: 'مجموعة واحدة من كلمات المرور المُعاد استخدامها',
      zero: 'لا توجد كلمات مرور مُعاد استخدامها',
    );
    return '$_temp0';
  }

  @override
  String get vaultListRecentlyUsed => 'المستخدمة مؤخرًا';

  @override
  String vaultA11yCopyPasswordOf(String title) {
    return 'نسخ كلمة مرور $title';
  }

  @override
  String get vaultA11ySort => 'ترتيب';

  @override
  String get vaultA11yRefresh => 'تحديث';

  @override
  String get vaultDetailTotpCode => 'رمز التحقق';

  @override
  String get settingsSectionVault => 'الخزنة';

  @override
  String get settingsSectionBackupSync => 'النسخ الاحتياطي والمزامنة';

  @override
  String get settingsBackupLocalGroup => 'على هذا الجهاز';

  @override
  String get settingsBackupCloudGroup => 'السحابة';

  @override
  String get settingsDataTransfer => 'الاستيراد والتصدير';

  @override
  String get genA11yHistory => 'سجل التوليد';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get appearanceTitle => 'المظهر';

  @override
  String get themeModeSystem => 'حسب النظام';

  @override
  String get themeModeLight => 'فاتح';

  @override
  String get themeModeDark => 'داكن';

  @override
  String syncJoin(String a, String b) {
    return '$a، $b';
  }

  @override
  String get syncNameSeparator => '، ';

  @override
  String syncTimeToday(String time) {
    return 'اليوم $time';
  }

  @override
  String syncTimeYesterday(String time) {
    return 'أمس $time';
  }

  @override
  String get syncedJustNow => 'تمت المزامنة الآن';

  @override
  String get syncLinkOffline => 'ليس على هذه الشبكة';

  @override
  String get syncLinkConnecting => 'جارٍ الاتصال';

  @override
  String get syncLinkConnected => 'متصل';

  @override
  String get syncLinkPeerLocked => 'الجهاز الآخر مقفل';

  @override
  String get syncLinkPeerTooOld => 'يحتاج إلى تحديث Keystow';

  @override
  String get syncLinkSelfTooOld => 'حدّث Keystow على هذا الجهاز';

  @override
  String get syncLinkSyncing => 'تجري المزامنة';

  @override
  String syncHintPeerLocked(String name) {
    return '$name مقفل. تُستأنف المزامنة بعد فتح قفله.';
  }

  @override
  String syncHintPeerTooOld(String name) {
    return 'حدّث Keystow على $name إلى أحدث إصدار.';
  }

  @override
  String get syncHintSelfTooOld =>
      'حدّث Keystow على هذا الجهاز إلى أحدث إصدار.';

  @override
  String syncHintOffline(String name) {
    return 'تعذّر العثور على $name. يجب أن يكون الجهازان على شبكة Wi-Fi نفسها.';
  }

  @override
  String get syncUnnamedDevice => 'الجهاز الآخر';

  @override
  String get syncErrBadCodeTitle => 'هذا ليس رمز إقران';

  @override
  String get syncErrBadCodeBody =>
      'امسح رمز QR الظاهر في Keystow على الجهاز الآخر.';

  @override
  String get syncErrExpiredTitle => 'انتهت صلاحية رمز QR';

  @override
  String get syncErrExpiredBody =>
      'رمز QR صالح لمدة دقيقتين ويُستخدم مرة واحدة فقط. اعرض رمزًا جديدًا على الجهاز الآخر، ثم امسحه مرة أخرى.';

  @override
  String syncErrUnreachableTitle(String name) {
    return 'تعذّر الوصول إلى $name';
  }

  @override
  String get syncErrUnreachableBody =>
      'يجب أن يكون الجهازان على شبكة Wi-Fi نفسها. غالبًا ما تعزل شبكات الضيوف الأجهزة بعضها عن بعض، لذا جرّب شبكة أخرى.';

  @override
  String get syncErrRejectedTitle => 'أُلغي الإقران';

  @override
  String syncErrRejectedBody(String name) {
    return 'لم يؤكّد $name الإقران، أو فشل التحقق من الهوية. لم تُرسل أي بيانات.';
  }

  @override
  String get syncErrNotMergedTitle => 'لم يتم الدمج';

  @override
  String syncErrNotMergedBody(String name) {
    return 'ألغى $name العملية، أو انقطع الاتصال. لم تُحفظ البيانات المُرسلة للمعاينة، ولم تتغيّر أي من الخزنتين.';
  }

  @override
  String get syncErrPeerTooOldTitle => 'الإصدار على الجهاز الآخر قديم جدًا';

  @override
  String get syncErrSelfTooOldTitle => 'الإصدار على هذا الجهاز قديم جدًا';

  @override
  String get syncErrNoPermissionTitle => 'لا يوجد إذن «الشبكة المحلية»';

  @override
  String get syncErrNoPermissionBody =>
      'يحتاج Keystow إلى هذا الإذن للعثور على أجهزتك الأخرى على شبكة Wi-Fi نفسها. شغّله في إعدادات النظام.';

  @override
  String get syncErrFailedTitle => 'لم يكتمل الإقران';

  @override
  String get syncErrFailedBody =>
      'حدث خطأ ما. لم تتغيّر خزنتك. يُرجى المحاولة مرة أخرى.';

  @override
  String get syncSendTooLong => 'النص طويل جدًا. الحد الأقصى 100 KB';

  @override
  String get syncSendEmpty => 'لا يوجد نص في الحافظة';

  @override
  String get syncSendOffline => 'لم يُرسل. الجهاز الآخر غير متصل';

  @override
  String get syncTitle => 'الأجهزة والمزامنة';

  @override
  String get syncNow => 'المزامنة الآن';

  @override
  String get syncNowFailed => 'لم تكتمل المزامنة. حاول مرة أخرى';

  @override
  String get syncNowDone => 'تمت المزامنة';

  @override
  String get syncOtherDevices => 'الأجهزة الأخرى';

  @override
  String get syncPairedDevices => 'الأجهزة المقترنة';

  @override
  String get syncClipboard => 'الحافظة';

  @override
  String syncClipboardOnWith(String names) {
    return 'مشغّلة، مع $names';
  }

  @override
  String get syncClipboardOnNone => 'مشغّلة، لم يُحدَّد جهاز';

  @override
  String get syncClipboardOff => 'متوقفة';

  @override
  String get syncHowTitle => 'كيف تتم المزامنة';

  @override
  String get syncHowBody =>
      'صِل الجهازين بشبكة Wi-Fi نفسها، ثم افتح Keystow وافتح قفله على كل منهما، وستتم المزامنة تلقائيًا. تُشفَّر البيانات وتُرسل مباشرةً، ولا تمر عبر أي خادم.';

  @override
  String get syncScanToPair => 'مسح رمز لإقران جهاز';

  @override
  String get syncShowMyCode => 'عرض رمز هذا الهاتف';

  @override
  String syncConflictsBanner(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'تغيّر $n عنصر على الجهازين',
      many: 'تغيّر $n عنصرًا على الجهازين',
      few: 'تغيّرت $n عناصر على الجهازين',
      two: 'تغيّر عنصران على الجهازين',
      one: 'تغيّر عنصر واحد على الجهازين',
      zero: 'لا توجد عناصر تغيّرت على الجهازين',
    );
    return '$_temp0';
  }

  @override
  String get syncEmptyTitle => 'المزامنة مع الكمبيوتر';

  @override
  String get syncEmptyBody =>
      'تتم مزامنة خزنتك وحافظتك مباشرةً عبر شبكة Wi-Fi نفسها. تُشفَّر البيانات وتُنقل مباشرةً، ولا تمر عبر أي خادم.';

  @override
  String get syncEmptyStep1 => 'ثبّت Keystow على الكمبيوتر';

  @override
  String get syncEmptyStep1Body =>
      'يجب أن يكون الكمبيوتر والهاتف على شبكة Wi-Fi نفسها';

  @override
  String get syncEmptyStep2Body => 'يظهر رمز QR على الكمبيوتر';

  @override
  String get syncEmptyStep3 => 'امسحه بهذا الهاتف';

  @override
  String get syncEmptyStep3Body => 'يمكن الإقران مع هاتف آخر بالطريقة نفسها';

  @override
  String get syncUndoTitle => 'التراجع عن أول دمج';

  @override
  String get syncUndoConfirm => 'التراجع عن الدمج';

  @override
  String get syncUndoDone => 'تم التراجع. عادت خزنتك إلى ما قبل الدمج';

  @override
  String get syncPausedTitle => 'المزامنة متوقفة مؤقتًا';

  @override
  String get syncPausedBody =>
      'لقد استعدت خزنتك للتو من نسخة احتياطية. اختر ما إذا كانت أجهزتك الأخرى ستتغيّر أيضًا.';

  @override
  String get syncPausedPush => 'تحديث الأجهزة الأخرى بالمحتوى المستعاد';

  @override
  String get syncPausedPushConfirm => 'تحديث';

  @override
  String get syncPausedOnlyHere => 'استعادة هذا الجهاز فقط';

  @override
  String get syncPausedOnlyHereBody =>
      'سيُلغى اقتران جميع الأجهزة، وتبقى الأجهزة الأخرى كما هي. للمزامنة مجددًا، عليك إقرانها من جديد.';

  @override
  String get syncPausedOnlyHereConfirm => 'إلغاء الاقتران';

  @override
  String get syncProblemUnavailable =>
      'المزامنة غير متاحة الآن. أنهِ Keystow وافتحه من جديد. وإذا لم ينجح ذلك، فأعد تشغيل الجهاز.';

  @override
  String get syncOpenSettings => 'فتح الإعدادات';

  @override
  String get syncOpenSettingsFailed =>
      'تعذّر فتح إعدادات النظام. افتحها بنفسك وابحث عن Keystow';

  @override
  String get syncDeviceTitle => 'الجهاز';

  @override
  String get syncConnect => 'اتصال';

  @override
  String get syncRename => 'الاسم';

  @override
  String get syncRenameTitle => 'إعادة التسمية';

  @override
  String get syncRenameNote => 'يغيّر هذا الاسم الذي تراه على هذا الجهاز فقط.';

  @override
  String get syncVaultSwitch => 'مزامنة الخزنة';

  @override
  String get syncVaultSwitchBody => 'العناصر والفئات والأيقونات وسلة المهملات';

  @override
  String get syncClipboardSwitch => 'مزامنة الحافظة';

  @override
  String get syncClipboardSwitchBody =>
      'إرسال النصوص واستقبالها أثناء فتح Keystow';

  @override
  String get syncLastSync => 'آخر مزامنة';

  @override
  String get syncLastSyncNever => 'لم تتم المزامنة بعد';

  @override
  String syncLastSyncCounts(int received, int sent) {
    return 'التغييرات المستلمة: $received، المرسلة: $sent';
  }

  @override
  String get syncPairedAt => 'تاريخ الإقران';

  @override
  String syncPairedOn(String date) {
    return 'أُقرن في $date';
  }

  @override
  String syncNamePaired(String name, String date) {
    return '$name (أُقرن في $date)';
  }

  @override
  String get syncPairedAtBody =>
      'الاتصال مشفّر، ويتم التحقق من هوية الجهاز في كل مرة';

  @override
  String get syncRemoveNote =>
      'تتوقف المزامنة بعد الإزالة. لا تُحذف البيانات التي سبقت مزامنتها مع ذلك الجهاز.';

  @override
  String get syncRemove => 'إزالة الجهاز';

  @override
  String syncRemoveTitle(String name) {
    return 'هل تريد إزالة $name؟';
  }

  @override
  String get syncRemoveConfirm => 'إزالة';

  @override
  String get syncTroubleLink => 'ألا يمكنك الاتصال؟';

  @override
  String syncedAt(String time) {
    return 'تمت المزامنة $time';
  }

  @override
  String syncedAgo(String time) {
    return 'تمت المزامنة $time';
  }

  @override
  String get syncScanTitle => 'مسح رمز للإقران';

  @override
  String get syncScanHint =>
      'وجّه الكاميرا نحو رمز QR الظاهر في Keystow على الجهاز الآخر';

  @override
  String get syncScanCameraDenied =>
      'يحتاج المسح إلى الكاميرا. اسمح لـ Keystow باستخدامها في إعدادات النظام.';

  @override
  String get syncScanCameraError =>
      'تعذّر تشغيل الكاميرا. يمكنك بدلًا من ذلك عرض رمز QR على هذا الهاتف ومسحه بهاتف آخر.';

  @override
  String get syncTorch => 'ضوء الفلاش';

  @override
  String get syncPairTitle => 'إقران';

  @override
  String get syncPairConnecting => 'جارٍ الاتصال';

  @override
  String syncPairConnectingTo(String name) {
    return 'جارٍ الاتصال بـ $name';
  }

  @override
  String get syncPairKeepOpen => 'أبقِ Keystow مفتوحًا على الجهازين.';

  @override
  String get syncPairTargetComputer => 'الكمبيوتر المراد إقرانه';

  @override
  String get syncPairTargetPhone => 'الهاتف المراد إقرانه';

  @override
  String get syncPairAfter => 'بعد الإقران';

  @override
  String get syncPairMergeTitle => 'تُدمج خزنتا الجهازين';

  @override
  String get syncPairMergeBody =>
      'بعد ذلك، تُزامَن التغييرات مع كل الأجهزة المقترنة';

  @override
  String get syncPairMasterTitle => 'لكل جهاز كلمة مرور رئيسية خاصة به';

  @override
  String get syncPairMasterBody => 'تغييرها على أحد الجهازين لا يؤثر في الآخر';

  @override
  String get syncPairSecureTitle => 'نقل مشفّر دائمًا';

  @override
  String get syncPairSecureBody =>
      'لا يمكن للآخرين على شبكة Wi-Fi نفسها رؤية أي محتوى';

  @override
  String get syncPairSameCode => 'يجب أن يعرض الجهاز الآخر الرقم نفسه';

  @override
  String get syncPairConfirmFace => 'التأكيد باستخدام Face ID';

  @override
  String get syncPairConfirmTouch => 'التأكيد باستخدام Touch ID';

  @override
  String get syncPairConfirmBiometric => 'التحقق من الهوية وتأكيد الإقران';

  @override
  String get syncPairConfirmPassword => 'التأكيد بكلمة المرور الرئيسية';

  @override
  String syncPairReason(String name) {
    return 'تحقّق من هويتك لمزامنة خزنتك مع $name';
  }

  @override
  String get syncPairNotVerified =>
      'لم يتم التحقق من الهوية، لذا لم يتم الإقران';

  @override
  String get syncPairCodeTitle => 'هل الأرقام متطابقة؟';

  @override
  String syncPairCodeBody(String name) {
    return 'يعرض $name أيضًا 6 أرقام. تابع فقط إذا كانت متطابقة.';
  }

  @override
  String get syncPairCodeSame => 'متطابقة، تأكيد الإقران';

  @override
  String get syncPairCodeDifferent => 'غير متطابقة';

  @override
  String syncPairWaiting(String name) {
    return 'بانتظار تأكيد $name';
  }

  @override
  String get syncPairWaitingBody => 'أكّد على ذلك الجهاز.';

  @override
  String get syncMerging => 'جارٍ الدمج';

  @override
  String syncMergingBody(String name) {
    return 'جارٍ دمج خزنتك مع $name. لن يستغرق ذلك طويلًا. لا تغلق Keystow.';
  }

  @override
  String syncDoneTitle(String name) {
    return 'تم الإقران مع $name';
  }

  @override
  String get syncDoneBody =>
      'من الآن فصاعدًا، تتم المزامنة تلقائيًا كلما كان Keystow مفتوحًا على الجهازين على شبكة Wi-Fi نفسها. يمكنك التراجع عن هذا الدمج من «الأجهزة والمزامنة» خلال 7 أيام.';

  @override
  String get syncPairRescan => 'المسح مرة أخرى';

  @override
  String get syncPairNewCode => 'عرض رمز جديد';

  @override
  String get syncShowCodeTitle => 'امسح الرمز بهاتفك الآخر';

  @override
  String get syncShowCodeBody =>
      'على الهاتف الآخر، افتح Keystow وانتقل إلى «الأجهزة والمزامنة»، ثم اضغط على «مسح رمز لإقران جهاز».';

  @override
  String syncShowCodeLeft(String time) {
    return 'تنتهي صلاحيته بعد $time، ويُستخدم مرة واحدة فقط';
  }

  @override
  String get syncShowCodeA11y => 'رمز QR للإقران';

  @override
  String get syncMergeTitle => 'دمج الخزنتين';

  @override
  String syncMergeSummary(int local, String name, int remote, int total) {
    return 'عدد العناصر: $local على هذا الهاتف، و$remote على $name. بعد الدمج يصبح $total على كل منهما.';
  }

  @override
  String get syncMergeGainPhone => 'جديدة على الهاتف';

  @override
  String get syncMergeGainComputer => 'جديدة على الكمبيوتر';

  @override
  String get syncMergeGainPeer => 'جديدة على الجهاز الآخر';

  @override
  String get syncMergeSame => 'متطابقة، تُدمج';

  @override
  String get syncMergeSimilar => 'تكرارات محتملة';

  @override
  String syncMergeSimilarCount(int n) {
    return 'العدد $n، تبقى كلها';
  }

  @override
  String get syncMergeRemoved => 'محذوفة من أحد الجهازين';

  @override
  String get syncMergeRemovedBody =>
      'تنتقل العناصر التي تحذفها إلى سلة المهملات على الجهازين. يمكنك استعادتها خلال 30 يومًا.';

  @override
  String get syncMergeRemovedPhone => 'حُذف من هذا الهاتف';

  @override
  String get syncMergeRemovedComputer => 'حُذف من هذا الكمبيوتر';

  @override
  String syncMergeRemovedPeer(String name) {
    return 'حُذف من $name';
  }

  @override
  String get syncMergeKeep => 'إبقاء';

  @override
  String get syncMergeDiffPassword => 'كلمة المرور مختلفة';

  @override
  String get syncMergeDiffWebsite => 'موقع الويب مختلف';

  @override
  String get syncMergeDiffUsername => 'اسم المستخدم مختلف';

  @override
  String get syncMergeSnapshot =>
      'قبل الدمج، يحفظ كل من الجهازين لقطة سريعة للخزنة. يمكنك التراجع خلال 7 أيام.';

  @override
  String get syncMergeStart => 'بدء الدمج';

  @override
  String get syncMergeLater => 'ليس الآن';

  @override
  String get syncClipToComputer => 'إرسال إلى الكمبيوتر';

  @override
  String get syncClipToPhone => 'إرسال إلى الهاتف';

  @override
  String get syncClipToDevices => 'إرسال إلى أجهزة أخرى';

  @override
  String get syncClipToHint =>
      'ثم الصق مباشرةً على ذلك الجهاز. يُمسح بعد 30 ثانية';

  @override
  String get syncClipToComputerHint =>
      'ثم الصق مباشرةً على الكمبيوتر. يُمسح بعد 30 ثانية';

  @override
  String get syncClipAllDevices => 'كل الأجهزة المتصلة';

  @override
  String get syncClipPick => 'إرسال إلى';

  @override
  String get syncClipPasteSend => 'لصق وإرسال';

  @override
  String get syncClipRecent => 'الأخيرة';

  @override
  String get syncClipRecentNote => 'تُمسح عند القفل';

  @override
  String get syncClipRecentEmpty => 'لا يوجد شيء هنا بعد';

  @override
  String get syncClipClear => 'مسح السجل';

  @override
  String get syncClipThisPhone => 'هذا الهاتف';

  @override
  String get syncClipCopied => 'تم النسخ';

  @override
  String get syncClipLimit =>
      'لا يعمل الإرسال والاستقبال إلا عندما يكون Keystow مفتوحًا. هذا قيد من أنظمة الهواتف.';

  @override
  String get syncClipSwitch => 'مزامنة الحافظة';

  @override
  String get syncClipOffTitle => 'نقل النصوص بين الكمبيوتر والهاتف';

  @override
  String get syncClipOffBody =>
      'يصل النص الذي تنسخه على الكمبيوتر عندما يكون Keystow مفتوحًا على الهاتف. اضغط عليه لنسخه. وعلى الهاتف، اضغط على «لصق وإرسال»، ثم الصق على الكمبيوتر.';

  @override
  String get syncClipOffPrivacy =>
      'يُنقل مشفّرًا بين الأجهزة المقترنة فقط، ولا يمر عبر أي خادم. المحتوى الذي تضع عليه تطبيقات إدارة كلمات المرور الأخرى علامة مخفي لا يُرسل تلقائيًا.';

  @override
  String get syncClipChoose => 'المزامنة مع';

  @override
  String get syncClipNoPeer => 'أقرن جهازًا أولًا لإرسال النصوص واستقبالها.';

  @override
  String get syncSendTitle => 'إرسال إلى جهاز آخر';

  @override
  String get syncSendBody =>
      'يمكن لصقه مباشرةً على الجهاز الآخر. يُمسح تلقائيًا بعد 30 ثانية.';

  @override
  String get syncSendPassword => 'كلمة المرور';

  @override
  String get syncSendCode => 'رمز التحقق';

  @override
  String get syncSendUsername => 'اسم المستخدم';

  @override
  String get syncSend => 'إرسال';

  @override
  String syncSendTo(String name) {
    return 'إرسال إلى $name';
  }

  @override
  String syncSendDone(String name) {
    return 'تم الإرسال إلى $name. يُمسح بعد 30 ثانية';
  }

  @override
  String get syncSendNothing =>
      'لا يحتوي هذا العنصر على كلمة مرور أو رمز تحقق أو اسم مستخدم لإرساله.';

  @override
  String get syncSendNoPeer => 'لا توجد أجهزة مقترنة بعد.';

  @override
  String get syncClose => 'إغلاق';

  @override
  String get syncTroubleComputer => 'تعذّر الوصول إلى الكمبيوتر';

  @override
  String get syncTroublePhone => 'تعذّر الوصول إلى الهاتف';

  @override
  String syncTroubleNotFound(String name) {
    return 'تعذّر العثور على $name';
  }

  @override
  String get syncTroubleSteps => 'تحقّق مما يلي بالترتيب:';

  @override
  String get syncTroubleWifi => 'استخدم شبكة Wi-Fi نفسها';

  @override
  String get syncTroubleWifiBody =>
      'غالبًا ما تعزل شبكات الضيوف الأجهزة بعضها عن بعض';

  @override
  String get syncTroubleOpenComputer => 'افتح Keystow وافتح قفله على الكمبيوتر';

  @override
  String get syncTroubleOpenComputerBody =>
      'لا يمكن الاتصال بالكمبيوتر وهو في وضع الإسبات';

  @override
  String get syncTroubleOpenPhone => 'افتح Keystow وافتح قفله على الهاتف الآخر';

  @override
  String get syncTroubleOpenPhoneBody =>
      'ينقطع الاتصال عند الانتقال إلى تطبيق آخر';

  @override
  String get syncTroublePermission => 'اسمح بالوصول إلى الشبكة المحلية';

  @override
  String get syncTroublePermissionBody =>
      'في إعدادات النظام، ابحث عن Keystow وشغّل الإذن';

  @override
  String get syncTroubleRetry => 'البحث مرة أخرى';

  @override
  String get syncTroubleManualComputer => 'إدخال عنوان الكمبيوتر';

  @override
  String get syncTroubleManualPhone => 'إدخال عنوان الهاتف';

  @override
  String syncTroubleStillNot(String name) {
    return 'لا يزال العثور على $name متعذّرًا';
  }

  @override
  String syncTroubleFound(String name) {
    return 'تم الاتصال بـ $name';
  }

  @override
  String get syncAddressLabel => 'العنوان';

  @override
  String get syncAddressHint => 'مثال: 192.168.1.8';

  @override
  String get syncAddressBody =>
      'ستجد العنوان في إعدادات الشبكة على ذلك الجهاز.';

  @override
  String get syncAddressInvalid =>
      'هذا العنوان غير صالح. استخدم 192.168.1.8 أو 192.168.1.8:51234';

  @override
  String get syncAddressFailed =>
      'تعذّر الاتصال بهذا العنوان. تحقّق منه وحاول مرة أخرى';

  @override
  String get syncDesktopAdd => 'إضافة';

  @override
  String get syncDesktopIntro =>
      'مزامنة مباشرة عبر الشبكة المحلية، دون المرور بأي خادم.';

  @override
  String get syncDesktopThisComputer => 'هذا الكمبيوتر';

  @override
  String get syncDesktopPaired => 'مقترن';

  @override
  String get syncDesktopNearby => 'أجهزة الكمبيوتر القريبة';

  @override
  String get syncDesktopNotPaired => 'غير مقترن بعد';

  @override
  String syncDesktopItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n عنصر',
      many: '$n عنصرًا',
      few: '$n عناصر',
      two: 'عنصران',
      one: 'عنصر واحد',
      zero: 'لا توجد عناصر',
    );
    return '$_temp0';
  }

  @override
  String syncDesktopClipOn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'مشغّلة، مع $n جهاز',
      many: 'مشغّلة، مع $n جهازًا',
      few: 'مشغّلة، مع $n أجهزة',
      two: 'مشغّلة، مع جهازين',
      one: 'مشغّلة، مع جهاز واحد',
      zero: 'مشغّلة، بلا أجهزة',
    );
    return '$_temp0';
  }

  @override
  String get syncDesktopClipHintPhone =>
      'يصل النص المنسوخ هنا إلى الهاتف عندما يكون Keystow مفتوحًا عليه';

  @override
  String get syncDesktopClipHintComputer => 'انسخ على كمبيوتر والصق على الآخر';

  @override
  String get syncDesktopClipNeedsMain =>
      'يسري بعد تشغيل «مزامنة الحافظة» على الجانب الآخر من النافذة';

  @override
  String get syncDesktopSelfNameNote => 'هذا هو الاسم الذي تراه أجهزتك الأخرى.';

  @override
  String get syncDesktopTroubleComputer =>
      'افتح Keystow وافتح قفله على الكمبيوتر الآخر';

  @override
  String get syncDesktopTroublePhone => 'افتح Keystow وافتح قفله على الهاتف';

  @override
  String get syncDesktopAddPhone => 'إضافة هاتف';

  @override
  String get syncDesktopAddPhoneSub => 'امسح الرمز بتطبيق Keystow على هاتفك';

  @override
  String get syncDesktopStep1 => 'افتح Keystow على هاتفك';

  @override
  String get syncDesktopStep2 =>
      'انتقل إلى «الإعدادات»، ثم «الأجهزة والمزامنة»';

  @override
  String get syncDesktopStep3 =>
      'اضغط على «مسح رمز لإقران جهاز»، ثم وجّه الكاميرا نحو رمز QR';

  @override
  String syncDesktopCodeLeft(String time) {
    return 'تنتهي صلاحية رمز QR بعد $time، ويُستخدم مرة واحدة فقط.';
  }

  @override
  String get syncDesktopCodeExpired => 'انتهت صلاحية رمز QR';

  @override
  String get syncDesktopNewCode => 'رمز جديد';

  @override
  String syncDesktopPairWith(String name) {
    return 'إقران مع $name';
  }

  @override
  String get syncDesktopPairWithSub =>
      'تابع فقط إذا ظهر الرقم نفسه على جهازي الكمبيوتر';

  @override
  String syncDesktopPairCheck(String name, String different) {
    return 'انظر إلى شاشة $name. إذا اختلفت الأرقام، فهناك جهاز آخر ينتحل هويته. انقر على «$different».';
  }

  @override
  String get syncDesktopSameTouch => 'متطابقة، أكّد باستخدام Touch ID';

  @override
  String get syncDesktopSamePassword => 'متطابقة، أكّد بكلمة المرور الرئيسية';

  @override
  String syncDesktopMergeSummary(
      int local, String name, int remote, int total) {
    return 'عدد العناصر: $local على هذا الكمبيوتر، و$remote على $name. بعد الدمج يصبح $total على كل منهما.';
  }

  @override
  String get syncDesktopMergeGainSelf => 'جديدة على هذا الكمبيوتر';

  @override
  String get syncDesktopDoneBody =>
      'من الآن فصاعدًا، تتم المزامنة تلقائيًا كلما كان الجهازان على شبكة Wi-Fi نفسها وكان Keystow مفتوحًا وقفله مفتوحًا على كليهما. يمكنك التراجع عن هذا الدمج من «الأجهزة» خلال 7 أيام.';

  @override
  String get syncDesktopRetry => 'إعادة المحاولة';

  @override
  String get syncDesktopClipSub => 'انسخ على جهاز والصق على جهاز آخر';

  @override
  String get syncDesktopClipMainHint =>
      'تلقائيًا بين أجهزة الكمبيوتر، وعلى الهواتف أثناء فتح Keystow';

  @override
  String get syncDesktopClipSkip => 'تخطي المحتوى المخفي';

  @override
  String get syncDesktopClipSkipHint =>
      'يُتخطى فقط المحتوى الذي عليه علامة مخفي. بعض تطبيقات إدارة كلمات المرور لا تضع هذه العلامة، لذا تُرسل كلمات المرور المنسوخة منها رغم ذلك.';

  @override
  String get syncDesktopClipFooter =>
      'النصوص فقط. يُحفظ السجل في الذاكرة فقط، بحد أقصى 20 نصًا.';

  @override
  String get syncDesktopClipBlocked => 'يمنع النظام Keystow من قراءة الحافظة';

  @override
  String get syncDesktopClipBlockedBody =>
      'في «إعدادات النظام › الخصوصية والأمن › اللصق من تطبيقات أخرى»، اضبط Keystow على «السماح».';

  @override
  String syncDesktopClipNoDevice(String toggle) {
    return 'لا يوجد جهاز يستخدمها بعد. اختر جهازًا مقترنًا وشغّل «$toggle».';
  }

  @override
  String get syncDesktopOpenSettings => 'فتح إعدادات النظام';

  @override
  String get syncDesktopConflictTitle => 'تغيّر على الجهازين';

  @override
  String get syncDesktopConflictSub => 'تغيّر على الجهازين';

  @override
  String get syncDesktopConflictSubLong =>
      'تغيّر هذا العنصر على الجهازين أثناء انقطاع الاتصال';

  @override
  String get syncDesktopConflictIntro =>
      'تُستخدم النسخة الأحدث وقتًا حاليًا. تظهر الاختلافات فقط:';

  @override
  String syncDesktopConflictCurrent(String time) {
    return '$time، قيد الاستخدام';
  }

  @override
  String get syncDesktopConflictKeep => 'متابعة استخدام هذه';

  @override
  String get syncDesktopConflictUse => 'استخدام هذه';

  @override
  String get syncDesktopConflictBoth => 'الاحتفاظ بكليهما';

  @override
  String get syncDesktopConflictNotePassword =>
      'تُحفظ كلمة المرور التي لا تختارها في سجل كلمات المرور.';

  @override
  String syncDesktopConflictNoteOther(String both) {
    return 'تُحذف النسخة التي لا تختارها. للاحتفاظ بالنسختين، اختر «$both».';
  }

  @override
  String get syncDesktopConflictEmpty => 'فارغ';

  @override
  String get syncDesktopConflictDone => 'اكتملت المعالجة';

  @override
  String get syncDesktopConflictDoneBody =>
      'لا توجد عناصر تغيّرت على الجهازين.';

  @override
  String get syncDesktopConflictOtherField => 'محتوى آخر';

  @override
  String get shellMenuAbout => 'حول Keystow';

  @override
  String get shellMenuSettings => 'الإعدادات…';

  @override
  String get shellMenuServices => 'خدمات';

  @override
  String get shellMenuHide => 'إخفاء Keystow';

  @override
  String get shellMenuHideOthers => 'إخفاء الأخرى';

  @override
  String get shellMenuShowAll => 'إظهار الكل';

  @override
  String get shellMenuQuit => 'إنهاء Keystow';

  @override
  String get shellMenuFile => 'ملف';

  @override
  String get shellMenuLock => 'قفل الخزنة';

  @override
  String get shellMenuCloseWindow => 'إغلاق النافذة';

  @override
  String get shellMenuEdit => 'تعديل';

  @override
  String get shellMenuUndo => 'تراجع';

  @override
  String get shellMenuRedo => 'إعادة';

  @override
  String get shellMenuCut => 'قص';

  @override
  String get shellMenuCopy => 'نسخ';

  @override
  String get shellMenuPaste => 'لصق';

  @override
  String get shellMenuSelectAll => 'تحديد الكل';

  @override
  String get shellMenuFind => 'بحث';

  @override
  String get shellMenuView => 'عرض';

  @override
  String get shellMenuFullScreen => 'دخول وضع ملء الشاشة أو إنهاؤه';

  @override
  String get shellMenuWindow => 'نافذة';

  @override
  String get shellMenuMinimize => 'تصغير';

  @override
  String get shellMenuZoom => 'تكبير/تصغير';

  @override
  String get shellMenuBringAllToFront => 'إحضار الكل إلى الأمام';

  @override
  String get shellOpenMain => 'فتح النافذة الرئيسية';

  @override
  String shellHotkeyHint(String keys) {
    return '$keys للفتح';
  }

  @override
  String get shellOpenItem => 'فتح';

  @override
  String get shellLocked => 'الخزنة مقفلة';

  @override
  String get shellUnlockTouchId => 'فتح القفل باستخدام Touch ID';

  @override
  String get shellPasswordOr => 'أو أدخل كلمة المرور الرئيسية';

  @override
  String get shellSetup => 'لا توجد خزنة بعد. أنشئ واحدة في النافذة الرئيسية.';

  @override
  String get shellEmpty => 'لا توجد عناصر بعد';

  @override
  String shellCopied(String label) {
    return 'تم نسخ $label. يُمسح بعد 30 ثانية.';
  }

  @override
  String shellMissing(String label) {
    return 'لا يحتوي هذا العنصر على $label';
  }

  @override
  String shellSynced(String name) {
    return 'تمت مزامنة $name';
  }

  @override
  String get desktopSyncOk => 'تمت المزامنة';

  @override
  String get desktopSyncBusy => 'تجري المزامنة';

  @override
  String get desktopSyncAttention => 'بحاجة إلى إجراء';

  @override
  String get desktopSyncOffline => 'غير متصل';

  @override
  String get desktopSendButton => 'إرسال إلى جهاز';

  @override
  String get desktopTotpFromImage => 'قراءة من صورة';

  @override
  String get desktopTotpNoCode =>
      'لم يُعثر على رمز QR لرمز التحقق في هذه الصورة';

  @override
  String get desktopClipboardA11y => 'الحافظة';

  @override
  String desktopClipboardOnlineA11y(String name) {
    return 'الحافظة، متصلة بـ $name';
  }

  @override
  String get syncDesktopConflictKeepShort => 'إبقاء هذه';

  @override
  String get syncDesktopConflictIconDiff => 'مختلفة عن النسخة الأخرى';

  @override
  String syncUndoUntil(String date) {
    return 'يمكن التراجع حتى $date';
  }

  @override
  String get desktopEntryHint =>
      'هل تستخدمه على هاتفك بالفعل؟ زامن منه مباشرةً.';

  @override
  String get desktopEntryFromDevice => 'المزامنة من جهاز آخر';

  @override
  String get desktopEntryNew => 'إنشاء خزنة جديدة';

  @override
  String get desktopSetupForSync =>
      'عيّن أولًا كلمة مرور رئيسية لهذا الكمبيوتر. يمكن أن تختلف عن تلك التي على هاتفك.';

  @override
  String get desktopUnlockTouchId => 'فتح القفل باستخدام Touch ID';

  @override
  String get desktopOrMasterPassword => 'أو أدخل كلمة المرور الرئيسية';

  @override
  String get desktopLockSyncNote =>
      'تتوقف مزامنة الخزنة مؤقتًا أثناء القفل، وتُستكمل تلقائيًا بعد فتح القفل.';

  @override
  String get desktopGenNewItem => 'عنصر جديد بها';

  @override
  String desktopGenAnother(String key) {
    return 'توليد أخرى ($key)';
  }

  @override
  String get desktopSectionBackup => 'النسخ الاحتياطي';

  @override
  String get desktopOnlyHere => 'يؤثر في هذا الكمبيوتر فقط، ولا تتم مزامنته.';

  @override
  String get desktopWindow => 'النافذة';

  @override
  String get desktopOpenAtLogin => 'فتح عند تسجيل الدخول';

  @override
  String get desktopOpenAtLoginDetail => 'يعمل في شريط القوائم دون فتح نافذة';

  @override
  String get desktopMenuBar => 'إظهار في شريط القوائم';

  @override
  String get desktopMenuBarDetail =>
      'عند الإيقاف، يؤدي إغلاق النافذة إلى إنهاء التطبيق وإيقاف مزامنة الحافظة والخزنة';

  @override
  String get desktopHotkey => 'اختصار اللوحة السريعة';

  @override
  String get desktopHotkeyDetail => 'يعمل في أي تطبيق';

  @override
  String get desktopHotkeyTaken =>
      'يستخدم تطبيق آخر هذا الاختصار. اختر اختصارًا مختلفًا.';

  @override
  String get desktopHotkeyNone => 'لم يتم التعيين';

  @override
  String get desktopHotkeyPress =>
      'اضغط على الاختصار الجديد. يجب أن يتضمن ⌘ أو ⌥ أو ⌃.';

  @override
  String get desktopHotkeyClear => 'بلا اختصار';

  @override
  String get desktopCloseAfterCopy => 'إغلاق اللوحة السريعة بعد النسخ';

  @override
  String get desktopAutoLockDetail => 'يُقفل بعد هذه المدة من عدم النشاط';

  @override
  String get desktopSleepLock => 'القفل عند إسبات الكمبيوتر أو قفل شاشته';

  @override
  String get desktopSleepLockDetail => 'مشغّل دائمًا ولا يمكن إيقافه';

  @override
  String get desktopTouchIdUnlock => 'فتح القفل باستخدام Touch ID';

  @override
  String get desktopChangePwdDetail =>
      'تحتفظ الأجهزة الأخرى بكلمة المرور الرئيسية الخاصة بها';

  @override
  String get desktopScreenCaptureDetail =>
      'عند الإيقاف، لا تظهر نوافذ Keystow في لقطات الشاشة أو تسجيلات الشاشة';

  @override
  String get desktopClipClear => 'مسح الحافظة تلقائيًا';

  @override
  String get desktopClipClearDetail => 'بعد نسخ كلمة مرور أو رمز تحقق';

  @override
  String get desktopBackupNote =>
      'المزامنة لا تغني عن النسخ الاحتياطي. العناصر المحذوفة تختفي من أجهزتك الأخرى أيضًا، ويمكن للنسخة الاحتياطية إعادتها.';

  @override
  String get desktopBackupChange => 'تغيير';

  @override
  String desktopBackedUpAt(String time) {
    return 'تم النسخ الاحتياطي $time';
  }

  @override
  String get desktopCropHint =>
      'اسحب للتحريك. مرّر أو استخدم إصبعين للتكبير والتصغير.';

  @override
  String desktopBackedUpAgo(String time) {
    return 'تم النسخ الاحتياطي $time';
  }

  @override
  String get syncDesktopScannedSub => 'مسح رمز QR للتو';

  @override
  String syncDesktopScannedBody(String name) {
    return 'تابع فقط إذا كان «$name» جهازك. إذا لم تمسح الرمز بنفسك، فانقر على «إلغاء».';
  }

  @override
  String get syncDesktopPairAfter =>
      'بعد التأكيد، تُدمج خزنتا الجهازين. ويحتفظ كل جهاز بكلمة المرور الرئيسية الخاصة به.';

  @override
  String get syncEmptyStep2 => 'افتح «الأجهزة» وانقر على «إضافة»';

  @override
  String get syncUndoConfirmBody =>
      'تعود الخزنة على هذا الجهاز إلى ما كانت عليه قبل الدمج، وتُزال العناصر التي جاءت من الجهاز الآخر. وتبقى العناصر التي أضفتها أو غيّرتها هنا بعد الدمج.\n\nيُلغى اقتران هذا الجهاز بجميع الأجهزة. ولا يتأثر الجهاز الآخر، وعليك التراجع عن الدمج عليه بشكل منفصل.';

  @override
  String get syncPausedPushBody =>
      'سيُستبدل محتوى أجهزتك الأخرى بما استعدته. وإذا كانت عليها تغييرات لم تتم مزامنتها بعد، فستُحفظ النسختان لتختار بينهما.';

  @override
  String get navDevices => 'الأجهزة';

  @override
  String get shellTotpFromClipboard => 'قراءة صورة من الحافظة';

  @override
  String get shellClipboardNoImage => 'لا توجد صورة في الحافظة';

  @override
  String get desktopTotpHint => 'امسح أو أدخل المفتاح';

  @override
  String get restoreNoVaultBody =>
      'تحتاج الاستعادة إلى خزنة تُستعاد إليها البيانات. عيّن كلمة مرور رئيسية أولًا، ثم اختر نسختك الاحتياطية.\n\nعند الاستعادة ستُدخل كلمة المرور الرئيسية التي كانت مستخدمة عند إنشاء النسخة الاحتياطية. يمكن للخزنة الجديدة أن تستخدم كلمة المرور الرئيسية نفسها أو كلمة جديدة.';

  @override
  String settingsImportSuccessInTrash(int n) {
    return ' ($n في سلة المهملات)';
  }

  @override
  String get syncErrKeyringTitle => 'تعذّر استخدام سلسلة مفاتيح النظام';

  @override
  String get syncErrKeyringBody =>
      'يحفظ Keystow مفتاح الإقران في سلسلة مفاتيح النظام (GNOME Keyring أو KWallet). افتح قفلها، أو ثبّت واحدة إذا لم تكن موجودة في نظامك، ثم حاول مرة أخرى. لم تتغيّر خزنتك.';

  @override
  String get syncTroubleFirewall => 'اسمح لتطبيق Keystow في جدار الحماية';

  @override
  String get syncTroubleFirewallBody =>
      'قد يكون جدار الحماية في هذا الكمبيوتر يحظر الاتصالات';

  @override
  String get vaultErrorAlreadyExists =>
      'توجد خزنة على هذا الجهاز بالفعل. أدخل كلمة المرور الرئيسية الخاصة بها';

  @override
  String get vaultErrorBiometricsChanged =>
      'تغيّرت البصمات أو الوجوه المسجّلة على هذا الجهاز، لذلك أُوقف فتح القفل بالقياسات الحيوية. افتح القفل بكلمة المرور الرئيسية، ثم أعد تفعيله من الإعدادات';

  @override
  String get syncDesktopClipWaylandHint =>
      'لا يُرسَل النص المنسوخ على هذا الكمبيوتر إلا بعد العودة إلى Keystow. أما النص المستلَم فيوضع في الحافظة تلقائيًا.';

  @override
  String get settingsImportUntitled => 'بلا عنوان';

  @override
  String get settingsBannerBackupDirLost =>
      '⚠ يتعذّر فتح مجلد النسخ الاحتياطي، لذلك لا تُحفظ نسخة احتياطية من التغييرات الأخيرة. إذا كان المجلد على قرص خارجي، فوصّل القرص. وإلا فاختر مجلد النسخ الاحتياطي من جديد.';

  @override
  String syncSendOffHere(String name, String toggle) {
    return 'لم يُرسل. اختر $name على هذا الجهاز وشغّل «$toggle». يجب تشغيله على الجهاز الآخر أيضًا.';
  }

  @override
  String syncSendOffThere(String name, String toggle) {
    return 'لم يُرسل. «$toggle» متوقف على $name أو شاشته مقفلة. في Keystow على $name، اختر هذا الجهاز وشغّل «$toggle».';
  }

  @override
  String syncSendPeerLocked(String name) {
    return 'لم يُرسل. $name مقفل. افتح قفله ثم أعد الإرسال.';
  }

  @override
  String syncSendPartly(String names, String toggle) {
    return 'لم يُرسل إلى: $names. تأكد من أنها متصلة وأن «$toggle» قيد التشغيل.';
  }

  @override
  String get syncMergeDiffOther => 'تفاصيل أخرى مختلفة';

  @override
  String get syncConflictChanged =>
      'تغيّر هذا العنصر مجددًا للتو. راجع المحتوى الجديد ثم اختر.';
}
