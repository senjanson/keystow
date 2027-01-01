// ignore_for_file: text_direction_code_point_in_literal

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
  String get vaultEditDiscardContent => '您有未保存的内容，\n放弃后无法恢复。';

  @override
  String get vaultEditDiscardKeepEditing => '继续编辑';

  @override
  String get vaultEditDiscardConfirm => '放弃';

  @override
  String get vaultDraftLossTitle => '有没保存的内容';

  @override
  String get vaultDraftLossContent =>
      '锁定前您正在编辑一个条目，还没保存。\n解锁后可以接着编辑，现在退出就找不回来了。';

  @override
  String get vaultDraftLossStay => '先不退出';

  @override
  String get vaultDraftLossQuit => '仍然退出';

  @override
  String get vaultEditLeftoverTitle => '有内容不会保存';

  @override
  String get vaultEditLeftoverBody => '换了类型后，这些内容没有地方放，不会保存：';

  @override
  String get vaultEditLeftoverSave => '仍然保存';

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
    return '确定删除分类「$name」？已归入该分类的条目将变为无分类。';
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
  String genEntropyHint(int chars, int bits) {
    return '$chars 位 · 熵 $bits 比特';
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
  String get settingsBackupDirCleared => '已停止备份到这个文件夹，自动备份要重新设置后才会继续';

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
      '未手动配置目录时，自动备份会写入系统 Downloads 下的「PasswordVault Backups」，APP 卸载后仍可保留。手机丢失或恢复出厂设置时这份备份也会没有，建议定期把备份文件另存到电脑或网盘。';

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
  String get settingsExportBackupHint => '用当前的主密码保护';

  @override
  String get settingsImportBackupHint => '恢复时输入当时的主密码';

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
  String settingsImportLostPasskeys(int n) {
    return '有 $n 条的通行密钥没有导入，请保留原来的密码库，不然可能登不上这些账号。';
  }

  @override
  String settingsImportLostAttachments(int n) {
    return '有 $n 条带附件，文件没有导入，请保留原来的文件。';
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
  String get brandCatGlobalShopping => '全球购物';

  @override
  String get brandCatGlobalMedia => '影音/阅读';

  @override
  String get brandCatTravel => '旅行/出行';

  @override
  String get brandCatFood => '餐饮/外卖';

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
  String get vaultEditCustomFieldHide => '在详情页隐藏';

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
  String get bioLockedOut => '尝试次数过多，生物识别已被锁定。请锁定设备后用锁屏密码解锁，再重新使用';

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
  String lockForgotBiometricBody(String item) {
    return '如果现在还能用面容或指纹解锁，先解锁，再到设置里选“$item”，之后可以导入新的密码库。不要用加密备份，它也需要你忘记的主密码。';
  }

  @override
  String get lockForgotRestoreTitle => '可以抹掉数据，再从备份恢复';

  @override
  String get lockForgotRestoreBody =>
      '如果之前做过备份，可以先抹掉本机数据（卸载后重新安装 App；Android 也可以在系统设置里清除本 App 的数据），重新创建密码库，再从备份恢复。抹掉后，本机上没有备份过的内容就找不回了。';

  @override
  String get lockForgotRestoreIosBody =>
      '如果备份存在“文件”App 的 Keystow 文件夹里，先把它移到别的地方：卸载 App 会把这个文件夹一起删掉。';

  @override
  String get lockForgotDesktopTitle => '可以重新创建密码库，再从备份恢复';

  @override
  String get lockForgotDesktopBody =>
      '在这台电脑上，卸载 App 不会清掉数据。如果之前做过备份：先完全退出 Keystow，把下面的文件夹改个名字留着，不要删除；再打开 Keystow，创建新的密码库，然后从备份恢复。没有备份过的内容还在改了名的文件夹里，以后想起主密码还用得上。';

  @override
  String get lockForgotDesktopFolder => '数据文件夹';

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
    return '$setting。$result';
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
  String get restoreIntro => '选择要恢复的备份。恢复时需要输入生成那份备份时的主密码。';

  @override
  String get restoreNoVaultTitle => '请先建一个密码库';

  @override
  String get restoreNoVaultAction => '去设置主密码';

  @override
  String get restoreSectionLocal => '备份目录';

  @override
  String get restoreSectionICloud => 'iCloud Drive';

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
  String get restoreICloudSignIn => '要先登录 iCloud';

  @override
  String get restoreICloudSignInHint => '请在系统设置里登录 iCloud 并打开 iCloud 云盘，再回到这里';

  @override
  String get restoreSwitchAccountTitle => '以后也备份到这个账号吗？';

  @override
  String restoreSwitchAccountContent(String email) {
    return '$email 不是自动备份在用的账号。选“只用来恢复”的话，离开这一页就会登出它，自动备份仍属于原来的账号，要在设置里重新登录才会继续。';
  }

  @override
  String get restoreSwitchAccountKeep => '只用来恢复';

  @override
  String get restoreSwitchAccountUse => '备份到这个账号';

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
  String get settingsBiometricWeakFace =>
      '这台手机的人脸识别安全等级较低，不能用于解锁和自动填充。请在系统设置里添加指纹。';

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
  String get settingsBackupInAppFolderTitle => '备份存在 Keystow 文件夹里';

  @override
  String get settingsBackupInAppFolderContent =>
      '卸载 App 时，这个文件夹会一起删掉。请在“文件”App 里把备份移到别的地方。';

  @override
  String get settingsBackupInAppFolderOk => '知道了';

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
  String get settingsIosStopLocalBackupNoCloud => '没有开启云备份，重新设置之前自动备份会停止。';

  @override
  String get settingsIosStopLocalBackupConfirm => '停止';

  @override
  String get settingsIosLocalBackupStopped => '已停止备份到这个文件夹，云备份照常进行';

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
  String vaultA11yCopyPasswordOf(String title) {
    return '复制 $title 的密码';
  }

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
  String get themeModeSystem => '跟随系统';

  @override
  String get themeModeLight => '浅色';

  @override
  String get themeModeDark => '深色';

  @override
  String syncJoin(String a, String b) {
    return '$a，$b';
  }

  @override
  String get syncNameSeparator => '、';

  @override
  String syncTimeToday(String time) {
    return '今天 $time';
  }

  @override
  String syncTimeYesterday(String time) {
    return '昨天 $time';
  }

  @override
  String get syncedJustNow => '刚刚同步';

  @override
  String get syncLinkOffline => '不在这个网络';

  @override
  String get syncLinkConnecting => '正在连接';

  @override
  String get syncLinkConnected => '已连接';

  @override
  String get syncLinkPeerLocked => '对方已锁定';

  @override
  String get syncLinkPeerTooOld => '对方要更新 Keystow';

  @override
  String get syncLinkSelfTooOld => '要更新这台设备上的 Keystow';

  @override
  String get syncLinkSyncing => '正在同步';

  @override
  String syncHintPeerLocked(String name) {
    return '$name 已锁定，解锁后继续同步。';
  }

  @override
  String syncHintPeerTooOld(String name) {
    return '请把 $name 上的 Keystow 更新到最新版。';
  }

  @override
  String get syncHintSelfTooOld => '请把这台设备上的 Keystow 更新到最新版。';

  @override
  String syncHintOffline(String name) {
    return '没找到 $name。两台设备要连同一个 Wi-Fi。';
  }

  @override
  String get syncUnnamedDevice => '另一台设备';

  @override
  String get syncErrBadCodeTitle => '这不是配对二维码';

  @override
  String get syncErrBadCodeBody => '请扫另一台设备上 Keystow 显示的二维码。';

  @override
  String get syncErrExpiredTitle => '二维码过期了';

  @override
  String get syncErrExpiredBody => '二维码 2 分钟内有效，只能用一次。请在另一台设备上换一个再扫。';

  @override
  String syncErrUnreachableTitle(String name) {
    return '连不上 $name';
  }

  @override
  String get syncErrUnreachableBody => '两台设备要连同一个 Wi-Fi。访客网络通常会把设备隔开，换一个网络再试。';

  @override
  String get syncErrRejectedTitle => '配对取消了';

  @override
  String syncErrRejectedBody(String name) {
    return '$name 没有确认，或者身份验证没通过。没有传任何数据。';
  }

  @override
  String get syncErrNotMergedTitle => '没有合并';

  @override
  String syncErrNotMergedBody(String name) {
    return '$name 取消了，或者连接断了。合并前互传的数据没有保存，两边的密码库都没有改动。';
  }

  @override
  String get syncErrPeerTooOldTitle => '对方的版本太旧';

  @override
  String get syncErrSelfTooOldTitle => '这台设备的版本太旧';

  @override
  String get syncErrNoPermissionTitle => '没有“本地网络”权限';

  @override
  String get syncErrNoPermissionBody =>
      'Keystow 要用它在同一个 Wi-Fi 里找到你的其他设备。请在系统设置里打开。';

  @override
  String get syncErrFailedTitle => '配对没有完成';

  @override
  String get syncErrFailedBody => '出了点问题，密码库没有改动。请再试一次。';

  @override
  String get syncSendTooLong => '文字太长，最多 100 KB';

  @override
  String get syncSendEmpty => '剪贴板里没有文字';

  @override
  String get syncSendOffline => '没发出去，对方不在线';

  @override
  String get syncTitle => '设备与同步';

  @override
  String get syncNow => '立即同步';

  @override
  String get syncNowFailed => '没同步成功，请再试一次';

  @override
  String get syncNowDone => '同步好了';

  @override
  String get syncOtherDevices => '其他设备';

  @override
  String get syncPairedDevices => '已配对的设备';

  @override
  String get syncClipboard => '剪贴板';

  @override
  String syncClipboardOnWith(String names) {
    return '已开启，和 $names';
  }

  @override
  String get syncClipboardOnNone => '已开启，还没选设备';

  @override
  String get syncClipboardOff => '未开启';

  @override
  String get syncHowTitle => '怎么同步';

  @override
  String get syncHowBody =>
      '两台设备连同一个 Wi-Fi，都打开并解锁 Keystow，就会自动同步。数据加密后直接传，不经过服务器。';

  @override
  String get syncScanToPair => '扫码配对新设备';

  @override
  String get syncShowMyCode => '显示这部手机的二维码';

  @override
  String syncConflictsBanner(int n) {
    return '$n 个条目两边都改过';
  }

  @override
  String get syncEmptyTitle => '和电脑同步';

  @override
  String get syncEmptyBody => '密码库和剪贴板在同一个 Wi-Fi 里直接同步。数据加密后直接传，不经过服务器。';

  @override
  String get syncEmptyStep1 => '在电脑上装 Keystow';

  @override
  String get syncEmptyStep1Body => '电脑和手机要连同一个 Wi-Fi';

  @override
  String get syncEmptyStep2Body => '电脑上会显示一个二维码';

  @override
  String get syncEmptyStep3 => '用这部手机扫码';

  @override
  String get syncEmptyStep3Body => '和另一部手机也可以这样配对';

  @override
  String get syncUndoTitle => '撤销第一次合并';

  @override
  String get syncUndoConfirm => '撤销合并';

  @override
  String get syncUndoDone => '已撤销，密码库回到合并前';

  @override
  String get syncPausedTitle => '同步暂停了';

  @override
  String get syncPausedBody => '你刚从备份恢复了密码库。请选择其他设备要不要跟着改。';

  @override
  String get syncPausedPush => '用恢复的内容更新其他设备';

  @override
  String get syncPausedPushConfirm => '更新';

  @override
  String get syncPausedOnlyHere => '只恢复这台';

  @override
  String get syncPausedOnlyHereBody => '会解除全部配对，其他设备保持原样。以后要同步，需要重新配对。';

  @override
  String get syncPausedOnlyHereConfirm => '解除配对';

  @override
  String get syncProblemUnavailable => '现在不能同步。请关掉 Keystow 重新打开；还是不行就重启设备。';

  @override
  String get syncOpenSettings => '去打开';

  @override
  String get syncOpenSettingsFailed => '打不开系统设置，请自己去系统设置里找到 Keystow';

  @override
  String get syncDeviceTitle => '设备';

  @override
  String get syncConnect => '连接';

  @override
  String get syncRename => '名称';

  @override
  String get syncRenameTitle => '改名';

  @override
  String get syncRenameNote => '只改这台设备上看到的名字。';

  @override
  String get syncVaultSwitch => '同步密码库';

  @override
  String get syncVaultSwitchBody => '条目、分类、图标、废纸篓';

  @override
  String get syncClipboardSwitch => '同步剪贴板';

  @override
  String get syncClipboardSwitchBody => '打开 Keystow 时互相收发文字';

  @override
  String get syncLastSync => '最近一次同步';

  @override
  String get syncLastSyncNever => '还没同步过';

  @override
  String syncLastSyncCounts(int received, int sent) {
    return '收到 $received 条改动，发出 $sent 条改动';
  }

  @override
  String get syncPairedAt => '配对时间';

  @override
  String syncPairedOn(String date) {
    return '$date配对';
  }

  @override
  String syncNamePaired(String name, String date) {
    return '$name（$date配对）';
  }

  @override
  String get syncPairedAtBody => '连接已加密，每次都会核对设备身份';

  @override
  String get syncRemoveNote => '移除后不再同步。已经同步到那台设备的数据不会被删除。';

  @override
  String get syncRemove => '移除设备';

  @override
  String syncRemoveTitle(String name) {
    return '移除 $name？';
  }

  @override
  String get syncRemoveConfirm => '移除';

  @override
  String get syncTroubleLink => '连不上怎么办';

  @override
  String syncedAt(String time) {
    return '$time 同步过';
  }

  @override
  String syncedAgo(String time) {
    return '$time同步过';
  }

  @override
  String get syncScanTitle => '扫码配对';

  @override
  String get syncScanHint => '对准另一台设备上 Keystow 显示的二维码';

  @override
  String get syncScanCameraDenied => '扫码需要使用相机。请在系统设置里允许 Keystow 使用相机。';

  @override
  String get syncScanCameraError => '相机没能启动。可以改成在这部手机上显示二维码，让另一部手机来扫。';

  @override
  String get syncTorch => '闪光灯';

  @override
  String get syncPairTitle => '配对';

  @override
  String get syncPairConnecting => '正在连接';

  @override
  String syncPairConnectingTo(String name) {
    return '正在连接 $name';
  }

  @override
  String get syncPairKeepOpen => '两台设备都不要关掉 Keystow。';

  @override
  String get syncPairTargetComputer => '要配对的电脑';

  @override
  String get syncPairTargetPhone => '要配对的手机';

  @override
  String get syncPairAfter => '配对后';

  @override
  String get syncPairMergeTitle => '两台设备的密码库会合并';

  @override
  String get syncPairMergeBody => '之后的改动会同步到所有已配对的设备';

  @override
  String get syncPairMasterTitle => '主密码各用各的';

  @override
  String get syncPairMasterBody => '在一台设备上改主密码，不影响另一台';

  @override
  String get syncPairSecureTitle => '加密传输';

  @override
  String get syncPairSecureBody => '同一个 Wi-Fi 里的其他人看不到内容';

  @override
  String get syncPairSameCode => '另一台上的数字要一样';

  @override
  String get syncPairConfirmFace => '用面容 ID 确认配对';

  @override
  String get syncPairConfirmTouch => '用触控 ID 确认配对';

  @override
  String get syncPairConfirmBiometric => '验证身份并确认配对';

  @override
  String get syncPairConfirmPassword => '输入主密码确认配对';

  @override
  String syncPairReason(String name) {
    return '验证身份，把密码库和 $name 同步';
  }

  @override
  String get syncPairNotVerified => '身份没有验证通过，还没有配对';

  @override
  String get syncPairCodeTitle => '两边的数字一样吗？';

  @override
  String syncPairCodeBody(String name) {
    return '$name 上也显示了 6 位数字。一样才能继续。';
  }

  @override
  String get syncPairCodeSame => '一样，确认配对';

  @override
  String get syncPairCodeDifferent => '不一样';

  @override
  String syncPairWaiting(String name) {
    return '等 $name 确认';
  }

  @override
  String get syncPairWaitingBody => '请在那台设备上确认。';

  @override
  String get syncMerging => '正在合并';

  @override
  String syncMergingBody(String name) {
    return '正在和 $name 合并密码库，很快就好。不要关掉 Keystow。';
  }

  @override
  String syncDoneTitle(String name) {
    return '和 $name 配对好了';
  }

  @override
  String get syncDoneBody =>
      '以后连同一个 Wi-Fi，两台设备都打开 Keystow，就会自动同步。7 天内可以在“设备与同步”里撤销这次合并。';

  @override
  String get syncPairRescan => '重新扫码';

  @override
  String get syncPairNewCode => '换一个二维码';

  @override
  String get syncShowCodeTitle => '用另一部手机扫码';

  @override
  String get syncShowCodeBody => '在另一部手机上打开 Keystow，进入“设备与同步”，点“扫码配对新设备”。';

  @override
  String syncShowCodeLeft(String time) {
    return '$time 后失效，只能用一次';
  }

  @override
  String get syncShowCodeA11y => '配对二维码';

  @override
  String get syncMergeTitle => '合并密码库';

  @override
  String syncMergeSummary(int local, String name, int remote, int total) {
    return '手机有 $local 个条目，$name 有 $remote 个。合并后两边都是 $total 个。';
  }

  @override
  String get syncMergeGainPhone => '手机新增';

  @override
  String get syncMergeGainComputer => '电脑新增';

  @override
  String get syncMergeGainPeer => '对方新增';

  @override
  String get syncMergeSame => '相同，合并';

  @override
  String get syncMergeSimilar => '可能重复';

  @override
  String syncMergeSimilarCount(int n) {
    return '$n 个，都会留下';
  }

  @override
  String get syncMergeRemoved => '一边删过的';

  @override
  String get syncMergeRemovedBody => '删除的放进两边的废纸篓，30 天内能找回。';

  @override
  String get syncMergeRemovedPhone => '这部手机上删过';

  @override
  String get syncMergeRemovedComputer => '这台电脑上删过';

  @override
  String syncMergeRemovedPeer(String name) {
    return '$name 上删过';
  }

  @override
  String get syncMergeKeep => '保留';

  @override
  String get syncMergeDiffPassword => '密码不同';

  @override
  String get syncMergeDiffWebsite => '网址不同';

  @override
  String get syncMergeDiffUsername => '用户名不同';

  @override
  String get syncMergeSnapshot => '合并前，两台设备各存一份快照。7 天内可以撤销。';

  @override
  String get syncMergeStart => '开始合并';

  @override
  String get syncMergeLater => '先不合并';

  @override
  String get syncClipToComputer => '发到电脑';

  @override
  String get syncClipToPhone => '发到手机';

  @override
  String get syncClipToDevices => '发到其他设备';

  @override
  String get syncClipToHint => '发送后，在对方设备上直接粘贴，30 秒后清除';

  @override
  String get syncClipToComputerHint => '发送后，在电脑上直接粘贴，30 秒后清除';

  @override
  String get syncClipAllDevices => '所有在线设备';

  @override
  String get syncClipPick => '发给哪台';

  @override
  String get syncClipPasteSend => '粘贴并发送';

  @override
  String get syncClipRecent => '最近';

  @override
  String get syncClipRecentNote => '锁定后清空';

  @override
  String get syncClipRecentEmpty => '这里还没有记录';

  @override
  String get syncClipClear => '清空记录';

  @override
  String get syncClipThisPhone => '这部手机';

  @override
  String get syncClipCopied => '已复制';

  @override
  String get syncClipLimit => '只有打开 Keystow 时才能收发，这是手机系统的限制。';

  @override
  String get syncClipSwitch => '剪贴板同步';

  @override
  String get syncClipOffTitle => '在电脑和手机之间传文字';

  @override
  String get syncClipOffBody =>
      '电脑上复制的文字，手机打开 Keystow 时收到，点一下就复制。手机上点“粘贴并发送”，电脑可以直接粘贴。';

  @override
  String get syncClipOffPrivacy => '只在配对的设备之间加密传输，不经过服务器。其他密码管理器标记为隐藏的内容不会自动发。';

  @override
  String get syncClipChoose => '和哪些设备同步';

  @override
  String get syncClipNoPeer => '先配对一台设备，才能收发文字。';

  @override
  String get syncSendTitle => '发到其他设备';

  @override
  String get syncSendBody => '对方可以直接粘贴，30 秒后自动清除。';

  @override
  String get syncSendPassword => '密码';

  @override
  String get syncSendCode => '验证码';

  @override
  String get syncSendUsername => '用户名';

  @override
  String get syncSend => '发送';

  @override
  String syncSendTo(String name) {
    return '发到 $name';
  }

  @override
  String syncSendDone(String name) {
    return '已发到 $name，30 秒后清除';
  }

  @override
  String get syncSendNothing => '这个条目没有可以发送的密码、验证码或用户名。';

  @override
  String get syncSendNoPeer => '还没有配对的设备。';

  @override
  String get syncClose => '关闭';

  @override
  String get syncTroubleComputer => '连不上电脑';

  @override
  String get syncTroublePhone => '连不上手机';

  @override
  String syncTroubleNotFound(String name) {
    return '没找到 $name';
  }

  @override
  String get syncTroubleSteps => '按下面的顺序检查：';

  @override
  String get syncTroubleWifi => '连同一个 Wi-Fi';

  @override
  String get syncTroubleWifiBody => '访客网络通常会把设备隔开';

  @override
  String get syncTroubleOpenComputer => '电脑上打开并解锁 Keystow';

  @override
  String get syncTroubleOpenComputerBody => '电脑睡眠时连不上';

  @override
  String get syncTroubleOpenPhone => '另一部手机上打开并解锁 Keystow';

  @override
  String get syncTroubleOpenPhoneBody => '切到别的 App 就会断开';

  @override
  String get syncTroublePermission => '允许使用本地网络';

  @override
  String get syncTroublePermissionBody => '在系统设置里，找到 Keystow 打开';

  @override
  String get syncTroubleRetry => '再找一次';

  @override
  String get syncTroubleManualComputer => '手动输入电脑地址';

  @override
  String get syncTroubleManualPhone => '手动输入手机地址';

  @override
  String syncTroubleStillNot(String name) {
    return '还是没找到 $name';
  }

  @override
  String syncTroubleFound(String name) {
    return '已连上 $name';
  }

  @override
  String get syncAddressLabel => '地址';

  @override
  String get syncAddressHint => '例如 192.168.1.8';

  @override
  String get syncAddressBody => '地址在那台设备的网络设置里查看。';

  @override
  String get syncAddressInvalid => '地址格式不对，应该像 192.168.1.8 或 192.168.1.8:51234';

  @override
  String get syncAddressFailed => '这个地址连不上，请核对后再试';

  @override
  String get syncDesktopAdd => '添加';

  @override
  String get syncDesktopIntro => '在同一个局域网里直接同步，不经过服务器。';

  @override
  String get syncDesktopThisComputer => '这台电脑';

  @override
  String get syncDesktopPaired => '已配对';

  @override
  String get syncDesktopNearby => '附近的电脑';

  @override
  String get syncDesktopNotPaired => '还没配对';

  @override
  String syncDesktopItems(int n) {
    return '$n 个条目';
  }

  @override
  String syncDesktopClipOn(int n) {
    return '已开启，和 $n 台设备';
  }

  @override
  String get syncDesktopClipHintPhone => '这台电脑复制的文字，手机打开 Keystow 时收到';

  @override
  String get syncDesktopClipHintComputer => '在一台电脑上复制，另一台直接粘贴';

  @override
  String get syncDesktopClipNeedsMain => '要先在左边打开“剪贴板同步”才会生效';

  @override
  String get syncDesktopSelfNameNote => '其他设备上看到的就是这个名字。';

  @override
  String get syncDesktopTroubleComputer => '另一台电脑上打开并解锁 Keystow';

  @override
  String get syncDesktopTroublePhone => '手机上打开并解锁 Keystow';

  @override
  String get syncDesktopAddPhone => '添加手机';

  @override
  String get syncDesktopAddPhoneSub => '用手机上的 Keystow 扫码';

  @override
  String get syncDesktopStep1 => '打开手机上的 Keystow';

  @override
  String get syncDesktopStep2 => '进入“设置”，选“设备与同步”';

  @override
  String get syncDesktopStep3 => '点“扫码配对新设备”，对准二维码';

  @override
  String syncDesktopCodeLeft(String time) {
    return '二维码 $time 后失效，只能用一次。';
  }

  @override
  String get syncDesktopCodeExpired => '二维码已失效';

  @override
  String get syncDesktopNewCode => '换一个';

  @override
  String syncDesktopPairWith(String name) {
    return '和 $name 配对';
  }

  @override
  String get syncDesktopPairWithSub => '两台电脑上的数字一样，才能继续';

  @override
  String syncDesktopPairCheck(String name, String different) {
    return '看一眼 $name 的屏幕。数字不一样，说明有别的设备在冒充它，请点“$different”。';
  }

  @override
  String get syncDesktopSameTouch => '一样，用触控 ID 确认';

  @override
  String get syncDesktopSamePassword => '一样，输入主密码确认';

  @override
  String syncDesktopMergeSummary(
      int local, String name, int remote, int total) {
    return '这台电脑有 $local 个条目，$name 有 $remote 个。合并后两边都是 $total 个。';
  }

  @override
  String get syncDesktopMergeGainSelf => '这台电脑新增';

  @override
  String get syncDesktopDoneBody =>
      '以后连同一个 Wi-Fi，两台设备都打开并解锁 Keystow，就会自动同步。7 天内可以在“设备”里撤销这次合并。';

  @override
  String get syncDesktopRetry => '重试';

  @override
  String get syncDesktopClipSub => '在一台设备上复制，在另一台上粘贴';

  @override
  String get syncDesktopClipMainHint => '电脑之间自动；手机打开 Keystow 时收发';

  @override
  String get syncDesktopClipSkip => '跳过隐藏内容';

  @override
  String get syncDesktopClipSkipHint =>
      '只能跳过标记为隐藏的内容。有的密码管理器不做标记，从那里复制的密码照样会发出去。';

  @override
  String get syncDesktopClipFooter => '只同步文字。记录只在内存里，最多 20 条。';

  @override
  String get syncDesktopClipBlocked => '系统不让 Keystow 读取剪贴板';

  @override
  String get syncDesktopClipBlockedBody =>
      '在“系统设置 → 隐私与安全性 → 从其他 App 粘贴”里，把 Keystow 改成“允许”。';

  @override
  String syncDesktopClipNoDevice(String toggle) {
    return '还没有设备在用。选一台已配对的设备，打开“$toggle”。';
  }

  @override
  String get syncDesktopOpenSettings => '打开系统设置';

  @override
  String get syncDesktopConflictTitle => '两边都改过';

  @override
  String get syncDesktopConflictSub => '两台设备都改过';

  @override
  String get syncDesktopConflictSubLong => '断开期间，两台设备都改过这个条目';

  @override
  String get syncDesktopConflictIntro => '先用了时间较晚的一份。只列出不一样的地方：';

  @override
  String syncDesktopConflictCurrent(String time) {
    return '$time，现在用的';
  }

  @override
  String get syncDesktopConflictKeep => '继续用这个';

  @override
  String get syncDesktopConflictUse => '改用这个';

  @override
  String get syncDesktopConflictBoth => '两份都留';

  @override
  String get syncDesktopConflictNotePassword => '没选的密码会放进密码历史，不会丢。';

  @override
  String syncDesktopConflictNoteOther(String both) {
    return '没选的那份不会保留。都想要就选“$both”。';
  }

  @override
  String get syncDesktopConflictEmpty => '没有填';

  @override
  String get syncDesktopConflictDone => '都处理完了';

  @override
  String get syncDesktopConflictDoneBody => '没有两边都改过的条目。';

  @override
  String get syncDesktopConflictOtherField => '其他内容';

  @override
  String get shellMenuAbout => '关于 Keystow';

  @override
  String get shellMenuSettings => '设置…';

  @override
  String get shellMenuServices => '服务';

  @override
  String get shellMenuHide => '隐藏 Keystow';

  @override
  String get shellMenuHideOthers => '隐藏其他';

  @override
  String get shellMenuShowAll => '全部显示';

  @override
  String get shellMenuQuit => '退出 Keystow';

  @override
  String get shellMenuFile => '文件';

  @override
  String get shellMenuLock => '锁定密码库';

  @override
  String get shellMenuCloseWindow => '关闭窗口';

  @override
  String get shellMenuEdit => '编辑';

  @override
  String get shellMenuUndo => '撤销';

  @override
  String get shellMenuRedo => '重做';

  @override
  String get shellMenuCut => '剪切';

  @override
  String get shellMenuCopy => '拷贝';

  @override
  String get shellMenuPaste => '粘贴';

  @override
  String get shellMenuSelectAll => '全选';

  @override
  String get shellMenuFind => '查找';

  @override
  String get shellMenuView => '显示';

  @override
  String get shellMenuFullScreen => '进入或退出全屏';

  @override
  String get shellMenuWindow => '窗口';

  @override
  String get shellMenuMinimize => '最小化';

  @override
  String get shellMenuZoom => '缩放';

  @override
  String get shellMenuBringAllToFront => '前置全部窗口';

  @override
  String get shellOpenMain => '打开主窗口';

  @override
  String shellHotkeyHint(String keys) {
    return '$keys 打开';
  }

  @override
  String get shellOpenItem => '打开';

  @override
  String get shellLocked => '密码库已锁定';

  @override
  String get shellUnlockTouchId => '用触控 ID 解锁';

  @override
  String get shellPasswordOr => '或输入主密码';

  @override
  String get shellSetup => '还没有密码库，请在主窗口里新建';

  @override
  String get shellEmpty => '还没有条目';

  @override
  String shellCopied(String label) {
    return '已复制$label，30 秒后清除';
  }

  @override
  String shellMissing(String label) {
    return '这个条目没有$label';
  }

  @override
  String shellSynced(String name) {
    return '$name 已同步';
  }

  @override
  String get desktopSyncOk => '已同步';

  @override
  String get desktopSyncBusy => '同步中';

  @override
  String get desktopSyncAttention => '待处理';

  @override
  String get desktopSyncOffline => '未连接';

  @override
  String get desktopSendButton => '发到设备';

  @override
  String get desktopTotpFromImage => '从图片识别';

  @override
  String get desktopTotpNoCode => '这张图片里没有找到验证码二维码';

  @override
  String get desktopClipboardA11y => '剪贴板';

  @override
  String desktopClipboardOnlineA11y(String name) {
    return '剪贴板，已连接 $name';
  }

  @override
  String get syncDesktopConflictKeepShort => '继续用';

  @override
  String get syncDesktopConflictIconDiff => '和另一份不一样';

  @override
  String syncUndoUntil(String date) {
    return '$date前可以撤销';
  }

  @override
  String get desktopEntryHint => '手机上已经在用？直接从手机同步过来。';

  @override
  String get desktopEntryFromDevice => '从其他设备同步';

  @override
  String get desktopEntryNew => '新建密码库';

  @override
  String get desktopSetupForSync => '先给这台电脑设一个主密码，和手机上的可以不一样。';

  @override
  String get desktopUnlockTouchId => '用触控 ID 解锁';

  @override
  String get desktopOrMasterPassword => '或输入主密码';

  @override
  String get desktopLockSyncNote => '锁定时密码库暂停同步，解锁后自动补上。';

  @override
  String get desktopGenNewItem => '用它新建条目';

  @override
  String desktopGenAnother(String key) {
    return '换一个（$key）';
  }

  @override
  String get desktopSectionBackup => '备份';

  @override
  String get desktopOnlyHere => '只影响这台电脑，不会同步';

  @override
  String get desktopWindow => '窗口';

  @override
  String get desktopOpenAtLogin => '登录电脑时自动打开';

  @override
  String get desktopOpenAtLoginDetail => '只在菜单栏运行，不弹出窗口';

  @override
  String get desktopMenuBar => '显示在菜单栏';

  @override
  String get desktopMenuBarDetail => '关闭后，关掉窗口就会退出，剪贴板和同步也会停止';

  @override
  String get desktopHotkey => '打开小窗的快捷键';

  @override
  String get desktopHotkeyDetail => '在任何 App 里都能用';

  @override
  String get desktopHotkeyTaken => '这个快捷键被别的 App 占用了，请换一个';

  @override
  String get desktopHotkeyNone => '未设置';

  @override
  String get desktopHotkeyPress => '直接按下新的快捷键，要带上 ⌘、⌥ 或 ⌃。';

  @override
  String get desktopHotkeyClear => '不用快捷键';

  @override
  String get desktopCloseAfterCopy => '复制后关闭小窗';

  @override
  String get desktopAutoLockDetail => '没有操作多久后锁定';

  @override
  String get desktopSleepLock => '电脑睡眠或锁屏时锁定';

  @override
  String get desktopSleepLockDetail => '一直开启，不能关闭';

  @override
  String get desktopTouchIdUnlock => '触控 ID 解锁';

  @override
  String get desktopChangePwdDetail => '不影响其他设备的主密码';

  @override
  String get desktopScreenCaptureDetail => '关闭时，截屏和录屏里看不到 Keystow 的窗口';

  @override
  String get desktopClipClear => '自动清除剪贴板';

  @override
  String get desktopClipClearDetail => '复制密码或验证码后';

  @override
  String get desktopBackupNote => '同步不能代替备份。误删的条目也会同步到其他设备，备份能找回来。';

  @override
  String get desktopBackupChange => '更换';

  @override
  String desktopBackedUpAt(String time) {
    return '$time 备份过';
  }

  @override
  String get desktopCropHint => '拖动调整位置，滚轮或双指缩放';

  @override
  String desktopBackedUpAgo(String time) {
    return '$time备份过';
  }

  @override
  String get syncDesktopScannedSub => '刚才扫了二维码';

  @override
  String syncDesktopScannedBody(String name) {
    return '确认“$name”是你的设备，再继续。不是你扫的，请点“取消”。';
  }

  @override
  String get syncDesktopPairAfter => '确认后，两台设备会合并各自的密码库。主密码保持不变。';

  @override
  String get syncEmptyStep2 => '打开“设备”，点“添加”';

  @override
  String get syncUndoConfirmBody =>
      '这台设备的密码库会回到合并前的样子，对方带来的条目会去掉。合并之后你在这里新增或改过的条目会保留。\n\n撤销后会解除这台设备的全部配对。另一台设备不受影响，要在那台设备上另外撤销。';

  @override
  String get syncPausedPushBody => '其他设备会换成这次恢复的内容。那边有还没同步过的改动时，两份都留着让你选。';

  @override
  String get navDevices => '设备';

  @override
  String get shellTotpFromClipboard => '识别剪贴板里的图片';

  @override
  String get shellClipboardNoImage => '剪贴板里没有图片';

  @override
  String get desktopTotpHint => '扫码或输入密钥';

  @override
  String get restoreNoVaultBody =>
      '恢复备份要先有一个密码库。请先设置主密码建库，建好后接着选择备份。\n\n恢复时要输入生成那份备份时的主密码。新库可以用同一个主密码，也可以用新的。';

  @override
  String settingsImportSuccessInTrash(int n) {
    return '（其中 $n 条在废纸篓里）';
  }

  @override
  String get syncErrKeyringTitle => '用不了系统密钥环';

  @override
  String get syncErrKeyringBody =>
      '配对用的密钥存在系统密钥环里（GNOME 密钥环或 KWallet）。请解锁密钥环再试；系统里没有时，先安装一个。密码库没有改动。';

  @override
  String get syncTroubleFirewall => '允许 Keystow 连接网络';

  @override
  String get syncTroubleFirewallBody => '这台电脑的网络安全设置可能不让 Keystow 连接';

  @override
  String get vaultErrorAlreadyExists => '这台设备上已经有密码库了，请输入它的主密码';

  @override
  String get vaultErrorBiometricsChanged =>
      '这台设备的生物识别录入变过，生物识别解锁已关闭。请用主密码解锁，再到设置里重新开启';

  @override
  String get syncDesktopClipWaylandHint =>
      '在这台电脑上复制后，切回 Keystow 才会发出去；收到的文字会自动写进剪贴板';

  @override
  String get settingsImportUntitled => '无标题';

  @override
  String get settingsBannerBackupDirLost =>
      '⚠ 打不开备份目录，新的改动没有备份。如果它在移动硬盘上，请先接好硬盘；否则请重新选择备份目录。';

  @override
  String syncSendOffHere(String name, String toggle) {
    return '没发出去。先在这台设备上选 $name，打开“$toggle”，对方也要打开。';
  }

  @override
  String syncSendOffThere(String name, String toggle) {
    return '没发出去，$name 没开“$toggle”，或者正锁着屏幕。请在 $name 上的 Keystow 里选这台设备，打开“$toggle”。';
  }

  @override
  String syncSendPeerLocked(String name) {
    return '没发出去，$name 已锁定。解锁后再发一次。';
  }

  @override
  String syncSendPartly(String names, String toggle) {
    return '没发到 $names。请检查是否在线、有没有打开“$toggle”。';
  }

  @override
  String get syncMergeDiffOther => '其他内容不同';

  @override
  String get syncConflictChanged => '这个条目刚刚有新修改，请看过新内容再选。';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get commonSave => '儲存';

  @override
  String get commonCancel => '取消';

  @override
  String get commonConfirm => '確認';

  @override
  String get commonDelete => '刪除';

  @override
  String get commonDone => '完成';

  @override
  String get commonCopy => '拷貝';

  @override
  String get commonEdit => '編輯';

  @override
  String get commonNotNow => '以後再說';

  @override
  String snackCopyFailed(String error) {
    return '拷貝失敗：$error';
  }

  @override
  String get navVault => '密碼庫';

  @override
  String get navGenerator => '產生器';

  @override
  String get navSettings => '設定';

  @override
  String get localeSystem => '跟隨系統';

  @override
  String get localeChooseDialogTitle => '選擇語言';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsSectionGeneral => '一般';

  @override
  String get settingsSectionSecurity => '安全性';

  @override
  String get settingsSectionData => '資料';

  @override
  String get settingsSectionAbout => '關於';

  @override
  String get settingsLanguageTitle => '語言';

  @override
  String get authSetupTitle => '設定主密碼';

  @override
  String get authSetupHelp => '這組密碼用來解鎖整個密碼庫，忘記後無法找回。';

  @override
  String get authSetupMasterPasswordLabel => '主密碼';

  @override
  String get authSetupConfirmPasswordLabel => '確認密碼';

  @override
  String get authSetupPasswordTooShort => '密碼至少要有 8 個字元';

  @override
  String get authSetupPasswordRequired => '請輸入密碼';

  @override
  String get authSetupPasswordMismatch => '兩次輸入的密碼不一致';

  @override
  String get authSetupStrengthLabel => '強度';

  @override
  String get authSetupStrengthUnknown => '未輸入';

  @override
  String get authSetupStrengthWeak => '弱';

  @override
  String get authSetupStrengthFair => '普通';

  @override
  String get authSetupStrengthStrong => '強';

  @override
  String get authSetupStrengthVeryStrong => '非常強';

  @override
  String get authSetupBiometricUnlock => '生物辨識解鎖';

  @override
  String get authSetupBiometricReason => '驗證身分以啟用生物辨識解鎖';

  @override
  String get authSetupBiometricSkipped => '已取消生物辨識驗證，未啟用生物辨識解鎖。';

  @override
  String get authSetupCreateButton => '建立密碼庫';

  @override
  String get authLockSubtitle => '請輸入主密碼';

  @override
  String get authLockPasswordHint => '主密碼';

  @override
  String get authLockWrongPassword => '密碼錯誤，請再試一次';

  @override
  String authLockWrongPasswordCount(int count) {
    return '密碼錯誤（已失敗 $count 次）';
  }

  @override
  String authLockThrottled(String wait) {
    return '錯誤次數過多，請於 $wait後再試';
  }

  @override
  String authLockWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 秒',
    );
    return '$_temp0';
  }

  @override
  String authLockWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分鐘',
    );
    return '$_temp0';
  }

  @override
  String get authLockUnlockButton => '解鎖';

  @override
  String get authLockFaceId => 'Face ID';

  @override
  String get authLockTouchId => 'Touch ID';

  @override
  String get vaultListTitle => '密碼庫';

  @override
  String vaultListItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個項目',
      one: '1 個項目',
      zero: '0 個項目',
    );
    return '$_temp0';
  }

  @override
  String get vaultListSortGrouped => '分組';

  @override
  String get vaultListSortAlphabetical => 'A → Z';

  @override
  String get vaultListSortRecentlyUsed => '最近';

  @override
  String get vaultListSortAddedTime => '最新';

  @override
  String get vaultListSortSheetTitle => '排序';

  @override
  String get vaultListSortLabelGrouped => '分組顯示';

  @override
  String get vaultListSortLabelAlphabetical => '依字母排序';

  @override
  String get vaultListSortLabelRecentlyUsed => '最近使用';

  @override
  String get vaultListSortLabelNewest => '最新加入';

  @override
  String get vaultListFilterAll => '全部';

  @override
  String get vaultListOverflowCategories => '分類';

  @override
  String get vaultListOverflowTrash => '垃圾桶';

  @override
  String get vaultListSearchHint => '搜尋標題、帳號、網址或備註…';

  @override
  String get vaultListSearchEmpty => '輸入文字開始搜尋';

  @override
  String get vaultListSearchNoResult => '找不到符合的項目';

  @override
  String vaultListSearchError(String error) {
    return '搜尋失敗：$error';
  }

  @override
  String get vaultListSectionFavorites => '最愛';

  @override
  String get vaultListSectionOther => '其他';

  @override
  String vaultListErrorLoading(String error) {
    return '錯誤：$error';
  }

  @override
  String get vaultListTrashDialogTitle => '移到垃圾桶';

  @override
  String vaultListTrashDialogContent(String title) {
    return '「$title」將移到垃圾桶。你可以在垃圾桶中復原或永久刪除它。';
  }

  @override
  String get vaultListTrashConfirm => '移到垃圾桶';

  @override
  String vaultListQuickCopyCopied(String label) {
    return '已拷貝$label（30 秒後自動清除）';
  }

  @override
  String vaultListQuickCopyLoadError(String error) {
    return '載入失敗：$error';
  }

  @override
  String get vaultListQuickCopyNoData => '無法載入資料';

  @override
  String get vaultListQuickCopyNoFields => '這種項目沒有可快速拷貝的欄位';

  @override
  String get vaultListQuickCopyCopyUsername => '拷貝使用者名稱';

  @override
  String get vaultListQuickCopyCopyPassword => '拷貝密碼';

  @override
  String get vaultListQuickCopyCopyTotpSecret => '拷貝 TOTP 金鑰';

  @override
  String get vaultListQuickCopyCopyCardNumber => '拷貝卡號';

  @override
  String get vaultListQuickCopyCopyCvv => '拷貝 CVV';

  @override
  String get vaultListQuickCopyLabelUsername => '使用者名稱';

  @override
  String get vaultListQuickCopyLabelPassword => '密碼';

  @override
  String get vaultListQuickCopyLabelTotpSecret => 'TOTP 金鑰';

  @override
  String get vaultListQuickCopyLabelCardNumber => '卡號';

  @override
  String get vaultListQuickCopyLabelCvv => 'CVV';

  @override
  String get vaultListEmptyTitle => '還沒有項目';

  @override
  String get vaultListEmptySubtitle => '點一下 + 新增第一個項目';

  @override
  String get vaultListDbIntegrityTitle => '資料庫完整性檢查失敗';

  @override
  String get vaultListDbIntegrityContent =>
      '資料庫可能已損毀。\n\n建議立即從備份回復，或聯絡開發者尋求協助。';

  @override
  String get vaultListDbIntegrityIgnore => '忽略';

  @override
  String get vaultListDbIntegrityRestore => '回復備份';

  @override
  String get vaultListIosBackupTitle => '設定自動備份';

  @override
  String get vaultListIosBackupContent =>
      '為了避免 App 當機或被刪除時資料遺失，強烈建議你現在就啟用自動備份：在「檔案」App 中選擇一個資料夾（建議選擇 iCloud 雲碟或第三方雲端服務中的資料夾），之後加密備份會自動寫入那裡。\n\n你之後可以在設定中更改。';

  @override
  String get vaultListIosBackupLater => '稍後';

  @override
  String get vaultListIosBackupIcloud => '開啟 iCloud';

  @override
  String get vaultListIosBackupChooseDir => '選擇資料夾';

  @override
  String get vaultListIosIcloudUnavailable => '這部裝置無法使用 iCloud，請改選外部資料夾。';

  @override
  String get vaultListIosIcloudSignIn =>
      'iCloud 無法使用。請確認已登入 iCloud 並開啟 iCloud 雲碟。如果仍然失敗，表示這個版本沒有 iCloud 存取權，請改選資料夾。';

  @override
  String get vaultListIosIcloudEnabled => '已開啟 iCloud 雲碟備份';

  @override
  String get vaultListIosNoDirSelected => '未選擇資料夾，下次啟動時會再提醒你。';

  @override
  String vaultListIosDirEnabled(String dir) {
    return '已啟用自動備份：$dir';
  }

  @override
  String get vaultEditNavCancel => '取消';

  @override
  String get vaultEditNavSave => '儲存';

  @override
  String get vaultEditNavTitleNew => '新增項目';

  @override
  String get vaultEditNavTitleEdit => '編輯';

  @override
  String get vaultEditDiscardTitle => '要放棄變更嗎？';

  @override
  String get vaultEditDiscardContent => '你有未儲存的變更。\n放棄後無法復原。';

  @override
  String get vaultEditDiscardKeepEditing => '繼續編輯';

  @override
  String get vaultEditDiscardConfirm => '放棄';

  @override
  String get vaultDraftLossTitle => '有未儲存的內容';

  @override
  String get vaultDraftLossContent =>
      '鎖定前你正在編輯一個項目，尚未儲存。\n解鎖後可以繼續編輯，現在結束就無法復原了。';

  @override
  String get vaultDraftLossStay => '先不結束';

  @override
  String get vaultDraftLossQuit => '仍要結束';

  @override
  String get vaultEditLeftoverTitle => '有內容不會儲存';

  @override
  String get vaultEditLeftoverBody => '更換類型後，這些內容沒有地方放，不會儲存：';

  @override
  String get vaultEditLeftoverSave => '仍要儲存';

  @override
  String vaultEditSaveFailed(String error) {
    return '儲存失敗：$error';
  }

  @override
  String get vaultEditFieldTitle => '標題';

  @override
  String get vaultEditFieldTitleHint => '例如 GitHub';

  @override
  String get vaultEditFieldTitleRequired => '請輸入標題';

  @override
  String get vaultEditTypeLogin => '登入資料';

  @override
  String get vaultEditTypeCard => '卡片';

  @override
  String get vaultEditTypeIdentity => '身分';

  @override
  String get vaultEditTypeNote => '備註';

  @override
  String get vaultEditSectionCredentials => '登入憑證';

  @override
  String get vaultEditSectionNotes => '備註';

  @override
  String get vaultEditSectionCard => '卡片';

  @override
  String get vaultEditSectionIdentity => '身分';

  @override
  String get vaultEditSectionAddress => '地址';

  @override
  String get vaultEditSectionNoteContent => '備註';

  @override
  String get vaultEditSectionOrganise => '整理';

  @override
  String get vaultEditFieldUsername => '使用者名稱';

  @override
  String get vaultEditFieldPassword => '密碼';

  @override
  String get vaultEditFieldTotp => 'TOTP';

  @override
  String get vaultEditFieldNote => '備註';

  @override
  String get vaultEditFieldCardholder => '持卡人';

  @override
  String get vaultEditFieldCardNumber => '卡號';

  @override
  String get vaultEditFieldCardBrand => '卡別';

  @override
  String get vaultEditFieldExpMonth => '到期月';

  @override
  String get vaultEditFieldExpYear => '到期年';

  @override
  String get vaultEditFieldCvv => 'CVV';

  @override
  String get vaultEditFieldFirstName => '名字';

  @override
  String get vaultEditFieldLastName => '姓氏';

  @override
  String get vaultEditFieldEmail => '電子郵件';

  @override
  String get vaultEditFieldPhone => '電話';

  @override
  String get vaultEditFieldAddress => '地址';

  @override
  String get vaultEditHintOptional => '選填';

  @override
  String get vaultEditHintCardholderName => '卡片上的姓名';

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
  String get vaultEditHintSecureNote => '在這裡輸入加密備註…';

  @override
  String get vaultEditNoteRequired => '請輸入內容';

  @override
  String get vaultEditPasswordHintAutoGenerate => '點一下按鈕產生';

  @override
  String get vaultEditTotpHint => '掃描 QR 碼或手動輸入';

  @override
  String get vaultEditNotesHint => '新增備註…';

  @override
  String get vaultEditAddUrl => '新增網址';

  @override
  String get vaultEditFieldCategory => '分類';

  @override
  String get vaultEditFieldFavorite => '最愛';

  @override
  String get vaultEditCategoryNone => '無';

  @override
  String get vaultEditCategoryPickerTitle => '選擇分類';

  @override
  String get vaultEditCategoryPickerNone => '無';

  @override
  String vaultDetailLoadError(String error) {
    return '載入失敗：$error';
  }

  @override
  String get vaultDetailNotFound => '找不到項目';

  @override
  String get vaultDetailSectionCustom => '自訂';

  @override
  String get vaultDetailSectionHistory => '記錄';

  @override
  String get vaultDetailFieldWebsite => '網站';

  @override
  String get vaultDetailFieldExpiry => '到期日';

  @override
  String get vaultDetailFieldName => '姓名';

  @override
  String get vaultDetailFieldContent => '內容';

  @override
  String get vaultDetailTotpInvalidKey => '金鑰無效';

  @override
  String vaultDetailCopiedAutoClear(String label) {
    return '已拷貝$label（30 秒後自動清除）';
  }

  @override
  String get vaultDetailHistoryLastUsed => '上次使用';

  @override
  String get vaultDetailHistoryModified => '修改時間';

  @override
  String get vaultDetailHistoryCreated => '建立時間';

  @override
  String get vaultDetailTimeJustNow => '剛剛';

  @override
  String get vaultDetailMoreTooltip => '更多';

  @override
  String get vaultTrashTitle => '垃圾桶';

  @override
  String get vaultTrashEmpty => '清空';

  @override
  String get vaultTrashBannerText => '項目會在 30 天後自動刪除。';

  @override
  String get vaultTrashEmptyTitle => '垃圾桶是空的';

  @override
  String vaultTrashDaysLeft(int days) {
    return '剩 $days 天';
  }

  @override
  String get vaultTrashMenuRestore => '復原';

  @override
  String get vaultTrashMenuDelete => '永久刪除';

  @override
  String get vaultTrashMenuTooltip => '動作';

  @override
  String get vaultTrashConfirmEmptyTitle => '清空垃圾桶';

  @override
  String get vaultTrashConfirmEmptyContent => '垃圾桶中的所有項目都會被永久刪除，且無法復原。';

  @override
  String get vaultTrashConfirmEmptyAction => '清空';

  @override
  String get vaultTrashConfirmDeleteTitle => '永久刪除';

  @override
  String vaultTrashConfirmDeleteContent(String title) {
    return '「$title」會被永久刪除，且無法復原。';
  }

  @override
  String vaultTrashRestoredSnack(String title) {
    return '已復原「$title」';
  }

  @override
  String vaultTrashDeletedSnack(String title) {
    return '已永久刪除「$title」';
  }

  @override
  String vaultTrashLoadError(String error) {
    return '載入失敗：$error';
  }

  @override
  String get vaultHealthTitle => '密碼健康';

  @override
  String vaultHealthScanError(String error) {
    return '掃描失敗：$error';
  }

  @override
  String get vaultHealthScanning => '正在掃描密碼庫…';

  @override
  String get vaultHealthHeadlineAllClear => '一切正常';

  @override
  String get vaultHealthHeadlineGood => '還不錯，但…';

  @override
  String get vaultHealthHeadlineNeedsAttention => '需要注意';

  @override
  String get vaultHealthScoreOf100 => '滿分 100';

  @override
  String vaultHealthIssuesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個項目',
    );
    return '$_temp0';
  }

  @override
  String vaultHealthNeedsAttentionDetail(int issues, int total) {
    return '$total 個項目中有 $issues 個需要注意。';
  }

  @override
  String get vaultHealthStatWeak => '弱';

  @override
  String get vaultHealthStatReused => '重複使用';

  @override
  String get vaultHealthKindWeak => '弱密碼';

  @override
  String get vaultHealthKindReused => '重複使用';

  @override
  String get vaultHealthKindUnreadable => '無法讀取';

  @override
  String get vaultHealthAllClearTitle => '一切正常';

  @override
  String get vaultHealthAllClearSubtitle => '沒有發現弱密碼或重複使用的密碼';

  @override
  String get vaultTotpNavCancel => '取消';

  @override
  String get vaultTotpTitle => '掃描 QR 碼';

  @override
  String get vaultTotpFrameHint => '將 QR 碼對準框內';

  @override
  String get vaultTotpEnterManually => '手動輸入金鑰';

  @override
  String get vaultIconTitle => '選擇圖示';

  @override
  String get vaultIconSearchHint => '搜尋';

  @override
  String get vaultIconTabBrands => '品牌';

  @override
  String get vaultIconTabUpload => '上傳';

  @override
  String get vaultIconCurrentLabel => '目前圖示';

  @override
  String get vaultIconPickFromGallery => '從照片圖庫選擇';

  @override
  String get vaultIconAutoCrop => '自動裁切成正方形';

  @override
  String get vaultIconSelectButton => '選擇照片';

  @override
  String vaultIconUploadError(String error) {
    return '圖片處理失敗：$error';
  }

  @override
  String get vaultIconResetToAuto => '改回自動';

  @override
  String get vaultIconNoMatch => '找不到符合的品牌';

  @override
  String get vaultIconCropTitle => '裁切圖示';

  @override
  String get catTitle => '分類';

  @override
  String catCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個分類',
      one: '1 個分類',
      zero: '0 個分類',
    );
    return '$_temp0';
  }

  @override
  String catItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個項目',
      one: '1 個項目',
      zero: '0 個項目',
    );
    return '$_temp0';
  }

  @override
  String get catEmptyTitle => '還沒有分類';

  @override
  String get catEmptyAddFirst => '新增第一個分類';

  @override
  String get catDialogTitleNew => '新增分類';

  @override
  String get catDialogTitleEdit => '編輯分類';

  @override
  String get catFieldNameLabel => '分類名稱';

  @override
  String get catFieldNameHint => '例如：工作';

  @override
  String get catSectionIcon => '圖示';

  @override
  String get catSectionColor => '顏色';

  @override
  String get catDeleteTitle => '刪除分類';

  @override
  String catDeleteContent(String name) {
    return '要刪除分類「$name」嗎？這個分類中的項目會變成未分類。';
  }

  @override
  String get genTitle => '產生器';

  @override
  String get genCopiedSnack => '已拷貝，30 秒後自動清除';

  @override
  String get genGeneratedLabel => '已產生';

  @override
  String genWordCount(int count) {
    return '$count 個單字';
  }

  @override
  String genEntropyHint(int chars, int bits) {
    return '$chars 個字元 · 熵 $bits 位元';
  }

  @override
  String get genStrengthLabel => '強度';

  @override
  String get genModeRandom => '隨機';

  @override
  String get genModePassphrase => '密碼短語';

  @override
  String get genModePassword => '密碼';

  @override
  String get genModePin => 'PIN';

  @override
  String get genLength => '長度';

  @override
  String get genWords => '單字數';

  @override
  String get genUppercase => '大寫字母';

  @override
  String get genLowercase => '小寫字母';

  @override
  String get genDigits => '數字';

  @override
  String get genSymbols => '符號';

  @override
  String get genSeparatorLabel => '分隔符號';

  @override
  String get genSepHyphen => '連字號';

  @override
  String get genSepUnderscore => '底線';

  @override
  String get genSepDot => '句點';

  @override
  String get genSepSpace => '空格';

  @override
  String genHistoryTitle(int count) {
    return '最近產生 · $count';
  }

  @override
  String get genClearHistory => '清除記錄';

  @override
  String get genUsePassword => '使用';

  @override
  String get genUseTooltip => '使用這組密碼';

  @override
  String get genSheetTitle => '產生密碼';

  @override
  String get settingsAutoLockPickerTitle => '自動鎖定';

  @override
  String get settingsTimeout30s => '30 秒';

  @override
  String get settingsTimeout1m => '1 分鐘';

  @override
  String get settingsTimeout5m => '5 分鐘';

  @override
  String get settingsTimeout15m => '15 分鐘';

  @override
  String get settingsTimeoutNever => '永不';

  @override
  String get settingsAutoLock => '自動鎖定';

  @override
  String get settingsHealthReport => '健康報告';

  @override
  String get settingsChangeMasterPassword => '更改主密碼';

  @override
  String get settingsRebindBiometrics => '重新綁定生物辨識';

  @override
  String get settingsChangePwdTitle => '更改主密碼';

  @override
  String get settingsChangePwdCurrentLabel => '目前密碼';

  @override
  String get settingsChangePwdCurrentRequired => '請輸入目前密碼';

  @override
  String get settingsChangePwdNewLabel => '新密碼';

  @override
  String get settingsChangePwdConfirmLabel => '確認新密碼';

  @override
  String get settingsChangePwdInputHint => '輸入密碼';

  @override
  String get settingsChangePwdSuccess => '主密碼已更新';

  @override
  String get settingsBackupFolder => '備份資料夾';

  @override
  String get settingsBackupNow => '立即備份';

  @override
  String get settingsResetToDefaultFolder => '改回預設資料夾';

  @override
  String get settingsCompleteIosSetup => '完成 iOS 自動備份設定';

  @override
  String get settingsBackupNowUnlockFirst => '請先解鎖密碼庫';

  @override
  String get settingsBackupSuccess => '備份完成';

  @override
  String get settingsBackupFailed => '備份失敗，請檢查資料夾權限或雲端連線';

  @override
  String get settingsAutoBackupDirSet => '已設定備份資料夾，iOS 自動備份已啟用';

  @override
  String get settingsAutoBackupDirSetGeneric => '已設定備份資料夾';

  @override
  String get settingsPickFolderDialogTitle => '選擇備份資料夾';

  @override
  String get settingsBackupDirCleared => '已停止備份到這個資料夾，自動備份要重新設定後才會繼續';

  @override
  String get settingsBackupDirClearedGeneric => '已改回預設備份資料夾';

  @override
  String get settingsSandboxWarningTitle => '警告：資料夾位於 App 沙箱內';

  @override
  String get settingsSandboxWarningContent =>
      '你選擇的資料夾位於目前 App 的沙箱內。解除安裝或重新安裝 App 時，所有備份檔案都會被永久刪除。\n\n請選擇 App 以外的資料夾，例如：\n• macOS：~/Documents、外接磁碟、iCloud 雲碟\n• Android：「下載」、Documents，或 SD 卡上的公用資料夾\n• iOS：使用「檔案」App 選擇 iCloud 雲碟中或 App 以外的資料夾\n\n仍要使用這個資料夾嗎？';

  @override
  String get settingsSandboxWarningUseAnyway => '仍要使用';

  @override
  String get settingsIosAutoBackupSetupTitle => '啟用 iOS 自動備份';

  @override
  String get settingsIosAutoBackupSetupContent =>
      '為了避免解除安裝或重新安裝 App 時，預設的 Documents 資料夾被系統清除，iOS 自動備份需要先完成一次設定。\n\n請選擇以下任一方式：\n1. 選擇 App 沙箱以外的資料夾（建議使用 iCloud 雲碟）\n2. 開啟 iCloud 雲碟雲端備份';

  @override
  String get settingsIosAutoBackupSetupEnableIcloud => '開啟 iCloud';

  @override
  String get settingsIosAutoBackupSetupChooseFolder => '選擇資料夾';

  @override
  String get iosBackupWirelessDataNote =>
      '選好資料夾後，iOS 可能會詢問是否允許使用無線資料。這是系統存取該資料夾時顯示的；備份只會寫入你選擇的資料夾，這個步驟不需要網路連線。';

  @override
  String get settingsBannerIosNotConfigured =>
      'iOS 自動備份尚未啟用。你必須先選擇 App 沙箱以外的資料夾，或開啟雲端備份。';

  @override
  String get settingsBannerAndroidDefault =>
      '未設定資料夾時，自動備份會寫入系統「下載」資料夾中的「PasswordVault Backups」，解除安裝 App 後仍會保留。但如果手機遺失或回復原廠設定，這份備份也會一起遺失，所以請定期把備份檔案拷貝到電腦或雲端硬碟。';

  @override
  String get settingsBannerIosCloudOnly =>
      '在 iOS 上，本機自動備份必須透過「檔案」App 選擇外部資料夾。目前只開啟了雲端備份；建議再選擇一個外部資料夾作為第二層保護。';

  @override
  String get settingsBannerDefault =>
      '未設定資料夾時，備份會寫入預設位置。建議同時開啟雲端備份，或選擇 App 以外的資料夾。';

  @override
  String get settingsBannerSandboxWarning =>
      '⚠ 目前的備份資料夾位於 App 沙箱內。解除安裝或重新安裝 App 會刪除所有備份。請改用沙箱以外的資料夾，或開啟雲端備份。';

  @override
  String get settingsBackupDirDetailNotConfigured => '未設定';

  @override
  String get settingsBackupDirDetailNoLocalFolder => '未選擇本機資料夾';

  @override
  String get settingsBackupDirDetailDefault => '預設';

  @override
  String get settingsBackupDirDetailLoading => '載入中…';

  @override
  String get settingsICloudUploaded => '最新備份已在 iCloud 中';

  @override
  String get settingsICloudUploading => '已儲存在這部裝置上，等待上傳';

  @override
  String get settingsICloudQuotaExceeded => 'iCloud 空間已滿，最新備份未上傳';

  @override
  String get settingsICloudUploadFailed => '最新備份無法上傳';

  @override
  String get settingsICloudBackupMissing => '找不到最新備份，請點「立即備份」';

  @override
  String get settingsICloudBackup => 'iCloud 雲碟備份';

  @override
  String get settingsICloudUnavailableHint =>
      '無法使用。請在 iOS「設定」中開啟 iCloud 雲碟，再回到這裡';

  @override
  String get settingsICloudUnavailable =>
      'iCloud 無法使用。請確認已登入 iCloud 並開啟 iCloud 雲碟。如果仍然失敗，表示這個版本沒有 iCloud 存取權，請改用備份資料夾。';

  @override
  String get settingsICloudEnabled => '已開啟 iCloud 雲碟備份';

  @override
  String get settingsICloudDisabledIosWarning => '已關閉 iCloud 雲碟備份，iOS 自動備份現已暫停';

  @override
  String get settingsICloudDisabled => '已關閉 iCloud 雲碟備份';

  @override
  String get settingsGDriveSignInCanceled => '未完成 Google 登入';

  @override
  String get settingsGDrivePermissionNeeded =>
      '未取得 Google Drive 存取權。請再試一次，並在 Google 的頁面上勾選 Google Drive 選項';

  @override
  String get settingsGDrivePermissionMissing => '沒有 Google Drive 存取權，點一下重新允許';

  @override
  String get settingsGDriveQuotaExceeded => 'Google Drive 空間已滿，最新備份未上傳';

  @override
  String get settingsGDriveOffline => '無法連線到 Google，請檢查網路';

  @override
  String get settingsGDriveUploadFailed => '上次的 Google Drive 要求失敗，請點「立即備份」重試';

  @override
  String get settingsGDriveDisabledIosWarning =>
      '已關閉 Google Drive 備份，iOS 自動備份現已暫停';

  @override
  String get settingsGDriveBackup => 'Google Drive 備份';

  @override
  String get settingsGDriveConnected => '已連線';

  @override
  String get settingsGDriveSignInRequired => '需要登入 Google';

  @override
  String get settingsGDriveSignInFailed => 'Google 登入失敗，請再試一次';

  @override
  String get settingsGDriveEnabled => '已開啟 Google Drive 備份';

  @override
  String get settingsGDriveDisabled => '已關閉 Google Drive 備份';

  @override
  String get settingsExportEncryptedBackup => '匯出加密備份';

  @override
  String get settingsImportBackup => '從 .pvbak 檔案匯入';

  @override
  String get settingsExportBackupHint => '以你目前的主密碼保護';

  @override
  String get settingsImportBackupHint => '請輸入建立備份時使用的主密碼';

  @override
  String get settingsImportBitwarden => '從 Bitwarden CSV 匯入';

  @override
  String get settingsExportCsv => '匯出為 CSV';

  @override
  String get settingsExportCsvTitle => '匯出明文 CSV';

  @override
  String get settingsExportCsvContent =>
      'CSV 檔案會包含所有明文密碼（包括使用者名稱、密碼和 TOTP 金鑰）。\n\n請只在安全的環境中操作。匯出後請盡快刪除檔案，也不要透過不安全的管道傳送。';

  @override
  String get settingsExportCsvConfirm => '匯出';

  @override
  String get settingsExportSubject => 'Keystow CSV 匯出';

  @override
  String get settingsExportJson => '匯出為 JSON';

  @override
  String get settingsExportJsonSubtitle => '包含卡片和身分，可再匯入';

  @override
  String get settingsExportJsonContent =>
      'JSON 檔案會以明文包含每一個項目：使用者名稱、密碼、TOTP 金鑰、卡號和安全碼、身分及備註。\n\n請只在安全的環境中操作。匯出後請盡快刪除檔案，也不要透過不安全的管道傳送。';

  @override
  String get settingsExportJsonNotIncluded =>
      '垃圾桶中的項目和自訂圖示不會包含在內。如果要把所有資料搬到新裝置，請使用加密備份。';

  @override
  String get settingsExportJsonSubject => 'Keystow JSON 匯出';

  @override
  String settingsExportFailed(String error) {
    return '匯出失敗：$error';
  }

  @override
  String get settingsImportModeTitle => '選擇匯入方式';

  @override
  String get settingsImportModeContent =>
      '覆蓋回復：備份中的項目會覆蓋現有資料；只存在於目前密碼庫中的項目會保留。\n\n附加合併：只匯入密碼庫中還沒有的項目；已存在的項目會略過。';

  @override
  String get settingsImportModeAppend => '附加合併';

  @override
  String get settingsImportModeOverwrite => '覆蓋回復';

  @override
  String get settingsImportPasswordTitle => '輸入備份的主密碼';

  @override
  String get settingsImportPasswordLabel => '主密碼';

  @override
  String get settingsImportOk => '好';

  @override
  String get settingsImportReadFileFailed => '無法讀取檔案';

  @override
  String get settingsImportUnlockFirst => '請先解鎖密碼庫';

  @override
  String get settingsImportProgress => '正在匯入…';

  @override
  String settingsImportProgressCount(int current, int total) {
    return '$current / $total 個項目';
  }

  @override
  String get settingsImportAnalyzing => '正在分析檔案…';

  @override
  String settingsImportBitwardenFailed(String error) {
    return '匯入失敗：$error';
  }

  @override
  String settingsImportSuccess(
      int added, String replaced, String skipped, String errors) {
    return '已回復備份：新增 $added 個$replaced$skipped$errors';
  }

  @override
  String settingsImportSuccessReplaced(int n) {
    return '，覆蓋 $n 個';
  }

  @override
  String settingsImportSuccessSkipped(int n) {
    return '，略過 $n 個';
  }

  @override
  String settingsImportSuccessErrors(int n) {
    return '，失敗 $n 個';
  }

  @override
  String settingsImportBitwardenSuccess(
      int imported, String skipped, String errors) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '已匯入 $imported 個項目$skipped$errors',
    );
    return '$_temp0';
  }

  @override
  String settingsImportLostPasskeys(int n) {
    return '有 $n 個項目的通行密鑰沒有匯入。請保留原本的密碼庫，否則可能無法登入這些帳號。';
  }

  @override
  String settingsImportLostAttachments(int n) {
    return '有 $n 個項目帶有附件，檔案沒有匯入。請保留原本的檔案。';
  }

  @override
  String get settingsVersionTitle => '版本';

  @override
  String vaultDetailTimeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分鐘前',
    );
    return '$_temp0';
  }

  @override
  String vaultDetailTimeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 小時前',
    );
    return '$_temp0';
  }

  @override
  String routerLoadFailed(String error) {
    return '載入失敗：$error';
  }

  @override
  String get routerItemNotFound => '項目不存在或已被刪除';

  @override
  String routerPageNotFound(String error) {
    return '找不到頁面：$error';
  }

  @override
  String get brandCatPopular => '熱門';

  @override
  String get brandCatCnSocial => '社群與通訊（中國）';

  @override
  String get brandCatCnShopping => '購物與生活（中國）';

  @override
  String get brandCatCnFinance => '金融（中國）';

  @override
  String get brandCatGlobalTech => '全球科技';

  @override
  String get brandCatGlobalSocial => '全球通訊';

  @override
  String get brandCatGlobalFinance => '全球金融';

  @override
  String get brandCatGlobalShopping => '全球購物';

  @override
  String get brandCatGlobalMedia => '影音與新聞';

  @override
  String get brandCatTravel => '旅遊';

  @override
  String get brandCatFood => '餐飲與外送';

  @override
  String get brandCatCloud => '雲端服務';

  @override
  String get brandCatEmail => '電子郵件';

  @override
  String get brandCatGaming => '遊戲';

  @override
  String get brandCatSecurity => '安全與工具';

  @override
  String get vaultErrorSetupFailed => '密碼庫初始化失敗，請再試一次';

  @override
  String get vaultErrorUnlockUnknown => '密碼庫發生錯誤，請稍後再試';

  @override
  String get vaultErrorBiometricFailed => '生物辨識解鎖失敗，請使用主密碼';

  @override
  String get vaultEditDraftRestored => '已復原密碼庫鎖定前尚未儲存的編輯內容';

  @override
  String get vaultErrorBiometricNeedsPassword =>
      '這次更新需要先用主密碼解鎖一次，之後生物辨識解鎖就能再次使用。';

  @override
  String get vaultErrorOldPasswordWrong => '目前密碼不正確';

  @override
  String get vaultErrorSaveNewMasterFailed => '無法儲存新的主密碼';

  @override
  String get vaultErrorChangeMasterRollbackFailed => '更改主密碼失敗，且資料還原未完成，請立即檢查資料';

  @override
  String get vaultErrorChangeMasterRolledBack => '更改主密碼失敗，資料已還原';

  @override
  String get vaultErrorBackupCorrupted => '備份檔案已損毀，或不是支援的備份';

  @override
  String get authLockBiometricReason => '驗證身分以解鎖密碼庫';

  @override
  String get settingsExportShareSubject => 'Keystow 備份';

  @override
  String get vaultDetailOpenUrlFailed => '無法開啟這個連結';

  @override
  String get vaultEditLabelUrl => '網址';

  @override
  String get vaultEditLabelTotp => 'TOTP';

  @override
  String get vaultEditLabelCvv => 'CVV';

  @override
  String get vaultTotpUnsupportedCode => '不支援這個 QR 碼。請掃描 TOTP 雙重驗證 QR 碼。';

  @override
  String get catNameRequired => '請輸入分類名稱';

  @override
  String get catNameDuplicate => '已有同名的分類';

  @override
  String catDeleteFailed(String error) {
    return '刪除失敗：$error';
  }

  @override
  String settingsBannerLastBackupFailed(String targets) {
    return '⚠ 上次備份失敗（$targets），最近的變更可能尚未備份。請檢查備份資料夾權限或雲端連線，再點「立即備份」重試。';
  }

  @override
  String get settingsExportCsvNotIncluded =>
      '卡片、身分和垃圾桶中的項目不會包含在內，因為 Bitwarden CSV 格式不支援它們。';

  @override
  String get settingsBackupDirInsideApp =>
      '不能使用 App 本身的資料夾：解除安裝 App 時，裡面的備份會被刪除。請選擇 iCloud 雲碟，或「我的 iPhone」中的其他資料夾。';

  @override
  String settingsImportInterrupted(int imported, int total) {
    return '匯入因自動鎖定而中斷：共 $total 列，已匯入 $imported 個。再次匯入同一個檔案即可完成；已匯入的項目會略過。';
  }

  @override
  String get settingsImportBackupInterrupted => '回復因自動鎖定而中斷，沒有完成。請重新匯入。';

  @override
  String get vaultEditAddCustomField => '新增自訂欄位';

  @override
  String get vaultEditCustomFieldNameHint => '欄位名稱';

  @override
  String get vaultEditCustomFieldValueHint => '內容';

  @override
  String get vaultEditCustomFieldHide => '在詳細資料頁隱藏';

  @override
  String get vaultEditExpMonthInvalid => '到期月份必須介於 1 到 12';

  @override
  String get vaultEditExpYearInvalid => '到期年份必須是 2 位或 4 位數字';

  @override
  String get vaultEditKeyboardNext => '下一項';

  @override
  String get vaultEditKeyboardDone => '完成';

  @override
  String get settingsRebindBiometricsDone => '已重新設定生物辨識解鎖';

  @override
  String get bioPromptTitle => '驗證身分';

  @override
  String get bioPromptHint => '驗證生物辨識資料';

  @override
  String get bioNotRecognized => '無法辨識，請再試一次。';

  @override
  String get bioSuccess => '驗證成功';

  @override
  String get bioRequiredTitle => '需要生物辨識';

  @override
  String get bioScreenLockRequiredTitle => '需要設定螢幕鎖定';

  @override
  String get bioScreenLockSetupDescription => '請先在系統設定中設定螢幕鎖定。';

  @override
  String get bioGoToSettings => '前往設定';

  @override
  String get bioGoToSettingsDescription => '這部裝置尚未登錄任何生物辨識資料，請在系統設定中新增。';

  @override
  String get bioLockedOut => '嘗試次數過多，生物辨識已被鎖定。請鎖定裝置後用螢幕鎖定密碼解鎖，即可再次使用。';

  @override
  String get commonErrorGeneric => '發生錯誤，請再試一次。';

  @override
  String get vaultErrorBackupWrongPassword => '備份密碼錯誤';

  @override
  String get vaultErrorBackupNewerVersion => '這份備份是由較新版本的 App 建立的，請先更新 App。';

  @override
  String get lockForgotPasswordLink => '忘記主密碼？';

  @override
  String get lockForgotTitle => '忘記主密碼';

  @override
  String get lockForgotNoRecoveryTitle => '主密碼無法找回';

  @override
  String get lockForgotNoRecoveryBody =>
      '只有你知道自己的主密碼。App 不會儲存或上傳它，開發者也無法查看或重設。沒有主密碼，就無法打開這部裝置上的密碼庫。';

  @override
  String lockForgotBiometricBody(String item) {
    return '如果現在還能用臉部或指紋解鎖，請先解鎖，再到設定中選擇「$item」，之後可以匯入新的密碼庫。不要使用加密備份，它同樣需要你忘記的主密碼。';
  }

  @override
  String get lockForgotRestoreTitle => '你可以清除資料，再從備份回復';

  @override
  String get lockForgotRestoreBody =>
      '如果你做過備份，可以先清除這部裝置上的資料（解除安裝後重新安裝 App；Android 也可以在系統設定中清除這個 App 的資料），建立新的密碼庫，再從備份回復。這部裝置上任何沒有備份過的內容都會遺失。';

  @override
  String get lockForgotRestoreIosBody =>
      '如果備份存放在「檔案」App 的 Keystow 檔案夾中，請先移到其他位置：解除安裝 App 會一併刪除這個檔案夾。';

  @override
  String get lockForgotDesktopTitle => '你可以重新建立密碼庫，再從備份回復';

  @override
  String get lockForgotDesktopBody =>
      '在這部電腦上，解除安裝 App 不會清除資料。如果你做過備份：先完全結束 Keystow，將下方的檔案夾改名並保留，不要刪除；再打開 Keystow，建立新的密碼庫，然後從備份回復。沒有備份過的內容仍在改名後的檔案夾中，日後想起主密碼時還用得上。';

  @override
  String get lockForgotDesktopFolder => '資料檔案夾';

  @override
  String get lockForgotBackupTitle => '回復備份需要建立備份時的主密碼';

  @override
  String get lockForgotBackupBody =>
      '備份會用建立當時使用中的主密碼加密，回復時需要那組密碼。如果備份是用你忘記的那組主密碼建立的，這份備份也同樣無法回復。';

  @override
  String get lockForgotBack => '返回解鎖';

  @override
  String get lockShowPassword => '顯示密碼';

  @override
  String get lockHidePassword => '隱藏密碼';

  @override
  String get setupNoRecoveryTitle => '請記住你的主密碼';

  @override
  String get setupNoRecoveryBody =>
      '主密碼無法找回，也無法重設。如果忘記主密碼，你的密碼庫和用它加密的備份都將無法打開。請把它寫下來，存放在安全的地方。';

  @override
  String get setupWeakTitle => '這組主密碼太弱';

  @override
  String get setupWeakBody =>
      '這組主密碼很容易被猜到：任何人只要取得你的裝置或備份檔案，就能離線無限次嘗試密碼。請使用 12 個以上的字元，混合大小寫字母、數字和符號，或使用幾個隨機單字。';

  @override
  String get setupWeakUseAnyway => '仍要使用';

  @override
  String get setupWeakChange => '換一組';

  @override
  String get setupHaveBackup => '有備份嗎？從備份回復';

  @override
  String get appErrorTitle => '這裡發生了問題';

  @override
  String get appErrorBody => '這部分畫面無法顯示。請返回再試一次；如果問題持續發生，請重新啟動 App。';

  @override
  String get settingsLastBackupLocal => '上次本機備份';

  @override
  String get settingsLastBackupICloud => '上次 iCloud 備份';

  @override
  String get settingsLastBackupGDrive => '上次 Google Drive 備份';

  @override
  String get settingsLastBackupNever => '從未';

  @override
  String get settingsBackupLocalFailed => '本機備份失敗，請檢查備份資料夾的權限。';

  @override
  String get settingsBackupICloudFailed => 'iCloud 備份失敗，請檢查 iCloud 登入狀態和儲存空間。';

  @override
  String get settingsBackupGDriveFailed =>
      'Google Drive 備份失敗，原因請見設定中的 Google Drive 一列。';

  @override
  String get settingsBackupTargetLocal => '本機';

  @override
  String get settingsBackupTargetSeparator => '、';

  @override
  String get settingsBackupUpToDate => '上次備份後沒有任何變更，備份已是最新。';

  @override
  String get settingsBackupInProgress => '正在備份…';

  @override
  String get settingsGDriveSessionExpired => '已登出，點一下重新登入';

  @override
  String get settingsGDriveChecking => '正在檢查…';

  @override
  String settingsBackupAfterSetup(String setting, String result) {
    return '$setting。$result';
  }

  @override
  String restoreBackupInfo(String time, int count) {
    return '備份時間：$time\n共 $count 個項目';
  }

  @override
  String restoreBackupInfoTrash(int n) {
    return '（垃圾桶中 $n 個）';
  }

  @override
  String get restoreBackupTimeUnknown => '時間不明';

  @override
  String get restoreWrongPasswordRetry => '密碼錯誤。請輸入建立這份備份時使用的主密碼。';

  @override
  String restoreFailedTitlesTitle(int n) {
    return '$n 個項目無法回復';
  }

  @override
  String restoreFailedTitlesMore(int n) {
    return '…還有另外 $n 個';
  }

  @override
  String get restoreTitle => '從備份回復';

  @override
  String get restoreIntro => '選擇要回復的備份。你需要輸入建立該備份時使用的主密碼。';

  @override
  String get restoreNoVaultTitle => '請先建立密碼庫';

  @override
  String get restoreNoVaultAction => '設定主密碼';

  @override
  String get restoreSectionLocal => '備份資料夾';

  @override
  String get restoreSectionICloud => 'iCloud 雲碟';

  @override
  String get restoreEmpty => '找不到備份';

  @override
  String get restoreEmptyReinstallHint =>
      '如果你重新安裝過 App，先前的備份仍在這支手機上，只是 Android 不允許 App 直接列出它們。請點下方的「選擇其他備份檔案…」，然後在「下載 › PasswordVault Backups」中選擇最新的檔案。';

  @override
  String get restoreLoadFailed => '無法載入備份';

  @override
  String get restoreSignInRequired => '請重新登入 Google Drive 以查看備份';

  @override
  String get restoreGoogleSignIn => '登入 Google 以查看 Google Drive 中的備份';

  @override
  String get restoreTapToSignIn => '點一下以登入';

  @override
  String get restoreTapToRetry => '點一下重試';

  @override
  String get restoreICloudEmptyHint =>
      '在新手機或重置過的手機上，iCloud 可能需要一段時間才會顯示備份。點一下重新檢查';

  @override
  String get restoreICloudSignIn => '請先登入 iCloud';

  @override
  String get restoreICloudSignInHint =>
      '請在 iOS「設定」中登入 iCloud 並開啟 iCloud 雲碟，再回到這裡';

  @override
  String get restoreSwitchAccountTitle => '以後也備份到這個帳號嗎？';

  @override
  String restoreSwitchAccountContent(String email) {
    return '$email 不是自動備份使用的帳號。如果選擇「只用來回復」，離開此頁時就會登出它；自動備份仍屬於原本的帳號，要在設定中重新登入後才會繼續。';
  }

  @override
  String get restoreSwitchAccountKeep => '只用來回復';

  @override
  String get restoreSwitchAccountUse => '備份到這個帳號';

  @override
  String get restoreThisVault => '這個密碼庫';

  @override
  String get restoreOtherVault => '其他密碼庫';

  @override
  String get restorePickFile => '選擇其他備份檔案…';

  @override
  String get restoreReadFailed => '無法讀取這份備份';

  @override
  String get settingsRestoreFromBackup => '從備份回復';

  @override
  String get settingsTimeoutImmediate => '立即';

  @override
  String get settingsBiometricUnlock => '生物辨識解鎖';

  @override
  String get settingsBiometricEnabled => '已開啟生物辨識解鎖';

  @override
  String get settingsBiometricDisabled => '已關閉生物辨識解鎖';

  @override
  String get settingsBiometricWeakFace =>
      '這部手機的臉部辨識安全等級較低，無法用於解鎖和自動填入。請在系統設定中新增指紋。';

  @override
  String get settingsAllowScreenshots => '允許截圖';

  @override
  String get settingsAllowScreenshotsDetail => '關閉時，App 畫面無法被截圖或螢幕錄影';

  @override
  String get settingsAutofill => '自動填寫';

  @override
  String get settingsAutofillOn => '開啟';

  @override
  String get settingsAutofillOff => '關閉';

  @override
  String get settingsAutofillCopyCode => '拷貝驗證碼';

  @override
  String get settingsAutofillCopyCodeDetail => '自動填寫密碼時，同時拷貝該登入資料目前的驗證碼';

  @override
  String get settingsAutofillDialogTitle => '自動填寫密碼';

  @override
  String get settingsAutofillStatusOn => '這個 App 是你的自動填寫服務。';

  @override
  String get settingsAutofillStatusOff => '這個 App 還不是你的自動填寫服務。請在系統設定中選擇它。';

  @override
  String get settingsAutofillRequirements =>
      '使用前請確認：\n1. 在這裡的設定中開啟生物辨識解鎖，填寫前都要先用它確認。\n2. 如果是 App（不是網站），請以 androidapp://套件名稱 的格式把它的位址加入項目，例如 androidapp://com.example.app。\n3. 在 Chrome 中開啟「設定 › 自動填入服務」，然後選擇「使用其他服務自動填入」。\n\n當網頁標示了驗證碼欄位時，Keystow 也能填入驗證碼。';

  @override
  String get settingsAutofillStatusOnIos => 'Keystow 已在「自動填寫與密碼」中開啟。';

  @override
  String get settingsAutofillStatusOffIos =>
      '尚未開啟。請前往「設定 › 一般 › 自動填寫與密碼」，然後開啟 Keystow。';

  @override
  String get settingsAutofillRequirementsIos =>
      '使用方式：在 Safari 或其他 App 的登入表單中，點一下鍵盤上方的建議，或點一下「密碼」並選擇 Keystow，然後使用 Face ID 或主密碼解鎖。\n在登入資料中加入網站網址，它就會顯示為該網站的建議。\n在 iOS 18 或以上版本，Keystow 也能為有驗證碼的登入資料填入驗證碼。';

  @override
  String get settingsAutofillOpenSettings => '開啟系統設定';

  @override
  String get settingsExportBackupNote =>
      '這份備份以你目前的主密碼保護。回復時需要這組密碼——即使你之後更改了主密碼也一樣。';

  @override
  String get settingsExportBackupContinue => '匯出';

  @override
  String get settingsBackupInAppFolderTitle => '備份存放在 Keystow 檔案夾中';

  @override
  String get settingsBackupInAppFolderContent =>
      '解除安裝 App 時，這個檔案夾會一併刪除。請在「檔案」App 中將備份移到其他位置。';

  @override
  String get settingsBackupInAppFolderOk => '知道了';

  @override
  String get settingsChangePwdSuccessOldBackups =>
      '主密碼已更新。在此之前建立的備份，回復時仍需要舊密碼。';

  @override
  String get settingsImportCsv => '從其他密碼管理器匯入';

  @override
  String get settingsImportCsvSources =>
      '支援 Bitwarden、1Password、KeePass、LastPass、Enpass、Chrome、Safari 等匯出的檔案';

  @override
  String get settingsImportCsvUnrecognized =>
      '無法辨識這個檔案。支援：Bitwarden（CSV 或 JSON，包括受密碼保護的 JSON）；1Password（.1pux 或 CSV）；KeePass / KeePassXC（.kdbx、XML 或 CSV）；Enpass（JSON）；Dashlane（匯出的 zip 檔或其中的 CSV 檔案）；以及 LastPass、Proton Pass、NordPass、RoboForm、Chrome、Edge、Firefox 和 Safari 匯出的 CSV。';

  @override
  String get settingsImportEncryptedFile =>
      '這份 Bitwarden 匯出檔是用你的帳號金鑰加密的，只有該 Bitwarden 帳號才能打開。請從 Bitwarden 重新匯出為 .json，或設定檔案密碼後匯出為加密的 .json。';

  @override
  String get settingsImportFilePasswordBitwarden => '輸入匯出檔案的密碼';

  @override
  String get settingsImportFilePasswordKeePass => '輸入 KeePass 主密碼';

  @override
  String get settingsImportFilePasswordLabel => '檔案密碼';

  @override
  String get settingsImportFileWrongPassword => '密碼錯誤，請再試一次。';

  @override
  String get settingsImportKeePassWrongPassword => '主密碼或金鑰檔案錯誤，請再試一次。';

  @override
  String get settingsImportKeyFile => '金鑰檔案';

  @override
  String get settingsImportKeyFileNone => '無（選填）';

  @override
  String get settingsImportKeyFileChoose => '選擇';

  @override
  String get settingsImportKeyFileRemove => '不使用金鑰檔案';

  @override
  String settingsImportUnsupportedFile(String detail) {
    return '這個檔案使用了尚未支援的版本或加密方式（$detail）。請從原本的 App 匯出為 XML 或 CSV，再匯入該檔案。';
  }

  @override
  String get settingsBackupDirNotWritable => '無法寫入這個資料夾，請選擇其他資料夾。';

  @override
  String get settingsIosStopLocalBackup => '停止備份到這個資料夾';

  @override
  String get settingsIosStopLocalBackupTitle => '要停止本機備份嗎？';

  @override
  String get settingsIosStopLocalBackupContent =>
      '自動備份將不再寫入這個資料夾。資料夾中現有的備份檔案會保留。';

  @override
  String get settingsIosStopLocalBackupNoCloud => '雲端備份已關閉，因此在你重新設定之前，自動備份會停止。';

  @override
  String get settingsIosStopLocalBackupConfirm => '停止';

  @override
  String get settingsIosLocalBackupStopped => '已停止備份到這個資料夾，雲端備份照常進行';

  @override
  String get settingsLicenses => '開放原始碼授權';

  @override
  String get settingsFeedback => '意見回饋';

  @override
  String get settingsPrivacyPolicy => '隱私權政策';

  @override
  String get settingsComingSoon => '即將推出';

  @override
  String get settingsOpenLinkFailed => '無法開啟連結';

  @override
  String get vaultDetailSectionPasswordHistory => '密碼記錄';

  @override
  String vaultDetailPasswordHistoryShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '顯示 $count 個舊密碼',
    );
    return '$_temp0';
  }

  @override
  String get vaultDetailPasswordHistoryHide => '隱藏舊密碼';

  @override
  String vaultDetailPasswordHistoryEntry(String date) {
    return '已於 $date 更換';
  }

  @override
  String get vaultListQuickCopyCopyTotpCode => '拷貝驗證碼';

  @override
  String get vaultListQuickCopyLabelTotpCode => '驗證碼';

  @override
  String get vaultListEmptyRestoreHint => '有備份嗎？從備份回復';

  @override
  String vaultHealthReusedGroup(int count) {
    return '$count 個項目使用相同的密碼';
  }

  @override
  String get vaultTotpPermissionDeniedTitle => '相機存取權已關閉';

  @override
  String get vaultTotpPermissionDeniedBody =>
      '掃描需要使用相機。請在系統設定中允許這個 App 存取相機，或手動輸入金鑰。';

  @override
  String get vaultTotpCameraErrorTitle => '無法使用相機';

  @override
  String get vaultTotpCameraErrorBody => '相機無法啟動。你可以手動輸入金鑰。';

  @override
  String get vaultTotpOpenSettings => '開啟設定';

  @override
  String get vaultTotpOpenSettingsFailed => '無法開啟系統設定。請在系統設定中為這個 App 開啟相機存取權。';

  @override
  String get vaultA11yShow => '顯示';

  @override
  String get vaultA11yHide => '隱藏';

  @override
  String get vaultA11yOpenUrl => '開啟網站';

  @override
  String get vaultA11yFavorite => '加入最愛';

  @override
  String get vaultA11yUnfavorite => '從最愛移除';

  @override
  String get vaultA11ySearch => '搜尋';

  @override
  String get vaultA11yLock => '鎖定密碼庫';

  @override
  String get vaultA11yBack => '返回';

  @override
  String get vaultA11yGeneratePassword => '產生密碼';

  @override
  String get vaultA11yNewItem => '新增項目';

  @override
  String get vaultA11yScanQr => '掃描 QR 碼';

  @override
  String get vaultA11yRemove => '移除';

  @override
  String get catA11yReorder => '拖移以重新排序';

  @override
  String vaultListBackupFailingBanner(int count) {
    return '備份已連續失敗 $count 次，點一下查看。';
  }

  @override
  String vaultListSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '搜尋 $count 個項目',
      zero: '搜尋',
    );
    return '$_temp0';
  }

  @override
  String get vaultListFilterFavorites => '最愛';

  @override
  String vaultListHealthWeak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個弱密碼',
    );
    return '$_temp0';
  }

  @override
  String vaultListHealthReused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 組重複使用的密碼',
    );
    return '$_temp0';
  }

  @override
  String get vaultListRecentlyUsed => '最近使用';

  @override
  String vaultA11yCopyPasswordOf(String title) {
    return '拷貝「$title」的密碼';
  }

  @override
  String get vaultA11ySort => '排序';

  @override
  String get vaultA11yRefresh => '重新整理';

  @override
  String get vaultDetailTotpCode => '驗證碼';

  @override
  String get settingsSectionVault => '密碼庫';

  @override
  String get settingsSectionBackupSync => '備份與同步';

  @override
  String get settingsBackupLocalGroup => '這部裝置';

  @override
  String get settingsBackupCloudGroup => '雲端';

  @override
  String get settingsDataTransfer => '匯入與匯出';

  @override
  String get genA11yHistory => '產生記錄';

  @override
  String get settingsAppearance => '外觀';

  @override
  String get appearanceTitle => '外觀';

  @override
  String get themeModeSystem => '跟隨系統';

  @override
  String get themeModeLight => '淺色';

  @override
  String get themeModeDark => '深色';

  @override
  String syncJoin(String a, String b) {
    return '$a，$b';
  }

  @override
  String get syncNameSeparator => '、';

  @override
  String syncTimeToday(String time) {
    return '今天 $time';
  }

  @override
  String syncTimeYesterday(String time) {
    return '昨天 $time';
  }

  @override
  String get syncedJustNow => '剛剛同步';

  @override
  String get syncLinkOffline => '不在這個網路上';

  @override
  String get syncLinkConnecting => '正在連線';

  @override
  String get syncLinkConnected => '已連線';

  @override
  String get syncLinkPeerLocked => '對方已鎖定';

  @override
  String get syncLinkPeerTooOld => '對方需要更新 Keystow';

  @override
  String get syncLinkSelfTooOld => '需要更新這部裝置上的 Keystow';

  @override
  String get syncLinkSyncing => '正在同步';

  @override
  String syncHintPeerLocked(String name) {
    return '$name 已鎖定，解鎖後會繼續同步。';
  }

  @override
  String syncHintPeerTooOld(String name) {
    return '請將 $name 上的 Keystow 更新到最新版本。';
  }

  @override
  String get syncHintSelfTooOld => '請將這部裝置上的 Keystow 更新到最新版本。';

  @override
  String syncHintOffline(String name) {
    return '找不到 $name。兩部裝置必須連接同一個 Wi-Fi。';
  }

  @override
  String get syncUnnamedDevice => '另一部裝置';

  @override
  String get syncErrBadCodeTitle => '這不是配對 QR 碼';

  @override
  String get syncErrBadCodeBody => '請掃描另一部裝置上 Keystow 顯示的 QR 碼。';

  @override
  String get syncErrExpiredTitle => 'QR 碼已過期';

  @override
  String get syncErrExpiredBody =>
      'QR 碼的有效時間為 2 分鐘，只能使用一次。請在另一部裝置上更換 QR 碼，再重新掃描。';

  @override
  String syncErrUnreachableTitle(String name) {
    return '無法連線到 $name';
  }

  @override
  String get syncErrUnreachableBody =>
      '兩部裝置必須連接同一個 Wi-Fi。訪客網路通常會隔離裝置，請換一個網路再試。';

  @override
  String get syncErrRejectedTitle => '配對已取消';

  @override
  String syncErrRejectedBody(String name) {
    return '$name 沒有確認，或身分驗證未通過。沒有傳送任何資料。';
  }

  @override
  String get syncErrNotMergedTitle => '沒有合併';

  @override
  String syncErrNotMergedBody(String name) {
    return '$name 已取消，或連線中斷了。合併前傳送的資料沒有儲存，兩邊的密碼庫都沒有更動。';
  }

  @override
  String get syncErrPeerTooOldTitle => '對方裝置的版本過舊';

  @override
  String get syncErrSelfTooOldTitle => '這部裝置的版本過舊';

  @override
  String get syncErrNoPermissionTitle => '沒有「區域網路」權限';

  @override
  String get syncErrNoPermissionBody =>
      'Keystow 需要這項權限，才能在同一個 Wi-Fi 中找到你的其他裝置。請在系統設定中開啟。';

  @override
  String get syncErrFailedTitle => '配對未完成';

  @override
  String get syncErrFailedBody => '發生錯誤，你的密碼庫沒有更動。請再試一次。';

  @override
  String get syncSendTooLong => '文字太長，上限為 100 KB';

  @override
  String get syncSendEmpty => '剪貼板上沒有文字';

  @override
  String get syncSendOffline => '未送出，對方裝置離線';

  @override
  String get syncTitle => '裝置與同步';

  @override
  String get syncNow => '立即同步';

  @override
  String get syncNowFailed => '同步未完成，請再試一次';

  @override
  String get syncNowDone => '同步完成';

  @override
  String get syncOtherDevices => '其他裝置';

  @override
  String get syncPairedDevices => '已配對的裝置';

  @override
  String get syncClipboard => '剪貼板';

  @override
  String syncClipboardOnWith(String names) {
    return '已開啟，與 $names';
  }

  @override
  String get syncClipboardOnNone => '已開啟，尚未選擇裝置';

  @override
  String get syncClipboardOff => '未開啟';

  @override
  String get syncHowTitle => '如何同步';

  @override
  String get syncHowBody =>
      '讓兩部裝置連接同一個 Wi-Fi，並在兩邊都開啟並解鎖 Keystow，就會自動同步。資料加密後直接傳輸，不經過伺服器。';

  @override
  String get syncScanToPair => '掃描以配對新裝置';

  @override
  String get syncShowMyCode => '顯示這部手機的 QR 碼';

  @override
  String syncConflictsBanner(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 個項目在兩邊都更改過',
    );
    return '$_temp0';
  }

  @override
  String get syncEmptyTitle => '與電腦同步';

  @override
  String get syncEmptyBody => '密碼庫和剪貼板透過同一個 Wi-Fi 直接同步。資料加密後直接傳輸，不經過伺服器。';

  @override
  String get syncEmptyStep1 => '在電腦上安裝 Keystow';

  @override
  String get syncEmptyStep1Body => '電腦和手機要連接同一個 Wi-Fi';

  @override
  String get syncEmptyStep2Body => '電腦上會顯示 QR 碼';

  @override
  String get syncEmptyStep3 => '用這部手機掃描';

  @override
  String get syncEmptyStep3Body => '也可以用同樣的方式與另一部手機配對';

  @override
  String get syncUndoTitle => '還原第一次合併';

  @override
  String get syncUndoConfirm => '還原合併';

  @override
  String get syncUndoDone => '已還原，密碼庫回到合併前的狀態';

  @override
  String get syncPausedTitle => '同步已暫停';

  @override
  String get syncPausedBody => '你剛剛從備份回復了密碼庫。請選擇其他裝置是否要跟著更改。';

  @override
  String get syncPausedPush => '用回復的內容更新其他裝置';

  @override
  String get syncPausedPushConfirm => '更新';

  @override
  String get syncPausedOnlyHere => '只回復這部裝置';

  @override
  String get syncPausedOnlyHereBody => '將取消所有裝置的配對，其他裝置維持原樣。之後如果要同步，需要重新配對。';

  @override
  String get syncPausedOnlyHereConfirm => '取消配對';

  @override
  String get syncProblemUnavailable =>
      '目前無法同步。請結束 Keystow 再重新開啟；如果還是不行，請重新啟動裝置。';

  @override
  String get syncOpenSettings => '開啟設定';

  @override
  String get syncOpenSettingsFailed => '無法開啟系統設定，請自行前往系統設定並找到 Keystow';

  @override
  String get syncDeviceTitle => '裝置';

  @override
  String get syncConnect => '連線';

  @override
  String get syncRename => '名稱';

  @override
  String get syncRenameTitle => '重新命名';

  @override
  String get syncRenameNote => '只會更改你在這部裝置上看到的名稱。';

  @override
  String get syncVaultSwitch => '同步密碼庫';

  @override
  String get syncVaultSwitchBody => '項目、分類、圖示和垃圾桶';

  @override
  String get syncClipboardSwitch => '同步剪貼板';

  @override
  String get syncClipboardSwitchBody => 'Keystow 開啟時互相收發文字';

  @override
  String get syncLastSync => '上次同步';

  @override
  String get syncLastSyncNever => '尚未同步過';

  @override
  String syncLastSyncCounts(int received, int sent) {
    return '收到 $received 筆更改，送出 $sent 筆更改';
  }

  @override
  String get syncPairedAt => '配對時間';

  @override
  String syncPairedOn(String date) {
    return '$date配對';
  }

  @override
  String syncNamePaired(String name, String date) {
    return '$name（$date配對）';
  }

  @override
  String get syncPairedAtBody => '連線已加密，每次都會核對裝置身分';

  @override
  String get syncRemoveNote => '移除後就不再同步。已同步到那部裝置的資料不會被刪除。';

  @override
  String get syncRemove => '移除裝置';

  @override
  String syncRemoveTitle(String name) {
    return '要移除 $name 嗎？';
  }

  @override
  String get syncRemoveConfirm => '移除';

  @override
  String get syncTroubleLink => '無法連線怎麼辦';

  @override
  String syncedAt(String time) {
    return '$time 同步過';
  }

  @override
  String syncedAgo(String time) {
    return '$time同步過';
  }

  @override
  String get syncScanTitle => '掃描配對';

  @override
  String get syncScanHint => '對準另一部裝置上 Keystow 顯示的 QR 碼';

  @override
  String get syncScanCameraDenied => '掃描需要使用相機。請在系統設定中允許 Keystow 使用相機。';

  @override
  String get syncScanCameraError => '相機無法啟動。你可以改在這部手機上顯示 QR 碼，再用另一部手機掃描。';

  @override
  String get syncTorch => '手電筒';

  @override
  String get syncPairTitle => '配對';

  @override
  String get syncPairConnecting => '正在連線';

  @override
  String syncPairConnectingTo(String name) {
    return '正在連線到 $name';
  }

  @override
  String get syncPairKeepOpen => '請讓兩部裝置上的 Keystow 都保持開啟。';

  @override
  String get syncPairTargetComputer => '要配對的電腦';

  @override
  String get syncPairTargetPhone => '要配對的手機';

  @override
  String get syncPairAfter => '配對後';

  @override
  String get syncPairMergeTitle => '兩部裝置的密碼庫會合併';

  @override
  String get syncPairMergeBody => '之後的更改會同步到所有已配對的裝置';

  @override
  String get syncPairMasterTitle => '兩部裝置各用各的主密碼';

  @override
  String get syncPairMasterBody => '在一部裝置上更改主密碼，不會影響另一部';

  @override
  String get syncPairSecureTitle => '全程加密傳輸';

  @override
  String get syncPairSecureBody => '同一個 Wi-Fi 上的其他人看不到任何內容';

  @override
  String get syncPairSameCode => '另一部裝置上的數字要一樣';

  @override
  String get syncPairConfirmFace => '使用 Face ID 確認配對';

  @override
  String get syncPairConfirmTouch => '使用 Touch ID 確認配對';

  @override
  String get syncPairConfirmBiometric => '驗證身分並確認配對';

  @override
  String get syncPairConfirmPassword => '輸入主密碼確認配對';

  @override
  String syncPairReason(String name) {
    return '驗證身分，以便與 $name 同步密碼庫';
  }

  @override
  String get syncPairNotVerified => '身分驗證未通過，尚未配對';

  @override
  String get syncPairCodeTitle => '兩邊的數字相同嗎？';

  @override
  String syncPairCodeBody(String name) {
    return '$name 上也會顯示 6 位數字。數字相同才能繼續。';
  }

  @override
  String get syncPairCodeSame => '數字相同，確認配對';

  @override
  String get syncPairCodeDifferent => '數字不同';

  @override
  String syncPairWaiting(String name) {
    return '正在等待 $name 確認';
  }

  @override
  String get syncPairWaitingBody => '請在那部裝置上確認。';

  @override
  String get syncMerging => '正在合併';

  @override
  String syncMergingBody(String name) {
    return '正在與 $name 合併密碼庫，很快就會完成。請不要關閉 Keystow。';
  }

  @override
  String syncDoneTitle(String name) {
    return '已與 $name 配對';
  }

  @override
  String get syncDoneBody =>
      '之後只要連接同一個 Wi-Fi，且兩部裝置都開啟 Keystow，就會自動同步。7 天內可以在「裝置與同步」中還原這次合併。';

  @override
  String get syncPairRescan => '重新掃描';

  @override
  String get syncPairNewCode => '更換 QR 碼';

  @override
  String get syncShowCodeTitle => '用另一部手機掃描';

  @override
  String get syncShowCodeBody => '在另一部手機上開啟 Keystow，前往「裝置與同步」，點「掃描以配對新裝置」。';

  @override
  String syncShowCodeLeft(String time) {
    return '$time 後失效，只能使用一次';
  }

  @override
  String get syncShowCodeA11y => '配對 QR 碼';

  @override
  String get syncMergeTitle => '合併密碼庫';

  @override
  String syncMergeSummary(int local, String name, int remote, int total) {
    return '這部手機有 $local 個項目，$name 有 $remote 個。合併後兩邊都是 $total 個。';
  }

  @override
  String get syncMergeGainPhone => '手機新增';

  @override
  String get syncMergeGainComputer => '電腦新增';

  @override
  String get syncMergeGainPeer => '對方新增';

  @override
  String get syncMergeSame => '相同，合併';

  @override
  String get syncMergeSimilar => '可能重複';

  @override
  String syncMergeSimilarCount(int n) {
    return '$n 個，全部保留';
  }

  @override
  String get syncMergeRemoved => '一邊刪過的';

  @override
  String get syncMergeRemovedBody => '刪除的項目會放進兩邊的垃圾桶，30 天內可以復原。';

  @override
  String get syncMergeRemovedPhone => '在這部手機上刪過';

  @override
  String get syncMergeRemovedComputer => '在這台電腦上刪過';

  @override
  String syncMergeRemovedPeer(String name) {
    return '在 $name 上刪過';
  }

  @override
  String get syncMergeKeep => '保留';

  @override
  String get syncMergeDiffPassword => '密碼不同';

  @override
  String get syncMergeDiffWebsite => '網址不同';

  @override
  String get syncMergeDiffUsername => '使用者名稱不同';

  @override
  String get syncMergeSnapshot => '合併前，兩部裝置會各自儲存一份快照。7 天內可以還原。';

  @override
  String get syncMergeStart => '開始合併';

  @override
  String get syncMergeLater => '先不合併';

  @override
  String get syncClipToComputer => '傳送到電腦';

  @override
  String get syncClipToPhone => '傳送到手機';

  @override
  String get syncClipToDevices => '傳送到其他裝置';

  @override
  String get syncClipToHint => '傳送後，在對方裝置上直接貼上，30 秒後清除';

  @override
  String get syncClipToComputerHint => '傳送後，在電腦上直接貼上，30 秒後清除';

  @override
  String get syncClipAllDevices => '所有連線中的裝置';

  @override
  String get syncClipPick => '傳送到';

  @override
  String get syncClipPasteSend => '貼上並傳送';

  @override
  String get syncClipRecent => '最近';

  @override
  String get syncClipRecentNote => '鎖定後清除';

  @override
  String get syncClipRecentEmpty => '這裡還沒有記錄';

  @override
  String get syncClipClear => '清除記錄';

  @override
  String get syncClipThisPhone => '這部手機';

  @override
  String get syncClipCopied => '已拷貝';

  @override
  String get syncClipLimit => '只有在 Keystow 開啟時才能收發，這是手機系統的限制。';

  @override
  String get syncClipSwitch => '剪貼板同步';

  @override
  String get syncClipOffTitle => '在電腦和手機之間傳送文字';

  @override
  String get syncClipOffBody =>
      '在電腦上拷貝的文字，手機開啟 Keystow 時就會收到，點一下即可拷貝。在手機上點「貼上並傳送」，就能在電腦上直接貼上。';

  @override
  String get syncClipOffPrivacy =>
      '只在已配對的裝置之間加密傳輸，不經過伺服器。其他密碼管理器標記為隱藏的內容不會自動傳送。';

  @override
  String get syncClipChoose => '要與哪些裝置同步';

  @override
  String get syncClipNoPeer => '請先配對一部裝置，才能收發文字。';

  @override
  String get syncSendTitle => '傳送到其他裝置';

  @override
  String get syncSendBody => '對方可以直接貼上，30 秒後自動清除。';

  @override
  String get syncSendPassword => '密碼';

  @override
  String get syncSendCode => '驗證碼';

  @override
  String get syncSendUsername => '使用者名稱';

  @override
  String get syncSend => '傳送';

  @override
  String syncSendTo(String name) {
    return '傳送到 $name';
  }

  @override
  String syncSendDone(String name) {
    return '已傳送到 $name，30 秒後清除';
  }

  @override
  String get syncSendNothing => '這個項目沒有可以傳送的密碼、驗證碼或使用者名稱。';

  @override
  String get syncSendNoPeer => '還沒有已配對的裝置。';

  @override
  String get syncClose => '關閉';

  @override
  String get syncTroubleComputer => '無法連線到電腦';

  @override
  String get syncTroublePhone => '無法連線到手機';

  @override
  String syncTroubleNotFound(String name) {
    return '找不到 $name';
  }

  @override
  String get syncTroubleSteps => '請依序檢查：';

  @override
  String get syncTroubleWifi => '連接同一個 Wi-Fi';

  @override
  String get syncTroubleWifiBody => '訪客網路通常會隔離裝置';

  @override
  String get syncTroubleOpenComputer => '在電腦上開啟並解鎖 Keystow';

  @override
  String get syncTroubleOpenComputerBody => '電腦睡眠時無法連線';

  @override
  String get syncTroubleOpenPhone => '在另一部手機上開啟並解鎖 Keystow';

  @override
  String get syncTroubleOpenPhoneBody => '切換到其他 App 就會中斷連線';

  @override
  String get syncTroublePermission => '允許使用區域網路';

  @override
  String get syncTroublePermissionBody => '在系統設定中找到 Keystow 並開啟';

  @override
  String get syncTroubleRetry => '重新尋找';

  @override
  String get syncTroubleManualComputer => '手動輸入電腦的位址';

  @override
  String get syncTroubleManualPhone => '手動輸入手機的位址';

  @override
  String syncTroubleStillNot(String name) {
    return '還是找不到 $name';
  }

  @override
  String syncTroubleFound(String name) {
    return '已連線到 $name';
  }

  @override
  String get syncAddressLabel => '位址';

  @override
  String get syncAddressHint => '例如 192.168.1.8';

  @override
  String get syncAddressBody => '請在那部裝置的網路設定中查看位址。';

  @override
  String get syncAddressInvalid =>
      '位址格式不正確，請使用 192.168.1.8 或 192.168.1.8:51234';

  @override
  String get syncAddressFailed => '無法連線到這個位址，請確認後再試一次';

  @override
  String get syncDesktopAdd => '加入';

  @override
  String get syncDesktopIntro => '透過區域網路直接同步，不經過伺服器。';

  @override
  String get syncDesktopThisComputer => '這台電腦';

  @override
  String get syncDesktopPaired => '已配對';

  @override
  String get syncDesktopNearby => '附近的電腦';

  @override
  String get syncDesktopNotPaired => '尚未配對';

  @override
  String syncDesktopItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 個項目',
    );
    return '$_temp0';
  }

  @override
  String syncDesktopClipOn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '已開啟，與 $n 部裝置',
    );
    return '$_temp0';
  }

  @override
  String get syncDesktopClipHintPhone => '在這台電腦上拷貝的文字，手機開啟 Keystow 時就會收到';

  @override
  String get syncDesktopClipHintComputer => '在一台電腦上拷貝，在另一台上直接貼上';

  @override
  String get syncDesktopClipNeedsMain => '要先在左側開啟「剪貼板同步」才會生效';

  @override
  String get syncDesktopSelfNameNote => '這是你的其他裝置上看到的名稱。';

  @override
  String get syncDesktopTroubleComputer => '在另一台電腦上開啟並解鎖 Keystow';

  @override
  String get syncDesktopTroublePhone => '在手機上開啟並解鎖 Keystow';

  @override
  String get syncDesktopAddPhone => '加入手機';

  @override
  String get syncDesktopAddPhoneSub => '用手機上的 Keystow 掃描';

  @override
  String get syncDesktopStep1 => '在手機上開啟 Keystow';

  @override
  String get syncDesktopStep2 => '前往「設定」，選擇「裝置與同步」';

  @override
  String get syncDesktopStep3 => '點「掃描以配對新裝置」，對準 QR 碼';

  @override
  String syncDesktopCodeLeft(String time) {
    return 'QR 碼將在 $time 後失效，只能使用一次。';
  }

  @override
  String get syncDesktopCodeExpired => 'QR 碼已失效';

  @override
  String get syncDesktopNewCode => '更換 QR 碼';

  @override
  String syncDesktopPairWith(String name) {
    return '與 $name 配對';
  }

  @override
  String get syncDesktopPairWithSub => '兩台電腦上的數字相同，才能繼續';

  @override
  String syncDesktopPairCheck(String name, String different) {
    return '請查看 $name 的螢幕。如果數字不同，表示有其他裝置在冒充它，請按一下「$different」。';
  }

  @override
  String get syncDesktopSameTouch => '數字相同，使用 Touch ID 確認';

  @override
  String get syncDesktopSamePassword => '數字相同，輸入主密碼確認';

  @override
  String syncDesktopMergeSummary(
      int local, String name, int remote, int total) {
    return '這台電腦有 $local 個項目，$name 有 $remote 個。合併後兩邊都是 $total 個。';
  }

  @override
  String get syncDesktopMergeGainSelf => '這台電腦新增';

  @override
  String get syncDesktopDoneBody =>
      '之後只要連接同一個 Wi-Fi，且兩部裝置都已開啟並解鎖 Keystow，就會自動同步。7 天內可以在「裝置」中還原這次合併。';

  @override
  String get syncDesktopRetry => '再試一次';

  @override
  String get syncDesktopClipSub => '在一部裝置上拷貝，在另一部上貼上';

  @override
  String get syncDesktopClipMainHint => '電腦之間自動同步；手機在 Keystow 開啟時收發';

  @override
  String get syncDesktopClipSkip => '略過隱藏內容';

  @override
  String get syncDesktopClipSkipHint =>
      '只能略過標記為隱藏的內容。有些密碼管理器不做標記，從那裡拷貝的密碼仍會傳送出去。';

  @override
  String get syncDesktopClipFooter => '只同步文字。記錄只存在記憶體中，最多 20 筆。';

  @override
  String get syncDesktopClipBlocked => '系統不允許 Keystow 讀取剪貼板';

  @override
  String get syncDesktopClipBlockedBody =>
      '請在「系統設定 › 隱私權與安全性 › 從其他 App 貼上」中，將 Keystow 設為「允許」。';

  @override
  String syncDesktopClipNoDevice(String toggle) {
    return '還沒有裝置在使用。請選擇一部已配對的裝置，然後開啟「$toggle」。';
  }

  @override
  String get syncDesktopOpenSettings => '開啟系統設定';

  @override
  String get syncDesktopConflictTitle => '兩邊都更改過';

  @override
  String get syncDesktopConflictSub => '兩部裝置都更改過';

  @override
  String get syncDesktopConflictSubLong => '中斷連線期間，兩部裝置都更改過這個項目';

  @override
  String get syncDesktopConflictIntro => '目前先使用時間較晚的一份。只列出不同的地方：';

  @override
  String syncDesktopConflictCurrent(String time) {
    return '$time，目前使用';
  }

  @override
  String get syncDesktopConflictKeep => '繼續使用這份';

  @override
  String get syncDesktopConflictUse => '改用這份';

  @override
  String get syncDesktopConflictBoth => '兩者皆保留';

  @override
  String get syncDesktopConflictNotePassword => '沒有選擇的密碼會保留在密碼記錄中，不會遺失。';

  @override
  String syncDesktopConflictNoteOther(String both) {
    return '沒有選擇的那份不會保留。如果兩份都要，請選擇「$both」。';
  }

  @override
  String get syncDesktopConflictEmpty => '未填寫';

  @override
  String get syncDesktopConflictDone => '全部處理完成';

  @override
  String get syncDesktopConflictDoneBody => '沒有兩邊都更改過的項目。';

  @override
  String get syncDesktopConflictOtherField => '其他內容';

  @override
  String get shellMenuAbout => '關於 Keystow';

  @override
  String get shellMenuSettings => '設定…';

  @override
  String get shellMenuServices => '服務';

  @override
  String get shellMenuHide => '隱藏 Keystow';

  @override
  String get shellMenuHideOthers => '隱藏其他';

  @override
  String get shellMenuShowAll => '顯示全部';

  @override
  String get shellMenuQuit => '結束 Keystow';

  @override
  String get shellMenuFile => '檔案';

  @override
  String get shellMenuLock => '鎖定密碼庫';

  @override
  String get shellMenuCloseWindow => '關閉視窗';

  @override
  String get shellMenuEdit => '編輯';

  @override
  String get shellMenuUndo => '還原';

  @override
  String get shellMenuRedo => '重做';

  @override
  String get shellMenuCut => '剪下';

  @override
  String get shellMenuCopy => '拷貝';

  @override
  String get shellMenuPaste => '貼上';

  @override
  String get shellMenuSelectAll => '全選';

  @override
  String get shellMenuFind => '尋找';

  @override
  String get shellMenuView => '顯示方式';

  @override
  String get shellMenuFullScreen => '進入或離開全螢幕';

  @override
  String get shellMenuWindow => '視窗';

  @override
  String get shellMenuMinimize => '縮到最小';

  @override
  String get shellMenuZoom => '縮放';

  @override
  String get shellMenuBringAllToFront => '將此程式所有視窗移至最前';

  @override
  String get shellOpenMain => '開啟主視窗';

  @override
  String shellHotkeyHint(String keys) {
    return '$keys 開啟';
  }

  @override
  String get shellOpenItem => '開啟';

  @override
  String get shellLocked => '密碼庫已鎖定';

  @override
  String get shellUnlockTouchId => '使用 Touch ID 解鎖';

  @override
  String get shellPasswordOr => '或輸入主密碼';

  @override
  String get shellSetup => '還沒有密碼庫，請在主視窗中建立。';

  @override
  String get shellEmpty => '還沒有項目';

  @override
  String shellCopied(String label) {
    return '已拷貝$label，30 秒後清除。';
  }

  @override
  String shellMissing(String label) {
    return '這個項目沒有$label';
  }

  @override
  String shellSynced(String name) {
    return '$name 已同步';
  }

  @override
  String get desktopSyncOk => '已同步';

  @override
  String get desktopSyncBusy => '同步中';

  @override
  String get desktopSyncAttention => '待處理';

  @override
  String get desktopSyncOffline => '未連線';

  @override
  String get desktopSendButton => '傳送到裝置';

  @override
  String get desktopTotpFromImage => '從圖片讀取';

  @override
  String get desktopTotpNoCode => '在這張圖片中找不到驗證碼 QR 碼';

  @override
  String get desktopClipboardA11y => '剪貼板';

  @override
  String desktopClipboardOnlineA11y(String name) {
    return '剪貼板，已連線到 $name';
  }

  @override
  String get syncDesktopConflictKeepShort => '繼續使用';

  @override
  String get syncDesktopConflictIconDiff => '與另一份不同';

  @override
  String syncUndoUntil(String date) {
    return '$date前可以還原';
  }

  @override
  String get desktopEntryHint => '手機上已經在使用了嗎？直接從手機同步過來。';

  @override
  String get desktopEntryFromDevice => '從其他裝置同步';

  @override
  String get desktopEntryNew => '建立新的密碼庫';

  @override
  String get desktopSetupForSync => '請先為這台電腦設定主密碼，可以和手機上的不同。';

  @override
  String get desktopUnlockTouchId => '使用 Touch ID 解鎖';

  @override
  String get desktopOrMasterPassword => '或輸入主密碼';

  @override
  String get desktopLockSyncNote => '鎖定時密碼庫會暫停同步，解鎖後自動補上。';

  @override
  String get desktopGenNewItem => '用它新增項目';

  @override
  String desktopGenAnother(String key) {
    return '重新產生（$key）';
  }

  @override
  String get desktopSectionBackup => '備份';

  @override
  String get desktopOnlyHere => '只影響這台電腦，不會同步。';

  @override
  String get desktopWindow => '視窗';

  @override
  String get desktopOpenAtLogin => '登入時開啟';

  @override
  String get desktopOpenAtLoginDetail => '只在選單列執行，不開啟視窗';

  @override
  String get desktopMenuBar => '顯示在選單列';

  @override
  String get desktopMenuBarDetail => '關閉時，關閉視窗就會結束 App，剪貼板和密碼庫也會停止同步';

  @override
  String get desktopHotkey => '小視窗快速鍵';

  @override
  String get desktopHotkeyDetail => '在任何 App 中都能使用';

  @override
  String get desktopHotkeyTaken => '其他 App 正在使用這個快速鍵，請換一個。';

  @override
  String get desktopHotkeyNone => '未設定';

  @override
  String get desktopHotkeyPress => '請直接按下新的快速鍵，需包含 ⌘、⌥ 或 ⌃。';

  @override
  String get desktopHotkeyClear => '不使用快速鍵';

  @override
  String get desktopCloseAfterCopy => '拷貝後關閉小視窗';

  @override
  String get desktopAutoLockDetail => '閒置這段時間後鎖定';

  @override
  String get desktopSleepLock => '電腦睡眠或鎖定時鎖定';

  @override
  String get desktopSleepLockDetail => '永遠開啟，無法關閉';

  @override
  String get desktopTouchIdUnlock => 'Touch ID 解鎖';

  @override
  String get desktopChangePwdDetail => '不影響其他裝置的主密碼';

  @override
  String get desktopScreenCaptureDetail => '關閉時，截圖和螢幕錄影中不會出現 Keystow 的視窗';

  @override
  String get desktopClipClear => '自動清除剪貼板';

  @override
  String get desktopClipClearDetail => '拷貝密碼或驗證碼後';

  @override
  String get desktopBackupNote => '同步不能取代備份。刪除的項目也會從其他裝置上消失，備份可以把它們找回來。';

  @override
  String get desktopBackupChange => '更換';

  @override
  String desktopBackedUpAt(String time) {
    return '$time 備份過';
  }

  @override
  String get desktopCropHint => '拖移來調整位置，捲動或用兩指開合來縮放。';

  @override
  String desktopBackedUpAgo(String time) {
    return '$time備份過';
  }

  @override
  String get syncDesktopScannedSub => '剛剛掃描了 QR 碼';

  @override
  String syncDesktopScannedBody(String name) {
    return '請先確認「$name」是你的裝置，再繼續。如果不是你掃描的，請按一下「取消」。';
  }

  @override
  String get syncDesktopPairAfter => '確認後，兩部裝置的密碼庫會合併。各自的主密碼維持不變。';

  @override
  String get syncEmptyStep2 => '開啟「裝置」，按一下「加入」';

  @override
  String get syncUndoConfirmBody =>
      '這部裝置的密碼庫會回到合併前的狀態，來自對方裝置的項目會被移除。合併之後你在這裡新增或更改過的項目會保留。\n\n還原後，這部裝置會取消所有配對。另一部裝置不受影響，需要在那部裝置上另外還原。';

  @override
  String get syncPausedPushBody => '其他裝置會換成這次回復的內容。如果那邊有尚未同步的更改，兩份都會保留，讓你選擇。';

  @override
  String get navDevices => '裝置';

  @override
  String get shellTotpFromClipboard => '從剪貼板讀取圖片';

  @override
  String get shellClipboardNoImage => '剪貼板上沒有圖片';

  @override
  String get desktopTotpHint => '掃描或輸入金鑰';

  @override
  String get restoreNoVaultBody =>
      '回復備份需要先有一個密碼庫。請先設定主密碼，接著選擇你的備份。\n\n回復時，你需要輸入建立該備份時使用的主密碼。新的密碼庫可以使用相同的主密碼，也可以使用新的主密碼。';

  @override
  String settingsImportSuccessInTrash(int n) {
    return '（其中 $n 個在垃圾桶）';
  }

  @override
  String get syncErrKeyringTitle => '無法使用系統金鑰環';

  @override
  String get syncErrKeyringBody =>
      '配對用的金鑰儲存在系統金鑰環中（GNOME 金鑰環或 KWallet）。請解鎖金鑰環後再試；如果系統沒有金鑰環，請先安裝。你的密碼庫沒有更動。';

  @override
  String get syncTroubleFirewall => '允許 Keystow 連接網路';

  @override
  String get syncTroubleFirewallBody => '這台電腦的網路安全設定可能不讓 Keystow 連接';

  @override
  String get vaultErrorAlreadyExists => '這部裝置上已經有密碼庫了，請輸入它的主密碼';

  @override
  String get vaultErrorBiometricsChanged =>
      '這部裝置登錄的生物辨識有變動，生物辨識解鎖已關閉。請用主密碼解鎖，再到設定裡重新開啟';

  @override
  String get syncDesktopClipWaylandHint =>
      '在這台電腦上拷貝後，切回 Keystow 才會傳送；收到的文字會自動寫入剪貼板';

  @override
  String get settingsImportUntitled => '無標題';

  @override
  String get settingsBannerBackupDirLost =>
      '⚠ 無法開啟備份資料夾，最近的變更沒有備份。如果它在外接硬碟上，請先接上硬碟；如果不是，請重新選擇備份資料夾。';

  @override
  String syncSendOffHere(String name, String toggle) {
    return '未送出。請先在這部裝置上選擇 $name，開啟「$toggle」，對方也要開啟。';
  }

  @override
  String syncSendOffThere(String name, String toggle) {
    return '未送出，$name 沒有開啟「$toggle」，或螢幕已鎖定。請在 $name 上的 Keystow 裡選擇這部裝置，開啟「$toggle」。';
  }

  @override
  String syncSendPeerLocked(String name) {
    return '未送出，$name 已鎖定。請解鎖後再傳送一次。';
  }

  @override
  String syncSendPartly(String names, String toggle) {
    return '未傳送到 $names。請確認是否在線上，以及有沒有開啟「$toggle」。';
  }

  @override
  String get syncMergeDiffOther => '其他內容不同';

  @override
  String get syncConflictChanged => '這個項目剛才有新的修改，請看過新內容再選擇。';
}
