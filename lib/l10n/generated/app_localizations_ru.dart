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
  String get vaultEditPasswordHintAutoGenerate =>
      'Нажмите кнопку, чтобы сгенерировать';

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
      'Восстановлена папка по умолчанию. Автоматическое резервное копирование iOS нужно настроить заново';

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
  String get lockForgotRestoreTitle =>
      'Можно стереть данные и восстановить их из резервной копии';

  @override
  String get lockForgotRestoreBody =>
      'Если у вас есть резервная копия, сотрите данные на этом устройстве (удалите и заново установите приложение; на Android можно также очистить данные приложения в настройках системы), создайте новое хранилище, а затем восстановите резервную копию. Всё, что есть на этом устройстве, но не попало в резервную копию, будет потеряно.';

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
  String get restoreNoVaultBody =>
      'Для восстановления нужно хранилище, в которое будут восстановлены данные. Сначала задайте мастер-пароль, затем откройте «Настройки › Восстановить из копии» и выберите резервную копию.\n\nПри восстановлении вы введёте мастер-пароль, который действовал при создании копии. Новое хранилище может использовать тот же мастер-пароль или новый.';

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
      'Резервное копирование в iCloud выключено, поэтому автоматическое копирование остановится, пока вы не настроите его снова.';

  @override
  String get settingsIosStopLocalBackupConfirm => 'Остановить';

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
  String get navDevices => 'Devices';
}
