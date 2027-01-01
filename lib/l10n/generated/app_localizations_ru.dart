// ignore_for_file: text_direction_code_point_in_literal

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get commonSave => 'Сохранить';

  @override
  String get commonCancel => 'Отменить';

  @override
  String get commonConfirm => 'Подтвердить';

  @override
  String get commonDelete => 'Удалить';

  @override
  String get commonDone => 'Готово';

  @override
  String get commonCopy => 'Скопировать';

  @override
  String get commonEdit => 'Изменить';

  @override
  String get commonNotNow => 'Не сейчас';

  @override
  String snackCopyFailed(String error) {
    return 'Не удалось скопировать: $error';
  }

  @override
  String get navVault => 'Хранилище';

  @override
  String get navGenerator => 'Генератор';

  @override
  String get navSettings => 'Настройки';

  @override
  String get localeSystem => 'Как в системе';

  @override
  String get localeChooseDialogTitle => 'Выберите язык';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsSectionGeneral => 'Основные';

  @override
  String get settingsSectionSecurity => 'Безопасность';

  @override
  String get settingsSectionData => 'Данные';

  @override
  String get settingsSectionAbout => 'О приложении';

  @override
  String get settingsLanguageTitle => 'Язык';

  @override
  String get authSetupTitle => 'Задайте мастер-пароль';

  @override
  String get authSetupHelp =>
      'Этот пароль открывает всё ваше хранилище. Восстановить его невозможно.';

  @override
  String get authSetupMasterPasswordLabel => 'Мастер-пароль';

  @override
  String get authSetupConfirmPasswordLabel => 'Подтвердите пароль';

  @override
  String get authSetupPasswordTooShort =>
      'Пароль должен содержать не менее 8 символов';

  @override
  String get authSetupPasswordRequired => 'Введите пароль';

  @override
  String get authSetupPasswordMismatch => 'Пароли не совпадают';

  @override
  String get authSetupStrengthLabel => 'Надёжность';

  @override
  String get authSetupStrengthUnknown => 'Не введён';

  @override
  String get authSetupStrengthWeak => 'Слабый';

  @override
  String get authSetupStrengthFair => 'Средний';

  @override
  String get authSetupStrengthStrong => 'Надёжный';

  @override
  String get authSetupStrengthVeryStrong => 'Очень надёжный';

  @override
  String get authSetupBiometricUnlock => 'Биометрическая разблокировка';

  @override
  String get authSetupBiometricReason =>
      'Подтвердите личность, чтобы включить биометрическую разблокировку';

  @override
  String get authSetupBiometricSkipped =>
      'Биометрическая проверка отменена; биометрическая разблокировка не включена.';

  @override
  String get authSetupCreateButton => 'Создать хранилище';

  @override
  String get authLockSubtitle => 'Введите мастер-пароль';

  @override
  String get authLockPasswordHint => 'Мастер-пароль';

  @override
  String get authLockWrongPassword => 'Неверный пароль, попробуйте ещё раз';

  @override
  String authLockWrongPasswordCount(int count) {
    return 'Неверный пароль (неудачных попыток: $count)';
  }

  @override
  String authLockThrottled(String wait) {
    return 'Слишком много неудачных попыток. Повторите через $wait';
  }

  @override
  String authLockWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count секунды',
      many: '$count секунд',
      few: '$count секунды',
      one: '$count секунду',
    );
    return '$_temp0';
  }

  @override
  String authLockWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуты',
      many: '$count минут',
      few: '$count минуты',
      one: '$count минуту',
    );
    return '$_temp0';
  }

  @override
  String get authLockUnlockButton => 'Разблокировать';

  @override
  String get authLockFaceId => 'Face ID';

  @override
  String get authLockTouchId => 'Touch ID';

  @override
  String get vaultListTitle => 'Хранилище';

  @override
  String vaultListItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записи',
      many: '$count записей',
      few: '$count записи',
      one: '$count запись',
    );
    return '$_temp0';
  }

  @override
  String get vaultListSortGrouped => 'По группам';

  @override
  String get vaultListSortAlphabetical => 'А → Я';

  @override
  String get vaultListSortRecentlyUsed => 'Недавние';

  @override
  String get vaultListSortAddedTime => 'Новые';

  @override
  String get vaultListSortSheetTitle => 'Сортировка';

  @override
  String get vaultListSortLabelGrouped => 'По группам';

  @override
  String get vaultListSortLabelAlphabetical => 'По алфавиту';

  @override
  String get vaultListSortLabelRecentlyUsed => 'Недавно использованные';

  @override
  String get vaultListSortLabelNewest => 'Сначала новые';

  @override
  String get vaultListFilterAll => 'Все';

  @override
  String get vaultListOverflowCategories => 'Категории';

  @override
  String get vaultListOverflowTrash => 'Корзина';

  @override
  String get vaultListSearchHint => 'Поиск: название, логин, URL…';

  @override
  String get vaultListSearchEmpty => 'Начните вводить для поиска';

  @override
  String get vaultListSearchNoResult => 'Подходящих записей не найдено';

  @override
  String vaultListSearchError(String error) {
    return 'Ошибка поиска: $error';
  }

  @override
  String get vaultListSectionFavorites => 'Избранное';

  @override
  String get vaultListSectionOther => 'Другое';

  @override
  String vaultListErrorLoading(String error) {
    return 'Ошибка: $error';
  }

  @override
  String get vaultListTrashDialogTitle => 'Переместить в корзину';

  @override
  String vaultListTrashDialogContent(String title) {
    return 'Запись «$title» будет перемещена в корзину. Там её можно восстановить или удалить навсегда.';
  }

  @override
  String get vaultListTrashConfirm => 'В корзину';

  @override
  String vaultListQuickCopyCopied(String label) {
    return 'Скопировано: $label (очистится через 30 с)';
  }

  @override
  String vaultListQuickCopyLoadError(String error) {
    return 'Не удалось загрузить: $error';
  }

  @override
  String get vaultListQuickCopyNoData => 'Не удалось загрузить данные';

  @override
  String get vaultListQuickCopyNoFields =>
      'Для этого типа записи нет полей быстрого копирования';

  @override
  String get vaultListQuickCopyCopyUsername => 'Скопировать имя пользователя';

  @override
  String get vaultListQuickCopyCopyPassword => 'Скопировать пароль';

  @override
  String get vaultListQuickCopyCopyTotpSecret => 'Скопировать ключ TOTP';

  @override
  String get vaultListQuickCopyCopyCardNumber => 'Скопировать номер карты';

  @override
  String get vaultListQuickCopyCopyCvv => 'Скопировать CVV';

  @override
  String get vaultListQuickCopyLabelUsername => 'имя пользователя';

  @override
  String get vaultListQuickCopyLabelPassword => 'пароль';

  @override
  String get vaultListQuickCopyLabelTotpSecret => 'ключ TOTP';

  @override
  String get vaultListQuickCopyLabelCardNumber => 'номер карты';

  @override
  String get vaultListQuickCopyLabelCvv => 'CVV';

  @override
  String get vaultListEmptyTitle => 'Записей пока нет';

  @override
  String get vaultListEmptySubtitle =>
      'Нажмите +, чтобы добавить первую запись';

  @override
  String get vaultListDbIntegrityTitle =>
      'Проверка целостности базы данных не пройдена';

  @override
  String get vaultListDbIntegrityContent =>
      'База данных может быть повреждена.\n\nРекомендуем немедленно восстановить данные из резервной копии или обратиться за помощью к разработчику.';

  @override
  String get vaultListDbIntegrityIgnore => 'Игнорировать';

  @override
  String get vaultListDbIntegrityRestore => 'Восстановить из копии';

  @override
  String get vaultListIosBackupTitle =>
      'Настройте автоматическое резервное копирование';

  @override
  String get vaultListIosBackupContent =>
      'Чтобы не потерять данные, если приложение аварийно завершится или будет удалено, настоятельно рекомендуем включить автоматическое резервное копирование прямо сейчас: выберите папку в приложении «Файлы» (лучше папку в iCloud Drive или в другом облачном сервисе), и туда будут автоматически записываться зашифрованные резервные копии.\n\nЭто можно изменить позже в настройках.';

  @override
  String get vaultListIosBackupLater => 'Позже';

  @override
  String get vaultListIosBackupIcloud => 'Включить iCloud';

  @override
  String get vaultListIosBackupChooseDir => 'Выбрать папку';

  @override
  String get vaultListIosIcloudUnavailable =>
      'iCloud недоступен на этом устройстве. Выберите внешнюю папку.';

  @override
  String get vaultListIosIcloudSignIn =>
      'iCloud недоступен. Убедитесь, что вы вошли в iCloud и iCloud Drive включён. Если это не помогает, у этой сборки нет доступа к iCloud; выберите папку.';

  @override
  String get vaultListIosIcloudEnabled =>
      'Резервное копирование в iCloud Drive включено';

  @override
  String get vaultListIosNoDirSelected =>
      'Папка не выбрана. Мы напомним об этом при следующем запуске.';

  @override
  String vaultListIosDirEnabled(String dir) {
    return 'Автоматическое резервное копирование включено: $dir';
  }

  @override
  String get vaultEditNavCancel => 'Отменить';

  @override
  String get vaultEditNavSave => 'Сохранить';

  @override
  String get vaultEditNavTitleNew => 'Новая запись';

  @override
  String get vaultEditNavTitleEdit => 'Изменить';

  @override
  String get vaultEditDiscardTitle => 'Отбросить изменения?';

  @override
  String get vaultEditDiscardContent =>
      'У вас есть несохранённые изменения.\nЕсли отбросить их, вернуть их будет невозможно.';

  @override
  String get vaultEditDiscardKeepEditing => 'Продолжить правку';

  @override
  String get vaultEditDiscardConfirm => 'Отбросить';

  @override
  String get vaultDraftLossTitle => 'Есть несохранённые изменения';

  @override
  String get vaultDraftLossContent =>
      'Перед блокировкой вы редактировали запись и не сохранили её.\nРазблокируйте хранилище, чтобы продолжить. Если выйти сейчас, изменения будут потеряны.';

  @override
  String get vaultDraftLossStay => 'Не выходить';

  @override
  String get vaultDraftLossQuit => 'Всё равно выйти';

  @override
  String get vaultEditLeftoverTitle => 'Часть данных не сохранится';

  @override
  String get vaultEditLeftoverBody =>
      'После смены типа для этих данных нет места, они не сохранятся:';

  @override
  String get vaultEditLeftoverSave => 'Всё равно сохранить';

  @override
  String vaultEditSaveFailed(String error) {
    return 'Не удалось сохранить: $error';
  }

  @override
  String get vaultEditFieldTitle => 'Название';

  @override
  String get vaultEditFieldTitleHint => 'Напр., GitHub';

  @override
  String get vaultEditFieldTitleRequired => 'Введите название';

  @override
  String get vaultEditTypeLogin => 'Логин';

  @override
  String get vaultEditTypeCard => 'Карта';

  @override
  String get vaultEditTypeIdentity => 'Личные данные';

  @override
  String get vaultEditTypeNote => 'Заметка';

  @override
  String get vaultEditSectionCredentials => 'Учётные данные';

  @override
  String get vaultEditSectionNotes => 'Заметки';

  @override
  String get vaultEditSectionCard => 'Карта';

  @override
  String get vaultEditSectionIdentity => 'Личные данные';

  @override
  String get vaultEditSectionAddress => 'Адрес';

  @override
  String get vaultEditSectionNoteContent => 'Заметка';

  @override
  String get vaultEditSectionOrganise => 'Упорядочить';

  @override
  String get vaultEditFieldUsername => 'Имя пользователя';

  @override
  String get vaultEditFieldPassword => 'Пароль';

  @override
  String get vaultEditFieldTotp => 'TOTP';

  @override
  String get vaultEditFieldNote => 'Заметка';

  @override
  String get vaultEditFieldCardholder => 'Владелец карты';

  @override
  String get vaultEditFieldCardNumber => 'Номер';

  @override
  String get vaultEditFieldCardBrand => 'Платёжная система';

  @override
  String get vaultEditFieldExpMonth => 'Месяц окончания';

  @override
  String get vaultEditFieldExpYear => 'Год окончания';

  @override
  String get vaultEditFieldCvv => 'CVV';

  @override
  String get vaultEditFieldFirstName => 'Имя';

  @override
  String get vaultEditFieldLastName => 'Фамилия';

  @override
  String get vaultEditFieldEmail => 'Эл. почта';

  @override
  String get vaultEditFieldPhone => 'Телефон';

  @override
  String get vaultEditFieldAddress => 'Адрес';

  @override
  String get vaultEditHintOptional => 'Необязательно';

  @override
  String get vaultEditHintCardholderName => 'Имя на карте';

  @override
  String get vaultEditHintCardNumber => '0000 0000 0000 0000';

  @override
  String get vaultEditHintCardBrand => 'Visa / Mastercard…';

  @override
  String get vaultEditHintExpMonth => 'ММ';

  @override
  String get vaultEditHintExpYear => 'ГГГГ';

  @override
  String get vaultEditHintCvv => '•••';

  @override
  String get vaultEditHintSecureNote => 'Введите зашифрованную заметку…';

  @override
  String get vaultEditNoteRequired => 'Введите текст';

  @override
  String get vaultEditPasswordHintAutoGenerate => 'Нажмите для генерации';

  @override
  String get vaultEditTotpHint => 'Отсканируйте QR-код или введите вручную';

  @override
  String get vaultEditNotesHint => 'Добавить заметки…';

  @override
  String get vaultEditAddUrl => 'Добавить URL';

  @override
  String get vaultEditFieldCategory => 'Категория';

  @override
  String get vaultEditFieldFavorite => 'Избранное';

  @override
  String get vaultEditCategoryNone => 'Нет';

  @override
  String get vaultEditCategoryPickerTitle => 'Выберите категорию';

  @override
  String get vaultEditCategoryPickerNone => 'Нет';

  @override
  String vaultDetailLoadError(String error) {
    return 'Не удалось загрузить: $error';
  }

  @override
  String get vaultDetailNotFound => 'Запись не найдена';

  @override
  String get vaultDetailSectionCustom => 'Свои поля';

  @override
  String get vaultDetailSectionHistory => 'История';

  @override
  String get vaultDetailFieldWebsite => 'Сайт';

  @override
  String get vaultDetailFieldExpiry => 'Срок действия';

  @override
  String get vaultDetailFieldName => 'Имя';

  @override
  String get vaultDetailFieldContent => 'Содержимое';

  @override
  String get vaultDetailTotpInvalidKey => 'Недействительный ключ';

  @override
  String vaultDetailCopiedAutoClear(String label) {
    return 'Скопировано: $label (очистится через 30 с)';
  }

  @override
  String get vaultDetailHistoryLastUsed => 'Последнее использование';

  @override
  String get vaultDetailHistoryModified => 'Изменено';

  @override
  String get vaultDetailHistoryCreated => 'Создано';

  @override
  String get vaultDetailTimeJustNow => 'только что';

  @override
  String get vaultDetailMoreTooltip => 'Ещё';

  @override
  String get vaultTrashTitle => 'Корзина';

  @override
  String get vaultTrashEmpty => 'Очистить';

  @override
  String get vaultTrashBannerText =>
      'Записи удаляются автоматически через 30 дней.';

  @override
  String get vaultTrashEmptyTitle => 'Корзина пуста';

  @override
  String vaultTrashDaysLeft(int days) {
    return 'Осталось дней: $days';
  }

  @override
  String get vaultTrashMenuRestore => 'Восстановить';

  @override
  String get vaultTrashMenuDelete => 'Удалить навсегда';

  @override
  String get vaultTrashMenuTooltip => 'Действия';

  @override
  String get vaultTrashConfirmEmptyTitle => 'Очистить корзину';

  @override
  String get vaultTrashConfirmEmptyContent =>
      'Все записи в корзине будут удалены навсегда без возможности восстановления.';

  @override
  String get vaultTrashConfirmEmptyAction => 'Очистить';

  @override
  String get vaultTrashConfirmDeleteTitle => 'Удалить навсегда';

  @override
  String vaultTrashConfirmDeleteContent(String title) {
    return 'Запись «$title» будет удалена навсегда без возможности восстановления.';
  }

  @override
  String vaultTrashRestoredSnack(String title) {
    return 'Запись «$title» восстановлена';
  }

  @override
  String vaultTrashDeletedSnack(String title) {
    return 'Запись «$title» удалена навсегда';
  }

  @override
  String vaultTrashLoadError(String error) {
    return 'Не удалось загрузить: $error';
  }

  @override
  String get vaultHealthTitle => 'Надёжность паролей';

  @override
  String vaultHealthScanError(String error) {
    return 'Ошибка проверки: $error';
  }

  @override
  String get vaultHealthScanning => 'Проверка хранилища…';

  @override
  String get vaultHealthHeadlineAllClear => 'Всё в порядке';

  @override
  String get vaultHealthHeadlineGood => 'Хорошо, но…';

  @override
  String get vaultHealthHeadlineNeedsAttention => 'Требует внимания';

  @override
  String get vaultHealthScoreOf100 => 'ИЗ 100';

  @override
  String vaultHealthIssuesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записи',
      many: '$count записей',
      few: '$count записи',
      one: '$count запись',
    );
    return '$_temp0';
  }

  @override
  String vaultHealthNeedsAttentionDetail(int issues, int total) {
    return 'Записей, требующих внимания: $issues из $total.';
  }

  @override
  String get vaultHealthStatWeak => 'Слабые';

  @override
  String get vaultHealthStatReused => 'Повторяющиеся';

  @override
  String get vaultHealthKindWeak => 'Слабый';

  @override
  String get vaultHealthKindReused => 'Повторяющийся';

  @override
  String get vaultHealthKindUnreadable => 'Не читается';

  @override
  String get vaultHealthAllClearTitle => 'Всё в порядке';

  @override
  String get vaultHealthAllClearSubtitle =>
      'Слабых или повторяющихся паролей не найдено';

  @override
  String get vaultTotpNavCancel => 'Отменить';

  @override
  String get vaultTotpTitle => 'Сканировать QR-код';

  @override
  String get vaultTotpFrameHint => 'Поместите код в рамку';

  @override
  String get vaultTotpEnterManually => 'Ввести ключ вручную';

  @override
  String get vaultIconTitle => 'Выберите значок';

  @override
  String get vaultIconSearchHint => 'Поиск';

  @override
  String get vaultIconTabBrands => 'Бренды';

  @override
  String get vaultIconTabUpload => 'Загрузить';

  @override
  String get vaultIconCurrentLabel => 'Текущий';

  @override
  String get vaultIconPickFromGallery => 'Выбрать из медиатеки';

  @override
  String get vaultIconAutoCrop => 'Автоматически обрезается до квадрата';

  @override
  String get vaultIconSelectButton => 'Выбрать фото';

  @override
  String vaultIconUploadError(String error) {
    return 'Не удалось обработать изображение: $error';
  }

  @override
  String get vaultIconResetToAuto => 'Вернуть автоматический';

  @override
  String get vaultIconNoMatch => 'Подходящих брендов не найдено';

  @override
  String get vaultIconCropTitle => 'Обрезать значок';

  @override
  String get catTitle => 'Категории';

  @override
  String catCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count категории',
      many: '$count категорий',
      few: '$count категории',
      one: '$count категория',
    );
    return '$_temp0';
  }

  @override
  String catItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записи',
      many: '$count записей',
      few: '$count записи',
      one: '$count запись',
    );
    return '$_temp0';
  }

  @override
  String get catEmptyTitle => 'Категорий пока нет';

  @override
  String get catEmptyAddFirst => 'Добавить первую категорию';

  @override
  String get catDialogTitleNew => 'Новая категория';

  @override
  String get catDialogTitleEdit => 'Изменить категорию';

  @override
  String get catFieldNameLabel => 'Название категории';

  @override
  String get catFieldNameHint => 'Напр., Работа';

  @override
  String get catSectionIcon => 'Значок';

  @override
  String get catSectionColor => 'Цвет';

  @override
  String get catDeleteTitle => 'Удалить категорию';

  @override
  String catDeleteContent(String name) {
    return 'Удалить категорию «$name»? Записи из этой категории останутся без категории.';
  }

  @override
  String get genTitle => 'Генератор';

  @override
  String get genCopiedSnack => 'Скопировано · очистится через 30 с';

  @override
  String get genGeneratedLabel => 'Сгенерировано';

  @override
  String genWordCount(int count) {
    return 'Слов: $count';
  }

  @override
  String genEntropyHint(int chars, int bits) {
    return 'Символов: $chars · энтропия: $bits бит';
  }

  @override
  String get genStrengthLabel => 'Надёжность';

  @override
  String get genModeRandom => 'Случайный';

  @override
  String get genModePassphrase => 'Парольная фраза';

  @override
  String get genModePassword => 'Пароль';

  @override
  String get genModePin => 'PIN';

  @override
  String get genLength => 'Длина';

  @override
  String get genWords => 'Слова';

  @override
  String get genUppercase => 'Заглавные';

  @override
  String get genLowercase => 'Строчные';

  @override
  String get genDigits => 'Цифры';

  @override
  String get genSymbols => 'Символы';

  @override
  String get genSeparatorLabel => 'Разделитель';

  @override
  String get genSepHyphen => 'Дефис';

  @override
  String get genSepUnderscore => 'Подчёркивание';

  @override
  String get genSepDot => 'Точка';

  @override
  String get genSepSpace => 'Пробел';

  @override
  String genHistoryTitle(int count) {
    return 'Недавние · $count';
  }

  @override
  String get genClearHistory => 'Очистить историю';

  @override
  String get genUsePassword => 'Выбрать';

  @override
  String get genUseTooltip => 'Использовать этот пароль';

  @override
  String get genSheetTitle => 'Сгенерировать пароль';

  @override
  String get settingsAutoLockPickerTitle => 'АВТОБЛОКИРОВКА';

  @override
  String get settingsTimeout30s => '30 секунд';

  @override
  String get settingsTimeout1m => '1 минута';

  @override
  String get settingsTimeout5m => '5 минут';

  @override
  String get settingsTimeout15m => '15 минут';

  @override
  String get settingsTimeoutNever => 'Никогда';

  @override
  String get settingsAutoLock => 'Автоблокировка';

  @override
  String get settingsHealthReport => 'Отчёт о надёжности';

  @override
  String get settingsChangeMasterPassword => 'Изменить мастер-пароль';

  @override
  String get settingsRebindBiometrics => 'Заново привязать биометрию';

  @override
  String get settingsChangePwdTitle => 'Изменить мастер-пароль';

  @override
  String get settingsChangePwdCurrentLabel => 'Текущий пароль';

  @override
  String get settingsChangePwdCurrentRequired => 'Введите текущий пароль';

  @override
  String get settingsChangePwdNewLabel => 'Новый пароль';

  @override
  String get settingsChangePwdConfirmLabel => 'Подтвердите новый пароль';

  @override
  String get settingsChangePwdInputHint => 'Введите пароль';

  @override
  String get settingsChangePwdSuccess => 'Мастер-пароль изменён';

  @override
  String get settingsBackupFolder => 'Папка резервных копий';

  @override
  String get settingsBackupNow => 'Создать копию сейчас';

  @override
  String get settingsResetToDefaultFolder => 'Вернуть папку по умолчанию';

  @override
  String get settingsCompleteIosSetup => 'Завершить настройку iOS';

  @override
  String get settingsBackupNowUnlockFirst => 'Сначала разблокируйте хранилище';

  @override
  String get settingsBackupSuccess => 'Резервная копия создана';

  @override
  String get settingsBackupFailed =>
      'Не удалось создать резервную копию. Проверьте разрешения папки или подключение к облаку';

  @override
  String get settingsAutoBackupDirSet =>
      'Папка резервных копий задана. Автоматическое резервное копирование iOS включено';

  @override
  String get settingsAutoBackupDirSetGeneric => 'Папка резервных копий задана';

  @override
  String get settingsPickFolderDialogTitle => 'Выберите папку резервных копий';

  @override
  String get settingsBackupDirCleared =>
      'Копирование в эту папку остановлено. Автоматическое копирование возобновится только после новой настройки';

  @override
  String get settingsBackupDirClearedGeneric =>
      'Восстановлена папка резервных копий по умолчанию';

  @override
  String get settingsSandboxWarningTitle =>
      'Внимание: папка находится в песочнице приложения';

  @override
  String get settingsSandboxWarningContent =>
      'Выбранная папка находится в песочнице этого приложения. При удалении или переустановке приложения все файлы резервных копий будут удалены навсегда.\n\nВыберите папку вне приложения, например:\n• macOS: ~/Documents, внешний диск, iCloud Drive\n• Android: «Загрузки», «Документы» или общая папка на SD-карте\n• iOS: в приложении «Файлы» выберите папку в iCloud Drive или вне приложения\n\nВсё равно использовать эту папку?';

  @override
  String get settingsSandboxWarningUseAnyway => 'Всё равно использовать';

  @override
  String get settingsIosAutoBackupSetupTitle =>
      'Включите автоматическое резервное копирование iOS';

  @override
  String get settingsIosAutoBackupSetupContent =>
      'Чтобы система не очистила папку Documents по умолчанию при удалении или переустановке приложения, автоматическое резервное копирование iOS нужно один раз настроить.\n\nВыберите один из вариантов:\n1. Выбрать папку вне песочницы приложения (рекомендуется iCloud Drive)\n2. Включить резервное копирование в iCloud Drive';

  @override
  String get settingsIosAutoBackupSetupEnableIcloud => 'Включить iCloud';

  @override
  String get settingsIosAutoBackupSetupChooseFolder => 'Выбрать папку';

  @override
  String get iosBackupWirelessDataNote =>
      'После выбора папки iOS может спросить, разрешить ли приложению использовать беспроводные данные. Система показывает этот запрос при обращении к папке; резервная копия записывается только в выбранную вами папку, и для этого шага подключение к сети не нужно.';

  @override
  String get settingsBannerIosNotConfigured =>
      'Автоматическое резервное копирование iOS не включено. Сначала выберите папку вне песочницы приложения или включите облачное резервное копирование.';

  @override
  String get settingsBannerAndroidDefault =>
      'Если папка не задана, автоматическое резервное копирование записывает копии в «PasswordVault Backups» в системной папке «Загрузки»; она сохраняется после удаления приложения. Если телефон потеряется или будет сброшен до заводских настроек, она пропадёт, поэтому время от времени копируйте файлы резервных копий на компьютер или в облачное хранилище.';

  @override
  String get settingsBannerIosCloudOnly =>
      'В iOS для локального автоматического резервного копирования нужно выбрать внешнюю папку через приложение «Файлы». Сейчас включено только облачное резервное копирование; для дополнительной защиты выберите и внешнюю папку.';

  @override
  String get settingsBannerDefault =>
      'Если папка не задана, резервная копия записывается в место по умолчанию. Рекомендуем также включить облачное резервное копирование или выбрать папку вне приложения.';

  @override
  String get settingsBannerSandboxWarning =>
      '⚠ Текущая папка резервных копий находится в песочнице приложения. При удалении или переустановке приложения все резервные копии будут удалены. Выберите папку вне песочницы или включите облачное резервное копирование.';

  @override
  String get settingsBackupDirDetailNotConfigured => 'Не настроено';

  @override
  String get settingsBackupDirDetailNoLocalFolder =>
      'Локальная папка не выбрана';

  @override
  String get settingsBackupDirDetailDefault => 'По умолчанию';

  @override
  String get settingsBackupDirDetailLoading => 'Загрузка…';

  @override
  String get settingsICloudUploaded => 'Последняя копия в iCloud';

  @override
  String get settingsICloudUploading =>
      'Сохранено на устройстве, ожидает выгрузки';

  @override
  String get settingsICloudQuotaExceeded =>
      'iCloud заполнен. Последняя копия не выгружена';

  @override
  String get settingsICloudUploadFailed =>
      'Не удалось выгрузить последнюю копию';

  @override
  String get settingsICloudBackupMissing =>
      'Последняя копия отсутствует. Создайте копию сейчас';

  @override
  String get settingsICloudBackup => 'Резервное копирование в iCloud Drive';

  @override
  String get settingsICloudUnavailableHint =>
      'Недоступно. Включите iCloud Drive в настройках iOS и вернитесь';

  @override
  String get settingsICloudUnavailable =>
      'iCloud недоступен. Убедитесь, что вы вошли в iCloud и iCloud Drive включён. Если это не помогает, у этой сборки нет доступа к iCloud; используйте папку резервных копий.';

  @override
  String get settingsICloudEnabled =>
      'Резервное копирование в iCloud Drive включено';

  @override
  String get settingsICloudDisabledIosWarning =>
      'Резервное копирование в iCloud Drive выключено. Автоматическое резервное копирование iOS приостановлено';

  @override
  String get settingsICloudDisabled =>
      'Резервное копирование в iCloud Drive выключено';

  @override
  String get settingsGDriveSignInCanceled => 'Вход в Google не завершён';

  @override
  String get settingsGDrivePermissionNeeded =>
      'Доступ к Drive не предоставлен. Повторите попытку и отметьте Google Drive на странице Google';

  @override
  String get settingsGDrivePermissionMissing =>
      'Нет доступа к Drive. Нажмите, чтобы разрешить снова';

  @override
  String get settingsGDriveQuotaExceeded =>
      'Google Drive заполнен. Последняя копия не выгружена';

  @override
  String get settingsGDriveOffline =>
      'Нет связи с Google. Проверьте подключение к сети';

  @override
  String get settingsGDriveUploadFailed =>
      'Последний запрос к Google Drive не выполнен. Нажмите «Создать копию сейчас», чтобы повторить';

  @override
  String get settingsGDriveDisabledIosWarning =>
      'Резервное копирование в Google Drive выключено. Автоматическое резервное копирование iOS приостановлено';

  @override
  String get settingsGDriveBackup => 'Резервное копирование в Google Drive';

  @override
  String get settingsGDriveConnected => 'Подключено';

  @override
  String get settingsGDriveSignInRequired => 'Требуется вход в Google';

  @override
  String get settingsGDriveSignInFailed =>
      'Не удалось войти в Google. Попробуйте ещё раз';

  @override
  String get settingsGDriveEnabled =>
      'Резервное копирование в Google Drive включено';

  @override
  String get settingsGDriveDisabled =>
      'Резервное копирование в Google Drive выключено';

  @override
  String get settingsExportEncryptedBackup => 'Экспорт зашифрованной копии';

  @override
  String get settingsImportBackup => 'Импорт из файла .pvbak';

  @override
  String get settingsExportBackupHint =>
      'Защищена вашим текущим мастер-паролем';

  @override
  String get settingsImportBackupHint =>
      'Введите мастер-пароль, который действовал при создании копии';

  @override
  String get settingsImportBitwarden => 'Импорт из CSV Bitwarden';

  @override
  String get settingsExportCsv => 'Экспорт в CSV';

  @override
  String get settingsExportCsvTitle => 'Экспорт CSV открытым текстом';

  @override
  String get settingsExportCsvContent =>
      'CSV-файл будет содержать все пароли открытым текстом (включая имя пользователя, пароль и ключ TOTP).\n\nДелайте это только в безопасной обстановке. Сразу после экспорта удалите файл и не передавайте его по незащищённым каналам.';

  @override
  String get settingsExportCsvConfirm => 'Экспортировать';

  @override
  String get settingsExportSubject => 'Экспорт CSV из Keystow';

  @override
  String get settingsExportJson => 'Экспорт в JSON';

  @override
  String get settingsExportJsonSubtitle =>
      'Включает карты и личные данные; можно импортировать обратно';

  @override
  String get settingsExportJsonContent =>
      'JSON-файл будет содержать все записи открытым текстом: имена пользователей, пароли, ключи TOTP, номера карт и коды безопасности, личные данные и заметки.\n\nДелайте это только в безопасной обстановке. Сразу после экспорта удалите файл и не передавайте его по незащищённым каналам.';

  @override
  String get settingsExportJsonNotIncluded =>
      'Записи из корзины и собственные значки не включаются. Чтобы перенести всё на новое устройство, используйте зашифрованную резервную копию.';

  @override
  String get settingsExportJsonSubject => 'Экспорт JSON из Keystow';

  @override
  String settingsExportFailed(String error) {
    return 'Ошибка экспорта: $error';
  }

  @override
  String get settingsImportModeTitle => 'Выберите способ импорта';

  @override
  String get settingsImportModeContent =>
      'Восстановить с заменой: записи из резервной копии перезаписывают существующие данные; записи, которые есть только в текущем хранилище, сохраняются.\n\nОбъединить с добавлением: импортируются только записи, которых ещё нет в хранилище; существующие записи пропускаются.';

  @override
  String get settingsImportModeAppend => 'Объединить с добавлением';

  @override
  String get settingsImportModeOverwrite => 'Восстановить с заменой';

  @override
  String get settingsImportPasswordTitle =>
      'Введите мастер-пароль резервной копии';

  @override
  String get settingsImportPasswordLabel => 'Мастер-пароль';

  @override
  String get settingsImportOk => 'OK';

  @override
  String get settingsImportReadFileFailed => 'Не удалось прочитать файл';

  @override
  String get settingsImportUnlockFirst => 'Сначала разблокируйте хранилище';

  @override
  String get settingsImportProgress => 'Импорт…';

  @override
  String settingsImportProgressCount(int current, int total) {
    return 'Записей: $current / $total';
  }

  @override
  String get settingsImportAnalyzing => 'Анализ файла…';

  @override
  String settingsImportBitwardenFailed(String error) {
    return 'Ошибка импорта: $error';
  }

  @override
  String settingsImportSuccess(
      int added, String replaced, String skipped, String errors) {
    return 'Резервная копия восстановлена. Добавлено: $added$replaced$skipped$errors';
  }

  @override
  String settingsImportSuccessReplaced(int n) {
    return ', перезаписано: $n';
  }

  @override
  String settingsImportSuccessSkipped(int n) {
    return ', пропущено: $n';
  }

  @override
  String settingsImportSuccessErrors(int n) {
    return ', с ошибкой: $n';
  }

  @override
  String settingsImportBitwardenSuccess(
      int imported, String skipped, String errors) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: 'Импортировано $imported записи$skipped$errors',
      many: 'Импортировано $imported записей$skipped$errors',
      few: 'Импортировано $imported записи$skipped$errors',
      one: 'Импортирована $imported запись$skipped$errors',
    );
    return '$_temp0';
  }

  @override
  String settingsImportLostPasskeys(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Ключи доступа (passkey) $n записи не импортированы. Сохраните старое хранилище, иначе вы можете потерять вход в эти аккаунты.',
      many:
          'Ключи доступа (passkey) $n записей не импортированы. Сохраните старое хранилище, иначе вы можете потерять вход в эти аккаунты.',
      few:
          'Ключи доступа (passkey) $n записей не импортированы. Сохраните старое хранилище, иначе вы можете потерять вход в эти аккаунты.',
      one:
          'Ключ доступа (passkey) $n записи не импортирован. Сохраните старое хранилище, иначе вы можете потерять вход в этот аккаунт.',
    );
    return '$_temp0';
  }

  @override
  String settingsImportLostAttachments(int n) {
    return 'Записей с вложениями: $n. Их файлы не импортированы. Сохраните исходные файлы.';
  }

  @override
  String get settingsVersionTitle => 'Версия';

  @override
  String vaultDetailTimeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count мин назад',
      many: '$count мин назад',
      few: '$count мин назад',
      one: '$count мин назад',
    );
    return '$_temp0';
  }

  @override
  String vaultDetailTimeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ч назад',
      many: '$count ч назад',
      few: '$count ч назад',
      one: '$count ч назад',
    );
    return '$_temp0';
  }

  @override
  String routerLoadFailed(String error) {
    return 'Не удалось загрузить: $error';
  }

  @override
  String get routerItemNotFound => 'Запись не существует или была удалена';

  @override
  String routerPageNotFound(String error) {
    return 'Страница не найдена: $error';
  }

  @override
  String get brandCatPopular => 'Популярные';

  @override
  String get brandCatCnSocial => 'Соцсети и мессенджеры (Китай)';

  @override
  String get brandCatCnShopping => 'Покупки и сервисы (Китай)';

  @override
  String get brandCatCnFinance => 'Финансы (Китай)';

  @override
  String get brandCatGlobalTech => 'Технологии (мир)';

  @override
  String get brandCatGlobalSocial => 'Мессенджеры (мир)';

  @override
  String get brandCatGlobalFinance => 'Финансы (мир)';

  @override
  String get brandCatGlobalShopping => 'Покупки (мир)';

  @override
  String get brandCatGlobalMedia => 'Стриминг и новости';

  @override
  String get brandCatTravel => 'Путешествия';

  @override
  String get brandCatFood => 'Еда и доставка';

  @override
  String get brandCatCloud => 'Облако';

  @override
  String get brandCatEmail => 'Эл. почта';

  @override
  String get brandCatGaming => 'Игры';

  @override
  String get brandCatSecurity => 'Безопасность и утилиты';

  @override
  String get vaultErrorSetupFailed =>
      'Не удалось создать хранилище, попробуйте ещё раз';

  @override
  String get vaultErrorUnlockUnknown => 'Ошибка хранилища, попробуйте позже';

  @override
  String get vaultErrorBiometricFailed =>
      'Биометрическая разблокировка не удалась, используйте мастер-пароль';

  @override
  String get vaultEditDraftRestored =>
      'Восстановлены изменения, которые вы не сохранили до блокировки хранилища';

  @override
  String get vaultErrorBiometricNeedsPassword =>
      'После этого обновления нужно один раз разблокировать хранилище мастер-паролем. Затем биометрическая разблокировка снова заработает.';

  @override
  String get vaultErrorOldPasswordWrong => 'Текущий пароль неверен';

  @override
  String get vaultErrorSaveNewMasterFailed =>
      'Не удалось сохранить новый мастер-пароль';

  @override
  String get vaultErrorChangeMasterRollbackFailed =>
      'Не удалось изменить мастер-пароль, и откат выполнен не полностью. Немедленно проверьте данные';

  @override
  String get vaultErrorChangeMasterRolledBack =>
      'Не удалось изменить мастер-пароль, данные возвращены в прежнее состояние';

  @override
  String get vaultErrorBackupCorrupted =>
      'Файл резервной копии повреждён или не является поддерживаемой резервной копией';

  @override
  String get authLockBiometricReason =>
      'Подтвердите личность, чтобы разблокировать хранилище';

  @override
  String get settingsExportShareSubject => 'Резервная копия Keystow';

  @override
  String get vaultDetailOpenUrlFailed => 'Не удалось открыть эту ссылку';

  @override
  String get vaultEditLabelUrl => 'URL';

  @override
  String get vaultEditLabelTotp => 'TOTP';

  @override
  String get vaultEditLabelCvv => 'CVV';

  @override
  String get vaultTotpUnsupportedCode =>
      'Этот QR-код не поддерживается. Отсканируйте код TOTP для двухфакторной аутентификации.';

  @override
  String get catNameRequired => 'Введите название категории';

  @override
  String get catNameDuplicate => 'Категория с таким названием уже существует';

  @override
  String catDeleteFailed(String error) {
    return 'Не удалось удалить: $error';
  }

  @override
  String settingsBannerLastBackupFailed(String targets) {
    return '⚠ Последнее резервное копирование не удалось ($targets), поэтому недавние изменения могут не попасть в копию. Проверьте разрешение папки резервных копий или подключение к облаку, затем нажмите «Создать копию сейчас», чтобы повторить.';
  }

  @override
  String get settingsExportCsvNotIncluded =>
      'Карты, личные данные и записи из корзины не включаются, так как формат CSV Bitwarden их не поддерживает.';

  @override
  String get settingsBackupDirInsideApp =>
      'Нельзя использовать собственную папку приложения: резервные копии в ней удаляются при удалении приложения. Выберите iCloud Drive или другую папку в разделе «На iPhone».';

  @override
  String settingsImportInterrupted(int imported, int total) {
    return 'Импорт прерван автоблокировкой (импортировано строк: $imported из $total). Импортируйте тот же файл ещё раз, чтобы завершить; уже импортированные записи будут пропущены.';
  }

  @override
  String get settingsImportBackupInterrupted =>
      'Восстановление прервано автоблокировкой и не завершено. Импортируйте ещё раз.';

  @override
  String get vaultEditAddCustomField => 'Добавить своё поле';

  @override
  String get vaultEditCustomFieldNameHint => 'Название поля';

  @override
  String get vaultEditCustomFieldValueHint => 'Значение';

  @override
  String get vaultEditCustomFieldHide => 'Скрывать при просмотре';

  @override
  String get vaultEditExpMonthInvalid =>
      'Месяц окончания должен быть от 1 до 12';

  @override
  String get vaultEditExpYearInvalid =>
      'Год окончания должен состоять из 2 или 4 цифр';

  @override
  String get vaultEditKeyboardNext => 'Далее';

  @override
  String get vaultEditKeyboardDone => 'Готово';

  @override
  String get settingsRebindBiometricsDone =>
      'Биометрическая разблокировка настроена заново';

  @override
  String get bioPromptTitle => 'Подтвердите личность';

  @override
  String get bioPromptHint => 'Подтвердите биометрические данные';

  @override
  String get bioNotRecognized => 'Не распознано. Попробуйте ещё раз.';

  @override
  String get bioSuccess => 'Подтверждено';

  @override
  String get bioRequiredTitle => 'Требуется биометрия';

  @override
  String get bioScreenLockRequiredTitle => 'Требуется блокировка экрана';

  @override
  String get bioScreenLockSetupDescription =>
      'Сначала настройте блокировку экрана в настройках системы.';

  @override
  String get bioGoToSettings => 'Открыть настройки';

  @override
  String get bioGoToSettingsDescription =>
      'На этом устройстве не зарегистрированы биометрические данные. Добавьте их в настройках системы.';

  @override
  String get bioLockedOut =>
      'Слишком много неудачных попыток — биометрия заблокирована. Заблокируйте устройство и разблокируйте его код-паролем, чтобы снова ей пользоваться.';

  @override
  String get commonErrorGeneric => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get vaultErrorBackupWrongPassword => 'Неверный пароль резервной копии';

  @override
  String get vaultErrorBackupNewerVersion =>
      'Эта резервная копия создана более новой версией приложения. Сначала обновите приложение.';

  @override
  String get lockForgotPasswordLink => 'Забыли мастер-пароль?';

  @override
  String get lockForgotTitle => 'Вы забыли мастер-пароль';

  @override
  String get lockForgotNoRecoveryTitle =>
      'Мастер-пароль невозможно восстановить';

  @override
  String get lockForgotNoRecoveryBody =>
      'Мастер-пароль знаете только вы. Приложение не хранит и не выгружает его, а разработчик не может ни увидеть, ни сбросить его. Без него хранилище на этом устройстве открыть невозможно.';

  @override
  String lockForgotBiometricBody(String item) {
    return 'Если Keystow ещё открывается по лицу или отпечатку, сначала разблокируйте его, затем выберите в настройках «$item». Этот файл можно импортировать в новое хранилище. Не используйте зашифрованную копию: для неё нужен забытый мастер-пароль.';
  }

  @override
  String get lockForgotRestoreTitle =>
      'Можно стереть данные и восстановить их из резервной копии';

  @override
  String get lockForgotRestoreBody =>
      'Если у вас есть резервная копия, сотрите данные на этом устройстве (удалите и заново установите приложение; на Android можно также очистить данные приложения в настройках системы), создайте новое хранилище, а затем восстановите резервную копию. Всё, что есть на этом устройстве, но не попало в резервную копию, будет потеряно.';

  @override
  String get lockForgotRestoreIosBody =>
      'Если резервная копия лежит в папке Keystow в приложении «Файлы», сначала переместите её в другое место. При удалении приложения эта папка тоже удаляется.';

  @override
  String get lockForgotDesktopTitle =>
      'Можно создать новое хранилище и восстановить данные из резервной копии';

  @override
  String get lockForgotDesktopBody =>
      'На этом компьютере удаление приложения не стирает данные. Если у вас есть резервная копия, полностью закройте Keystow, переименуйте папку ниже и сохраните её. Не удаляйте её. Снова откройте Keystow, создайте новое хранилище и восстановите резервную копию. Всё, что не попало в копию, останется в переименованной папке на случай, если вы вспомните мастер-пароль.';

  @override
  String get lockForgotDesktopFolder => 'Папка с данными';

  @override
  String get lockForgotBackupTitle =>
      'Для восстановления копии нужен мастер-пароль, с которым она создана';

  @override
  String get lockForgotBackupBody =>
      'Резервная копия шифруется мастер-паролем, который действовал при её создании, и для восстановления нужен именно этот пароль. Если копия создана с забытым паролем, восстановить её тоже невозможно.';

  @override
  String get lockForgotBack => 'Назад к разблокировке';

  @override
  String get lockShowPassword => 'Показать пароль';

  @override
  String get lockHidePassword => 'Скрыть пароль';

  @override
  String get setupNoRecoveryTitle => 'Запомните мастер-пароль';

  @override
  String get setupNoRecoveryBody =>
      'Мастер-пароль невозможно восстановить или сбросить. Если вы его забудете, не откроются ни ваше хранилище, ни зашифрованные им резервные копии. Запишите его и храните в надёжном месте.';

  @override
  String get setupWeakTitle => 'Этот мастер-пароль слабый';

  @override
  String get setupWeakBody =>
      'Этот мастер-пароль легко подобрать: любой, кто получит ваше устройство или файл резервной копии, сможет перебирать пароли офлайн сколько угодно раз. Используйте не менее 12 символов — заглавные и строчные буквы, цифры и символы — или несколько случайных слов.';

  @override
  String get setupWeakUseAnyway => 'Всё равно использовать';

  @override
  String get setupWeakChange => 'Изменить';

  @override
  String get setupHaveBackup => 'Есть резервная копия? Восстановите её';

  @override
  String get appErrorTitle => 'Здесь что-то пошло не так';

  @override
  String get appErrorBody =>
      'Эту часть экрана не удалось показать. Вернитесь назад и попробуйте ещё раз; если ошибка повторяется, перезапустите приложение.';

  @override
  String get settingsLastBackupLocal => 'Последняя локальная копия';

  @override
  String get settingsLastBackupICloud => 'Последняя копия в iCloud';

  @override
  String get settingsLastBackupGDrive => 'Последняя копия в Google Drive';

  @override
  String get settingsLastBackupNever => 'Никогда';

  @override
  String get settingsBackupLocalFailed =>
      'Не удалось создать локальную копию. Проверьте разрешения папки резервных копий.';

  @override
  String get settingsBackupICloudFailed =>
      'Не удалось создать копию в iCloud. Проверьте вход в iCloud и свободное место.';

  @override
  String get settingsBackupGDriveFailed =>
      'Не удалось создать копию в Google Drive. Причину смотрите в строке Google Drive в настройках.';

  @override
  String get settingsBackupTargetLocal => 'локально';

  @override
  String get settingsBackupTargetSeparator => ', ';

  @override
  String get settingsBackupUpToDate =>
      'С момента последнего резервного копирования ничего не изменилось. Копия актуальна.';

  @override
  String get settingsBackupInProgress => 'Резервное копирование…';

  @override
  String get settingsGDriveSessionExpired =>
      'Выполнен выход. Нажмите, чтобы войти снова';

  @override
  String get settingsGDriveChecking => 'Проверка…';

  @override
  String settingsBackupAfterSetup(String setting, String result) {
    return '$setting. $result';
  }

  @override
  String restoreBackupInfo(String time, int count) {
    return 'Копия: $time\nЗаписей: $count';
  }

  @override
  String restoreBackupInfoTrash(int n) {
    return ' (в корзине: $n)';
  }

  @override
  String get restoreBackupTimeUnknown => 'время неизвестно';

  @override
  String get restoreWrongPasswordRetry =>
      'Неверный пароль. Введите мастер-пароль, который действовал при создании этой резервной копии.';

  @override
  String restoreFailedTitlesTitle(int n) {
    return 'Не удалось восстановить записей: $n';
  }

  @override
  String restoreFailedTitlesMore(int n) {
    return '…и ещё $n';
  }

  @override
  String get restoreTitle => 'Восстановление из резервной копии';

  @override
  String get restoreIntro =>
      'Выберите резервную копию для восстановления. Понадобится мастер-пароль, который действовал при создании копии.';

  @override
  String get restoreNoVaultTitle => 'Сначала создайте хранилище';

  @override
  String get restoreNoVaultAction => 'Задать мастер-пароль';

  @override
  String get restoreSectionLocal => 'Папка резервных копий';

  @override
  String get restoreSectionICloud => 'iCloud Drive';

  @override
  String get restoreEmpty => 'Резервные копии не найдены';

  @override
  String get restoreEmptyReinstallHint =>
      'Если вы переустановили приложение, прежние резервные копии остались на этом телефоне — просто Android не даёт приложению их показать. Нажмите «Выбрать другой файл копии…» ниже и выберите самый новый файл в «Загрузки › PasswordVault Backups».';

  @override
  String get restoreLoadFailed => 'Не удалось загрузить резервные копии';

  @override
  String get restoreSignInRequired =>
      'Войдите в Google Drive снова, чтобы увидеть копии';

  @override
  String get restoreGoogleSignIn =>
      'Войдите в Google, чтобы увидеть копии в Drive';

  @override
  String get restoreTapToSignIn => 'Нажмите, чтобы войти';

  @override
  String get restoreTapToRetry => 'Нажмите, чтобы повторить';

  @override
  String get restoreICloudEmptyHint =>
      'На новом или сброшенном телефоне iCloud может показать их не сразу. Нажмите, чтобы проверить снова';

  @override
  String get restoreICloudSignIn => 'Сначала войдите в iCloud';

  @override
  String get restoreICloudSignInHint =>
      'Войдите в iCloud и включите iCloud Drive в настройках iOS, затем вернитесь';

  @override
  String get restoreSwitchAccountTitle =>
      'Сохранять копии в этот аккаунт и дальше?';

  @override
  String restoreSwitchAccountContent(String email) {
    return '$email — не тот аккаунт, в который сохраняются автоматические копии. Если выбрать «Только восстановить», вы выйдете из него, когда закроете эту страницу. Автоматические копии останутся в прежнем аккаунте и возобновятся, только когда вы снова войдёте в него в настройках.';
  }

  @override
  String get restoreSwitchAccountKeep => 'Только восстановить';

  @override
  String get restoreSwitchAccountUse => 'Сохранять в этот аккаунт';

  @override
  String get restoreThisVault => 'Это хранилище';

  @override
  String get restoreOtherVault => 'Другое хранилище';

  @override
  String get restorePickFile => 'Выбрать другой файл копии…';

  @override
  String get restoreReadFailed => 'Не удалось прочитать эту резервную копию';

  @override
  String get settingsRestoreFromBackup => 'Восстановить из копии';

  @override
  String get settingsTimeoutImmediate => 'Сразу';

  @override
  String get settingsBiometricUnlock => 'Биометрическая разблокировка';

  @override
  String get settingsBiometricEnabled =>
      'Биометрическая разблокировка включена';

  @override
  String get settingsBiometricDisabled =>
      'Биометрическая разблокировка выключена';

  @override
  String get settingsBiometricWeakFace =>
      'Распознавание лица на этом телефоне имеет низкий уровень защиты, поэтому его нельзя использовать для разблокировки и автозаполнения. Добавьте отпечаток пальца в настройках системы.';

  @override
  String get settingsAllowScreenshots => 'Разрешить снимки экрана';

  @override
  String get settingsAllowScreenshotsDetail =>
      'Если выключено, приложение не попадёт на снимки экрана и в записи экрана';

  @override
  String get settingsAutofill => 'Автозаполнение';

  @override
  String get settingsAutofillOn => 'Вкл.';

  @override
  String get settingsAutofillOff => 'Выкл.';

  @override
  String get settingsAutofillCopyCode => 'Копировать код проверки';

  @override
  String get settingsAutofillCopyCodeDetail =>
      'Копирует текущий код логина, когда автозаполнение подставляет его пароль';

  @override
  String get settingsAutofillDialogTitle => 'Автозаполнение паролей';

  @override
  String get settingsAutofillStatusOn =>
      'Это приложение — ваш сервис автозаполнения.';

  @override
  String get settingsAutofillStatusOff =>
      'Это приложение ещё не выбрано сервисом автозаполнения. Выберите его в настройках системы.';

  @override
  String get settingsAutofillRequirements =>
      'Перед использованием:\n1. Включите здесь, в настройках, биометрическую разблокировку — она понадобится для подтверждения перед заполнением.\n2. Для приложения (не сайта) добавьте в запись его адрес в виде androidapp://имя пакета, например androidapp://com.example.app.\n3. В Chrome откройте «Настройки › Сервисы автозаполнения» и выберите «Автозаполнение с помощью другого сервиса».\n\nЕсли страница помечает поле для кода проверки, Keystow может заполнить и код.';

  @override
  String get settingsAutofillStatusOnIos =>
      'Keystow включён в разделе «Автозаполнение и пароли».';

  @override
  String get settingsAutofillStatusOffIos =>
      'Ещё не включено. Откройте «Настройки › Основные › Автозаполнение и пароли» и включите Keystow.';

  @override
  String get settingsAutofillRequirementsIos =>
      'Как пользоваться: в форме входа в Safari или другом приложении нажмите подсказку над клавиатурой или нажмите «Пароли» и выберите Keystow, затем разблокируйте с помощью Face ID или мастер-пароля.\nДобавьте адрес сайта в логин, чтобы он появлялся в подсказках на этом сайте.\nВ iOS 18 и новее Keystow также может заполнять коды проверки для логинов, у которых они есть.';

  @override
  String get settingsAutofillOpenSettings => 'Открыть настройки системы';

  @override
  String get settingsExportBackupNote =>
      'Эта резервная копия защищена вашим текущим мастер-паролем. Для её восстановления понадобится этот пароль — даже если позже вы измените мастер-пароль.';

  @override
  String get settingsExportBackupContinue => 'Экспортировать';

  @override
  String get settingsBackupInAppFolderTitle =>
      'Резервная копия лежит в папке Keystow';

  @override
  String get settingsBackupInAppFolderContent =>
      'При удалении приложения эта папка тоже удаляется. Переместите копию в другое место в приложении «Файлы».';

  @override
  String get settingsBackupInAppFolderOk => 'ОК';

  @override
  String get settingsChangePwdSuccessOldBackups =>
      'Мастер-пароль изменён. Для восстановления резервных копий, созданных до этого момента, по-прежнему нужен старый пароль.';

  @override
  String get settingsImportCsv => 'Импорт из другого менеджера паролей';

  @override
  String get settingsImportCsvSources =>
      'Экспорт из Bitwarden, 1Password, KeePass, LastPass, Enpass, Chrome, Safari и других';

  @override
  String get settingsImportCsvUnrecognized =>
      'Этот файл не распознан. Поддерживаются: Bitwarden (CSV или JSON, в том числе JSON с паролем); 1Password (.1pux или CSV); KeePass / KeePassXC (.kdbx, XML или CSV); Enpass (JSON); Dashlane (экспортированный zip или его CSV-файлы), а также экспорт в CSV из LastPass, Proton Pass, NordPass, RoboForm, Chrome, Edge, Firefox и Safari.';

  @override
  String get settingsImportEncryptedFile =>
      'Этот экспорт Bitwarden зашифрован ключом вашей учётной записи, и открыть его может только эта учётная запись Bitwarden. Экспортируйте из Bitwarden заново в формате .json или в зашифрованном .json с паролем файла.';

  @override
  String get settingsImportFilePasswordBitwarden =>
      'Введите пароль файла экспорта';

  @override
  String get settingsImportFilePasswordKeePass =>
      'Введите мастер-пароль KeePass';

  @override
  String get settingsImportFilePasswordLabel => 'Пароль файла';

  @override
  String get settingsImportFileWrongPassword =>
      'Неверный пароль. Попробуйте ещё раз.';

  @override
  String get settingsImportKeePassWrongPassword =>
      'Неверный мастер-пароль или ключевой файл. Попробуйте ещё раз.';

  @override
  String get settingsImportKeyFile => 'Ключевой файл';

  @override
  String get settingsImportKeyFileNone => 'Нет (необязательно)';

  @override
  String get settingsImportKeyFileChoose => 'Выбрать';

  @override
  String get settingsImportKeyFileRemove => 'Не использовать ключевой файл';

  @override
  String settingsImportUnsupportedFile(String detail) {
    return 'Этот файл использует версию или способ шифрования, которые пока не поддерживаются ($detail). Экспортируйте его в XML или CSV из исходного приложения и импортируйте этот файл.';
  }

  @override
  String get settingsBackupDirNotWritable =>
      'В эту папку нельзя записать. Выберите другую.';

  @override
  String get settingsIosStopLocalBackup =>
      'Больше не сохранять копии в эту папку';

  @override
  String get settingsIosStopLocalBackupTitle =>
      'Остановить локальное копирование?';

  @override
  String get settingsIosStopLocalBackupContent =>
      'Автоматические резервные копии больше не будут записываться в эту папку. Уже имеющиеся там файлы копий сохранятся.';

  @override
  String get settingsIosStopLocalBackupNoCloud =>
      'Резервное копирование в облако выключено, поэтому автоматическое копирование остановится, пока вы не настроите его снова.';

  @override
  String get settingsIosStopLocalBackupConfirm => 'Остановить';

  @override
  String get settingsIosLocalBackupStopped =>
      'Копирование в эту папку остановлено. Резервное копирование в облако продолжается';

  @override
  String get settingsLicenses => 'Лицензии открытого ПО';

  @override
  String get settingsFeedback => 'Обратная связь';

  @override
  String get settingsPrivacyPolicy => 'Политика конфиденциальности';

  @override
  String get settingsComingSoon => 'Скоро';

  @override
  String get settingsOpenLinkFailed => 'Не удалось открыть ссылку';

  @override
  String get vaultDetailSectionPasswordHistory => 'История паролей';

  @override
  String vaultDetailPasswordHistoryShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Показать $count прежнего пароля',
      many: 'Показать $count прежних паролей',
      few: 'Показать $count прежних пароля',
      one: 'Показать $count прежний пароль',
    );
    return '$_temp0';
  }

  @override
  String get vaultDetailPasswordHistoryHide => 'Скрыть прежние пароли';

  @override
  String vaultDetailPasswordHistoryEntry(String date) {
    return 'Заменён: $date';
  }

  @override
  String get vaultListQuickCopyCopyTotpCode => 'Скопировать код проверки';

  @override
  String get vaultListQuickCopyLabelTotpCode => 'Код проверки';

  @override
  String get vaultListEmptyRestoreHint =>
      'Есть резервная копия? Восстановите её';

  @override
  String vaultHealthReusedGroup(int count) {
    return 'Записей с этим паролем: $count';
  }

  @override
  String get vaultTotpPermissionDeniedTitle => 'Доступ к камере выключен';

  @override
  String get vaultTotpPermissionDeniedBody =>
      'Для сканирования нужна камера. Разрешите этому приложению доступ к камере в настройках системы или введите ключ вручную.';

  @override
  String get vaultTotpCameraErrorTitle => 'Камера недоступна';

  @override
  String get vaultTotpCameraErrorBody =>
      'Не удалось запустить камеру. Можно ввести ключ вручную.';

  @override
  String get vaultTotpOpenSettings => 'Открыть настройки';

  @override
  String get vaultTotpOpenSettingsFailed =>
      'Не удалось открыть настройки системы. Включите там доступ к камере для этого приложения.';

  @override
  String get vaultA11yShow => 'Показать';

  @override
  String get vaultA11yHide => 'Скрыть';

  @override
  String get vaultA11yOpenUrl => 'Открыть сайт';

  @override
  String get vaultA11yFavorite => 'Добавить в избранное';

  @override
  String get vaultA11yUnfavorite => 'Убрать из избранного';

  @override
  String get vaultA11ySearch => 'Поиск';

  @override
  String get vaultA11yLock => 'Заблокировать хранилище';

  @override
  String get vaultA11yBack => 'Назад';

  @override
  String get vaultA11yGeneratePassword => 'Сгенерировать пароль';

  @override
  String get vaultA11yNewItem => 'Новая запись';

  @override
  String get vaultA11yScanQr => 'Сканировать QR-код';

  @override
  String get vaultA11yRemove => 'Удалить';

  @override
  String get catA11yReorder => 'Перетащите, чтобы изменить порядок';

  @override
  String vaultListBackupFailingBanner(int count) {
    return 'Неудачных попыток резервного копирования подряд: $count. Нажмите, чтобы проверить.';
  }

  @override
  String vaultListSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Поиск по $count записи',
      many: 'Поиск по $count записям',
      few: 'Поиск по $count записям',
      one: 'Поиск по $count записи',
      zero: 'Поиск',
    );
    return '$_temp0';
  }

  @override
  String get vaultListFilterFavorites => 'Избранное';

  @override
  String vaultListHealthWeak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count слабого пароля',
      many: '$count слабых паролей',
      few: '$count слабых пароля',
      one: '$count слабый пароль',
    );
    return '$_temp0';
  }

  @override
  String vaultListHealthReused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count группы повторяющихся паролей',
      many: '$count групп повторяющихся паролей',
      few: '$count группы повторяющихся паролей',
      one: '$count группа повторяющихся паролей',
    );
    return '$_temp0';
  }

  @override
  String get vaultListRecentlyUsed => 'Недавно использованные';

  @override
  String vaultA11yCopyPasswordOf(String title) {
    return 'Скопировать пароль для «$title»';
  }

  @override
  String get vaultA11ySort => 'Сортировка';

  @override
  String get vaultA11yRefresh => 'Обновить';

  @override
  String get vaultDetailTotpCode => 'Код проверки';

  @override
  String get settingsSectionVault => 'Хранилище';

  @override
  String get settingsSectionBackupSync => 'Резервные копии';

  @override
  String get settingsBackupLocalGroup => 'На этом устройстве';

  @override
  String get settingsBackupCloudGroup => 'Облако';

  @override
  String get settingsDataTransfer => 'Импорт и экспорт';

  @override
  String get genA11yHistory => 'История генерации';

  @override
  String get settingsAppearance => 'Оформление';

  @override
  String get appearanceTitle => 'Оформление';

  @override
  String get themeModeSystem => 'Как в системе';

  @override
  String get themeModeLight => 'Светлое';

  @override
  String get themeModeDark => 'Тёмное';

  @override
  String syncJoin(String a, String b) {
    return '$a, $b';
  }

  @override
  String get syncNameSeparator => ', ';

  @override
  String syncTimeToday(String time) {
    return 'сегодня $time';
  }

  @override
  String syncTimeYesterday(String time) {
    return 'вчера $time';
  }

  @override
  String get syncedJustNow => 'только что синхронизировано';

  @override
  String get syncLinkOffline => 'Не в этой сети';

  @override
  String get syncLinkConnecting => 'Подключение';

  @override
  String get syncLinkConnected => 'Подключено';

  @override
  String get syncLinkPeerLocked => 'Заблокировано';

  @override
  String get syncLinkPeerTooOld => 'Там нужно обновить Keystow';

  @override
  String get syncLinkSelfTooOld => 'Обновите Keystow на этом устройстве';

  @override
  String get syncLinkSyncing => 'Синхронизация';

  @override
  String syncHintPeerLocked(String name) {
    return '$name: заблокировано. Синхронизация продолжится после разблокировки.';
  }

  @override
  String syncHintPeerTooOld(String name) {
    return '$name: обновите Keystow на этом устройстве до последней версии.';
  }

  @override
  String get syncHintSelfTooOld =>
      'Обновите Keystow на этом устройстве до последней версии.';

  @override
  String syncHintOffline(String name) {
    return 'Не удалось найти $name. Оба устройства должны быть в одной сети Wi-Fi.';
  }

  @override
  String get syncUnnamedDevice => 'Другое устройство';

  @override
  String get syncErrBadCodeTitle => 'Это не код для создания пары';

  @override
  String get syncErrBadCodeBody =>
      'Отсканируйте QR-код, который показывает Keystow на другом устройстве.';

  @override
  String get syncErrExpiredTitle => 'Срок действия QR-кода истёк';

  @override
  String get syncErrExpiredBody =>
      'QR-код действует 2 минуты, и использовать его можно только один раз. Создайте новый на другом устройстве и отсканируйте его.';

  @override
  String syncErrUnreachableTitle(String name) {
    return '$name: нет связи';
  }

  @override
  String get syncErrUnreachableBody =>
      'Оба устройства должны быть в одной сети Wi-Fi. Гостевые сети часто изолируют устройства друг от друга, попробуйте другую сеть.';

  @override
  String get syncErrRejectedTitle => 'Создание пары отменено';

  @override
  String syncErrRejectedBody(String name) {
    return '$name: нет подтверждения или не пройдена проверка личности. Никакие данные не передавались.';
  }

  @override
  String get syncErrNotMergedTitle => 'Объединение не выполнено';

  @override
  String syncErrNotMergedBody(String name) {
    return '$name: отменено или соединение прервалось. Данные, переданные для предпросмотра, не сохранены, оба хранилища не изменились.';
  }

  @override
  String get syncErrPeerTooOldTitle =>
      'На другом устройстве устаревшая версия Keystow';

  @override
  String get syncErrSelfTooOldTitle =>
      'На этом устройстве устаревшая версия Keystow';

  @override
  String get syncErrNoPermissionTitle => 'Нет доступа к локальной сети';

  @override
  String get syncErrNoPermissionBody =>
      'Он нужен Keystow, чтобы находить другие ваши устройства в той же сети Wi-Fi. Включите его в настройках системы.';

  @override
  String get syncErrFailedTitle => 'Не удалось создать пару';

  @override
  String get syncErrFailedBody =>
      'Что-то пошло не так. Хранилище не изменилось. Попробуйте ещё раз.';

  @override
  String get syncSendTooLong => 'Текст слишком длинный, максимум 100 КБ';

  @override
  String get syncSendEmpty => 'В буфере обмена нет текста';

  @override
  String get syncSendOffline => 'Не отправлено, другое устройство не в сети';

  @override
  String get syncTitle => 'Устройства и синхронизация';

  @override
  String get syncNow => 'Синхронизировать';

  @override
  String get syncNowFailed => 'Не удалось синхронизировать. Попробуйте ещё раз';

  @override
  String get syncNowDone => 'Синхронизировано';

  @override
  String get syncOtherDevices => 'Другие устройства';

  @override
  String get syncPairedDevices => 'Устройства в паре';

  @override
  String get syncClipboard => 'Буфер обмена';

  @override
  String syncClipboardOnWith(String names) {
    return 'Включено: $names';
  }

  @override
  String get syncClipboardOnNone => 'Включено, устройство не выбрано';

  @override
  String get syncClipboardOff => 'Выключено';

  @override
  String get syncHowTitle => 'Как это работает';

  @override
  String get syncHowBody =>
      'Подключите оба устройства к одной сети Wi-Fi, откройте и разблокируйте Keystow на каждом. Они синхронизируются автоматически. Данные шифруются и передаются напрямую, никогда не через сервер.';

  @override
  String get syncScanToPair => 'Создать пару по QR-коду';

  @override
  String get syncShowMyCode => 'Показать QR-код этого телефона';

  @override
  String syncConflictsBanner(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n записи изменено на обоих устройствах',
      many: '$n записей изменено на обоих устройствах',
      few: '$n записи изменены на обоих устройствах',
      one: '$n запись изменена на обоих устройствах',
    );
    return '$_temp0';
  }

  @override
  String get syncEmptyTitle => 'Синхронизация с компьютером';

  @override
  String get syncEmptyBody =>
      'Хранилище и буфер обмена синхронизируются напрямую в одной сети Wi-Fi. Данные шифруются и никогда не проходят через сервер.';

  @override
  String get syncEmptyStep1 => 'Установите Keystow на компьютер';

  @override
  String get syncEmptyStep1Body =>
      'Компьютер и телефон должны быть в одной сети Wi-Fi';

  @override
  String get syncEmptyStep2Body => 'На компьютере появится QR-код';

  @override
  String get syncEmptyStep3 => 'Отсканируйте его этим телефоном';

  @override
  String get syncEmptyStep3Body =>
      'Так же можно создать пару с другим телефоном';

  @override
  String get syncUndoTitle => 'Отменить первое объединение';

  @override
  String get syncUndoConfirm => 'Отменить объединение';

  @override
  String get syncUndoDone =>
      'Объединение отменено. Хранилище вернулось к прежнему состоянию';

  @override
  String get syncPausedTitle => 'Синхронизация приостановлена';

  @override
  String get syncPausedBody =>
      'Вы только что восстановили хранилище из резервной копии. Выберите, нужно ли изменить и другие устройства.';

  @override
  String get syncPausedPush => 'Обновить и другие устройства';

  @override
  String get syncPausedPushConfirm => 'Обновить';

  @override
  String get syncPausedOnlyHere => 'Восстановить только это устройство';

  @override
  String get syncPausedOnlyHereBody =>
      'Все пары будут разорваны, другие устройства останутся без изменений. Чтобы синхронизировать снова, нужно будет заново создать пары.';

  @override
  String get syncPausedOnlyHereConfirm => 'Разорвать пары';

  @override
  String get syncProblemUnavailable =>
      'Сейчас синхронизация недоступна. Закройте Keystow и откройте снова. Если не поможет, перезагрузите устройство.';

  @override
  String get syncOpenSettings => 'Открыть настройки';

  @override
  String get syncOpenSettingsFailed =>
      'Не удалось открыть настройки системы. Откройте их сами и найдите Keystow';

  @override
  String get syncDeviceTitle => 'Устройство';

  @override
  String get syncConnect => 'Подключиться';

  @override
  String get syncRename => 'Имя';

  @override
  String get syncRenameTitle => 'Переименовать';

  @override
  String get syncRenameNote =>
      'Изменится только имя, которое видно на этом устройстве.';

  @override
  String get syncVaultSwitch => 'Синхронизировать хранилище';

  @override
  String get syncVaultSwitchBody => 'Записи, категории, значки и корзина';

  @override
  String get syncClipboardSwitch => 'Синхронизировать буфер обмена';

  @override
  String get syncClipboardSwitchBody =>
      'Отправка и получение текста, пока открыт Keystow';

  @override
  String get syncLastSync => 'Последняя синхронизация';

  @override
  String get syncLastSyncNever => 'Ещё не синхронизировалось';

  @override
  String syncLastSyncCounts(int received, int sent) {
    return 'Изменений получено: $received, отправлено: $sent';
  }

  @override
  String get syncPairedAt => 'Пара создана';

  @override
  String syncPairedOn(String date) {
    return 'Пара создана $date';
  }

  @override
  String syncNamePaired(String name, String date) {
    return '$name (пара создана $date)';
  }

  @override
  String get syncPairedAtBody =>
      'Соединение зашифровано, подлинность устройства проверяется каждый раз';

  @override
  String get syncRemoveNote =>
      'После удаления синхронизация прекратится. Данные, которые уже есть на том устройстве, не удаляются.';

  @override
  String get syncRemove => 'Удалить устройство';

  @override
  String syncRemoveTitle(String name) {
    return 'Удалить $name?';
  }

  @override
  String get syncRemoveConfirm => 'Удалить';

  @override
  String get syncTroubleLink => 'Не подключается?';

  @override
  String syncedAt(String time) {
    return 'синхронизировано: $time';
  }

  @override
  String syncedAgo(String time) {
    return 'синхронизировано $time';
  }

  @override
  String get syncScanTitle => 'Сканировать код';

  @override
  String get syncScanHint =>
      'Наведите камеру на QR-код, который показывает Keystow на другом устройстве';

  @override
  String get syncScanCameraDenied =>
      'Для сканирования нужна камера. Разрешите Keystow доступ к камере в настройках системы.';

  @override
  String get syncScanCameraError =>
      'Не удалось запустить камеру. Можно показать QR-код на этом телефоне и отсканировать его другим телефоном.';

  @override
  String get syncTorch => 'Фонарик';

  @override
  String get syncPairTitle => 'Создать пару';

  @override
  String get syncPairConnecting => 'Подключение';

  @override
  String syncPairConnectingTo(String name) {
    return 'Подключение к $name';
  }

  @override
  String get syncPairKeepOpen =>
      'Не закрывайте Keystow ни на одном из устройств.';

  @override
  String get syncPairTargetComputer => 'Компьютер для создания пары';

  @override
  String get syncPairTargetPhone => 'Телефон для создания пары';

  @override
  String get syncPairAfter => 'После создания пары';

  @override
  String get syncPairMergeTitle => 'Хранилища обоих устройств будут объединены';

  @override
  String get syncPairMergeBody =>
      'Затем изменения синхронизируются со всеми устройствами в паре';

  @override
  String get syncPairMasterTitle => 'У каждого устройства свой мастер-пароль';

  @override
  String get syncPairMasterBody =>
      'Смена мастер-пароля на одном устройстве не влияет на другое';

  @override
  String get syncPairSecureTitle => 'Передача всегда зашифрована';

  @override
  String get syncPairSecureBody =>
      'Другие люди в той же сети Wi-Fi ничего не увидят';

  @override
  String get syncPairSameCode => 'На другом устройстве должно быть то же число';

  @override
  String get syncPairConfirmFace => 'Подтвердить с Face ID';

  @override
  String get syncPairConfirmTouch => 'Подтвердить с Touch ID';

  @override
  String get syncPairConfirmBiometric => 'Подтвердить личность и создать пару';

  @override
  String get syncPairConfirmPassword => 'Подтвердить мастер-паролем';

  @override
  String syncPairReason(String name) {
    return 'Подтвердите личность, чтобы синхронизировать хранилище с $name';
  }

  @override
  String get syncPairNotVerified => 'Личность не подтверждена, пара не создана';

  @override
  String get syncPairCodeTitle => 'Числа совпадают?';

  @override
  String syncPairCodeBody(String name) {
    return '$name тоже показывает 6 цифр. Продолжайте, только если они совпадают.';
  }

  @override
  String get syncPairCodeSame => 'Совпадают, подтвердить';

  @override
  String get syncPairCodeDifferent => 'Не совпадают';

  @override
  String syncPairWaiting(String name) {
    return 'Ожидание $name';
  }

  @override
  String get syncPairWaitingBody => 'Подтвердите на том устройстве.';

  @override
  String get syncMerging => 'Объединение';

  @override
  String syncMergingBody(String name) {
    return 'Хранилище объединяется с хранилищем на $name. Это не займёт много времени. Не закрывайте Keystow.';
  }

  @override
  String syncDoneTitle(String name) {
    return 'Пара с $name создана';
  }

  @override
  String get syncDoneBody =>
      'Теперь устройства будут синхронизироваться автоматически, когда они в одной сети Wi-Fi и Keystow открыт на обоих. Отменить это объединение можно в разделе «Устройства и синхронизация» в течение 7 дней.';

  @override
  String get syncPairRescan => 'Сканировать снова';

  @override
  String get syncPairNewCode => 'Новый QR-код';

  @override
  String get syncShowCodeTitle => 'Отсканируйте другим телефоном';

  @override
  String get syncShowCodeBody =>
      'На другом телефоне откройте Keystow, перейдите в раздел «Устройства и синхронизация» и нажмите «Создать пару по QR-коду».';

  @override
  String syncShowCodeLeft(String time) {
    return 'Действителен ещё $time, только для одного раза';
  }

  @override
  String get syncShowCodeA11y => 'QR-код для создания пары';

  @override
  String get syncMergeTitle => 'Объединение хранилищ';

  @override
  String syncMergeSummary(int local, String name, int remote, int total) {
    return 'Записей: $local на телефоне, $remote на $name. После объединения на обоих будет $total.';
  }

  @override
  String get syncMergeGainPhone => 'Новые на телефоне';

  @override
  String get syncMergeGainComputer => 'Новые на компьютере';

  @override
  String get syncMergeGainPeer => 'Новые на другом устройстве';

  @override
  String get syncMergeSame => 'Совпадают, одна копия';

  @override
  String get syncMergeSimilar => 'Возможные дубликаты';

  @override
  String syncMergeSimilarCount(int n) {
    return '$n, все сохранятся';
  }

  @override
  String get syncMergeRemoved => 'Удалено на одном устройстве';

  @override
  String get syncMergeRemovedBody =>
      'Удалённые записи попадут в корзину на обоих устройствах. Их можно восстановить в течение 30 дней.';

  @override
  String get syncMergeRemovedPhone => 'Удалено на этом телефоне';

  @override
  String get syncMergeRemovedComputer => 'Удалено на этом компьютере';

  @override
  String syncMergeRemovedPeer(String name) {
    return 'Удалено на $name';
  }

  @override
  String get syncMergeKeep => 'Оставить';

  @override
  String get syncMergeDiffPassword => 'другой пароль';

  @override
  String get syncMergeDiffWebsite => 'другой сайт';

  @override
  String get syncMergeDiffUsername => 'другое имя пользователя';

  @override
  String get syncMergeSnapshot =>
      'Перед объединением каждое устройство сохранит моментальную копию. Отменить объединение можно в течение 7 дней.';

  @override
  String get syncMergeStart => 'Объединить';

  @override
  String get syncMergeLater => 'Не сейчас';

  @override
  String get syncClipToComputer => 'Отправить на компьютер';

  @override
  String get syncClipToPhone => 'Отправить на телефон';

  @override
  String get syncClipToDevices => 'Отправить на другие устройства';

  @override
  String get syncClipToHint =>
      'Затем вставьте текст на том устройстве. Через 30 секунд он очистится';

  @override
  String get syncClipToComputerHint =>
      'Затем вставьте текст на компьютере. Через 30 секунд он очистится';

  @override
  String get syncClipAllDevices => 'Все устройства в сети';

  @override
  String get syncClipPick => 'Куда отправить';

  @override
  String get syncClipPasteSend => 'Вставить и отправить';

  @override
  String get syncClipRecent => 'Недавние';

  @override
  String get syncClipRecentNote => 'Очищается при блокировке';

  @override
  String get syncClipRecentEmpty => 'Здесь пока пусто';

  @override
  String get syncClipClear => 'Очистить историю';

  @override
  String get syncClipThisPhone => 'Этот телефон';

  @override
  String get syncClipCopied => 'Скопировано';

  @override
  String get syncClipLimit =>
      'Отправлять и получать текст можно, только пока Keystow открыт. Это ограничение системы телефона.';

  @override
  String get syncClipSwitch => 'Синхронизация буфера обмена';

  @override
  String get syncClipOffTitle =>
      'Передача текста между компьютером и телефоном';

  @override
  String get syncClipOffBody =>
      'Текст, скопированный на компьютере, придёт на телефон, когда на нём открыт Keystow. Нажмите на текст, чтобы скопировать его. На телефоне нажмите «Вставить и отправить», и текст можно сразу вставить на компьютере.';

  @override
  String get syncClipOffPrivacy =>
      'Данные передаются в зашифрованном виде и только между устройствами в паре, никогда не через сервер. Содержимое, которое другие менеджеры паролей помечают как скрытое, не отправляется автоматически.';

  @override
  String get syncClipChoose => 'Синхронизировать с';

  @override
  String get syncClipNoPeer =>
      'Чтобы отправлять и получать текст, сначала создайте пару с устройством.';

  @override
  String get syncSendTitle => 'Отправить на другое устройство';

  @override
  String get syncSendBody =>
      'Сразу вставьте на другом устройстве. Через 30 секунд данные автоматически очистятся.';

  @override
  String get syncSendPassword => 'Пароль';

  @override
  String get syncSendCode => 'Код проверки';

  @override
  String get syncSendUsername => 'Имя пользователя';

  @override
  String get syncSend => 'Отправить';

  @override
  String syncSendTo(String name) {
    return 'Отправить на $name';
  }

  @override
  String syncSendDone(String name) {
    return 'Отправлено на $name, очистится через 30 секунд';
  }

  @override
  String get syncSendNothing =>
      'В этой записи нет пароля, кода проверки или имени пользователя, которые можно отправить.';

  @override
  String get syncSendNoPeer => 'Устройств в паре пока нет.';

  @override
  String get syncClose => 'Закрыть';

  @override
  String get syncTroubleComputer => 'Нет связи с компьютером';

  @override
  String get syncTroublePhone => 'Нет связи с телефоном';

  @override
  String syncTroubleNotFound(String name) {
    return 'Не удалось найти $name';
  }

  @override
  String get syncTroubleSteps => 'Проверьте по порядку:';

  @override
  String get syncTroubleWifi => 'Подключитесь к одной сети Wi-Fi';

  @override
  String get syncTroubleWifiBody =>
      'Гостевые сети часто изолируют устройства друг от друга';

  @override
  String get syncTroubleOpenComputer =>
      'Откройте и разблокируйте Keystow на компьютере';

  @override
  String get syncTroubleOpenComputerBody => 'Во сне компьютер не подключается';

  @override
  String get syncTroubleOpenPhone =>
      'Откройте и разблокируйте Keystow на другом телефоне';

  @override
  String get syncTroubleOpenPhoneBody =>
      'При переходе в другое приложение связь прервётся';

  @override
  String get syncTroublePermission => 'Разрешите доступ к локальной сети';

  @override
  String get syncTroublePermissionBody =>
      'В настройках системы найдите Keystow и включите доступ';

  @override
  String get syncTroubleRetry => 'Искать снова';

  @override
  String get syncTroubleManualComputer => 'Ввести адрес компьютера';

  @override
  String get syncTroubleManualPhone => 'Ввести адрес телефона';

  @override
  String syncTroubleStillNot(String name) {
    return '$name всё ещё не удаётся найти';
  }

  @override
  String syncTroubleFound(String name) {
    return 'Подключено к $name';
  }

  @override
  String get syncAddressLabel => 'Адрес';

  @override
  String get syncAddressHint => 'Например, 192.168.1.8';

  @override
  String get syncAddressBody =>
      'Его можно найти в настройках сети на том устройстве.';

  @override
  String get syncAddressInvalid =>
      'Неверный формат адреса. Введите, например, 192.168.1.8 или 192.168.1.8:51234';

  @override
  String get syncAddressFailed =>
      'Не удалось подключиться к этому адресу. Проверьте его и попробуйте ещё раз';

  @override
  String get syncDesktopAdd => 'Добавить';

  @override
  String get syncDesktopIntro =>
      'Прямая синхронизация по локальной сети, без сервера.';

  @override
  String get syncDesktopThisComputer => 'Этот компьютер';

  @override
  String get syncDesktopPaired => 'В паре';

  @override
  String get syncDesktopNearby => 'Компьютеры рядом';

  @override
  String get syncDesktopNotPaired => 'Пара ещё не создана';

  @override
  String syncDesktopItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n записи',
      many: '$n записей',
      few: '$n записи',
      one: '$n запись',
    );
    return '$_temp0';
  }

  @override
  String syncDesktopClipOn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Включено, $n устройства',
      many: 'Включено, $n устройств',
      few: 'Включено, $n устройства',
      one: 'Включено, $n устройство',
    );
    return '$_temp0';
  }

  @override
  String get syncDesktopClipHintPhone =>
      'Скопированный здесь текст придёт на телефон, когда на нём открыт Keystow';

  @override
  String get syncDesktopClipHintComputer =>
      'Скопируйте на одном компьютере и сразу вставьте на другом';

  @override
  String get syncDesktopClipNeedsMain =>
      'Заработает, когда вы включите параметр «Синхронизация буфера обмена» слева';

  @override
  String get syncDesktopSelfNameNote =>
      'Это имя видно на других ваших устройствах.';

  @override
  String get syncDesktopTroubleComputer =>
      'Откройте и разблокируйте Keystow на другом компьютере';

  @override
  String get syncDesktopTroublePhone =>
      'Откройте и разблокируйте Keystow на телефоне';

  @override
  String get syncDesktopAddPhone => 'Добавить телефон';

  @override
  String get syncDesktopAddPhoneSub => 'Отсканируйте код в Keystow на телефоне';

  @override
  String get syncDesktopStep1 => 'Откройте Keystow на телефоне';

  @override
  String get syncDesktopStep2 =>
      'Откройте «Настройки» и выберите «Устройства и синхронизация»';

  @override
  String get syncDesktopStep3 =>
      'Нажмите «Создать пару по QR-коду» и наведите камеру на QR-код';

  @override
  String syncDesktopCodeLeft(String time) {
    return 'QR-код действителен ещё $time, использовать его можно только один раз.';
  }

  @override
  String get syncDesktopCodeExpired => 'Срок действия QR-кода истёк';

  @override
  String get syncDesktopNewCode => 'Новый код';

  @override
  String syncDesktopPairWith(String name) {
    return 'Создать пару с $name';
  }

  @override
  String get syncDesktopPairWithSub =>
      'Продолжайте, только если на обоих компьютерах одинаковое число';

  @override
  String syncDesktopPairCheck(String name, String different) {
    return 'Посмотрите на экран $name. Если числа разные, другое устройство выдаёт себя за него. В этом случае нажмите «$different».';
  }

  @override
  String get syncDesktopSameTouch => 'Совпадают, подтвердить с Touch ID';

  @override
  String get syncDesktopSamePassword => 'Совпадают, ввести мастер-пароль';

  @override
  String syncDesktopMergeSummary(
      int local, String name, int remote, int total) {
    return 'Записей: $local на этом компьютере, $remote на $name. После объединения на обоих будет $total.';
  }

  @override
  String get syncDesktopMergeGainSelf => 'Новые на этом компьютере';

  @override
  String get syncDesktopDoneBody =>
      'Теперь устройства будут синхронизироваться автоматически, когда они в одной сети Wi-Fi, а Keystow открыт и разблокирован на обоих. Отменить это объединение можно в разделе «Устройства» в течение 7 дней.';

  @override
  String get syncDesktopRetry => 'Повторить';

  @override
  String get syncDesktopClipSub =>
      'Копируйте на одном устройстве, вставляйте на другом';

  @override
  String get syncDesktopClipMainHint =>
      'Между компьютерами — автоматически, на телефоне — пока открыт Keystow';

  @override
  String get syncDesktopClipSkip => 'Пропускать скрытое содержимое';

  @override
  String get syncDesktopClipSkipHint =>
      'Пропускается только содержимое, помеченное как скрытое. Некоторые менеджеры паролей его не помечают, и скопированные из них пароли всё равно отправляются.';

  @override
  String get syncDesktopClipFooter =>
      'Только текст. История хранится лишь в оперативной памяти, не более 20 фрагментов.';

  @override
  String get syncDesktopClipBlocked =>
      'Система не даёт Keystow читать буфер обмена';

  @override
  String get syncDesktopClipBlockedBody =>
      'В разделе «Системные настройки › Конфиденциальность и безопасность › Вставка из других приложений» выберите для Keystow вариант «Разрешить».';

  @override
  String syncDesktopClipNoDevice(String toggle) {
    return 'Пока ни одно устройство её не использует. Выберите устройство в паре и включите параметр «$toggle».';
  }

  @override
  String get syncDesktopOpenSettings => 'Открыть Системные настройки';

  @override
  String get syncDesktopConflictTitle => 'Изменено на обоих';

  @override
  String get syncDesktopConflictSub => 'Изменено на обоих устройствах';

  @override
  String get syncDesktopConflictSubLong =>
      'Запись изменили на обоих устройствах, пока они были отключены друг от друга';

  @override
  String get syncDesktopConflictIntro =>
      'Пока используется более поздняя версия. Показаны только различия:';

  @override
  String syncDesktopConflictCurrent(String time) {
    return '$time, текущая';
  }

  @override
  String get syncDesktopConflictKeep => 'Оставить эту';

  @override
  String get syncDesktopConflictUse => 'Выбрать эту';

  @override
  String get syncDesktopConflictBoth => 'Оставить обе';

  @override
  String get syncDesktopConflictNotePassword =>
      'Невыбранный пароль сохранится в истории паролей и не потеряется.';

  @override
  String syncDesktopConflictNoteOther(String both) {
    return 'Невыбранная версия не сохранится. Если нужны обе, выберите «$both».';
  }

  @override
  String get syncDesktopConflictEmpty => 'Не заполнено';

  @override
  String get syncDesktopConflictDone => 'Всё готово';

  @override
  String get syncDesktopConflictDoneBody =>
      'Нет записей, изменённых на обоих устройствах.';

  @override
  String get syncDesktopConflictOtherField => 'Другие данные';

  @override
  String get shellMenuAbout => 'О приложении «Keystow»';

  @override
  String get shellMenuSettings => 'Настройки…';

  @override
  String get shellMenuServices => 'Службы';

  @override
  String get shellMenuHide => 'Скрыть Keystow';

  @override
  String get shellMenuHideOthers => 'Скрыть остальные';

  @override
  String get shellMenuShowAll => 'Показать все';

  @override
  String get shellMenuQuit => 'Завершить Keystow';

  @override
  String get shellMenuFile => 'Файл';

  @override
  String get shellMenuLock => 'Заблокировать хранилище';

  @override
  String get shellMenuCloseWindow => 'Закрыть окно';

  @override
  String get shellMenuEdit => 'Правка';

  @override
  String get shellMenuUndo => 'Отменить';

  @override
  String get shellMenuRedo => 'Повторить';

  @override
  String get shellMenuCut => 'Вырезать';

  @override
  String get shellMenuCopy => 'Скопировать';

  @override
  String get shellMenuPaste => 'Вставить';

  @override
  String get shellMenuSelectAll => 'Выбрать все';

  @override
  String get shellMenuFind => 'Найти';

  @override
  String get shellMenuView => 'Вид';

  @override
  String get shellMenuFullScreen => 'Полноэкранный режим';

  @override
  String get shellMenuWindow => 'Окно';

  @override
  String get shellMenuMinimize => 'Убрать в Dock';

  @override
  String get shellMenuZoom => 'Изменить масштаб';

  @override
  String get shellMenuBringAllToFront => 'Все окна — на передний план';

  @override
  String get shellOpenMain => 'Открыть главное окно';

  @override
  String shellHotkeyHint(String keys) {
    return '$keys — открыть';
  }

  @override
  String get shellOpenItem => 'Открыть';

  @override
  String get shellLocked => 'Хранилище заблокировано';

  @override
  String get shellUnlockTouchId => 'Разблокировать с Touch ID';

  @override
  String get shellPasswordOr => 'Или введите мастер-пароль';

  @override
  String get shellSetup => 'Хранилища пока нет. Создайте его в главном окне.';

  @override
  String get shellEmpty => 'Записей пока нет';

  @override
  String shellCopied(String label) {
    return 'Скопировано: $label. Очистится через 30 секунд.';
  }

  @override
  String shellMissing(String label) {
    return 'В этой записи нет данных: $label';
  }

  @override
  String shellSynced(String name) {
    return '$name: синхронизировано';
  }

  @override
  String get desktopSyncOk => 'Актуально';

  @override
  String get desktopSyncBusy => 'Синхронизация';

  @override
  String get desktopSyncAttention => 'Внимание';

  @override
  String get desktopSyncOffline => 'Не в сети';

  @override
  String get desktopSendButton => 'Отправить на устройство';

  @override
  String get desktopTotpFromImage => 'Из изображения';

  @override
  String get desktopTotpNoCode =>
      'На этом изображении не найден QR-код для кодов проверки';

  @override
  String get desktopClipboardA11y => 'Буфер обмена';

  @override
  String desktopClipboardOnlineA11y(String name) {
    return 'Буфер обмена, подключено к $name';
  }

  @override
  String get syncDesktopConflictKeepShort => 'Оставить';

  @override
  String get syncDesktopConflictIconDiff => 'Отличается от другой версии';

  @override
  String syncUndoUntil(String date) {
    return 'Доступно до $date';
  }

  @override
  String get desktopEntryHint =>
      'Уже пользуетесь на телефоне? Синхронизируйте прямо с него.';

  @override
  String get desktopEntryFromDevice => 'Синхронизировать с другого устройства';

  @override
  String get desktopEntryNew => 'Создать хранилище';

  @override
  String get desktopSetupForSync =>
      'Сначала задайте мастер-пароль для этого компьютера. Он может отличаться от мастер-пароля на телефоне.';

  @override
  String get desktopUnlockTouchId => 'Разблокировать с Touch ID';

  @override
  String get desktopOrMasterPassword => 'Или введите мастер-пароль';

  @override
  String get desktopLockSyncNote =>
      'Пока хранилище заблокировано, синхронизация приостановлена. После разблокировки всё обновится автоматически.';

  @override
  String get desktopGenNewItem => 'Новая запись с ним';

  @override
  String desktopGenAnother(String key) {
    return 'Другой вариант ($key)';
  }

  @override
  String get desktopSectionBackup => 'Резервная копия';

  @override
  String get desktopOnlyHere =>
      'Действует только на этом компьютере, не синхронизируется';

  @override
  String get desktopWindow => 'Окно';

  @override
  String get desktopOpenAtLogin => 'Открывать при входе';

  @override
  String get desktopOpenAtLoginDetail =>
      'Работает только в строке меню, не открывая окно';

  @override
  String get desktopMenuBar => 'Показывать в строке меню';

  @override
  String get desktopMenuBarDetail =>
      'Если выключено, при закрытии окна приложение завершится, а буфер обмена и синхронизация остановятся';

  @override
  String get desktopHotkey => 'Сочетание клавиш для быстрого окна';

  @override
  String get desktopHotkeyDetail => 'Работает в любом приложении';

  @override
  String get desktopHotkeyTaken =>
      'Это сочетание клавиш занято другим приложением. Выберите другое.';

  @override
  String get desktopHotkeyNone => 'Не задано';

  @override
  String get desktopHotkeyPress =>
      'Нажмите новое сочетание клавиш. В нём должна быть клавиша ⌘, ⌥ или ⌃.';

  @override
  String get desktopHotkeyClear => 'Без сочетания клавиш';

  @override
  String get desktopCloseAfterCopy =>
      'Закрывать быстрое окно после копирования';

  @override
  String get desktopAutoLockDetail =>
      'Блокирует после такого времени бездействия';

  @override
  String get desktopSleepLock =>
      'Блокировать при переходе компьютера в сон или блокировке экрана';

  @override
  String get desktopSleepLockDetail => 'Всегда включено, отключить нельзя';

  @override
  String get desktopTouchIdUnlock => 'Разблокировка с Touch ID';

  @override
  String get desktopChangePwdDetail =>
      'Не влияет на мастер-пароль других устройств';

  @override
  String get desktopScreenCaptureDetail =>
      'Если выключено, окна Keystow не видны на снимках экрана и в записях экрана';

  @override
  String get desktopClipClear => 'Автоматически очищать буфер обмена';

  @override
  String get desktopClipClearDetail =>
      'После копирования пароля или кода проверки';

  @override
  String get desktopBackupNote =>
      'Синхронизация не заменяет резервную копию. Удалённые записи исчезнут и с других ваших устройств, а из копии их можно вернуть.';

  @override
  String get desktopBackupChange => 'Изменить';

  @override
  String desktopBackedUpAt(String time) {
    return 'Копия: $time';
  }

  @override
  String get desktopCropHint =>
      'Перетащите, чтобы переместить. Масштаб меняется прокруткой или двумя пальцами.';

  @override
  String desktopBackedUpAgo(String time) {
    return 'Копия: $time';
  }

  @override
  String get syncDesktopScannedSub => 'Только что отсканирован QR-код';

  @override
  String syncDesktopScannedBody(String name) {
    return 'Продолжайте, только если «$name» — ваше устройство. Если код сканировали не вы, нажмите «Отменить».';
  }

  @override
  String get syncDesktopPairAfter =>
      'После подтверждения хранилища обоих устройств будут объединены. Мастер-пароли не изменятся.';

  @override
  String get syncEmptyStep2 => 'Откройте «Устройства» и нажмите «Добавить»';

  @override
  String get syncUndoConfirmBody =>
      'Хранилище на этом устройстве вернётся к состоянию до объединения, а записи с другого устройства будут удалены. Записи, которые вы добавили или изменили здесь после объединения, сохранятся.\n\nВсе пары этого устройства будут разорваны. Другое устройство не изменится: на нём объединение нужно отменить отдельно.';

  @override
  String get syncPausedPushBody =>
      'Содержимое других устройств будет заменено восстановленным. Если на них есть ещё не синхронизированные изменения, сохранятся обе версии и вы сможете выбрать.';

  @override
  String get navDevices => 'Устройства';

  @override
  String get shellTotpFromClipboard => 'Изображение из буфера обмена';

  @override
  String get shellClipboardNoImage => 'В буфере обмена нет изображения';

  @override
  String get desktopTotpHint => 'Скан или ввод ключа';

  @override
  String get restoreNoVaultBody =>
      'Для восстановления нужно хранилище, в которое будут восстановлены данные. Сначала задайте мастер-пароль, затем выберите резервную копию.\n\nПри восстановлении вы введёте мастер-пароль, который действовал при создании копии. Новое хранилище может использовать тот же мастер-пароль или новый.';

  @override
  String settingsImportSuccessInTrash(int n) {
    return ' (из них в корзине: $n)';
  }

  @override
  String get syncErrKeyringTitle => 'Связка ключей недоступна';

  @override
  String get syncErrKeyringBody =>
      'Keystow хранит ключ сопряжения в системной связке ключей (GNOME Keyring или KWallet). Разблокируйте её или установите, если в системе её нет, и попробуйте ещё раз. Хранилище не изменилось.';

  @override
  String get syncTroubleFirewall => 'Разрешите Keystow в брандмауэре';

  @override
  String get syncTroubleFirewallBody =>
      'Брандмауэр этого компьютера может блокировать подключения';

  @override
  String get vaultErrorAlreadyExists =>
      'На этом устройстве уже есть хранилище. Введите его мастер-пароль';

  @override
  String get vaultErrorBiometricsChanged =>
      'Отпечатки или лица, добавленные на этом устройстве, изменились, поэтому биометрическая разблокировка выключена. Разблокируйте мастер-паролем и снова включите её в настройках';

  @override
  String get syncDesktopClipWaylandHint =>
      'Текст, скопированный на этом компьютере, отправляется только после возврата в Keystow. Полученный текст автоматически попадает в буфер обмена.';

  @override
  String get settingsImportUntitled => 'Без названия';

  @override
  String get settingsBannerBackupDirLost =>
      '⚠ Не удаётся открыть папку резервных копий, поэтому последние изменения не сохраняются в копию. Если папка на внешнем диске, подключите его. Если нет, выберите папку резервных копий заново.';

  @override
  String syncSendOffHere(String name, String toggle) {
    return 'Не отправлено. Выберите $name на этом устройстве и включите параметр «$toggle». На другом устройстве он тоже должен быть включён.';
  }

  @override
  String syncSendOffThere(String name, String toggle) {
    return 'Не отправлено. На $name выключен параметр «$toggle» или заблокирован экран. В Keystow на $name выберите это устройство и включите параметр «$toggle».';
  }

  @override
  String syncSendPeerLocked(String name) {
    return 'Не отправлено. $name: заблокировано. Разблокируйте устройство и отправьте ещё раз.';
  }

  @override
  String syncSendPartly(String names, String toggle) {
    return 'Не отправлено на: $names. Проверьте, что устройства в сети и параметр «$toggle» включён.';
  }

  @override
  String get syncMergeDiffOther => 'другие данные отличаются';

  @override
  String get syncConflictChanged =>
      'Эта запись только что снова изменилась. Проверьте новое содержимое и сделайте выбор.';
}
