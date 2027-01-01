// ignore_for_file: text_direction_code_point_in_literal

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get commonSave => '保存';

  @override
  String get commonCancel => 'キャンセル';

  @override
  String get commonConfirm => '確認';

  @override
  String get commonDelete => '削除';

  @override
  String get commonDone => '完了';

  @override
  String get commonCopy => 'コピー';

  @override
  String get commonEdit => '編集';

  @override
  String get commonNotNow => '今はしない';

  @override
  String snackCopyFailed(String error) {
    return 'コピーできませんでした：$error';
  }

  @override
  String get navVault => '保管庫';

  @override
  String get navGenerator => '生成';

  @override
  String get navSettings => '設定';

  @override
  String get localeSystem => 'システムに合わせる';

  @override
  String get localeChooseDialogTitle => '言語を選択';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsSectionGeneral => '一般';

  @override
  String get settingsSectionSecurity => 'セキュリティ';

  @override
  String get settingsSectionData => 'データ';

  @override
  String get settingsSectionAbout => '情報';

  @override
  String get settingsLanguageTitle => '言語';

  @override
  String get authSetupTitle => 'マスターパスワードを設定';

  @override
  String get authSetupHelp => 'このパスワードで保管庫全体のロックを解除します。忘れると復旧できません。';

  @override
  String get authSetupMasterPasswordLabel => 'マスターパスワード';

  @override
  String get authSetupConfirmPasswordLabel => 'パスワードを確認';

  @override
  String get authSetupPasswordTooShort => 'パスワードは8文字以上にしてください';

  @override
  String get authSetupPasswordRequired => 'パスワードを入力してください';

  @override
  String get authSetupPasswordMismatch => 'パスワードが一致しません';

  @override
  String get authSetupStrengthLabel => '強度';

  @override
  String get authSetupStrengthUnknown => '未入力';

  @override
  String get authSetupStrengthWeak => '弱い';

  @override
  String get authSetupStrengthFair => '普通';

  @override
  String get authSetupStrengthStrong => '強い';

  @override
  String get authSetupStrengthVeryStrong => '非常に強い';

  @override
  String get authSetupBiometricUnlock => '生体認証でロック解除';

  @override
  String get authSetupBiometricReason => '生体認証でのロック解除を有効にするため、本人確認を行ってください';

  @override
  String get authSetupBiometricSkipped =>
      '生体認証がキャンセルされたため、生体認証でのロック解除は有効になっていません。';

  @override
  String get authSetupCreateButton => '保管庫を作成';

  @override
  String get authLockSubtitle => 'マスターパスワードを入力';

  @override
  String get authLockPasswordHint => 'マスターパスワード';

  @override
  String get authLockWrongPassword => 'パスワードが違います。もう一度お試しください';

  @override
  String authLockWrongPasswordCount(int count) {
    return 'パスワードが違います（$count回失敗）';
  }

  @override
  String authLockThrottled(String wait) {
    return '間違いが多すぎます。$wait後にもう一度お試しください';
  }

  @override
  String authLockWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count秒',
    );
    return '$_temp0';
  }

  @override
  String authLockWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分',
    );
    return '$_temp0';
  }

  @override
  String get authLockUnlockButton => 'ロック解除';

  @override
  String get authLockFaceId => 'Face ID';

  @override
  String get authLockTouchId => 'Touch ID';

  @override
  String get vaultListTitle => '保管庫';

  @override
  String vaultListItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の項目',
    );
    return '$_temp0';
  }

  @override
  String get vaultListSortGrouped => 'グループ';

  @override
  String get vaultListSortAlphabetical => 'A → Z';

  @override
  String get vaultListSortRecentlyUsed => '最近';

  @override
  String get vaultListSortAddedTime => '新しい順';

  @override
  String get vaultListSortSheetTitle => '並べ替え';

  @override
  String get vaultListSortLabelGrouped => 'グループ別';

  @override
  String get vaultListSortLabelAlphabetical => 'アルファベット順';

  @override
  String get vaultListSortLabelRecentlyUsed => '最近使った順';

  @override
  String get vaultListSortLabelNewest => '追加日の新しい順';

  @override
  String get vaultListFilterAll => 'すべて';

  @override
  String get vaultListOverflowCategories => 'カテゴリ';

  @override
  String get vaultListOverflowTrash => 'ゴミ箱';

  @override
  String get vaultListSearchHint => 'タイトル、ユーザ名、URLで検索';

  @override
  String get vaultListSearchEmpty => '入力して検索を開始';

  @override
  String get vaultListSearchNoResult => '一致する項目はありません';

  @override
  String vaultListSearchError(String error) {
    return '検索できませんでした：$error';
  }

  @override
  String get vaultListSectionFavorites => 'お気に入り';

  @override
  String get vaultListSectionOther => 'その他';

  @override
  String vaultListErrorLoading(String error) {
    return 'エラー：$error';
  }

  @override
  String get vaultListTrashDialogTitle => 'ゴミ箱に移動';

  @override
  String vaultListTrashDialogContent(String title) {
    return '「$title」をゴミ箱に移動します。ゴミ箱から戻すことも、完全に削除することもできます。';
  }

  @override
  String get vaultListTrashConfirm => 'ゴミ箱に移動';

  @override
  String vaultListQuickCopyCopied(String label) {
    return '$labelをコピーしました（30秒後に消去）';
  }

  @override
  String vaultListQuickCopyLoadError(String error) {
    return '読み込めませんでした：$error';
  }

  @override
  String get vaultListQuickCopyNoData => 'データを読み込めません';

  @override
  String get vaultListQuickCopyNoFields => 'この種類の項目にはクイックコピーできるフィールドがありません';

  @override
  String get vaultListQuickCopyCopyUsername => 'ユーザ名をコピー';

  @override
  String get vaultListQuickCopyCopyPassword => 'パスワードをコピー';

  @override
  String get vaultListQuickCopyCopyTotpSecret => 'TOTP キーをコピー';

  @override
  String get vaultListQuickCopyCopyCardNumber => 'カード番号をコピー';

  @override
  String get vaultListQuickCopyCopyCvv => 'CVV をコピー';

  @override
  String get vaultListQuickCopyLabelUsername => 'ユーザ名';

  @override
  String get vaultListQuickCopyLabelPassword => 'パスワード';

  @override
  String get vaultListQuickCopyLabelTotpSecret => 'TOTP キー';

  @override
  String get vaultListQuickCopyLabelCardNumber => 'カード番号';

  @override
  String get vaultListQuickCopyLabelCvv => 'CVV';

  @override
  String get vaultListEmptyTitle => '項目はまだありません';

  @override
  String get vaultListEmptySubtitle => '+ をタップして最初の項目を追加';

  @override
  String get vaultListDbIntegrityTitle => 'データベースの整合性チェックに失敗しました';

  @override
  String get vaultListDbIntegrityContent =>
      'データベースが破損している可能性があります。\n\nすぐにバックアップから復元するか、開発者にお問い合わせください。';

  @override
  String get vaultListDbIntegrityIgnore => '無視';

  @override
  String get vaultListDbIntegrityRestore => 'バックアップを復元';

  @override
  String get vaultListIosBackupTitle => '自動バックアップを設定';

  @override
  String get vaultListIosBackupContent =>
      'App が異常終了したり削除されたりしたときにデータを失わないよう、今すぐ自動バックアップを有効にすることを強くおすすめします。「ファイル」App でフォルダを選択すると（iCloud Drive またはほかのクラウドサービス内のフォルダがおすすめです）、暗号化されたバックアップが自動的にそこへ書き込まれます。\n\nこの設定はあとから「設定」で変更できます。';

  @override
  String get vaultListIosBackupLater => 'あとで';

  @override
  String get vaultListIosBackupIcloud => 'iCloud をオンにする';

  @override
  String get vaultListIosBackupChooseDir => 'フォルダを選択';

  @override
  String get vaultListIosIcloudUnavailable =>
      'このデバイスでは iCloud を利用できません。代わりに外部のフォルダを選択してください。';

  @override
  String get vaultListIosIcloudSignIn =>
      'iCloud を利用できません。iCloud にサインインし、iCloud Drive がオンになっていることを確認してください。それでも失敗する場合、このビルドには iCloud へのアクセス権がありません。代わりにフォルダを選択してください。';

  @override
  String get vaultListIosIcloudEnabled => 'iCloud Drive へのバックアップをオンにしました';

  @override
  String get vaultListIosNoDirSelected => 'フォルダが選択されていません。次回の起動時にもう一度お知らせします。';

  @override
  String vaultListIosDirEnabled(String dir) {
    return '自動バックアップを有効にしました：$dir';
  }

  @override
  String get vaultEditNavCancel => 'キャンセル';

  @override
  String get vaultEditNavSave => '保存';

  @override
  String get vaultEditNavTitleNew => '新規項目';

  @override
  String get vaultEditNavTitleEdit => '編集';

  @override
  String get vaultEditDiscardTitle => '変更を破棄しますか？';

  @override
  String get vaultEditDiscardContent => '保存していない変更があります。\n破棄すると元に戻せません。';

  @override
  String get vaultEditDiscardKeepEditing => '編集を続ける';

  @override
  String get vaultEditDiscardConfirm => '破棄';

  @override
  String get vaultDraftLossTitle => '保存していない変更があります';

  @override
  String get vaultDraftLossContent =>
      'ロックされる前に編集していた項目が、まだ保存されていません。\nロックを解除すると編集を続けられます。今終了すると元に戻せません。';

  @override
  String get vaultDraftLossStay => '終了しない';

  @override
  String get vaultDraftLossQuit => 'このまま終了';

  @override
  String get vaultEditLeftoverTitle => '保存されない内容があります';

  @override
  String get vaultEditLeftoverBody => '種類を変更したため、次の内容は入れる場所がなく、保存されません：';

  @override
  String get vaultEditLeftoverSave => 'このまま保存';

  @override
  String vaultEditSaveFailed(String error) {
    return '保存できませんでした：$error';
  }

  @override
  String get vaultEditFieldTitle => 'タイトル';

  @override
  String get vaultEditFieldTitleHint => '例：GitHub';

  @override
  String get vaultEditFieldTitleRequired => 'タイトルを入力してください';

  @override
  String get vaultEditTypeLogin => 'ログイン';

  @override
  String get vaultEditTypeCard => 'カード';

  @override
  String get vaultEditTypeIdentity => '個人情報';

  @override
  String get vaultEditTypeNote => 'メモ';

  @override
  String get vaultEditSectionCredentials => 'ログイン情報';

  @override
  String get vaultEditSectionNotes => 'メモ';

  @override
  String get vaultEditSectionCard => 'カード';

  @override
  String get vaultEditSectionIdentity => '個人情報';

  @override
  String get vaultEditSectionAddress => '住所';

  @override
  String get vaultEditSectionNoteContent => 'メモ';

  @override
  String get vaultEditSectionOrganise => '整理';

  @override
  String get vaultEditFieldUsername => 'ユーザ名';

  @override
  String get vaultEditFieldPassword => 'パスワード';

  @override
  String get vaultEditFieldTotp => 'TOTP';

  @override
  String get vaultEditFieldNote => 'メモ';

  @override
  String get vaultEditFieldCardholder => 'カード名義人';

  @override
  String get vaultEditFieldCardNumber => 'カード番号';

  @override
  String get vaultEditFieldCardBrand => 'ブランド';

  @override
  String get vaultEditFieldExpMonth => '有効期限（月）';

  @override
  String get vaultEditFieldExpYear => '有効期限（年）';

  @override
  String get vaultEditFieldCvv => 'CVV';

  @override
  String get vaultEditFieldFirstName => '名';

  @override
  String get vaultEditFieldLastName => '姓';

  @override
  String get vaultEditFieldEmail => 'メール';

  @override
  String get vaultEditFieldPhone => '電話';

  @override
  String get vaultEditFieldAddress => '住所';

  @override
  String get vaultEditHintOptional => '任意';

  @override
  String get vaultEditHintCardholderName => 'カードに記載の名前';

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
  String get vaultEditHintSecureNote => '暗号化されるメモをここに入力…';

  @override
  String get vaultEditNoteRequired => '内容を入力してください';

  @override
  String get vaultEditPasswordHintAutoGenerate => 'ボタンをタップして生成';

  @override
  String get vaultEditTotpHint => 'QR コードをスキャンするか手動で入力';

  @override
  String get vaultEditNotesHint => 'メモを追加…';

  @override
  String get vaultEditAddUrl => 'URL を追加';

  @override
  String get vaultEditFieldCategory => 'カテゴリ';

  @override
  String get vaultEditFieldFavorite => 'お気に入り';

  @override
  String get vaultEditCategoryNone => 'なし';

  @override
  String get vaultEditCategoryPickerTitle => 'カテゴリを選択';

  @override
  String get vaultEditCategoryPickerNone => 'なし';

  @override
  String vaultDetailLoadError(String error) {
    return '読み込めませんでした：$error';
  }

  @override
  String get vaultDetailNotFound => '項目が見つかりません';

  @override
  String get vaultDetailSectionCustom => 'カスタム';

  @override
  String get vaultDetailSectionHistory => '履歴';

  @override
  String get vaultDetailFieldWebsite => 'Webサイト';

  @override
  String get vaultDetailFieldExpiry => '有効期限';

  @override
  String get vaultDetailFieldName => '名前';

  @override
  String get vaultDetailFieldContent => '内容';

  @override
  String get vaultDetailTotpInvalidKey => '無効なキー';

  @override
  String vaultDetailCopiedAutoClear(String label) {
    return '$labelをコピーしました（30秒後に消去）';
  }

  @override
  String get vaultDetailHistoryLastUsed => '最終使用';

  @override
  String get vaultDetailHistoryModified => '変更日';

  @override
  String get vaultDetailHistoryCreated => '作成日';

  @override
  String get vaultDetailTimeJustNow => 'たった今';

  @override
  String get vaultDetailMoreTooltip => 'その他';

  @override
  String get vaultTrashTitle => 'ゴミ箱';

  @override
  String get vaultTrashEmpty => '空にする';

  @override
  String get vaultTrashBannerText => '項目は30日後に自動的に削除されます。';

  @override
  String get vaultTrashEmptyTitle => 'ゴミ箱は空です';

  @override
  String vaultTrashDaysLeft(int days) {
    return '残り$days日';
  }

  @override
  String get vaultTrashMenuRestore => '戻す';

  @override
  String get vaultTrashMenuDelete => '完全に削除';

  @override
  String get vaultTrashMenuTooltip => '操作';

  @override
  String get vaultTrashConfirmEmptyTitle => 'ゴミ箱を空にする';

  @override
  String get vaultTrashConfirmEmptyContent => 'ゴミ箱内のすべての項目が完全に削除され、復元できなくなります。';

  @override
  String get vaultTrashConfirmEmptyAction => '空にする';

  @override
  String get vaultTrashConfirmDeleteTitle => '完全に削除';

  @override
  String vaultTrashConfirmDeleteContent(String title) {
    return '「$title」は完全に削除され、復元できなくなります。';
  }

  @override
  String vaultTrashRestoredSnack(String title) {
    return '「$title」を戻しました';
  }

  @override
  String vaultTrashDeletedSnack(String title) {
    return '「$title」を完全に削除しました';
  }

  @override
  String vaultTrashLoadError(String error) {
    return '読み込めませんでした：$error';
  }

  @override
  String get vaultHealthTitle => 'パスワードの安全性';

  @override
  String vaultHealthScanError(String error) {
    return 'スキャンできませんでした：$error';
  }

  @override
  String get vaultHealthScanning => '保管庫をスキャン中…';

  @override
  String get vaultHealthHeadlineAllClear => '問題なし';

  @override
  String get vaultHealthHeadlineGood => '良好、ただし…';

  @override
  String get vaultHealthHeadlineNeedsAttention => '要確認';

  @override
  String get vaultHealthScoreOf100 => '100点中';

  @override
  String vaultHealthIssuesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件',
    );
    return '$_temp0';
  }

  @override
  String vaultHealthNeedsAttentionDetail(int issues, int total) {
    return '$total件中$issues件の項目に確認が必要です。';
  }

  @override
  String get vaultHealthStatWeak => '弱い';

  @override
  String get vaultHealthStatReused => '使い回し';

  @override
  String get vaultHealthKindWeak => '弱い';

  @override
  String get vaultHealthKindReused => '使い回し';

  @override
  String get vaultHealthKindUnreadable => '読み取り不可';

  @override
  String get vaultHealthAllClearTitle => '問題なし';

  @override
  String get vaultHealthAllClearSubtitle => '弱いパスワードや使い回されたパスワードは見つかりませんでした';

  @override
  String get vaultTotpNavCancel => 'キャンセル';

  @override
  String get vaultTotpTitle => 'QR コードをスキャン';

  @override
  String get vaultTotpFrameHint => 'コードを枠内に合わせてください';

  @override
  String get vaultTotpEnterManually => 'キーを手動で入力';

  @override
  String get vaultIconTitle => 'アイコンを選択';

  @override
  String get vaultIconSearchHint => '検索';

  @override
  String get vaultIconTabBrands => 'ブランド';

  @override
  String get vaultIconTabUpload => 'アップロード';

  @override
  String get vaultIconCurrentLabel => '現在のアイコン';

  @override
  String get vaultIconPickFromGallery => '写真ライブラリから選択';

  @override
  String get vaultIconAutoCrop => '正方形に自動で切り取ります';

  @override
  String get vaultIconSelectButton => '写真を選択';

  @override
  String vaultIconUploadError(String error) {
    return '画像を処理できませんでした：$error';
  }

  @override
  String get vaultIconResetToAuto => '自動に戻す';

  @override
  String get vaultIconNoMatch => '一致するブランドはありません';

  @override
  String get vaultIconCropTitle => 'アイコンを切り取る';

  @override
  String get catTitle => 'カテゴリ';

  @override
  String catCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のカテゴリ',
    );
    return '$_temp0';
  }

  @override
  String catItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の項目',
    );
    return '$_temp0';
  }

  @override
  String get catEmptyTitle => 'カテゴリはまだありません';

  @override
  String get catEmptyAddFirst => '最初のカテゴリを追加';

  @override
  String get catDialogTitleNew => '新規カテゴリ';

  @override
  String get catDialogTitleEdit => 'カテゴリを編集';

  @override
  String get catFieldNameLabel => 'カテゴリ名';

  @override
  String get catFieldNameHint => '例：仕事';

  @override
  String get catSectionIcon => 'アイコン';

  @override
  String get catSectionColor => 'カラー';

  @override
  String get catDeleteTitle => 'カテゴリを削除';

  @override
  String catDeleteContent(String name) {
    return 'カテゴリ「$name」を削除しますか？このカテゴリ内の項目は未分類になります。';
  }

  @override
  String get genTitle => 'ジェネレータ';

  @override
  String get genCopiedSnack => 'コピーしました（30秒後に消去）';

  @override
  String get genGeneratedLabel => '生成結果';

  @override
  String genWordCount(int count) {
    return '$count語';
  }

  @override
  String genEntropyHint(int chars, int bits) {
    return '$chars文字 · エントロピー $bits ビット';
  }

  @override
  String get genStrengthLabel => '強度';

  @override
  String get genModeRandom => 'ランダム';

  @override
  String get genModePassphrase => 'パスフレーズ';

  @override
  String get genModePassword => 'パスワード';

  @override
  String get genModePin => 'PIN';

  @override
  String get genLength => '長さ';

  @override
  String get genWords => '単語数';

  @override
  String get genUppercase => '大文字';

  @override
  String get genLowercase => '小文字';

  @override
  String get genDigits => '数字';

  @override
  String get genSymbols => '記号';

  @override
  String get genSeparatorLabel => '区切り文字';

  @override
  String get genSepHyphen => 'ハイフン';

  @override
  String get genSepUnderscore => 'アンダースコア';

  @override
  String get genSepDot => 'ドット';

  @override
  String get genSepSpace => 'スペース';

  @override
  String genHistoryTitle(int count) {
    return '最近の生成 · $count';
  }

  @override
  String get genClearHistory => '履歴を消去';

  @override
  String get genUsePassword => '使用';

  @override
  String get genUseTooltip => 'このパスワードを使用';

  @override
  String get genSheetTitle => 'パスワードを生成';

  @override
  String get settingsAutoLockPickerTitle => '自動ロック';

  @override
  String get settingsTimeout30s => '30秒';

  @override
  String get settingsTimeout1m => '1分';

  @override
  String get settingsTimeout5m => '5分';

  @override
  String get settingsTimeout15m => '15分';

  @override
  String get settingsTimeoutNever => 'なし';

  @override
  String get settingsAutoLock => '自動ロック';

  @override
  String get settingsHealthReport => '安全性レポート';

  @override
  String get settingsChangeMasterPassword => 'マスターパスワードを変更';

  @override
  String get settingsRebindBiometrics => '生体認証を再登録';

  @override
  String get settingsChangePwdTitle => 'マスターパスワードを変更';

  @override
  String get settingsChangePwdCurrentLabel => '現在のパスワード';

  @override
  String get settingsChangePwdCurrentRequired => '現在のパスワードを入力してください';

  @override
  String get settingsChangePwdNewLabel => '新しいパスワード';

  @override
  String get settingsChangePwdConfirmLabel => '新しいパスワードを確認';

  @override
  String get settingsChangePwdInputHint => 'パスワードを入力';

  @override
  String get settingsChangePwdSuccess => 'マスターパスワードを変更しました';

  @override
  String get settingsBackupFolder => 'バックアップフォルダ';

  @override
  String get settingsBackupNow => '今すぐバックアップ';

  @override
  String get settingsResetToDefaultFolder => 'デフォルトのフォルダに戻す';

  @override
  String get settingsCompleteIosSetup => 'iOS の設定を完了';

  @override
  String get settingsBackupNowUnlockFirst => '先に保管庫のロックを解除してください';

  @override
  String get settingsBackupSuccess => 'バックアップが完了しました';

  @override
  String get settingsBackupFailed =>
      'バックアップできませんでした。フォルダのアクセス権またはクラウドへの接続を確認してください';

  @override
  String get settingsAutoBackupDirSet =>
      'バックアップフォルダを設定しました。iOS の自動バックアップが有効になりました';

  @override
  String get settingsAutoBackupDirSetGeneric => 'バックアップフォルダを設定しました';

  @override
  String get settingsPickFolderDialogTitle => 'バックアップフォルダを選択';

  @override
  String get settingsBackupDirCleared =>
      'このフォルダへのバックアップを停止しました。もう一度設定するまで自動バックアップは行われません';

  @override
  String get settingsBackupDirClearedGeneric => 'デフォルトのバックアップフォルダに戻しました';

  @override
  String get settingsSandboxWarningTitle => '警告：フォルダが App のサンドボックス内にあります';

  @override
  String get settingsSandboxWarningContent =>
      '選択したフォルダは、この App のサンドボックス内にあります。App を削除または再インストールすると、すべてのバックアップファイルが完全に削除されます。\n\nApp の外にあるフォルダを選択してください。例：\n• macOS：~/Documents、外付けドライブ、iCloud Drive\n• Android：ダウンロード、Documents、SD カード上の共有フォルダ\n• iOS：「ファイル」App で、iCloud Drive 内または App の外にあるフォルダを選択\n\nこのフォルダを使用しますか？';

  @override
  String get settingsSandboxWarningUseAnyway => 'このまま使用';

  @override
  String get settingsIosAutoBackupSetupTitle => 'iOS の自動バックアップを有効にする';

  @override
  String get settingsIosAutoBackupSetupContent =>
      'App を削除または再インストールしたときに、デフォルトの Documents フォルダがシステムによって消去されないよう、iOS の自動バックアップには最初に一度だけ設定が必要です。\n\n次のいずれかを選んでください：\n1. App のサンドボックス外にあるフォルダを選択（iCloud Drive がおすすめ）\n2. iCloud Drive へのクラウドバックアップをオンにする';

  @override
  String get settingsIosAutoBackupSetupEnableIcloud => 'iCloud をオンにする';

  @override
  String get settingsIosAutoBackupSetupChooseFolder => 'フォルダを選択';

  @override
  String get iosBackupWirelessDataNote =>
      'フォルダを選択したあと、iOS がワイヤレスデータの使用を許可するかどうか尋ねることがあります。これはフォルダにアクセスするときにシステムが表示するものです。バックアップは選択したフォルダにのみ書き込まれ、この手順にネットワーク接続は必要ありません。';

  @override
  String get settingsBannerIosNotConfigured =>
      'iOS の自動バックアップは有効になっていません。先に App のサンドボックス外のフォルダを選択するか、クラウドバックアップをオンにする必要があります。';

  @override
  String get settingsBannerAndroidDefault =>
      'フォルダを設定していない場合、自動バックアップはシステムの「ダウンロード」フォルダ内の「PasswordVault Backups」に書き込まれ、App を削除しても残ります。ただし、スマートフォンを紛失したり初期化したりすると失われるため、ときどきバックアップファイルをコンピュータやクラウドストレージにコピーしてください。';

  @override
  String get settingsBannerIosCloudOnly =>
      'iOS でローカルの自動バックアップを行うには、「ファイル」App で外部のフォルダを選択する必要があります。現在はクラウドバックアップのみがオンです。二重の備えとして、外部のフォルダも選択することをおすすめします。';

  @override
  String get settingsBannerDefault =>
      'フォルダを設定していない場合、バックアップはデフォルトの場所に書き込まれます。クラウドバックアップもオンにするか、App の外にあるフォルダを選択することをおすすめします。';

  @override
  String get settingsBannerSandboxWarning =>
      '⚠ 現在のバックアップフォルダは App のサンドボックス内にあります。App を削除または再インストールすると、すべてのバックアップが削除されます。サンドボックス外のフォルダに切り替えるか、クラウドバックアップをオンにしてください。';

  @override
  String get settingsBackupDirDetailNotConfigured => '未設定';

  @override
  String get settingsBackupDirDetailNoLocalFolder => 'ローカルフォルダ未選択';

  @override
  String get settingsBackupDirDetailDefault => 'デフォルト';

  @override
  String get settingsBackupDirDetailLoading => '読み込み中…';

  @override
  String get settingsICloudUploaded => '最新のバックアップは iCloud にあります';

  @override
  String get settingsICloudUploading => 'このデバイスに保存済み、アップロード待ち';

  @override
  String get settingsICloudQuotaExceeded =>
      'iCloud の容量が不足しています。最新のバックアップはアップロードされていません';

  @override
  String get settingsICloudUploadFailed => '最新のバックアップをアップロードできませんでした';

  @override
  String get settingsICloudBackupMissing =>
      '最新のバックアップが見つかりません。「今すぐバックアップ」をタップしてください';

  @override
  String get settingsICloudBackup => 'iCloud Drive へのバックアップ';

  @override
  String get settingsICloudUnavailableHint =>
      '利用できません。iOS の「設定」で iCloud Drive をオンにしてから、ここに戻ってください';

  @override
  String get settingsICloudUnavailable =>
      'iCloud を利用できません。iCloud にサインインし、iCloud Drive がオンになっていることを確認してください。それでも失敗する場合、このビルドには iCloud へのアクセス権がありません。代わりにバックアップフォルダを使用してください。';

  @override
  String get settingsICloudEnabled => 'iCloud Drive へのバックアップをオンにしました';

  @override
  String get settingsICloudDisabledIosWarning =>
      'iCloud Drive へのバックアップをオフにしました。iOS の自動バックアップは一時停止中です';

  @override
  String get settingsICloudDisabled => 'iCloud Drive へのバックアップをオフにしました';

  @override
  String get settingsGDriveSignInCanceled => 'Google へのサインインが完了しませんでした';

  @override
  String get settingsGDrivePermissionNeeded =>
      'Google Drive へのアクセスが許可されませんでした。もう一度お試しいただき、Google のページで Google Drive のチェックボックスをオンにしてください';

  @override
  String get settingsGDrivePermissionMissing =>
      'Google Drive へのアクセス権がありません。タップしてもう一度許可してください';

  @override
  String get settingsGDriveQuotaExceeded =>
      'Google Drive の容量が不足しています。最新のバックアップはアップロードされていません';

  @override
  String get settingsGDriveOffline => 'Google に接続できません。ネットワークを確認してください';

  @override
  String get settingsGDriveUploadFailed =>
      '前回の Google Drive へのリクエストに失敗しました。「今すぐバックアップ」をタップして再試行してください';

  @override
  String get settingsGDriveDisabledIosWarning =>
      'Google Drive へのバックアップをオフにしました。iOS の自動バックアップは一時停止中です';

  @override
  String get settingsGDriveBackup => 'Google Drive へのバックアップ';

  @override
  String get settingsGDriveConnected => '接続済み';

  @override
  String get settingsGDriveSignInRequired => 'Google へのサインインが必要です';

  @override
  String get settingsGDriveSignInFailed => 'Google にサインインできませんでした。もう一度お試しください';

  @override
  String get settingsGDriveEnabled => 'Google Drive へのバックアップをオンにしました';

  @override
  String get settingsGDriveDisabled => 'Google Drive へのバックアップをオフにしました';

  @override
  String get settingsExportEncryptedBackup => '暗号化されたバックアップを書き出す';

  @override
  String get settingsImportBackup => '.pvbak ファイルから読み込む';

  @override
  String get settingsExportBackupHint => '現在のマスターパスワードで保護されます';

  @override
  String get settingsImportBackupHint => 'バックアップ作成時のマスターパスワードを入力してください';

  @override
  String get settingsImportBitwarden => 'Bitwarden の CSV から読み込む';

  @override
  String get settingsExportCsv => 'CSV として書き出す';

  @override
  String get settingsExportCsvTitle => '平文の CSV を書き出す';

  @override
  String get settingsExportCsvContent =>
      'CSV ファイルには、すべてのパスワードが平文で含まれます（ユーザ名、パスワード、TOTP キーを含む）。\n\n安全な環境でのみ行ってください。書き出したファイルは速やかに削除し、安全でない方法で送信しないでください。';

  @override
  String get settingsExportCsvConfirm => '書き出す';

  @override
  String get settingsExportSubject => 'Keystow CSV 書き出し';

  @override
  String get settingsExportJson => 'JSON として書き出す';

  @override
  String get settingsExportJsonSubtitle => 'カードと個人情報を含み、あとで読み込み直せます';

  @override
  String get settingsExportJsonContent =>
      'JSON ファイルには、すべての項目が平文で含まれます：ユーザ名、パスワード、TOTP キー、カード番号とセキュリティコード、個人情報、メモ。\n\n安全な環境でのみ行ってください。書き出したファイルは速やかに削除し、安全でない方法で送信しないでください。';

  @override
  String get settingsExportJsonNotIncluded =>
      'ゴミ箱内の項目とカスタムアイコンは含まれません。すべてを新しいデバイスに移すには、暗号化されたバックアップを使用してください。';

  @override
  String get settingsExportJsonSubject => 'Keystow JSON 書き出し';

  @override
  String settingsExportFailed(String error) {
    return '書き出せませんでした：$error';
  }

  @override
  String get settingsImportModeTitle => '読み込み方法を選択';

  @override
  String get settingsImportModeContent =>
      '上書きして復元：バックアップ内の項目で既存のデータを上書きします。現在の保管庫にしかない項目は残ります。\n\n追加して統合：保管庫にまだない項目だけを読み込みます。既存の項目はスキップされます。';

  @override
  String get settingsImportModeAppend => '追加して統合';

  @override
  String get settingsImportModeOverwrite => '上書きして復元';

  @override
  String get settingsImportPasswordTitle => 'バックアップのマスターパスワードを入力';

  @override
  String get settingsImportPasswordLabel => 'マスターパスワード';

  @override
  String get settingsImportOk => 'OK';

  @override
  String get settingsImportReadFileFailed => 'ファイルを読み取れません';

  @override
  String get settingsImportUnlockFirst => '先に保管庫のロックを解除してください';

  @override
  String get settingsImportProgress => '読み込み中…';

  @override
  String settingsImportProgressCount(int current, int total) {
    return '$current / $total 件';
  }

  @override
  String get settingsImportAnalyzing => 'ファイルを分析中…';

  @override
  String settingsImportBitwardenFailed(String error) {
    return '読み込めませんでした：$error';
  }

  @override
  String settingsImportSuccess(
      int added, String replaced, String skipped, String errors) {
    return 'バックアップを復元しました：$added件追加$replaced$skipped$errors';
  }

  @override
  String settingsImportSuccessReplaced(int n) {
    return '、$n件上書き';
  }

  @override
  String settingsImportSuccessSkipped(int n) {
    return '、$n件スキップ';
  }

  @override
  String settingsImportSuccessErrors(int n) {
    return '、$n件失敗';
  }

  @override
  String settingsImportBitwardenSuccess(
      int imported, String skipped, String errors) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported件を読み込みました$skipped$errors',
    );
    return '$_temp0';
  }

  @override
  String settingsImportLostPasskeys(int n) {
    return '$n件のパスキーは読み込まれませんでした。元の保管庫を残しておいてください。削除すると、これらのアカウントにサインインできなくなることがあります。';
  }

  @override
  String settingsImportLostAttachments(int n) {
    return '$n件の項目に添付ファイルがありますが、ファイルは読み込まれませんでした。元のファイルを残しておいてください。';
  }

  @override
  String get settingsVersionTitle => 'バージョン';

  @override
  String vaultDetailTimeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分前',
    );
    return '$_temp0';
  }

  @override
  String vaultDetailTimeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count時間前',
    );
    return '$_temp0';
  }

  @override
  String routerLoadFailed(String error) {
    return '読み込めませんでした：$error';
  }

  @override
  String get routerItemNotFound => '項目が存在しないか、削除されています';

  @override
  String routerPageNotFound(String error) {
    return 'ページが見つかりません：$error';
  }

  @override
  String get brandCatPopular => '人気';

  @override
  String get brandCatCnSocial => 'SNS・メッセージ（中国）';

  @override
  String get brandCatCnShopping => 'ショッピング・生活（中国）';

  @override
  String get brandCatCnFinance => '金融（中国）';

  @override
  String get brandCatGlobalTech => 'グローバルテック';

  @override
  String get brandCatGlobalSocial => 'グローバルメッセージ';

  @override
  String get brandCatGlobalFinance => 'グローバル金融';

  @override
  String get brandCatGlobalShopping => 'グローバルショッピング';

  @override
  String get brandCatGlobalMedia => '動画配信・ニュース';

  @override
  String get brandCatTravel => '旅行';

  @override
  String get brandCatFood => 'グルメ・デリバリー';

  @override
  String get brandCatCloud => 'クラウド';

  @override
  String get brandCatEmail => 'メール';

  @override
  String get brandCatGaming => 'ゲーム';

  @override
  String get brandCatSecurity => 'セキュリティ・ツール';

  @override
  String get vaultErrorSetupFailed => '保管庫を初期化できませんでした。もう一度お試しください';

  @override
  String get vaultErrorUnlockUnknown => '保管庫でエラーが起きました。しばらくしてからもう一度お試しください';

  @override
  String get vaultErrorBiometricFailed =>
      '生体認証でロックを解除できませんでした。マスターパスワードを使用してください';

  @override
  String get vaultEditDraftRestored => '保管庫がロックされる前に保存していなかった編集内容を復元しました';

  @override
  String get vaultErrorBiometricNeedsPassword =>
      'このアップデートでは、一度マスターパスワードでロックを解除する必要があります。その後は再び生体認証でロックを解除できます。';

  @override
  String get vaultErrorOldPasswordWrong => '現在のパスワードが正しくありません';

  @override
  String get vaultErrorSaveNewMasterFailed => '新しいマスターパスワードを保存できませんでした';

  @override
  String get vaultErrorChangeMasterRollbackFailed =>
      'マスターパスワードを変更できず、ロールバックも完了しませんでした。すぐにデータを確認してください';

  @override
  String get vaultErrorChangeMasterRolledBack =>
      'マスターパスワードを変更できませんでした。データはロールバックされました';

  @override
  String get vaultErrorBackupCorrupted => 'バックアップファイルが破損しているか、対応していないバックアップです';

  @override
  String get authLockBiometricReason => '保管庫のロックを解除するため、本人確認を行ってください';

  @override
  String get settingsExportShareSubject => 'Keystow バックアップ';

  @override
  String get vaultDetailOpenUrlFailed => 'このリンクを開けませんでした';

  @override
  String get vaultEditLabelUrl => 'URL';

  @override
  String get vaultEditLabelTotp => 'TOTP';

  @override
  String get vaultEditLabelCvv => 'CVV';

  @override
  String get vaultTotpUnsupportedCode =>
      'この QR コードには対応していません。TOTP の2ファクタ認証用コードをスキャンしてください。';

  @override
  String get catNameRequired => 'カテゴリ名を入力してください';

  @override
  String get catNameDuplicate => '同じ名前のカテゴリがすでにあります';

  @override
  String catDeleteFailed(String error) {
    return '削除できませんでした：$error';
  }

  @override
  String settingsBannerLastBackupFailed(String targets) {
    return '⚠ 前回のバックアップに失敗したため（$targets）、最近の変更はバックアップされていない可能性があります。バックアップフォルダのアクセス権またはクラウドへの接続を確認し、「今すぐバックアップ」をタップして再試行してください。';
  }

  @override
  String get settingsExportCsvNotIncluded =>
      'Bitwarden の CSV 形式が対応していないため、カード、個人情報、ゴミ箱内の項目は含まれません。';

  @override
  String get settingsBackupDirInsideApp =>
      'App 自体のフォルダは使用できません。そこにあるバックアップは App を削除すると一緒に削除されます。iCloud Drive か、「このiPhone内」のほかのフォルダを選択してください。';

  @override
  String settingsImportInterrupted(int imported, int total) {
    return '自動ロックにより読み込みが中断されました：$total行中$imported件を読み込みました。同じファイルをもう一度読み込むと完了します。読み込み済みの項目はスキップされます。';
  }

  @override
  String get settingsImportBackupInterrupted =>
      '自動ロックにより復元が中断され、完了しませんでした。もう一度読み込んでください。';

  @override
  String get vaultEditAddCustomField => 'カスタムフィールドを追加';

  @override
  String get vaultEditCustomFieldNameHint => 'フィールド名';

  @override
  String get vaultEditCustomFieldValueHint => '値';

  @override
  String get vaultEditCustomFieldHide => '詳細画面で隠す';

  @override
  String get vaultEditExpMonthInvalid => '有効期限の月は1〜12で入力してください';

  @override
  String get vaultEditExpYearInvalid => '有効期限の年は2桁または4桁で入力してください';

  @override
  String get vaultEditKeyboardNext => '次へ';

  @override
  String get vaultEditKeyboardDone => '完了';

  @override
  String get settingsRebindBiometricsDone => '生体認証でのロック解除を再設定しました';

  @override
  String get bioPromptTitle => '本人確認';

  @override
  String get bioPromptHint => '生体認証を行ってください';

  @override
  String get bioNotRecognized => '認識できませんでした。もう一度お試しください。';

  @override
  String get bioSuccess => '確認しました';

  @override
  String get bioRequiredTitle => '生体認証が必要です';

  @override
  String get bioScreenLockRequiredTitle => '画面ロックが必要です';

  @override
  String get bioScreenLockSetupDescription => '先にシステム設定で画面ロックを設定してください。';

  @override
  String get bioGoToSettings => '設定を開く';

  @override
  String get bioGoToSettingsDescription =>
      'このデバイスには生体情報が登録されていません。システム設定で登録してください。';

  @override
  String get bioLockedOut =>
      '試行回数が多すぎるため、生体認証がロックされました。デバイスをロックしてからパスコードで解除すると、再び使えるようになります。';

  @override
  String get commonErrorGeneric => '問題が起きました。もう一度お試しください。';

  @override
  String get vaultErrorBackupWrongPassword => 'バックアップのパスワードが違います';

  @override
  String get vaultErrorBackupNewerVersion =>
      'このバックアップは新しいバージョンの App で作成されています。先に App をアップデートしてください。';

  @override
  String get lockForgotPasswordLink => 'マスターパスワードを忘れた場合';

  @override
  String get lockForgotTitle => 'マスターパスワードを忘れた場合';

  @override
  String get lockForgotNoRecoveryTitle => 'マスターパスワードは復旧できません';

  @override
  String get lockForgotNoRecoveryBody =>
      'マスターパスワードを知っているのはあなただけです。App はマスターパスワードを保存もアップロードもせず、開発者も確認やリセットはできません。マスターパスワードがなければ、このデバイスの保管庫は開けません。';

  @override
  String lockForgotBiometricBody(String item) {
    return '顔または指紋でまだロックを解除できる場合は、先に解除してから、設定で「$item」を選択してください。書き出したファイルは新しい保管庫に読み込めます。暗号化されたバックアップは使わないでください。忘れたマスターパスワードが必要になります。';
  }

  @override
  String get lockForgotRestoreTitle => 'データを消去してバックアップから復元できます';

  @override
  String get lockForgotRestoreBody =>
      'バックアップがある場合は、このデバイスのデータを消去し（App を削除して再インストールします。Android ではシステム設定で App のデータを消去することもできます）、新しい保管庫を作成してから、バックアップから復元します。このデバイス上のバックアップされていないデータはすべて失われます。';

  @override
  String get lockForgotRestoreIosBody =>
      'バックアップが「ファイル」App の Keystow フォルダにある場合は、先に別の場所へ移動してください。App を削除すると、このフォルダも一緒に削除されます。';

  @override
  String get lockForgotDesktopTitle => '新しい保管庫を作成してバックアップから復元できます';

  @override
  String get lockForgotDesktopBody =>
      'このコンピュータでは、App を削除してもデータは消えません。バックアップがある場合は、Keystow を完全に終了し、下のフォルダの名前を変更して残しておきます（削除しないでください）。もう一度 Keystow を開いて新しい保管庫を作成し、バックアップから復元します。バックアップしていない内容は、名前を変更したフォルダに残っているので、マスターパスワードを思い出したときに役立ちます。';

  @override
  String get lockForgotDesktopFolder => 'データフォルダ';

  @override
  String get lockForgotBackupTitle => 'バックアップの復元には作成時のマスターパスワードが必要です';

  @override
  String get lockForgotBackupBody =>
      'バックアップは作成時に使用していたマスターパスワードで暗号化されており、復元にはそのパスワードが必要です。忘れたパスワードで作成したバックアップは、同じく復元できません。';

  @override
  String get lockForgotBack => 'ロック解除に戻る';

  @override
  String get lockShowPassword => 'パスワードを表示';

  @override
  String get lockHidePassword => 'パスワードを隠す';

  @override
  String get setupNoRecoveryTitle => 'マスターパスワードを覚えておいてください';

  @override
  String get setupNoRecoveryBody =>
      'マスターパスワードは復旧もリセットもできません。忘れると、保管庫も、そのパスワードで暗号化されたバックアップも開けなくなります。書き留めて安全な場所に保管してください。';

  @override
  String get setupWeakTitle => 'このマスターパスワードは弱いです';

  @override
  String get setupWeakBody =>
      'このマスターパスワードは推測されやすいです。デバイスやバックアップファイルを手に入れた人は、オフラインで何度でもパスワードを試せます。大文字・小文字・数字・記号を組み合わせた12文字以上のパスワードか、ランダムな単語をいくつか組み合わせたものを使用してください。';

  @override
  String get setupWeakUseAnyway => 'このまま使用';

  @override
  String get setupWeakChange => '変更する';

  @override
  String get setupHaveBackup => 'バックアップがある場合は復元';

  @override
  String get appErrorTitle => '問題が起きました';

  @override
  String get appErrorBody =>
      '画面のこの部分を表示できませんでした。戻ってもう一度お試しください。何度も起きる場合は App を再起動してください。';

  @override
  String get settingsLastBackupLocal => '前回のローカルバックアップ';

  @override
  String get settingsLastBackupICloud => '前回の iCloud バックアップ';

  @override
  String get settingsLastBackupGDrive => '前回の Google Drive バックアップ';

  @override
  String get settingsLastBackupNever => 'なし';

  @override
  String get settingsBackupLocalFailed =>
      'ローカルバックアップに失敗しました。バックアップフォルダのアクセス権を確認してください。';

  @override
  String get settingsBackupICloudFailed =>
      'iCloud バックアップに失敗しました。iCloud へのサインインと空き容量を確認してください。';

  @override
  String get settingsBackupGDriveFailed =>
      'Google Drive バックアップに失敗しました。理由は「設定」の Google Drive の行を確認してください。';

  @override
  String get settingsBackupTargetLocal => 'ローカル';

  @override
  String get settingsBackupTargetSeparator => '、';

  @override
  String get settingsBackupUpToDate => '前回のバックアップから変更はありません。最新の状態です。';

  @override
  String get settingsBackupInProgress => 'バックアップ中…';

  @override
  String get settingsGDriveSessionExpired => 'サインアウトされました。タップしてもう一度サインイン';

  @override
  String get settingsGDriveChecking => '確認中…';

  @override
  String settingsBackupAfterSetup(String setting, String result) {
    return '$setting。$result';
  }

  @override
  String restoreBackupInfo(String time, int count) {
    return '$timeのバックアップ\n$count件の項目';
  }

  @override
  String restoreBackupInfoTrash(int n) {
    return '（ゴミ箱内に$n件）';
  }

  @override
  String get restoreBackupTimeUnknown => '日時不明';

  @override
  String get restoreWrongPasswordRetry =>
      'パスワードが違います。このバックアップを作成したときのマスターパスワードを入力してください。';

  @override
  String restoreFailedTitlesTitle(int n) {
    return '$n件の項目を復元できませんでした';
  }

  @override
  String restoreFailedTitlesMore(int n) {
    return '…ほか$n件';
  }

  @override
  String get restoreTitle => 'バックアップから復元';

  @override
  String get restoreIntro =>
      '復元するバックアップを選択してください。バックアップ作成時に使用していたマスターパスワードが必要です。';

  @override
  String get restoreNoVaultTitle => '先に保管庫を作成してください';

  @override
  String get restoreNoVaultAction => 'マスターパスワードを設定';

  @override
  String get restoreSectionLocal => 'バックアップフォルダ';

  @override
  String get restoreSectionICloud => 'iCloud Drive';

  @override
  String get restoreEmpty => 'バックアップが見つかりません';

  @override
  String get restoreEmptyReinstallHint =>
      'App を再インストールした場合でも、以前のバックアップはこのスマートフォンに残っています。Android では App からその一覧を表示できないだけです。下の「ほかのバックアップファイルを選択…」をタップし、「ダウンロード › PasswordVault Backups」で最新のファイルを選んでください。';

  @override
  String get restoreLoadFailed => 'バックアップを読み込めませんでした';

  @override
  String get restoreSignInRequired =>
      'バックアップを表示するには、もう一度 Google Drive にサインインしてください';

  @override
  String get restoreGoogleSignIn => 'Google にサインインして Google Drive 内のバックアップを表示';

  @override
  String get restoreTapToSignIn => 'タップしてサインイン';

  @override
  String get restoreTapToRetry => 'タップして再試行';

  @override
  String get restoreICloudEmptyHint =>
      '新しいスマートフォンや初期化したスマートフォンでは、iCloud に表示されるまで時間がかかることがあります。タップしてもう一度確認';

  @override
  String get restoreICloudSignIn => '先に iCloud にサインインしてください';

  @override
  String get restoreICloudSignInHint =>
      'iOS の「設定」で iCloud にサインインし、iCloud Drive をオンにしてから、ここに戻ってください';

  @override
  String get restoreSwitchAccountTitle => '今後はこのアカウントにバックアップしますか？';

  @override
  String restoreSwitchAccountContent(String email) {
    return '$email は自動バックアップに使用しているアカウントではありません。「復元のみに使う」を選ぶと、このページを離れるときにサインアウトします。自動バックアップは元のアカウントのままで、設定でもう一度サインインするまで再開しません。';
  }

  @override
  String get restoreSwitchAccountKeep => '復元のみに使う';

  @override
  String get restoreSwitchAccountUse => 'このアカウントにバックアップ';

  @override
  String get restoreThisVault => 'この保管庫';

  @override
  String get restoreOtherVault => '別の保管庫';

  @override
  String get restorePickFile => 'ほかのバックアップファイルを選択…';

  @override
  String get restoreReadFailed => 'このバックアップを読み取れませんでした';

  @override
  String get settingsRestoreFromBackup => 'バックアップから復元';

  @override
  String get settingsTimeoutImmediate => 'すぐに';

  @override
  String get settingsBiometricUnlock => '生体認証でロック解除';

  @override
  String get settingsBiometricEnabled => '生体認証でのロック解除をオンにしました';

  @override
  String get settingsBiometricDisabled => '生体認証でのロック解除をオフにしました';

  @override
  String get settingsBiometricWeakFace =>
      'このスマートフォンの顔認証はセキュリティレベルが低いため、ロック解除と自動入力には使えません。システム設定で指紋を追加してください。';

  @override
  String get settingsAllowScreenshots => 'スクリーンショットを許可';

  @override
  String get settingsAllowScreenshotsDetail =>
      'オフにすると、App の画面はスクリーンショットにも画面収録にも写りません';

  @override
  String get settingsAutofill => '自動入力';

  @override
  String get settingsAutofillOn => 'オン';

  @override
  String get settingsAutofillOff => 'オフ';

  @override
  String get settingsAutofillCopyCode => '確認コードをコピー';

  @override
  String get settingsAutofillCopyCodeDetail =>
      '自動入力でパスワードを入力するときに、そのログインの現在のコードをコピーします';

  @override
  String get settingsAutofillDialogTitle => 'パスワードの自動入力';

  @override
  String get settingsAutofillStatusOn => 'この App が自動入力サービスに設定されています。';

  @override
  String get settingsAutofillStatusOff =>
      'この App はまだ自動入力サービスに設定されていません。システム設定で選択してください。';

  @override
  String get settingsAutofillRequirements =>
      '使う前に：\n1. この「設定」で生体認証でのロック解除をオンにしてください。入力する前に毎回これで確認します。\n2. App（Webサイトではない）の場合は、その項目にアドレスを androidapp://パッケージ名 の形式で追加してください。例：androidapp://com.example.app\n3. Chrome で「設定 › 自動入力サービス」を開き、「別のサービスを使用して自動入力する」を選択してください。\n\nページで確認コードの入力欄が指定されている場合は、Keystow がコードも入力できます。';

  @override
  String get settingsAutofillStatusOnIos => '「自動入力とパスワード」で Keystow がオンになっています。';

  @override
  String get settingsAutofillStatusOffIos =>
      'まだオンになっていません。「設定 › 一般 › 自動入力とパスワード」で Keystow をオンにしてください。';

  @override
  String get settingsAutofillRequirementsIos =>
      '使いかた：Safari やほかの App のサインイン画面で、キーボードの上に表示される候補をタップするか、「パスワード」をタップして Keystow を選び、Face ID またはマスターパスワードでロックを解除します。\nログインに Webサイトのアドレスを追加すると、そのサイトで候補として表示されます。\niOS 18 以降では、確認コードがあるログインについて、Keystow が確認コードも入力できます。';

  @override
  String get settingsAutofillOpenSettings => 'システム設定を開く';

  @override
  String get settingsExportBackupNote =>
      'このバックアップは現在のマスターパスワードで保護されます。復元にはこのパスワードが必要です。あとでマスターパスワードを変更しても同じです。';

  @override
  String get settingsExportBackupContinue => '書き出す';

  @override
  String get settingsBackupInAppFolderTitle => 'バックアップが Keystow フォルダにあります';

  @override
  String get settingsBackupInAppFolderContent =>
      'App を削除すると、このフォルダも一緒に削除されます。「ファイル」App でバックアップを別の場所に移動してください。';

  @override
  String get settingsBackupInAppFolderOk => 'OK';

  @override
  String get settingsChangePwdSuccessOldBackups =>
      'マスターパスワードを変更しました。これまでに作成したバックアップの復元には、引き続き古いパスワードが必要です。';

  @override
  String get settingsImportCsv => 'ほかのパスワード管理アプリから読み込む';

  @override
  String get settingsImportCsvSources =>
      'Bitwarden、1Password、KeePass、LastPass、Enpass、Chrome、Safari などから書き出したファイル';

  @override
  String get settingsImportCsvUnrecognized =>
      'このファイルは認識できません。対応形式：Bitwarden（CSV または JSON。パスワード保護された JSON を含む）、1Password（.1pux または CSV）、KeePass / KeePassXC（.kdbx、XML、CSV）、Enpass（JSON）、Dashlane（書き出した zip またはその中の CSV ファイル）、および LastPass、Proton Pass、NordPass、RoboForm、Chrome、Edge、Firefox、Safari から書き出した CSV。';

  @override
  String get settingsImportEncryptedFile =>
      'この Bitwarden の書き出しファイルはアカウントのキーで暗号化されており、その Bitwarden アカウントでしか開けません。Bitwarden から .json として、またはファイルパスワード付きの暗号化された .json として書き出し直してください。';

  @override
  String get settingsImportFilePasswordBitwarden => '書き出しファイルのパスワードを入力';

  @override
  String get settingsImportFilePasswordKeePass => 'KeePass のマスターパスワードを入力';

  @override
  String get settingsImportFilePasswordLabel => 'ファイルのパスワード';

  @override
  String get settingsImportFileWrongPassword => 'パスワードが違います。もう一度お試しください。';

  @override
  String get settingsImportKeePassWrongPassword =>
      'マスターパスワードまたはキーファイルが違います。もう一度お試しください。';

  @override
  String get settingsImportKeyFile => 'キーファイル';

  @override
  String get settingsImportKeyFileNone => 'なし（任意）';

  @override
  String get settingsImportKeyFileChoose => '選択';

  @override
  String get settingsImportKeyFileRemove => 'キーファイルを使用しない';

  @override
  String settingsImportUnsupportedFile(String detail) {
    return 'このファイルは、まだ対応していないバージョンまたは暗号化方式を使用しています（$detail）。元の App から XML または CSV として書き出し、そのファイルを読み込んでください。';
  }

  @override
  String get settingsBackupDirNotWritable => 'このフォルダには書き込めません。別のフォルダを選択してください。';

  @override
  String get settingsIosStopLocalBackup => 'このフォルダへのバックアップを停止';

  @override
  String get settingsIosStopLocalBackupTitle => 'ローカルバックアップを停止しますか？';

  @override
  String get settingsIosStopLocalBackupContent =>
      'このフォルダには今後、自動バックアップが書き込まれなくなります。すでにあるバックアップファイルは残ります。';

  @override
  String get settingsIosStopLocalBackupNoCloud =>
      'クラウドへのバックアップがオフのため、もう一度設定するまで自動バックアップは停止します。';

  @override
  String get settingsIosStopLocalBackupConfirm => '停止';

  @override
  String get settingsIosLocalBackupStopped =>
      'このフォルダへのバックアップを停止しました。クラウドへのバックアップは続きます';

  @override
  String get settingsLicenses => 'オープンソースライセンス';

  @override
  String get settingsFeedback => 'フィードバック';

  @override
  String get settingsPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get settingsComingSoon => '近日公開';

  @override
  String get settingsOpenLinkFailed => 'リンクを開けませんでした';

  @override
  String get vaultDetailSectionPasswordHistory => 'パスワードの履歴';

  @override
  String vaultDetailPasswordHistoryShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '以前のパスワードを表示（$count件）',
    );
    return '$_temp0';
  }

  @override
  String get vaultDetailPasswordHistoryHide => '以前のパスワードを隠す';

  @override
  String vaultDetailPasswordHistoryEntry(String date) {
    return '$dateに変更';
  }

  @override
  String get vaultListQuickCopyCopyTotpCode => '確認コードをコピー';

  @override
  String get vaultListQuickCopyLabelTotpCode => '確認コード';

  @override
  String get vaultListEmptyRestoreHint => 'バックアップがある場合は復元';

  @override
  String vaultHealthReusedGroup(int count) {
    return '$count件の項目が同じパスワードを使用しています';
  }

  @override
  String get vaultTotpPermissionDeniedTitle => 'カメラへのアクセスがオフです';

  @override
  String get vaultTotpPermissionDeniedBody =>
      'スキャンにはカメラが必要です。システム設定でこの App にカメラへのアクセスを許可するか、キーを手動で入力してください。';

  @override
  String get vaultTotpCameraErrorTitle => 'カメラを使用できません';

  @override
  String get vaultTotpCameraErrorBody => 'カメラを起動できませんでした。キーを手動で入力できます。';

  @override
  String get vaultTotpOpenSettings => '設定を開く';

  @override
  String get vaultTotpOpenSettingsFailed =>
      'システム設定を開けませんでした。システム設定で、この App のカメラへのアクセスをオンにしてください。';

  @override
  String get vaultA11yShow => '表示';

  @override
  String get vaultA11yHide => '隠す';

  @override
  String get vaultA11yOpenUrl => 'Webサイトを開く';

  @override
  String get vaultA11yFavorite => 'お気に入りに追加';

  @override
  String get vaultA11yUnfavorite => 'お気に入りから削除';

  @override
  String get vaultA11ySearch => '検索';

  @override
  String get vaultA11yLock => '保管庫をロック';

  @override
  String get vaultA11yBack => '戻る';

  @override
  String get vaultA11yGeneratePassword => 'パスワードを生成';

  @override
  String get vaultA11yNewItem => '新規項目';

  @override
  String get vaultA11yScanQr => 'QR コードをスキャン';

  @override
  String get vaultA11yRemove => '削除';

  @override
  String get catA11yReorder => 'ドラッグして並べ替え';

  @override
  String vaultListBackupFailingBanner(int count) {
    return 'バックアップが$count回続けて失敗しています。タップして確認してください。';
  }

  @override
  String vaultListSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の項目を検索',
      zero: '検索',
    );
    return '$_temp0';
  }

  @override
  String get vaultListFilterFavorites => 'お気に入り';

  @override
  String vaultListHealthWeak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '弱いパスワード$count件',
    );
    return '$_temp0';
  }

  @override
  String vaultListHealthReused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '使い回されたパスワード$count組',
    );
    return '$_temp0';
  }

  @override
  String get vaultListRecentlyUsed => '最近使った項目';

  @override
  String vaultA11yCopyPasswordOf(String title) {
    return '$titleのパスワードをコピー';
  }

  @override
  String get vaultA11ySort => '並べ替え';

  @override
  String get vaultA11yRefresh => '更新';

  @override
  String get vaultDetailTotpCode => '確認コード';

  @override
  String get settingsSectionVault => '保管庫';

  @override
  String get settingsSectionBackupSync => 'バックアップと同期';

  @override
  String get settingsBackupLocalGroup => 'このデバイス';

  @override
  String get settingsBackupCloudGroup => 'クラウド';

  @override
  String get settingsDataTransfer => '読み込みと書き出し';

  @override
  String get genA11yHistory => '生成履歴';

  @override
  String get settingsAppearance => '外観モード';

  @override
  String get appearanceTitle => '外観モード';

  @override
  String get themeModeSystem => 'システムに合わせる';

  @override
  String get themeModeLight => 'ライト';

  @override
  String get themeModeDark => 'ダーク';

  @override
  String syncJoin(String a, String b) {
    return '$a、$b';
  }

  @override
  String get syncNameSeparator => '、';

  @override
  String syncTimeToday(String time) {
    return '今日 $time';
  }

  @override
  String syncTimeYesterday(String time) {
    return '昨日 $time';
  }

  @override
  String get syncedJustNow => 'たった今同期';

  @override
  String get syncLinkOffline => 'このネットワーク上にありません';

  @override
  String get syncLinkConnecting => '接続中';

  @override
  String get syncLinkConnected => '接続済み';

  @override
  String get syncLinkPeerLocked => '相手がロック中';

  @override
  String get syncLinkPeerTooOld => '相手の Keystow のアップデートが必要';

  @override
  String get syncLinkSelfTooOld => 'このデバイスの Keystow をアップデート';

  @override
  String get syncLinkSyncing => '同期中';

  @override
  String syncHintPeerLocked(String name) {
    return '$nameはロックされています。ロックを解除すると同期が再開します。';
  }

  @override
  String syncHintPeerTooOld(String name) {
    return '$nameの Keystow を最新バージョンにアップデートしてください。';
  }

  @override
  String get syncHintSelfTooOld => 'このデバイスの Keystow を最新バージョンにアップデートしてください。';

  @override
  String syncHintOffline(String name) {
    return '$nameが見つかりません。両方のデバイスが同じ Wi-Fi に接続されている必要があります。';
  }

  @override
  String get syncUnnamedDevice => 'もう一方のデバイス';

  @override
  String get syncErrBadCodeTitle => 'ペアリング用のコードではありません';

  @override
  String get syncErrBadCodeBody =>
      'もう一方のデバイスの Keystow に表示されている QR コードをスキャンしてください。';

  @override
  String get syncErrExpiredTitle => 'QR コードの有効期限が切れました';

  @override
  String get syncErrExpiredBody =>
      'QR コードの有効期限は2分で、使えるのは1回だけです。もう一方のデバイスで新しいコードを表示して、もう一度スキャンしてください。';

  @override
  String syncErrUnreachableTitle(String name) {
    return '$nameに接続できません';
  }

  @override
  String get syncErrUnreachableBody =>
      '両方のデバイスが同じ Wi-Fi に接続されている必要があります。ゲストネットワークではデバイス同士が接続できないことが多いため、別のネットワークをお試しください。';

  @override
  String get syncErrRejectedTitle => 'ペアリングがキャンセルされました';

  @override
  String syncErrRejectedBody(String name) {
    return '$nameで確認されなかったか、本人確認に失敗しました。データは一切送信されていません。';
  }

  @override
  String get syncErrNotMergedTitle => '統合されませんでした';

  @override
  String syncErrNotMergedBody(String name) {
    return '$nameでキャンセルされたか、接続が切れました。プレビュー用に送信されたデータは保存されていません。どちらの保管庫も変更されていません。';
  }

  @override
  String get syncErrPeerTooOldTitle => '相手のデバイスのバージョンが古すぎます';

  @override
  String get syncErrSelfTooOldTitle => 'このデバイスのバージョンが古すぎます';

  @override
  String get syncErrNoPermissionTitle => '「ローカルネットワーク」へのアクセス権がありません';

  @override
  String get syncErrNoPermissionBody =>
      'Keystow が同じ Wi-Fi 上にあるほかのデバイスを見つけるために必要です。システム設定でオンにしてください。';

  @override
  String get syncErrFailedTitle => 'ペアリングが完了しませんでした';

  @override
  String get syncErrFailedBody => '問題が起きました。保管庫は変更されていません。もう一度お試しください。';

  @override
  String get syncSendTooLong => 'テキストが長すぎます。上限は 100 KB です';

  @override
  String get syncSendEmpty => 'クリップボードにテキストがありません';

  @override
  String get syncSendOffline => '送信できませんでした。相手のデバイスがオフラインです';

  @override
  String get syncTitle => 'デバイスと同期';

  @override
  String get syncNow => '今すぐ同期';

  @override
  String get syncNowFailed => '同期が完了しませんでした。もう一度お試しください';

  @override
  String get syncNowDone => '同期しました';

  @override
  String get syncOtherDevices => 'その他のデバイス';

  @override
  String get syncPairedDevices => 'ペアリング済みのデバイス';

  @override
  String get syncClipboard => 'クリップボード';

  @override
  String syncClipboardOnWith(String names) {
    return 'オン、$names';
  }

  @override
  String get syncClipboardOnNone => 'オン、デバイス未選択';

  @override
  String get syncClipboardOff => 'オフ';

  @override
  String get syncHowTitle => '同期のしくみ';

  @override
  String get syncHowBody =>
      '両方のデバイスを同じ Wi-Fi に接続し、それぞれで Keystow を開いてロックを解除すると、自動的に同期します。データは暗号化して直接送信され、サーバは経由しません。';

  @override
  String get syncScanToPair => 'スキャンしてペアリング';

  @override
  String get syncShowMyCode => 'このスマートフォンのコードを表示';

  @override
  String syncConflictsBanner(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n件の項目が両方のデバイスで変更されました',
    );
    return '$_temp0';
  }

  @override
  String get syncEmptyTitle => 'コンピュータと同期';

  @override
  String get syncEmptyBody =>
      '保管庫とクリップボードを、同じ Wi-Fi 上で直接同期します。データは暗号化して直接送信され、サーバは経由しません。';

  @override
  String get syncEmptyStep1 => 'コンピュータに Keystow をインストール';

  @override
  String get syncEmptyStep1Body => 'コンピュータとスマートフォンを同じ Wi-Fi に接続してください';

  @override
  String get syncEmptyStep2Body => 'コンピュータに QR コードが表示されます';

  @override
  String get syncEmptyStep3 => 'このスマートフォンでスキャン';

  @override
  String get syncEmptyStep3Body => '別のスマートフォンとも同じ方法でペアリングできます';

  @override
  String get syncUndoTitle => '最初の統合を取り消す';

  @override
  String get syncUndoConfirm => '統合を取り消す';

  @override
  String get syncUndoDone => '取り消しました。保管庫は統合前の状態に戻りました';

  @override
  String get syncPausedTitle => '同期を一時停止中';

  @override
  String get syncPausedBody => 'バックアップから保管庫を復元しました。ほかのデバイスにも反映するかどうかを選んでください。';

  @override
  String get syncPausedPush => 'ほかのデバイスも復元内容に更新';

  @override
  String get syncPausedPushConfirm => '更新';

  @override
  String get syncPausedOnlyHere => 'このデバイスだけ復元';

  @override
  String get syncPausedOnlyHereBody =>
      'すべてのデバイスのペアリングが解除され、ほかのデバイスは今のまま変わりません。もう一度同期するには、ペアリングし直す必要があります。';

  @override
  String get syncPausedOnlyHereConfirm => 'ペアリングを解除';

  @override
  String get syncProblemUnavailable =>
      '現在同期できません。Keystow を終了して開き直してください。それでも解決しない場合は、デバイスを再起動してください。';

  @override
  String get syncOpenSettings => '設定を開く';

  @override
  String get syncOpenSettingsFailed =>
      'システム設定を開けませんでした。ご自分でシステム設定を開き、Keystow を探してください';

  @override
  String get syncDeviceTitle => 'デバイス';

  @override
  String get syncConnect => '接続';

  @override
  String get syncRename => '名前';

  @override
  String get syncRenameTitle => '名前を変更';

  @override
  String get syncRenameNote => 'このデバイスでの表示名だけが変わります。';

  @override
  String get syncVaultSwitch => '保管庫を同期';

  @override
  String get syncVaultSwitchBody => '項目、カテゴリ、アイコン、ゴミ箱';

  @override
  String get syncClipboardSwitch => 'クリップボードを同期';

  @override
  String get syncClipboardSwitchBody => 'Keystow を開いている間、テキストを送受信します';

  @override
  String get syncLastSync => '前回の同期';

  @override
  String get syncLastSyncNever => 'まだ同期していません';

  @override
  String syncLastSyncCounts(int received, int sent) {
    return '受信した変更$received件、送信した変更$sent件';
  }

  @override
  String get syncPairedAt => 'ペアリング日';

  @override
  String syncPairedOn(String date) {
    return '$dateにペアリング';
  }

  @override
  String syncNamePaired(String name, String date) {
    return '$name（$dateにペアリング）';
  }

  @override
  String get syncPairedAtBody => '接続は暗号化され、毎回デバイスが本物か確認します';

  @override
  String get syncRemoveNote => '削除すると同期が止まります。そのデバイスにすでに同期されたデータは削除されません。';

  @override
  String get syncRemove => 'デバイスを削除';

  @override
  String syncRemoveTitle(String name) {
    return '$nameを削除しますか？';
  }

  @override
  String get syncRemoveConfirm => '削除';

  @override
  String get syncTroubleLink => '接続できない場合';

  @override
  String syncedAt(String time) {
    return '$timeに同期';
  }

  @override
  String syncedAgo(String time) {
    return '$timeに同期';
  }

  @override
  String get syncScanTitle => 'QRコードをスキャン';

  @override
  String get syncScanHint => 'もう一方のデバイスの Keystow に表示されている QR コードに向けてください';

  @override
  String get syncScanCameraDenied =>
      'スキャンにはカメラが必要です。システム設定で Keystow にカメラの使用を許可してください。';

  @override
  String get syncScanCameraError =>
      'カメラを起動できませんでした。代わりにこのスマートフォンに QR コードを表示し、別のスマートフォンでスキャンできます。';

  @override
  String get syncTorch => 'フラッシュライト';

  @override
  String get syncPairTitle => 'ペアリング';

  @override
  String get syncPairConnecting => '接続中';

  @override
  String syncPairConnectingTo(String name) {
    return '$nameに接続中';
  }

  @override
  String get syncPairKeepOpen => '両方のデバイスで Keystow を開いたままにしてください。';

  @override
  String get syncPairTargetComputer => 'ペアリングするコンピュータ';

  @override
  String get syncPairTargetPhone => 'ペアリングするスマートフォン';

  @override
  String get syncPairAfter => 'ペアリング後';

  @override
  String get syncPairMergeTitle => '両方の保管庫が統合されます';

  @override
  String get syncPairMergeBody => 'その後の変更は、ペアリング済みのすべてのデバイスに同期されます';

  @override
  String get syncPairMasterTitle => 'マスターパスワードはデバイスごとに別々';

  @override
  String get syncPairMasterBody => '1台で変更しても、もう1台には影響しません';

  @override
  String get syncPairSecureTitle => '通信はすべて暗号化';

  @override
  String get syncPairSecureBody => '同じ Wi-Fi 上のほかの人には何も見えません';

  @override
  String get syncPairSameCode => 'もう1台にも同じ数字が表示されていることを確認してください';

  @override
  String get syncPairConfirmFace => 'Face ID でペアリングを確認';

  @override
  String get syncPairConfirmTouch => 'Touch ID でペアリングを確認';

  @override
  String get syncPairConfirmBiometric => '本人確認をしてペアリング';

  @override
  String get syncPairConfirmPassword => 'マスターパスワードでペアリングを確認';

  @override
  String syncPairReason(String name) {
    return '$nameと保管庫を同期するため、本人確認を行ってください';
  }

  @override
  String get syncPairNotVerified => '本人確認ができなかったため、ペアリングしていません';

  @override
  String get syncPairCodeTitle => '数字は一致していますか？';

  @override
  String syncPairCodeBody(String name) {
    return '$nameにも6桁の数字が表示されています。同じ場合だけ続けてください。';
  }

  @override
  String get syncPairCodeSame => '一致、ペアリングする';

  @override
  String get syncPairCodeDifferent => '一致しない';

  @override
  String syncPairWaiting(String name) {
    return '$nameの確認を待っています';
  }

  @override
  String get syncPairWaitingBody => '相手のデバイスで確認してください。';

  @override
  String get syncMerging => '統合中';

  @override
  String syncMergingBody(String name) {
    return '$nameと保管庫を統合しています。まもなく完了します。Keystow を閉じないでください。';
  }

  @override
  String syncDoneTitle(String name) {
    return '$nameとペアリングしました';
  }

  @override
  String get syncDoneBody =>
      '今後は、同じ Wi-Fi で両方のデバイスの Keystow を開いていれば、自動的に同期します。この統合は、7日以内なら「デバイスと同期」で取り消せます。';

  @override
  String get syncPairRescan => 'もう一度スキャン';

  @override
  String get syncPairNewCode => '新しいコードを表示';

  @override
  String get syncShowCodeTitle => '別のスマートフォンでスキャン';

  @override
  String get syncShowCodeBody =>
      'もう1台のスマートフォンで Keystow を開き、「デバイスと同期」で「スキャンしてペアリング」をタップしてください。';

  @override
  String syncShowCodeLeft(String time) {
    return 'あと$timeで無効、使えるのは1回だけ';
  }

  @override
  String get syncShowCodeA11y => 'ペアリング用 QR コード';

  @override
  String get syncMergeTitle => '保管庫を統合';

  @override
  String syncMergeSummary(int local, String name, int remote, int total) {
    return 'このスマートフォンには$local件、$nameには$remote件の項目があります。統合後はどちらも$total件になります。';
  }

  @override
  String get syncMergeGainPhone => 'スマートフォンに追加';

  @override
  String get syncMergeGainComputer => 'コンピュータに追加';

  @override
  String get syncMergeGainPeer => '相手に追加';

  @override
  String get syncMergeSame => '同じ項目を統合';

  @override
  String get syncMergeSimilar => '重複の可能性';

  @override
  String syncMergeSimilarCount(int n) {
    return '$n件、すべて残します';
  }

  @override
  String get syncMergeRemoved => 'どちらかで削除した項目';

  @override
  String get syncMergeRemovedBody => '「削除」を選んだ項目は両方のゴミ箱に入ります。30日以内なら戻せます。';

  @override
  String get syncMergeRemovedPhone => 'このスマートフォンで削除';

  @override
  String get syncMergeRemovedComputer => 'このコンピュータで削除';

  @override
  String syncMergeRemovedPeer(String name) {
    return '$nameで削除';
  }

  @override
  String get syncMergeKeep => '残す';

  @override
  String get syncMergeDiffPassword => 'パスワードが異なる';

  @override
  String get syncMergeDiffWebsite => 'Webサイトが異なる';

  @override
  String get syncMergeDiffUsername => 'ユーザ名が異なる';

  @override
  String get syncMergeSnapshot => '統合の前に、両方のデバイスでスナップショットを保存します。7日以内なら取り消せます。';

  @override
  String get syncMergeStart => '統合を開始';

  @override
  String get syncMergeLater => '今は統合しない';

  @override
  String get syncClipToComputer => 'コンピュータに送信';

  @override
  String get syncClipToPhone => 'スマートフォンに送信';

  @override
  String get syncClipToDevices => 'ほかのデバイスに送信';

  @override
  String get syncClipToHint => '送信後、相手のデバイスでそのままペースト。30秒後に消去されます';

  @override
  String get syncClipToComputerHint => '送信後、コンピュータでそのままペースト。30秒後に消去されます';

  @override
  String get syncClipAllDevices => 'オンラインのすべてのデバイス';

  @override
  String get syncClipPick => '送信先';

  @override
  String get syncClipPasteSend => 'ペーストして送信';

  @override
  String get syncClipRecent => '最近';

  @override
  String get syncClipRecentNote => 'ロックすると消去';

  @override
  String get syncClipRecentEmpty => 'まだ履歴はありません';

  @override
  String get syncClipClear => '履歴を消去';

  @override
  String get syncClipThisPhone => 'このスマートフォン';

  @override
  String get syncClipCopied => 'コピーしました';

  @override
  String get syncClipLimit => 'Keystow を開いている間だけ送受信できます。これはスマートフォンのシステムの制限です。';

  @override
  String get syncClipSwitch => 'クリップボード同期';

  @override
  String get syncClipOffTitle => 'コンピュータとスマートフォンでテキストをやり取り';

  @override
  String get syncClipOffBody =>
      'コンピュータでコピーしたテキストは、スマートフォンで Keystow を開いているときに届きます。タップするとコピーできます。スマートフォンで「ペーストして送信」をタップすると、コンピュータでそのままペーストできます。';

  @override
  String get syncClipOffPrivacy =>
      'ペアリングしたデバイス間だけで暗号化して送信し、サーバは経由しません。ほかのパスワードマネージャが非表示の印を付けた内容は、自動では送信されません。';

  @override
  String get syncClipChoose => '同期するデバイス';

  @override
  String get syncClipNoPeer => 'テキストを送受信するには、先にデバイスをペアリングしてください。';

  @override
  String get syncSendTitle => 'ほかのデバイスに送信';

  @override
  String get syncSendBody => '相手側ですぐにペーストできます。30秒後に自動的に消去されます。';

  @override
  String get syncSendPassword => 'パスワード';

  @override
  String get syncSendCode => '確認コード';

  @override
  String get syncSendUsername => 'ユーザ名';

  @override
  String get syncSend => '送信';

  @override
  String syncSendTo(String name) {
    return '$nameに送信';
  }

  @override
  String syncSendDone(String name) {
    return '$nameに送信しました。30秒後に消去されます';
  }

  @override
  String get syncSendNothing => 'この項目には、送信できるパスワード、確認コード、ユーザ名がありません。';

  @override
  String get syncSendNoPeer => 'ペアリング済みのデバイスはまだありません。';

  @override
  String get syncClose => '閉じる';

  @override
  String get syncTroubleComputer => 'コンピュータに接続できません';

  @override
  String get syncTroublePhone => 'スマートフォンに接続できません';

  @override
  String syncTroubleNotFound(String name) {
    return '$nameが見つかりません';
  }

  @override
  String get syncTroubleSteps => '次の順に確認してください：';

  @override
  String get syncTroubleWifi => '同じ Wi-Fi に接続';

  @override
  String get syncTroubleWifiBody => 'ゲストネットワークではデバイス同士が接続できないことがよくあります';

  @override
  String get syncTroubleOpenComputer => 'コンピュータで Keystow を開いてロックを解除';

  @override
  String get syncTroubleOpenComputerBody => 'スリープ中は接続できません';

  @override
  String get syncTroubleOpenPhone => 'もう1台のスマートフォンで Keystow を開いてロックを解除';

  @override
  String get syncTroubleOpenPhoneBody => 'ほかの App に切り替えると接続が切れます';

  @override
  String get syncTroublePermission => 'ローカルネットワークへのアクセスを許可';

  @override
  String get syncTroublePermissionBody => 'システム設定で Keystow を探してオンにします';

  @override
  String get syncTroubleRetry => 'もう一度探す';

  @override
  String get syncTroubleManualComputer => 'コンピュータのアドレスを入力';

  @override
  String get syncTroubleManualPhone => 'スマートフォンのアドレスを入力';

  @override
  String syncTroubleStillNot(String name) {
    return 'まだ$nameが見つかりません';
  }

  @override
  String syncTroubleFound(String name) {
    return '$nameに接続しました';
  }

  @override
  String get syncAddressLabel => 'アドレス';

  @override
  String get syncAddressHint => '例：192.168.1.8';

  @override
  String get syncAddressBody => 'アドレスは、相手のデバイスのネットワーク設定で確認できます。';

  @override
  String get syncAddressInvalid =>
      'アドレスの形式が正しくありません。192.168.1.8 または 192.168.1.8:51234 のように入力してください';

  @override
  String get syncAddressFailed => 'このアドレスに接続できませんでした。確認してもう一度お試しください';

  @override
  String get syncDesktopAdd => '追加';

  @override
  String get syncDesktopIntro => 'ローカルネットワーク上で直接同期し、サーバは経由しません。';

  @override
  String get syncDesktopThisComputer => 'このコンピュータ';

  @override
  String get syncDesktopPaired => 'ペアリング済み';

  @override
  String get syncDesktopNearby => '近くのコンピュータ';

  @override
  String get syncDesktopNotPaired => 'ペアリングされていません';

  @override
  String syncDesktopItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n件の項目',
    );
    return '$_temp0';
  }

  @override
  String syncDesktopClipOn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'オン、$n台のデバイス',
    );
    return '$_temp0';
  }

  @override
  String get syncDesktopClipHintPhone =>
      'ここでコピーしたテキストは、スマートフォンで Keystow を開いているときに届きます';

  @override
  String get syncDesktopClipHintComputer => '1台のコンピュータでコピーして、もう1台でペースト';

  @override
  String get syncDesktopClipNeedsMain => '左側の「クリップボード同期」をオンにすると有効になります';

  @override
  String get syncDesktopSelfNameNote => 'ほかのデバイスにはこの名前で表示されます。';

  @override
  String get syncDesktopTroubleComputer => 'もう1台のコンピュータで Keystow を開いてロックを解除';

  @override
  String get syncDesktopTroublePhone => 'スマートフォンで Keystow を開いてロックを解除';

  @override
  String get syncDesktopAddPhone => 'スマートフォンを追加';

  @override
  String get syncDesktopAddPhoneSub => 'スマートフォンの Keystow でスキャン';

  @override
  String get syncDesktopStep1 => 'スマートフォンで Keystow を開く';

  @override
  String get syncDesktopStep2 => '「設定」で「デバイスと同期」を選ぶ';

  @override
  String get syncDesktopStep3 => '「スキャンしてペアリング」をタップし、QR コードに向ける';

  @override
  String syncDesktopCodeLeft(String time) {
    return 'QR コードはあと$timeで無効になります。使えるのは1回だけです。';
  }

  @override
  String get syncDesktopCodeExpired => 'QR コードの有効期限が切れました';

  @override
  String get syncDesktopNewCode => '新しいコード';

  @override
  String syncDesktopPairWith(String name) {
    return '$nameとペアリング';
  }

  @override
  String get syncDesktopPairWithSub => '両方のコンピュータの数字が同じ場合だけ続けてください';

  @override
  String syncDesktopPairCheck(String name, String different) {
    return '$nameの画面を確認してください。数字が異なる場合は、別のデバイスがなりすましています。「$different」をクリックしてください。';
  }

  @override
  String get syncDesktopSameTouch => '一致、Touch ID で確認';

  @override
  String get syncDesktopSamePassword => '一致、マスターパスワードで確認';

  @override
  String syncDesktopMergeSummary(
      int local, String name, int remote, int total) {
    return 'このコンピュータには$local件、$nameには$remote件の項目があります。統合後はどちらも$total件になります。';
  }

  @override
  String get syncDesktopMergeGainSelf => 'このコンピュータに追加';

  @override
  String get syncDesktopDoneBody =>
      '今後は、両方のデバイスが同じ Wi-Fi に接続され、Keystow を開いてロックを解除していれば、自動的に同期します。この統合は、7日以内なら「デバイス」で取り消せます。';

  @override
  String get syncDesktopRetry => '再試行';

  @override
  String get syncDesktopClipSub => '1台でコピーして、別のデバイスでペースト';

  @override
  String get syncDesktopClipMainHint =>
      'コンピュータ間は自動、スマートフォンは Keystow を開いている間に送受信';

  @override
  String get syncDesktopClipSkip => '非表示の内容をスキップ';

  @override
  String get syncDesktopClipSkipHint =>
      '非表示の印が付いた内容だけをスキップします。印を付けないパスワードマネージャもあり、そこでコピーしたパスワードは送信されます。';

  @override
  String get syncDesktopClipFooter => 'テキストのみ同期します。履歴はメモリ内だけに保持され、最大20件です。';

  @override
  String get syncDesktopClipBlocked =>
      'システムが Keystow によるクリップボードの読み取りをブロックしています';

  @override
  String get syncDesktopClipBlockedBody =>
      '「システム設定 › プライバシーとセキュリティ › ほかのアプリからペースト」で、Keystow を「許可」に設定してください。';

  @override
  String syncDesktopClipNoDevice(String toggle) {
    return '使用中のデバイスはまだありません。ペアリング済みのデバイスを選んで「$toggle」をオンにしてください。';
  }

  @override
  String get syncDesktopOpenSettings => 'システム設定を開く';

  @override
  String get syncDesktopConflictTitle => '両方で変更';

  @override
  String get syncDesktopConflictSub => '両方のデバイスで変更';

  @override
  String get syncDesktopConflictSubLong => '接続が切れている間に、両方のデバイスでこの項目が変更されました';

  @override
  String get syncDesktopConflictIntro => '今は新しい方を使用しています。異なる部分だけを表示しています：';

  @override
  String syncDesktopConflictCurrent(String time) {
    return '$time、使用中';
  }

  @override
  String get syncDesktopConflictKeep => 'こちらを使い続ける';

  @override
  String get syncDesktopConflictUse => 'こちらを使う';

  @override
  String get syncDesktopConflictBoth => '両方とも残す';

  @override
  String get syncDesktopConflictNotePassword => '選ばなかったパスワードは、パスワードの履歴に残ります。';

  @override
  String syncDesktopConflictNoteOther(String both) {
    return '選ばなかった方は破棄されます。両方必要な場合は「$both」を選んでください。';
  }

  @override
  String get syncDesktopConflictEmpty => '未入力';

  @override
  String get syncDesktopConflictDone => 'すべて完了しました';

  @override
  String get syncDesktopConflictDoneBody => '両方のデバイスで変更された項目はありません。';

  @override
  String get syncDesktopConflictOtherField => 'その他の内容';

  @override
  String get shellMenuAbout => 'Keystow について';

  @override
  String get shellMenuSettings => '設定…';

  @override
  String get shellMenuServices => 'サービス';

  @override
  String get shellMenuHide => 'Keystow を非表示';

  @override
  String get shellMenuHideOthers => 'ほかを非表示';

  @override
  String get shellMenuShowAll => 'すべてを表示';

  @override
  String get shellMenuQuit => 'Keystow を終了';

  @override
  String get shellMenuFile => 'ファイル';

  @override
  String get shellMenuLock => '保管庫をロック';

  @override
  String get shellMenuCloseWindow => 'ウインドウを閉じる';

  @override
  String get shellMenuEdit => '編集';

  @override
  String get shellMenuUndo => '取り消す';

  @override
  String get shellMenuRedo => 'やり直す';

  @override
  String get shellMenuCut => 'カット';

  @override
  String get shellMenuCopy => 'コピー';

  @override
  String get shellMenuPaste => 'ペースト';

  @override
  String get shellMenuSelectAll => 'すべてを選択';

  @override
  String get shellMenuFind => '検索';

  @override
  String get shellMenuView => '表示';

  @override
  String get shellMenuFullScreen => 'フルスクリーンにする/解除';

  @override
  String get shellMenuWindow => 'ウインドウ';

  @override
  String get shellMenuMinimize => 'しまう';

  @override
  String get shellMenuZoom => '拡大/縮小';

  @override
  String get shellMenuBringAllToFront => 'すべてを手前に移動';

  @override
  String get shellOpenMain => 'メインウインドウを開く';

  @override
  String shellHotkeyHint(String keys) {
    return '$keys で開く';
  }

  @override
  String get shellOpenItem => '開く';

  @override
  String get shellLocked => '保管庫はロックされています';

  @override
  String get shellUnlockTouchId => 'Touch ID でロック解除';

  @override
  String get shellPasswordOr => 'またはマスターパスワードを入力';

  @override
  String get shellSetup => '保管庫がまだありません。メインウインドウで作成してください。';

  @override
  String get shellEmpty => '項目はまだありません';

  @override
  String shellCopied(String label) {
    return '$labelをコピーしました。30秒後に消去されます。';
  }

  @override
  String shellMissing(String label) {
    return 'この項目には$labelがありません';
  }

  @override
  String shellSynced(String name) {
    return '$nameと同期済み';
  }

  @override
  String get desktopSyncOk => '同期済み';

  @override
  String get desktopSyncBusy => '同期中';

  @override
  String get desktopSyncAttention => '要対応';

  @override
  String get desktopSyncOffline => '未接続';

  @override
  String get desktopSendButton => 'デバイスに送信';

  @override
  String get desktopTotpFromImage => '画像から読み取る';

  @override
  String get desktopTotpNoCode => 'この画像に確認コードの QR コードが見つかりませんでした';

  @override
  String get desktopClipboardA11y => 'クリップボード';

  @override
  String desktopClipboardOnlineA11y(String name) {
    return 'クリップボード、$nameに接続済み';
  }

  @override
  String get syncDesktopConflictKeepShort => '使い続ける';

  @override
  String get syncDesktopConflictIconDiff => 'もう一方と異なります';

  @override
  String syncUndoUntil(String date) {
    return '$dateまで取り消せます';
  }

  @override
  String get desktopEntryHint => 'すでにスマートフォンで使用中ですか？そこから直接同期できます。';

  @override
  String get desktopEntryFromDevice => 'ほかのデバイスから同期';

  @override
  String get desktopEntryNew => '新しい保管庫を作成';

  @override
  String get desktopSetupForSync =>
      'まず、このコンピュータのマスターパスワードを設定してください。スマートフォンのものと違っていてもかまいません。';

  @override
  String get desktopUnlockTouchId => 'Touch ID でロック解除';

  @override
  String get desktopOrMasterPassword => 'またはマスターパスワードを入力';

  @override
  String get desktopLockSyncNote => 'ロック中は保管庫の同期が一時停止し、ロックを解除すると自動的に追いつきます。';

  @override
  String get desktopGenNewItem => 'これで新規項目を作成';

  @override
  String desktopGenAnother(String key) {
    return '別のものを生成（$key）';
  }

  @override
  String get desktopSectionBackup => 'バックアップ';

  @override
  String get desktopOnlyHere => 'このコンピュータだけに適用され、同期されません。';

  @override
  String get desktopWindow => 'ウインドウ';

  @override
  String get desktopOpenAtLogin => 'ログイン時に開く';

  @override
  String get desktopOpenAtLoginDetail => 'ウインドウを開かずにメニューバーで動作します';

  @override
  String get desktopMenuBar => 'メニューバーに表示';

  @override
  String get desktopMenuBarDetail =>
      'オフにすると、ウインドウを閉じたときに App が終了し、クリップボードと保管庫の同期も停止します';

  @override
  String get desktopHotkey => 'クイックパネルのショートカット';

  @override
  String get desktopHotkeyDetail => 'どの App からでも使えます';

  @override
  String get desktopHotkeyTaken => 'このショートカットは別の App が使用しています。別のものを選んでください。';

  @override
  String get desktopHotkeyNone => '未設定';

  @override
  String get desktopHotkeyPress => '新しいショートカットを押してください。⌘、⌥、⌃ のいずれかを含めてください。';

  @override
  String get desktopHotkeyClear => 'ショートカットなし';

  @override
  String get desktopCloseAfterCopy => 'コピー後にクイックパネルを閉じる';

  @override
  String get desktopAutoLockDetail => 'この時間操作がないとロックします';

  @override
  String get desktopSleepLock => 'スリープ時または画面ロック時にロック';

  @override
  String get desktopSleepLockDetail => '常にオン（オフにできません）';

  @override
  String get desktopTouchIdUnlock => 'Touch ID でロック解除';

  @override
  String get desktopChangePwdDetail => 'ほかのデバイスのマスターパスワードは変わりません';

  @override
  String get desktopScreenCaptureDetail =>
      'オフにすると、Keystow のウインドウはスクリーンショットにも画面収録にも写りません';

  @override
  String get desktopClipClear => 'クリップボードを自動的に消去';

  @override
  String get desktopClipClearDetail => 'パスワードや確認コードをコピーした後';

  @override
  String get desktopBackupNote =>
      '同期はバックアップの代わりにはなりません。削除した項目はほかのデバイスからも消えますが、バックアップがあれば元に戻せます。';

  @override
  String get desktopBackupChange => '変更';

  @override
  String desktopBackedUpAt(String time) {
    return 'バックアップ：$time';
  }

  @override
  String get desktopCropHint => 'ドラッグで移動、スクロールまたはピンチで拡大/縮小できます。';

  @override
  String desktopBackedUpAgo(String time) {
    return 'バックアップ：$time';
  }

  @override
  String get syncDesktopScannedSub => 'たった今 QR コードをスキャンしました';

  @override
  String syncDesktopScannedBody(String name) {
    return '「$name」が自分のデバイスである場合だけ続けてください。自分でスキャンしていない場合は「キャンセル」をクリックしてください。';
  }

  @override
  String get syncDesktopPairAfter =>
      '確認すると、両方の保管庫が統合されます。マスターパスワードは、それぞれのデバイスで今のまま変わりません。';

  @override
  String get syncEmptyStep2 => '「デバイス」を開いて「追加」をクリック';

  @override
  String get syncUndoConfirmBody =>
      'このデバイスの保管庫は統合前の状態に戻り、相手のデバイスから来た項目は取り除かれます。統合後にここで追加または変更した項目は残ります。\n\nこのデバイスのペアリングはすべて解除されます。もう一方のデバイスには影響しません。そちらでも戻すには、そのデバイスで別に取り消してください。';

  @override
  String get syncPausedPushBody =>
      'ほかのデバイスは、今回復元した内容に置き換わります。まだ同期されていない変更がある場合は、両方を残して選べるようにします。';

  @override
  String get navDevices => 'デバイス';

  @override
  String get shellTotpFromClipboard => 'クリップボードの画像を読み取る';

  @override
  String get shellClipboardNoImage => 'クリップボードに画像がありません';

  @override
  String get desktopTotpHint => 'スキャンまたはキー入力';

  @override
  String get restoreNoVaultBody =>
      '復元するには、復元先の保管庫が必要です。先にマスターパスワードを設定し、続けてバックアップを選択してください。\n\n復元時には、バックアップ作成時に使用していたマスターパスワードを入力します。新しい保管庫には同じマスターパスワードも、新しいマスターパスワードも使用できます。';

  @override
  String settingsImportSuccessInTrash(int n) {
    return '（うち$n件はゴミ箱）';
  }

  @override
  String get syncErrKeyringTitle => 'システムのキーリングを使用できません';

  @override
  String get syncErrKeyringBody =>
      'Keystow はペアリング用のキーをシステムのキーリング（GNOME キーリングまたは KWallet）に保存します。キーリングのロックを解除するか、システムにない場合はインストールしてから、もう一度お試しください。保管庫は変更されていません。';

  @override
  String get syncTroubleFirewall => 'ファイアウォールで Keystow を許可';

  @override
  String get syncTroubleFirewallBody => 'このコンピュータのファイアウォールが接続をブロックしている可能性があります';

  @override
  String get vaultErrorAlreadyExists =>
      'このデバイスにはすでに保管庫があります。その保管庫のマスターパスワードを入力してください';

  @override
  String get vaultErrorBiometricsChanged =>
      'このデバイスの生体認証の登録内容が変更されたため、生体認証でのロック解除をオフにしました。マスターパスワードでロックを解除し、設定でもう一度オンにしてください';

  @override
  String get syncDesktopClipWaylandHint =>
      'このコンピュータでコピーしたテキストは、Keystow に戻ったときに送信されます。受け取ったテキストは自動でクリップボードに入ります';

  @override
  String get settingsImportUntitled => '無題';

  @override
  String get settingsBannerBackupDirLost =>
      '⚠ バックアップフォルダを開けないため、最近の変更がバックアップされていません。外付けドライブにある場合は、ドライブを接続してください。それ以外の場合は、バックアップフォルダを選択し直してください。';

  @override
  String syncSendOffHere(String name, String toggle) {
    return '送信できませんでした。このデバイスで$nameを選び、「$toggle」をオンにしてください。相手側でもオンにする必要があります。';
  }

  @override
  String syncSendOffThere(String name, String toggle) {
    return '送信できませんでした。$nameで「$toggle」がオフになっているか、画面がロックされています。$nameの Keystow でこのデバイスを選び、「$toggle」をオンにしてください。';
  }

  @override
  String syncSendPeerLocked(String name) {
    return '送信できませんでした。$nameはロックされています。ロックを解除してからもう一度送信してください。';
  }

  @override
  String syncSendPartly(String names, String toggle) {
    return '$namesには送信できませんでした。オンラインか、「$toggle」がオンになっているか確認してください。';
  }

  @override
  String get syncMergeDiffOther => 'その他の内容が異なる';

  @override
  String get syncConflictChanged => 'この項目はたった今また変更されました。新しい内容を確認してから選んでください。';
}
