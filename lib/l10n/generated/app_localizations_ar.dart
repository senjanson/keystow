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
      'تمت العودة إلى المجلد الافتراضي. يجب إعداد النسخ الاحتياطي التلقائي في iOS من جديد';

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
  String get lockForgotRestoreTitle =>
      'يمكنك مسح البيانات والاستعادة من نسخة احتياطية';

  @override
  String get lockForgotRestoreBody =>
      'إذا كنت قد أنشأت نسخة احتياطية، فامسح البيانات على هذا الجهاز (ألغِ تثبيت التطبيق وأعد تثبيته؛ وفي Android يمكنك أيضًا مسح بيانات التطبيق من إعدادات النظام)، ثم أنشئ خزنة جديدة واستعد النسخة الاحتياطية. أي شيء على هذا الجهاز لم يُنسخ احتياطيًا سيضيع.';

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
  String get restoreNoVaultBody =>
      'تحتاج الاستعادة إلى خزنة تُستعاد إليها البيانات. عيّن كلمة مرور رئيسية أولًا، ثم انتقل إلى «الإعدادات › الاستعادة من نسخة احتياطية» واختر نسختك الاحتياطية.\n\nعند الاستعادة ستُدخل كلمة المرور الرئيسية التي كانت مستخدمة عند إنشاء النسخة الاحتياطية. يمكن للخزنة الجديدة أن تستخدم كلمة المرور الرئيسية نفسها أو كلمة جديدة.';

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
      'النسخ الاحتياطي إلى iCloud متوقف، لذا ستتوقف النسخ الاحتياطية التلقائية إلى أن تعيد إعدادها.';

  @override
  String get settingsIosStopLocalBackupConfirm => 'إيقاف';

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
  String get navDevices => 'Devices';
}
