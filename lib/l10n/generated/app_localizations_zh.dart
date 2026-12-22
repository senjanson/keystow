// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get commonSave => '保存';

  @override
  String get commonCancel => '取消';

  @override
  String get commonConfirm => '确认';

  @override
  String get commonDelete => '删除';

  @override
  String get commonDone => '完成';

  @override
  String get commonCopy => '复制';

  @override
  String get commonEdit => '编辑';

  @override
  String get commonNotNow => '稍后再说';

  @override
  String snackCopyFailed(String error) {
    return '复制失败：$error';
  }

  @override
  String get navVault => '密码库';

  @override
  String get navGenerator => '生成器';

  @override
  String get navSettings => '设置';

  @override
  String get localeSystem => '跟随系统';

  @override
  String get localeZh => '简体中文';

  @override
  String get localeEn => 'English';

  @override
  String get localeChooseDialogTitle => '选择语言';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsSectionGeneral => '通用';

  @override
  String get settingsSectionSecurity => '安全';

  @override
  String get settingsSectionData => '数据';

  @override
  String get settingsSectionAbout => '关于';

  @override
  String get settingsLanguageTitle => '语言';

  @override
  String get authSetupTitle => '设置主密码';

  @override
  String get authSetupHelp => '此密码用于解锁整个密码库，无法找回。';

  @override
  String get authSetupMasterPasswordLabel => '主密码';

  @override
  String get authSetupConfirmPasswordLabel => '确认密码';

  @override
  String get authSetupPasswordTooShort => '密码不能少于 8 位';

  @override
  String get authSetupPasswordRequired => '请输入密码';

  @override
  String get authSetupPasswordMismatch => '两次密码不一致';

  @override
  String get authSetupStrengthLabel => '强度';

  @override
  String get authSetupStrengthUnknown => '未输入';

  @override
  String get authSetupStrengthWeak => '弱';

  @override
  String get authSetupStrengthFair => '一般';

  @override
  String get authSetupStrengthStrong => '强';

  @override
  String get authSetupStrengthVeryStrong => '非常强';

  @override
  String get authSetupBiometricUnlock => '生物识别解锁';

  @override
  String get authSetupBiometricReason => '验证身份以启用生物识别解锁';

  @override
  String get authSetupBiometricSkipped => '未完成生物识别验证，本次未启用生物识别解锁';

  @override
  String get authSetupCreateButton => '创建密码库';

  @override
  String get authLockSubtitle => '请输入主密码';

  @override
  String get authLockPasswordHint => '主密码';

  @override
  String get authLockWrongPassword => '密码错误，请重试';

  @override
  String authLockWrongPasswordCount(int count) {
    return '密码错误（已失败 $count 次）';
  }

  @override
  String authLockThrottled(String wait) {
    return '输错次数太多，请 $wait后再试';
  }

  @override
  String authLockWaitSeconds(int count) {
    return '$count 秒';
  }

  @override
  String authLockWaitMinutes(int count) {
    return '$count 分钟';
  }

  @override
  String get authLockUnlockButton => '解锁';

  @override
  String get authLockFaceId => '面容 ID';

  @override
  String get authLockTouchId => '触控 ID';

  @override
  String get vaultListTitle => '密码库';

  @override
  String vaultListItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项',
      one: '1 项',
      zero: '0 项',
    );
    return '$_temp0';
  }

  @override
  String get vaultListSortGrouped => '分组';

  @override
  String get vaultListSortAlphabetical => 'A → Z';

  @override
  String get vaultListSortRecentlyUsed => '最近';

  @override
  String get vaultListSortAddedTime => '最新';

  @override
  String get vaultListSortSheetTitle => '排序';

  @override
  String get vaultListSortLabelGrouped => '分组显示';

  @override
  String get vaultListSortLabelAlphabetical => '字母排序';

  @override
  String get vaultListSortLabelRecentlyUsed => '最近使用';

  @override
  String get vaultListSortLabelNewest => '最新添加';

  @override
  String get vaultListFilterAll => '全部';

  @override
  String get vaultListOverflowCategories => '管理分类';

  @override
  String get vaultListOverflowTrash => '废纸篓';

  @override
  String get vaultListSearchHint => '搜索标题、用户名、网址或备注…';

  @override
  String get vaultListSearchEmpty => '输入关键词开始搜索';

  @override
  String get vaultListSearchNoResult => '未找到匹配的密码';

  @override
  String vaultListSearchError(String error) {
    return '搜索失败：$error';
  }

  @override
  String get vaultListSectionFavorites => '收藏';

  @override
  String get vaultListSectionOther => '其他';

  @override
  String vaultListErrorLoading(String error) {
    return '错误：$error';
  }

  @override
  String get vaultListTrashDialogTitle => '移入废纸篓';

  @override
  String vaultListTrashDialogContent(String title) {
    return '「$title」将移入废纸篓，可在废纸篓中恢复或彻底删除。';
  }

  @override
  String get vaultListTrashConfirm => '移入废纸篓';

  @override
  String vaultListQuickCopyCopied(String label) {
    return '已复制$label（30 秒后自动清除）';
  }

  @override
  String vaultListQuickCopyLoadError(String error) {
    return '加载失败：$error';
  }

  @override
  String get vaultListQuickCopyNoData => '无法加载数据';

  @override
  String get vaultListQuickCopyNoFields => '该类型没有可快速复制的字段';

  @override
  String get vaultListQuickCopyCopyUsername => '复制用户名';

  @override
  String get vaultListQuickCopyCopyPassword => '复制密码';

  @override
  String get vaultListQuickCopyCopyTotpSecret => '复制 TOTP 密钥';

  @override
  String get vaultListQuickCopyCopyCardNumber => '复制卡号';

  @override
  String get vaultListQuickCopyCopyCvv => '复制 CVV';

  @override
  String get vaultListQuickCopyLabelUsername => '用户名';

  @override
  String get vaultListQuickCopyLabelPassword => '密码';

  @override
  String get vaultListQuickCopyLabelTotpSecret => 'TOTP 密钥';

  @override
  String get vaultListQuickCopyLabelCardNumber => '卡号';

  @override
  String get vaultListQuickCopyLabelCvv => 'CVV';

  @override
  String get vaultListEmptyTitle => '还没有密码';

  @override
  String get vaultListEmptySubtitle => '点击右下角 + 添加';

  @override
  String get vaultListDbIntegrityTitle => '数据库完整性校验失败';

  @override
  String get vaultListDbIntegrityContent =>
      '检测到数据库可能已损坏。\n\n建议立即从备份中恢复数据，或联系开发者获取帮助。';

  @override
  String get vaultListDbIntegrityIgnore => '忽略';

  @override
  String get vaultListDbIntegrityRestore => '去恢复备份';

  @override
  String get vaultListIosBackupTitle => '请先配置自动备份';

  @override
  String get vaultListIosBackupContent =>
      '为了避免 APP 异常或被卸载时密码丢失，强烈建议你现在就启用自动备份：通过「文件」App 选择一个目录（推荐 iCloud 云盘或第三方云盘里的文件夹），之后加密备份会自动写到那里。\n\n你可以稍后在设置页随时更改。';

  @override
  String get vaultListIosBackupLater => '稍后再说';

  @override
  String get vaultListIosBackupIcloud => '开启 iCloud';

  @override
  String get vaultListIosBackupChooseDir => '选择目录';

  @override
  String get vaultListIosIcloudUnavailable => '当前设备 iCloud 不可用，请改为选择外部目录';

  @override
  String get vaultListIosIcloudSignIn =>
      'iCloud 不可用。请确认已在系统设置登录 iCloud 并开启 iCloud Drive；已开启仍不可用，说明这个安装包没有开通 iCloud，请改为选择目录。';

  @override
  String get vaultListIosIcloudEnabled => 'iCloud Drive 备份已开启';

  @override
  String get vaultListIosNoDirSelected => '未选择目录，下次启动还会再提醒';

  @override
  String vaultListIosDirEnabled(String dir) {
    return '已启用自动备份目录：$dir';
  }

  @override
  String get vaultEditNavCancel => '取消';

  @override
  String get vaultEditNavSave => '保存';

  @override
  String get vaultEditNavTitleNew => '新建条目';

  @override
  String get vaultEditNavTitleEdit => '编辑';

  @override
  String get vaultEditDiscardTitle => '放弃更改？';

  @override
  String get vaultEditDiscardSubtitle => '放弃未保存的更改？';

  @override
  String get vaultEditDiscardContent => '您有未保存的内容，\n放弃后无法恢复。';

  @override
  String get vaultEditDiscardKeepEditing => '继续编辑';

  @override
  String get vaultEditDiscardConfirm => '放弃';

  @override
  String vaultEditSaveFailed(String error) {
    return '保存失败：$error';
  }

  @override
  String get vaultEditFieldTitle => '标题';

  @override
  String get vaultEditFieldTitleHint => '例如 GitHub';

  @override
  String get vaultEditFieldTitleRequired => '请输入标题';

  @override
  String get vaultEditTypeLogin => '登录';

  @override
  String get vaultEditTypeCard => '卡';

  @override
  String get vaultEditTypeIdentity => '身份';

  @override
  String get vaultEditTypeNote => '备注';

  @override
  String get vaultEditSectionCredentials => '凭据';

  @override
  String get vaultEditSectionNotes => '备注';

  @override
  String get vaultEditSectionCard => '卡片';

  @override
  String get vaultEditSectionIdentity => '身份';

  @override
  String get vaultEditSectionAddress => '地址';

  @override
  String get vaultEditSectionNoteContent => '备注内容';

  @override
  String get vaultEditSectionOrganise => '归类';

  @override
  String get vaultEditFieldUsername => '用户名';

  @override
  String get vaultEditFieldPassword => '密码';

  @override
  String get vaultEditFieldTotp => 'TOTP';

  @override
  String get vaultEditFieldNote => '备注';

  @override
  String get vaultEditFieldCardholder => '持卡人';

  @override
  String get vaultEditFieldCardNumber => '卡号';

  @override
  String get vaultEditFieldCardBrand => '品牌';

  @override
  String get vaultEditFieldExpMonth => '有效月';

  @override
  String get vaultEditFieldExpYear => '有效年';

  @override
  String get vaultEditFieldCvv => 'CVV';

  @override
  String get vaultEditFieldFirstName => '名';

  @override
  String get vaultEditFieldLastName => '姓';

  @override
  String get vaultEditFieldEmail => '邮箱';

  @override
  String get vaultEditFieldPhone => '手机';

  @override
  String get vaultEditFieldAddress => '地址';

  @override
  String get vaultEditHintOptional => '可选';

  @override
  String get vaultEditHintCardholderName => '持卡人姓名';

  @override
  String get vaultEditHintCardNumber => '0000 0000 0000 0000';

  @override
  String get vaultEditHintCardBrand => 'Visa / MasterCard…';

  @override
  String get vaultEditHintExpMonth => 'MM';

  @override
  String get vaultEditHintExpYear => 'YYYY';

  @override
  String get vaultEditHintCvv => '•••';

  @override
  String get vaultEditHintSecureNote => '在此输入加密备注内容…';

  @override
  String get vaultEditNoteRequired => '请输入内容';

  @override
  String get vaultEditPasswordHintAutoGenerate => '点右侧按钮生成';

  @override
  String get vaultEditTotpHint => '扫码或手动输入';

  @override
  String get vaultEditNotesHint => '添加备注…';

  @override
  String get vaultEditAddUrl => '添加网址';

  @override
  String get vaultEditFieldCategory => '分类';

  @override
  String get vaultEditFieldFavorite => '收藏';

  @override
  String get vaultEditCategoryNone => '无';

  @override
  String get vaultEditCategoryPickerTitle => '选择分类';

  @override
  String get vaultEditCategoryPickerNone => '无';

  @override
  String vaultDetailLoadError(String error) {
    return '加载失败：$error';
  }

  @override
  String get vaultDetailNotFound => '密码不存在';

  @override
  String get vaultDetailSectionCredentials => '登录凭据';

  @override
  String get vaultDetailSectionCustom => '自定义';

  @override
  String get vaultDetailSectionHistory => '历史';

  @override
  String get vaultDetailFieldWebsite => '网址';

  @override
  String get vaultDetailFieldExpiry => '有效期';

  @override
  String get vaultDetailFieldName => '姓名';

  @override
  String get vaultDetailFieldContent => '内容';

  @override
  String get vaultDetailTotpInvalidKey => '无效密钥';

  @override
  String vaultDetailCopiedAutoClear(String label) {
    return '已复制$label（30 秒后自动清除）';
  }

  @override
  String get vaultDetailHistoryLastUsed => '最近使用';

  @override
  String get vaultDetailHistoryModified => '修改时间';

  @override
  String get vaultDetailHistoryCreated => '创建时间';

  @override
  String get vaultDetailTimeJustNow => '刚刚';

  @override
  String get vaultDetailMoreTooltip => '更多';

  @override
  String get vaultTrashTitle => '废纸篓';

  @override
  String get vaultTrashNavBack => '密码库';

  @override
  String get vaultTrashEmpty => '清空';

  @override
  String get vaultTrashBannerText => '30 天后自动清除。';

  @override
  String get vaultTrashEmptyTitle => '废纸篓为空';

  @override
  String vaultTrashDaysLeft(int days) {
    return '剩 $days 天';
  }

  @override
  String get vaultTrashMenuRestore => '恢复';

  @override
  String get vaultTrashMenuDelete => '彻底删除';

  @override
  String get vaultTrashMenuTooltip => '操作';

  @override
  String get vaultTrashConfirmEmptyTitle => '清空废纸篓';

  @override
  String get vaultTrashConfirmEmptyContent => '废纸篓中的所有条目将被永久删除，无法恢复。';

  @override
  String get vaultTrashConfirmEmptyAction => '清空';

  @override
  String get vaultTrashConfirmDeleteTitle => '彻底删除';

  @override
  String vaultTrashConfirmDeleteContent(String title) {
    return '「$title」将被永久删除，无法恢复。';
  }

  @override
  String vaultTrashRestoredSnack(String title) {
    return '「$title」已恢复';
  }

  @override
  String vaultTrashDeletedSnack(String title) {
    return '「$title」已彻底删除';
  }

  @override
  String vaultTrashLoadError(String error) {
    return '加载失败：$error';
  }

  @override
  String get vaultHealthTitle => '密码健康';

  @override
  String vaultHealthScanError(String error) {
    return '扫描失败：$error';
  }

  @override
  String get vaultHealthScanning => '正在扫描密码库…';

  @override
  String get vaultHealthHeadlineAllClear => '一切正常';

  @override
  String get vaultHealthHeadlineGood => '还不错，但…';

  @override
  String get vaultHealthHeadlineNeedsAttention => '需要关注';

  @override
  String get vaultHealthScoreOf100 => '满分 100';

  @override
  String get vaultHealthIssuesSectionLabel => '问题';

  @override
  String vaultHealthIssuesCount(int count) {
    return '$count 项';
  }

  @override
  String vaultHealthNeedsAttentionDetail(int issues, int total) {
    return '$total 项中有 $issues 项需要关注。';
  }

  @override
  String get vaultHealthStatWeak => '弱';

  @override
  String get vaultHealthStatReused => '重复';

  @override
  String get vaultHealthKindWeak => '弱密码';

  @override
  String get vaultHealthKindReused => '重复使用';

  @override
  String get vaultHealthKindUnreadable => '无法读取';

  @override
  String get vaultHealthAllClearTitle => '一切正常';

  @override
  String get vaultHealthAllClearSubtitle => '未发现弱密码或重复密码';

  @override
  String get vaultTotpNavCancel => '取消';

  @override
  String get vaultTotpTitle => '扫码';

  @override
  String get vaultTotpFrameHint => '将二维码放入框内';

  @override
  String get vaultTotpEnterManually => '手动输入密钥';

  @override
  String get vaultIconTitle => '选择图标';

  @override
  String get vaultIconSearchHint => '搜索';

  @override
  String get vaultIconTabBrands => '品牌';

  @override
  String get vaultIconTabUpload => '上传';

  @override
  String get vaultIconCurrentLabel => '当前图标';

  @override
  String get vaultIconPickFromGallery => '从图库选择图片';

  @override
  String get vaultIconAutoCrop => '自动裁剪为正方形';

  @override
  String get vaultIconSelectButton => '选择图片';

  @override
  String vaultIconUploadError(String error) {
    return '图片处理失败：$error';
  }

  @override
  String get vaultIconResetToAuto => '恢复默认';

  @override
  String get vaultIconNoMatch => '未找到匹配品牌';

  @override
  String get vaultIconCropTitle => '裁剪图标';

  @override
  String get catTitle => '分类管理';

  @override
  String catCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个分类',
      one: '1 个分类',
      zero: '0 个分类',
    );
    return '$_temp0';
  }

  @override
  String catItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项',
      one: '1 项',
      zero: '0 项',
    );
    return '$_temp0';
  }

  @override
  String get catEmptyTitle => '暂无分类';

  @override
  String get catEmptyAddFirst => '添加第一个分类';

  @override
  String get catDialogTitleNew => '新建分类';

  @override
  String get catDialogTitleEdit => '编辑分类';

  @override
  String get catFieldNameLabel => '分类名称';

  @override
  String get catFieldNameHint => '例：工作';

  @override
  String get catSectionIcon => '图标';

  @override
  String get catSectionColor => '颜色';

  @override
  String get catDeleteTitle => '删除分类';

  @override
  String catDeleteContent(String name) {
    return '确定删除分类\"$name\"？已归入该分类的条目将变为无分类。';
  }

  @override
  String get genTitle => '生成器';

  @override
  String get genCopiedSnack => '已复制，30 秒后自动清除';

  @override
  String get genGeneratedLabel => '已生成';

  @override
  String genWordCount(int count) {
    return '$count 个单词';
  }

  @override
  String genCharCount(int count) {
    return '$count 位';
  }

  @override
  String genEntropyHint(int chars, int bits) {
    return '$chars 位 · 熵 $bits bits';
  }

  @override
  String get genStrengthLabel => '强度';

  @override
  String get genModeRandom => '随机';

  @override
  String get genModePassphrase => '助记词';

  @override
  String get genModePassword => '密码';

  @override
  String get genModePin => '数字码';

  @override
  String get genLength => '长度';

  @override
  String get genWords => '单词数量';

  @override
  String get genUppercase => '大写字母';

  @override
  String get genLowercase => '小写字母';

  @override
  String get genDigits => '数字';

  @override
  String get genSymbols => '符号';

  @override
  String get genSeparatorLabel => '分隔符';

  @override
  String get genSepHyphen => '连字符';

  @override
  String get genSepUnderscore => '下划线';

  @override
  String get genSepDot => '点';

  @override
  String get genSepSpace => '空格';

  @override
  String genHistoryTitle(int count) {
    return '最近生成 · $count';
  }

  @override
  String get genClearHistory => '清空历史';

  @override
  String get genUsePassword => '使用';

  @override
  String get genUseTooltip => '使用此密码';

  @override
  String get genSheetTitle => '生成密码';

  @override
  String get settingsAutoLockPickerTitle => '自动锁定';

  @override
  String get settingsTimeout30s => '30 秒';

  @override
  String get settingsTimeout1m => '1 分钟';

  @override
  String get settingsTimeout5m => '5 分钟';

  @override
  String get settingsTimeout15m => '15 分钟';

  @override
  String get settingsTimeoutNever => '不锁定';

  @override
  String get settingsAutoLock => '自动锁定';

  @override
  String get settingsHealthReport => '密码健康报告';

  @override
  String get settingsChangeMasterPassword => '修改主密码';

  @override
  String get settingsRebindBiometrics => '重新绑定生物识别';

  @override
  String get settingsChangePwdTitle => '修改主密码';

  @override
  String get settingsChangePwdSubtitle => '更换主密码';

  @override
  String get settingsChangePwdCurrentLabel => '当前密码';

  @override
  String get settingsChangePwdCurrentRequired => '请输入当前密码';

  @override
  String get settingsChangePwdNewLabel => '新密码';

  @override
  String get settingsChangePwdConfirmLabel => '确认新密码';

  @override
  String get settingsChangePwdInputHint => '输入密码';

  @override
  String get settingsChangePwdSuccess => '主密码已修改';

  @override
  String get settingsBackupFolder => '备份目录';

  @override
  String get settingsBackupNow => '立即备份';

  @override
  String get settingsResetToDefaultFolder => '恢复默认目录';

  @override
  String get settingsCompleteIosSetup => '完成自动备份安全配置';

  @override
  String get settingsBackupNowUnlockFirst => '请先解锁密码库';

  @override
  String get settingsBackupSuccess => '备份完成';

  @override
  String get settingsBackupFailed => '备份失败，请检查目录权限或云端连接';

  @override
  String get settingsAutoBackupDirSet => '已设置自动备份目录，iOS 自动备份已启用';

  @override
  String get settingsAutoBackupDirSetGeneric => '已设置自动备份目录';

  @override
  String get settingsPickFolderDialogTitle => '选择自动备份目录';

  @override
  String get settingsBackupDirCleared => '已恢复默认目录，iOS 自动备份现需重新完成安全配置';

  @override
  String get settingsBackupDirClearedGeneric => '已恢复默认备份目录';

  @override
  String get settingsSandboxWarningTitle => '警告：目录位于 APP 沙盒内';

  @override
  String get settingsSandboxWarningContent =>
      '你选择的目录位于当前 APP 的沙盒范围内，卸载或重装 APP 时系统会一并删除其中的所有备份文件，导致备份永久丢失。\n\n建议选择一个 APP 之外的目录，例如：\n• macOS：~/Documents、外接硬盘、iCloud Drive\n• Android：Downloads、Documents、SD 卡中的公开目录\n• iOS：通过「文件」App 选择 iCloud Drive 或「我的 iPhone」下的外部文件夹\n\n仍要使用此目录吗？';

  @override
  String get settingsSandboxWarningUseAnyway => '仍然使用';

  @override
  String get settingsIosAutoBackupSetupTitle => '开启 iOS 自动备份';

  @override
  String get settingsIosAutoBackupSetupContent =>
      '为了避免卸载或重装 APP 后默认文稿目录被系统清理，iOS 自动备份在首次启用前必须先完成安全配置。\n\n请选择以下任一方式：\n1. 选择一个 APP 沙盒外目录（推荐 iCloud Drive）\n2. 开启 iCloud Drive 云备份';

  @override
  String get settingsIosAutoBackupSetupEnableIcloud => '开启 iCloud';

  @override
  String get settingsIosAutoBackupSetupChooseFolder => '选择目录';

  @override
  String get iosBackupWirelessDataNote =>
      '选好目录后，iOS 可能会询问是否允许使用无线数据。这是系统访问该目录时弹出的；备份文件只写入你选的目录，这一步不需要联网。';

  @override
  String get settingsBannerIosNotConfigured =>
      'iOS 自动备份尚未启用。首次启用必须先选择 APP 沙盒外目录或开启云备份，否则不会执行。';

  @override
  String get settingsBannerAndroidDefault =>
      '未手动配置目录时，自动备份会写入系统 Downloads 下的 \"PasswordVault Backups\"，APP 卸载后仍可保留。手机丢失或恢复出厂设置时这份备份也会没有，建议定期把备份文件另存到电脑或网盘。';

  @override
  String get settingsBannerIosCloudOnly =>
      'iOS 上本地自动备份必须通过「文件」App 选择外部目录。当前仅开启了云备份；建议再选择一个外部目录做双保险。';

  @override
  String get settingsBannerDefault =>
      '未手动配置目录时，备份会写入默认位置；建议同时开启云备份或选择 APP 之外的目录。';

  @override
  String get settingsBannerSandboxWarning =>
      '⚠ 当前备份目录位于 APP 沙盒内，卸载或重装会导致备份全部丢失，请尽快切换到沙盒以外的目录或开启云备份。';

  @override
  String get settingsBackupDirDetailNotConfigured => '未配置';

  @override
  String get settingsBackupDirDetailNoLocalFolder => '未选择本地目录';

  @override
  String get settingsBackupDirDetailDefault => '默认';

  @override
  String get settingsBackupDirDetailLoading => '加载中…';

  @override
  String get settingsICloudUploaded => '最近的备份已传到 iCloud';

  @override
  String get settingsICloudUploading => '已存到本机，等待上传到 iCloud';

  @override
  String get settingsICloudQuotaExceeded => 'iCloud 空间不足，最近的备份没有传上去';

  @override
  String get settingsICloudUploadFailed => '最近的备份没能传到 iCloud';

  @override
  String get settingsICloudBackupMissing => 'iCloud 里找不到最近的备份，请点“立即备份”';

  @override
  String get settingsICloudBackup => 'iCloud Drive 备份';

  @override
  String get settingsICloudUnavailableHint => '现在不能用。请在系统设置里打开 iCloud 云盘，再回到这里';

  @override
  String get settingsICloudUnavailable =>
      'iCloud 不可用。请确认已在系统设置登录 iCloud 并开启 iCloud Drive；已开启仍不可用，说明这个安装包没有开通 iCloud，请改用备份目录。';

  @override
  String get settingsICloudEnabled => 'iCloud Drive 备份已开启';

  @override
  String get settingsICloudDisabledIosWarning =>
      'iCloud Drive 备份已关闭，iOS 自动备份现已暂停';

  @override
  String get settingsICloudDisabled => 'iCloud Drive 备份已关闭';

  @override
  String get settingsGDriveSignInCanceled => '没有完成 Google 登录';

  @override
  String get settingsGDrivePermissionNeeded =>
      '没有拿到云盘权限。请再试一次，并在 Google 授权页勾选云盘权限';

  @override
  String get settingsGDrivePermissionMissing => '没有云盘权限，点按重新授权';

  @override
  String get settingsGDriveQuotaExceeded => 'Google 云盘空间不足，最近的备份没有传上去';

  @override
  String get settingsGDriveOffline => '连不上 Google，请检查网络';

  @override
  String get settingsGDriveUploadFailed => '最近一次连接 Google Drive 出错，请点“立即备份”重试';

  @override
  String get settingsGDriveDisabledIosWarning =>
      'Google Drive 备份已关闭，iOS 自动备份现已暂停';

  @override
  String get settingsGDriveBackup => 'Google Drive 备份';

  @override
  String get settingsGDriveConnected => '已连接';

  @override
  String get settingsGDriveSignInRequired => '需要登录 Google';

  @override
  String get settingsGDriveSignInFailed => 'Google 登录失败，请重试';

  @override
  String get settingsGDriveEnabled => 'Google Drive 备份已开启';

  @override
  String get settingsGDriveDisabled => 'Google Drive 备份已关闭';

  @override
  String get settingsExportEncryptedBackup => '导出加密备份';

  @override
  String get settingsImportBackup => '从 .pvbak 文件恢复';

  @override
  String get settingsImportBitwarden => '从 Bitwarden CSV 导入';

  @override
  String get settingsExportCsv => '导出明文 CSV';

  @override
  String get settingsExportCsvTitle => '导出明文 CSV';

  @override
  String get settingsExportCsvContent =>
      'CSV 文件将包含所有明文密码（含账号、密码、TOTP 密钥）。\n\n请仅在安全环境下操作，导出后及时删除文件，不要通过不安全渠道传输。';

  @override
  String get settingsExportCsvConfirm => '继续导出';

  @override
  String get settingsExportSubject => 'Keystow CSV 导出';

  @override
  String get settingsExportJson => '导出明文 JSON';

  @override
  String get settingsExportJsonSubtitle => '含银行卡和身份信息，可以再导入';

  @override
  String get settingsExportJsonContent =>
      'JSON 文件将以明文包含全部条目：账号、密码、TOTP 密钥、银行卡号和安全码、身份信息、备注。\n\n请仅在安全环境下操作，导出后及时删除文件，不要通过不安全渠道传输。';

  @override
  String get settingsExportJsonNotIncluded =>
      '废纸篓中的条目和自定义图标不会导出。要完整搬到新设备，请用加密备份。';

  @override
  String get settingsExportJsonSubject => 'Keystow JSON 导出';

  @override
  String settingsExportFailed(String error) {
    return '导出失败：$error';
  }

  @override
  String get settingsImportModeTitle => '选择导入方式';

  @override
  String get settingsImportModeContent =>
      '覆盖恢复：备份中存在的条目会用备份内容覆盖当前数据，当前库独有的条目保留。\n\n追加合并：仅导入当前库不存在的条目，已存在的条目跳过。';

  @override
  String get settingsImportModeAppend => '追加合并';

  @override
  String get settingsImportModeOverwrite => '覆盖恢复';

  @override
  String get settingsImportPasswordTitle => '输入备份时的主密码';

  @override
  String get settingsImportPasswordLabel => '主密码';

  @override
  String get settingsImportOk => '确定';

  @override
  String get settingsImportReadFileFailed => '无法读取文件';

  @override
  String get settingsImportUnlockFirst => '请先解锁密码库';

  @override
  String get settingsImportProgress => '正在导入…';

  @override
  String settingsImportProgressCount(int current, int total) {
    return '$current / $total 条';
  }

  @override
  String get settingsImportAnalyzing => '正在分析文件…';

  @override
  String settingsImportBitwardenFailed(String error) {
    return '导入失败：$error';
  }

  @override
  String settingsImportSuccess(
      int added, String replaced, String skipped, String errors) {
    return '恢复备份完成：新增 $added 条$replaced$skipped$errors';
  }

  @override
  String settingsImportSuccessReplaced(int n) {
    return '，覆盖 $n 条';
  }

  @override
  String settingsImportSuccessSkipped(int n) {
    return '，跳过 $n 条';
  }

  @override
  String settingsImportSuccessErrors(int n) {
    return '，失败 $n 条';
  }

  @override
  String settingsImportBitwardenSuccess(
      int imported, String skipped, String errors) {
    return '已导入 $imported 条$skipped$errors';
  }

  @override
  String get settingsVersionTitle => '版本';

  @override
  String vaultDetailTimeMinutesAgo(int count) {
    return '$count 分钟前';
  }

  @override
  String vaultDetailTimeHoursAgo(int count) {
    return '$count 小时前';
  }

  @override
  String routerLoadFailed(String error) {
    return '加载失败：$error';
  }

  @override
  String get routerItemNotFound => '条目不存在或已删除';

  @override
  String routerPageNotFound(String error) {
    return '页面不存在：$error';
  }

  @override
  String get brandCatPopular => '热门';

  @override
  String get brandCatCnSocial => '中国社交/通讯';

  @override
  String get brandCatCnShopping => '中国购物/生活';

  @override
  String get brandCatCnFinance => '中国金融';

  @override
  String get brandCatGlobalTech => '全球科技';

  @override
  String get brandCatGlobalSocial => '全球通讯';

  @override
  String get brandCatGlobalFinance => '全球金融';

  @override
  String get brandCatCloud => '云服务';

  @override
  String get brandCatEmail => '邮件';

  @override
  String get brandCatGaming => '游戏';

  @override
  String get brandCatSecurity => '安全/工具';

  @override
  String get vaultErrorSetupFailed => '初始化密码库失败，请重试';

  @override
  String get vaultErrorUnlockUnknown => '密码库异常，请稍后重试';

  @override
  String get vaultErrorBiometricFailed => '生物识别解锁失败，请使用主密码解锁';

  @override
  String get vaultEditDraftRestored => '已恢复锁定前没有保存的编辑';

  @override
  String get vaultErrorBiometricNeedsPassword => '这次升级需要先用主密码解锁一次，之后可以继续使用生物识别';

  @override
  String get vaultErrorOldPasswordWrong => '旧密码错误';

  @override
  String get vaultErrorSaveNewMasterFailed => '保存新主密码信息失败';

  @override
  String get vaultErrorChangeMasterRollbackFailed => '修改主密码失败，且回滚未完成，请立即检查数据';

  @override
  String get vaultErrorChangeMasterRolledBack => '修改主密码失败，数据已回滚';

  @override
  String get vaultErrorBackupCorrupted => '备份文件已损坏或不是支持的备份';

  @override
  String get authLockBiometricReason => '验证身份以解锁密码库';

  @override
  String get settingsExportShareSubject => 'Keystow 备份';

  @override
  String get vaultDetailOpenUrlFailed => '无法打开此链接';

  @override
  String get vaultEditLabelUrl => '网址';

  @override
  String get vaultEditLabelTotp => '动态码';

  @override
  String get vaultEditLabelCvv => '安全码';

  @override
  String get vaultTotpUnsupportedCode => '不支持这个二维码，请扫描 TOTP 两步验证码';

  @override
  String get catNameRequired => '请输入分类名称';

  @override
  String get catNameDuplicate => '已有同名分类';

  @override
  String catDeleteFailed(String error) {
    return '删除失败：$error';
  }

  @override
  String settingsBannerLastBackupFailed(String targets) {
    return '⚠ 最近一次备份失败（$targets），新的改动可能没有备份。请检查备份目录权限或云端连接，然后点“立即备份”重试。';
  }

  @override
  String get settingsExportCsvNotIncluded =>
      '银行卡、身份信息和废纸篓中的条目不会导出（Bitwarden CSV 不支持）。';

  @override
  String get settingsBackupDirInsideApp =>
      '不能选 App 自己的目录：卸载 App 时里面的备份会一起被删除。请选 iCloud Drive，或“我的 iPhone”下的其他文件夹。';

  @override
  String settingsImportInterrupted(int imported, int total) {
    return '导入被锁定打断：共 $total 行，只导入了 $imported 条。重新导入同一个文件即可补齐，已导入的会自动跳过。';
  }

  @override
  String get settingsImportBackupInterrupted => '恢复备份被锁定打断，没有完成，请重新导入。';

  @override
  String get vaultEditAddCustomField => '添加自定义字段';

  @override
  String get vaultEditCustomFieldNameHint => '字段名';

  @override
  String get vaultEditCustomFieldValueHint => '内容';

  @override
  String get vaultEditExpMonthInvalid => '有效期月份要填 1 到 12';

  @override
  String get vaultEditExpYearInvalid => '有效期年份要填 2 位或 4 位数字';

  @override
  String get vaultEditKeyboardNext => '下一项';

  @override
  String get vaultEditKeyboardDone => '完成';

  @override
  String get settingsRebindBiometricsDone => '已重新绑定生物识别解锁';

  @override
  String get bioPromptTitle => '验证身份';

  @override
  String get bioPromptHint => '验证生物识别信息';

  @override
  String get bioNotRecognized => '未能识别，请重试';

  @override
  String get bioSuccess => '验证成功';

  @override
  String get bioRequiredTitle => '需要生物识别';

  @override
  String get bioScreenLockRequiredTitle => '需要设置锁屏密码';

  @override
  String get bioScreenLockSetupDescription => '请先在系统设置中设置锁屏密码';

  @override
  String get bioGoToSettings => '去设置';

  @override
  String get bioGoToSettingsDescription => '设备上还没有录入生物识别信息，请到系统设置中添加';

  @override
  String get commonErrorGeneric => '出了点问题，请重试。';

  @override
  String get vaultErrorBackupWrongPassword => '备份密码错误';

  @override
  String get vaultErrorBackupNewerVersion => '这个备份由更新版本的 App 生成，请先升级 App';

  @override
  String get lockForgotPasswordLink => '忘记主密码？';

  @override
  String get lockForgotTitle => '忘记了主密码';

  @override
  String get lockForgotNoRecoveryTitle => '主密码无法找回';

  @override
  String get lockForgotNoRecoveryBody =>
      '主密码只有你自己知道：App 不保存、不上传，开发者也无法查看或重置。没有它，这台设备上的密码库就打不开。';

  @override
  String get lockForgotRestoreTitle => '可以抹掉数据，再从备份恢复';

  @override
  String get lockForgotRestoreBody =>
      '如果之前做过备份，可以先抹掉本机数据（卸载后重新安装 App；Android 也可以在系统设置里清除本 App 的数据），重新创建密码库，再从备份恢复。抹掉后，本机上没有备份过的内容就找不回了。';

  @override
  String get lockForgotBackupTitle => '恢复备份也需要当时的主密码';

  @override
  String get lockForgotBackupBody =>
      '备份用创建它时的主密码加密，恢复时要输入那个主密码。如果备份时用的就是忘记的这个主密码，备份同样无法恢复。';

  @override
  String get lockForgotBack => '返回输入主密码';

  @override
  String get lockShowPassword => '显示密码';

  @override
  String get lockHidePassword => '隐藏密码';

  @override
  String get setupNoRecoveryTitle => '请牢记主密码';

  @override
  String get setupNoRecoveryBody =>
      '主密码无法找回，也无法重置。忘记后，密码库和用它加密的备份都打不开。建议写下来，放在安全的地方。';

  @override
  String get setupWeakTitle => '主密码太弱';

  @override
  String get setupWeakBody =>
      '这个主密码很容易被猜中：拿到你设备或备份文件的人可以离线反复尝试。建议用 12 位以上、混合大小写字母、数字和符号的密码，或者几个随机单词的组合。';

  @override
  String get setupWeakUseAnyway => '仍然使用';

  @override
  String get setupWeakChange => '换一个';

  @override
  String get setupHaveBackup => '已有备份？去恢复';

  @override
  String get appErrorTitle => '这里出了点问题';

  @override
  String get appErrorBody => '这部分内容没能显示出来。请返回重试；如果一直这样，请重启 App。';

  @override
  String get settingsLastBackupLocal => '上次本地备份';

  @override
  String get settingsLastBackupICloud => '上次 iCloud 备份';

  @override
  String get settingsLastBackupGDrive => '上次 Google Drive 备份';

  @override
  String get settingsLastBackupNever => '尚未成功';

  @override
  String get settingsBackupLocalFailed => '本地备份失败，请检查备份目录的权限';

  @override
  String get settingsBackupICloudFailed => 'iCloud 备份失败，请检查 iCloud 登录和剩余空间';

  @override
  String get settingsBackupGDriveFailed =>
      'Google Drive 备份失败，原因见设置里的 Google Drive 一行';

  @override
  String get settingsBackupTargetLocal => '本地';

  @override
  String get settingsBackupTargetSeparator => '、';

  @override
  String get settingsBackupUpToDate => '内容没有变化，上次的备份已是最新';

  @override
  String get settingsBackupInProgress => '正在备份…';

  @override
  String get settingsGDriveSessionExpired => '登录已失效，点按重新登录';

  @override
  String get settingsGDriveChecking => '正在检查…';

  @override
  String settingsBackupAfterSetup(String setting, String result) {
    return '$setting$result';
  }

  @override
  String restoreBackupInfo(String time, int count) {
    return '备份时间：$time\n共 $count 条';
  }

  @override
  String restoreBackupInfoTrash(int n) {
    return '（其中废纸篓 $n 条）';
  }

  @override
  String get restoreBackupTimeUnknown => '未知';

  @override
  String get restoreWrongPasswordRetry => '密码不对。请输入生成这份备份时的主密码。';

  @override
  String restoreFailedTitlesTitle(int n) {
    return '$n 条没能恢复';
  }

  @override
  String restoreFailedTitlesMore(int n) {
    return '…等另外 $n 条';
  }

  @override
  String get restoreTitle => '从备份恢复';

  @override
  String get restoreBack => '返回';

  @override
  String get restoreIntro => '选择要恢复的备份。恢复时需要输入生成那份备份时的主密码。';

  @override
  String get restoreNoVaultTitle => '请先建一个密码库';

  @override
  String get restoreNoVaultBody =>
      '恢复备份要先有一个密码库。请先设置主密码建库，建好后到「设置 › 从备份恢复」选择备份。\n\n恢复时要输入生成那份备份时的主密码。新库可以用同一个主密码，也可以用新的。';

  @override
  String get restoreNoVaultAction => '去设置主密码';

  @override
  String get restoreSectionLocal => '备份目录';

  @override
  String get restoreEmpty => '没有找到备份';

  @override
  String get restoreEmptyReinstallHint =>
      '如果重装过 App：以前的备份文件还在手机里，只是系统不让 App 直接列出来。点下面的「选择其他备份文件…」，到「下载 › PasswordVault Backups」里选最新的一份。';

  @override
  String get restoreLoadFailed => '读取备份列表失败';

  @override
  String get restoreSignInRequired => '需要重新登录 Google Drive 才能列出备份';

  @override
  String get restoreGoogleSignIn => '登录 Google，查看云盘里的备份';

  @override
  String get restoreTapToSignIn => '点按登录';

  @override
  String get restoreTapToRetry => '点按重试';

  @override
  String get restoreICloudEmptyHint => '刚换手机或重装时，iCloud 可能要过一会儿才显示。点按重新读取';

  @override
  String get restoreThisVault => '当前密码库';

  @override
  String get restoreOtherVault => '其他密码库';

  @override
  String get restorePickFile => '选择其他备份文件…';

  @override
  String get restoreReadFailed => '无法读取这份备份';

  @override
  String get settingsRestoreFromBackup => '从备份恢复';

  @override
  String get settingsTimeoutImmediate => '立即';

  @override
  String get settingsBiometricUnlock => '生物识别解锁';

  @override
  String get settingsBiometricEnabled => '已开启生物识别解锁';

  @override
  String get settingsBiometricDisabled => '已关闭生物识别解锁';

  @override
  String get settingsAllowScreenshots => '允许截屏';

  @override
  String get settingsAllowScreenshotsDetail => '关闭时，App 界面不能截屏或录屏';

  @override
  String get settingsAutofill => '自动填充';

  @override
  String get settingsAutofillOn => '已启用';

  @override
  String get settingsAutofillOff => '未启用';

  @override
  String get settingsAutofillCopyCode => '同时复制验证码';

  @override
  String get settingsAutofillCopyCodeDetail => '自动填充密码时，把这个登录当前的验证码复制到剪贴板';

  @override
  String get settingsAutofillDialogTitle => '自动填充密码';

  @override
  String get settingsAutofillStatusOn => '本 App 已是系统的自动填充服务。';

  @override
  String get settingsAutofillStatusOff => '本 App 还不是系统的自动填充服务，请在系统设置里选择它。';

  @override
  String get settingsAutofillRequirements =>
      '使用前请确认：\n1. 先在本页开启生物识别解锁，填充前要用它验证。\n2. 原生 App（不是网站）的网址要填 androidapp://包名，例如 androidapp://com.example.app。\n3. Chrome 里要在 设置 › 自动填充服务 中打开「使用其他服务自动填充」。\n\n网页标明了验证码输入框时，也能直接填验证码。';

  @override
  String get settingsAutofillStatusOnIos => 'Keystow 已在系统的「自动填充与密码」里打开。';

  @override
  String get settingsAutofillStatusOffIos =>
      '还没打开。请到 设置 › 通用 › 自动填充与密码，打开 Keystow。';

  @override
  String get settingsAutofillRequirementsIos =>
      '使用方法：在 Safari 或其他 App 的登录框，点键盘上方的建议，或点「密码」后选 Keystow，用面容 ID 或主密码解锁后填入。\n条目里要填网址，键盘上方才会给出对应网站的建议。\niOS 18 起，条目里存了验证码的，还能直接填验证码输入框。';

  @override
  String get settingsAutofillOpenSettings => '打开系统设置';

  @override
  String get settingsExportBackupNote =>
      '这份备份用当前的主密码保护。恢复时需要输入这个密码，以后改了主密码也一样。';

  @override
  String get settingsExportBackupContinue => '导出';

  @override
  String get settingsChangePwdSuccessOldBackups => '主密码已修改。之前的备份恢复时仍需要旧密码。';

  @override
  String get settingsImportCsv => '从其他密码管理器导入';

  @override
  String get settingsImportCsvSources =>
      'Bitwarden、1Password、KeePass、LastPass、Enpass、Chrome、Safari 等导出的文件';

  @override
  String get settingsImportCsvUnrecognized =>
      '认不出这个文件。支持：Bitwarden（CSV、JSON，含设了文件密码的 JSON）；1Password（.1pux 或 CSV）；KeePass / KeePassXC（.kdbx、XML 或 CSV）；Enpass（JSON）；Dashlane（导出的 zip 或其中的 CSV）；以及 LastPass、Proton Pass、NordPass、RoboForm、Chrome、Edge、Firefox、Safari 导出的 CSV。';

  @override
  String get settingsImportEncryptedFile =>
      '这份 Bitwarden 导出是用账号密钥加密的，离开 Bitwarden 账号就解不开。请在 Bitwarden 里重新导出：选 .json，或者选「加密的 .json」并设置文件密码。';

  @override
  String get settingsImportFilePasswordBitwarden => '输入导出文件的密码';

  @override
  String get settingsImportFilePasswordKeePass => '输入 KeePass 数据库的主密码';

  @override
  String get settingsImportFilePasswordLabel => '文件密码';

  @override
  String get settingsImportFileWrongPassword => '密码不对，请重新输入。';

  @override
  String get settingsImportKeePassWrongPassword => '主密码或密钥文件不对，请重新输入。';

  @override
  String get settingsImportKeyFile => '密钥文件';

  @override
  String get settingsImportKeyFileNone => '不用（可选）';

  @override
  String get settingsImportKeyFileChoose => '选择';

  @override
  String get settingsImportKeyFileRemove => '不用密钥文件';

  @override
  String settingsImportUnsupportedFile(String detail) {
    return '这个文件用了还不支持的版本或加密方式（$detail）。请在原来的软件里导出成 XML 或 CSV 再导入。';
  }

  @override
  String get settingsBackupDirNotWritable => '这个文件夹无法写入，请换一个。';

  @override
  String get settingsIosStopLocalBackup => '停止备份到这个文件夹';

  @override
  String get settingsIosStopLocalBackupTitle => '停止本地备份？';

  @override
  String get settingsIosStopLocalBackupContent =>
      '以后不再往这个文件夹写自动备份，里面已有的备份文件会保留。';

  @override
  String get settingsIosStopLocalBackupNoCloud =>
      'iCloud 备份没有开启，重新设置之前自动备份会停止。';

  @override
  String get settingsIosStopLocalBackupConfirm => '停止';

  @override
  String get settingsLicenses => '开源许可';

  @override
  String get settingsFeedback => '反馈';

  @override
  String get settingsPrivacyPolicy => '隐私政策';

  @override
  String get settingsComingSoon => '即将提供';

  @override
  String get settingsOpenLinkFailed => '无法打开链接';

  @override
  String get vaultDetailSectionPasswordHistory => '密码历史';

  @override
  String vaultDetailPasswordHistoryShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '查看 $count 个旧密码',
    );
    return '$_temp0';
  }

  @override
  String get vaultDetailPasswordHistoryHide => '收起旧密码';

  @override
  String vaultDetailPasswordHistoryEntry(String date) {
    return '替换于 $date';
  }

  @override
  String get vaultListQuickCopyCopyTotpCode => '复制验证码';

  @override
  String get vaultListQuickCopyLabelTotpCode => '验证码';

  @override
  String get vaultListEmptyRestoreHint => '已有备份？去恢复';

  @override
  String vaultHealthReusedGroup(int count) {
    return '$count 项使用同一个密码';
  }

  @override
  String get vaultTotpPermissionDeniedTitle => '没有相机权限';

  @override
  String get vaultTotpPermissionDeniedBody =>
      '扫码需要使用相机。请在系统设置中允许本 App 使用相机，或者手动输入密钥。';

  @override
  String get vaultTotpCameraErrorTitle => '相机不可用';

  @override
  String get vaultTotpCameraErrorBody => '相机没能启动，可以手动输入密钥。';

  @override
  String get vaultTotpOpenSettings => '去设置';

  @override
  String get vaultTotpOpenSettingsFailed => '无法打开系统设置，请在系统设置中为本 App 打开相机权限。';

  @override
  String get vaultA11yShow => '显示';

  @override
  String get vaultA11yHide => '隐藏';

  @override
  String get vaultA11yOpenUrl => '打开网址';

  @override
  String get vaultA11yFavorite => '加入收藏';

  @override
  String get vaultA11yUnfavorite => '取消收藏';

  @override
  String get vaultA11ySearch => '搜索';

  @override
  String get vaultA11yLock => '锁定密码库';

  @override
  String get vaultA11yBack => '返回';

  @override
  String get vaultA11yGeneratePassword => '生成密码';

  @override
  String get vaultA11yNewItem => '新建条目';

  @override
  String get vaultA11yScanQr => '扫描二维码';

  @override
  String get vaultA11yRemove => '移除';

  @override
  String get catA11yReorder => '拖动排序';

  @override
  String vaultListBackupFailingBanner(int count) {
    return '备份已连续失败 $count 次，点这里查看';
  }

  @override
  String vaultListSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '搜索 $count 个条目',
      zero: '搜索',
    );
    return '$_temp0';
  }

  @override
  String get vaultListFilterFavorites => '收藏';

  @override
  String vaultListHealthWeak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个弱密码',
    );
    return '$_temp0';
  }

  @override
  String vaultListHealthReused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 组重复密码',
    );
    return '$_temp0';
  }

  @override
  String get vaultListRecentlyUsed => '最近使用';

  @override
  String get vaultA11ySort => '排序';

  @override
  String get vaultA11yRefresh => '刷新';

  @override
  String get vaultDetailTotpCode => '验证码';

  @override
  String get settingsSectionVault => '密码库';

  @override
  String get settingsSectionBackupSync => '备份与同步';

  @override
  String get settingsBackupLocalGroup => '本机';

  @override
  String get settingsBackupCloudGroup => '云端';

  @override
  String get settingsDataTransfer => '导入与导出';

  @override
  String get genA11yHistory => '生成历史';

  @override
  String get settingsAppearance => '外观';

  @override
  String get appearanceTitle => '外观';

  @override
  String get appearanceSkinSection => '皮肤';

  @override
  String get appearanceModeSection => '明暗';

  @override
  String get skinAurora => '极光玻璃';

  @override
  String get skinPaper => '暖调纸感';

  @override
  String get skinVaultNight => '深夜保险库';

  @override
  String get themeModeSystem => '跟随系统';

  @override
  String get themeModeLight => '浅色';

  @override
  String get themeModeDark => '深色';

  @override
  String get appearanceDarkOnlyHint => '深夜保险库只有深色，明暗设置对它不生效。';

  @override
  String get appearanceSelected => '已选中';
}
