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
      'デフォルトのフォルダに戻しました。iOS の自動バックアップはもう一度設定する必要があります';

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
  String get lockForgotRestoreTitle => 'データを消去してバックアップから復元できます';

  @override
  String get lockForgotRestoreBody =>
      'バックアップがある場合は、このデバイスのデータを消去し（App を削除して再インストールします。Android ではシステム設定で App のデータを消去することもできます）、新しい保管庫を作成してから、バックアップから復元します。このデバイス上のバックアップされていないデータはすべて失われます。';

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
  String get restoreNoVaultBody =>
      '復元するには、復元先の保管庫が必要です。先にマスターパスワードを設定してから、「設定 › バックアップから復元」でバックアップを選択してください。\n\n復元時には、バックアップ作成時に使用していたマスターパスワードを入力します。新しい保管庫には同じマスターパスワードも、新しいマスターパスワードも使用できます。';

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
      'iCloud バックアップがオフのため、もう一度設定するまで自動バックアップは停止します。';

  @override
  String get settingsIosStopLocalBackupConfirm => '停止';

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
  String get navDevices => 'Devices';
}
