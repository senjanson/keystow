import 'dart:async';
import 'dart:io';
import 'dart:typed_data' show BytesBuilder;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/googleapis_auth.dart'
    show AccessDeniedException, AuthClient;
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:icloud_storage/icloud_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backup_rotation.dart';
import '../../../core/security/auto_lock_hold.dart';
import 'backup_status.dart';

const _iCloudEnabledKey = 'cloud_icloud_enabled';
const _gDriveEnabledKey = 'cloud_gdrive_enabled';
const _gDriveFolderIdKey = 'cloud_gdrive_folder_id';

/// 上次传到 Google Drive 的备份的文件 id，用来查它还在不在。
const _gDriveLastFileIdKey = 'cloud_gdrive_last_file_id';

/// 用户同意用来备份的 Google 账号的 id。原生侧现在登录的可能是别的账号（在恢复页换着
/// 看备份），对不上就不能上传。空字符串表示不知道是哪个，要重新登录。
const _gDriveAccountKey = 'cloud_gdrive_account';

/// 上次用 Google Drive 失败的原因（[GDriveIssue] 的名字），成功后清掉。
const _gDriveIssueKey = 'cloud_gdrive_issue';
const _iCloudContainerId = 'iCloud.com.asen.password';

/// 上次写进 iCloud 的备份文件名，用来查它有没有传到云端。
const _iCloudLastFileKey = 'cloud_icloud_last_file';

/// 容器里放备份的目录。只有 `Documents/` 下的内容会出现在“文件”App 里。
/// 要和 ios/Runner/ICloudBackup.swift 一致。
const _iCloudBackupDir = 'Documents/backups/';
const _gDriveFolderName = 'PasswordVault';
// 创建文件夹时打的私有标记，便于识别"我们自己创建的文件夹"，
// 避免与用户云盘里已有的同名目录混淆
const _gDriveAppMarker = 'com.sen.passwordVault';

/// 云端的一个备份文件（恢复页列表用）。
class CloudBackupFile {
  /// iCloud 是 backups/ 下的文件名，Google Drive 是文件 id。
  final String id;
  final String name;
  final int? size;
  final DateTime? modified;

  const CloudBackupFile({
    required this.id,
    required this.name,
    this.size,
    this.modified,
  });
}

/// 上次写进 iCloud 的备份现在的状态。写进 iCloud 只代表存到了本机，上传由系统安排。
/// 名字和 ICloudBackup.swift 的 `UploadState` 一一对应。
enum ICloudUploadState {
  uploaded,

  /// 排队中、正在传，或没网在等。
  uploading,

  /// iCloud 空间不足。
  quotaExceeded,
  failed,

  /// 文件不在了，例如用户在“文件”App 里删掉了。
  missing,
}

/// Google Drive 用不了的原因。
enum GDriveIssue {
  /// 没登录、登录过期，或用户在 Google 账号页面撤销了授权。
  signInRequired,

  /// 登录了，但授权页上没有勾选云盘权限。
  permissionMissing,
  quotaExceeded,

  /// 没网，或连不上 Google。
  offline,
  other;

  /// 要用户重新登录或授权才能好，等下次备份也没用。
  bool get needsSignIn => this == signInRequired || this == permissionMissing;
}

/// 登录 Google 的结果。
enum GoogleSignInOutcome {
  success,

  /// 用户关掉了登录页。
  canceled,

  /// 登录了，但没有勾选云盘权限。
  permissionDenied,
  offline,
  failed,
}

/// 用 Google Drive 列出、下载或上传备份失败。
class GDriveException implements Exception {
  const GDriveException(this.issue);

  final GDriveIssue issue;

  @override
  String toString() => 'GDriveException(${issue.name})';
}

/// 一个云端的上传占用，同一时间只跑一批。两个云端各有一个，Google 卡住时不影响
/// iCloud。
class _UploadLane {
  int generation = 0;
  bool running = false;
  DateTime? startedAt;
  bool timedOut = false;

  /// 关掉正在用的 Drive client，超时后不再发新请求。
  void Function()? close;

  /// [generation] 那一批已超时或已被放弃，不该再发请求。
  bool isStale(int generation) => generation != this.generation || timedOut;
}

/// 云备份服务（iCloud Drive + Google Drive）
///
/// 默认关闭，用户在设置中手动开启。
/// 开启后，每次自动备份完成时同步上传加密 .pvbak 到云端。
/// 备份文件本身已用 AES-256-GCM 加密，上传到云端也是安全的。
class CloudBackupService {
  /// 网络卡住时不能永远占着“备份在途”，否则后续备份全部排队，改主密码也会一直等
  @visibleForTesting
  static Duration uploadTimeout = const Duration(minutes: 2);

  /// 下载、核对时这么久没有新数据就算断网
  @visibleForTesting
  static Duration stallTimeout = const Duration(seconds: 30);

  // 超时只是调用方不再等，底层上传还在跑，这期间临时文件不能删，也不能再发一批。
  // 但 Google 的 client 关不掉底层请求，它可能永远不结束，所以占用超过
  // [_abandonAfterTimeouts] 个超时就放弃那一批，否则重启前所有云上传都会被拒。
  static const _abandonAfterTimeouts = 5;
  static final _lanes = {
    BackupTarget.iCloud: _UploadLane(),
    BackupTarget.googleDrive: _UploadLane(),
  };

  // ── 平台检测 ────────────────────────────────────────────────────────

  /// iCloud 仅在 iOS / macOS 上可用
  static bool get isICloudAvailable =>
      debugICloudAvailableOverride ?? (Platform.isIOS || Platform.isMacOS);

  /// 测试用：覆盖 [isICloudAvailable] 的平台判断。测试也会在 Linux 上跑。
  @visibleForTesting
  static bool? debugICloudAvailableOverride;

  /// 只有 iOS 和 Android 在 Google Cloud 后台登记了 OAuth 客户端。
  ///
  /// iOS 的客户端 ID 在 Info.plist 的 `GIDClientID`，还要有对应的反向 URL scheme，
  /// 缺了任何一个，发起登录时原生 SDK 抛 NSException，App 直接闪退。Android 按包名
  /// 和签名的 SHA-1 匹配，换签名要去后台补登记。其他平台没登记，不能放开。
  static bool get isGDriveAvailable =>
      debugGDriveAvailableOverride ?? (Platform.isIOS || Platform.isAndroid);

  /// 测试用：覆盖 [isGDriveAvailable] 的平台判断。测试在 macOS 上跑时
  /// Google Drive 那一行不显示，相关的用例要靠它打开。
  @visibleForTesting
  static bool? debugGDriveAvailableOverride;

  // ── 配置读写 ────────────────────────────────────────────────────────

  static Future<bool> isICloudEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_iCloudEnabledKey) ?? false;
  }

  static Future<void> setICloudEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_iCloudEnabledKey, enabled);
    if (!enabled) await prefs.remove(_iCloudLastFileKey);
    await _enabledChanged(BackupTarget.iCloud, enabled);
  }

  static Future<bool> isGDriveEnabled() async {
    if (!isGDriveAvailable) return false;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_gDriveEnabledKey) ?? false;
  }

  static Future<void> setGDriveEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_gDriveEnabledKey, enabled);
    await _enabledChanged(BackupTarget.googleDrive, enabled);
  }

  /// 开了备份的云端。
  static Future<Set<BackupTarget>> enabledTargets() async => {
        if (isICloudAvailable && await isICloudEnabled()) BackupTarget.iCloud,
        if (await isGDriveEnabled()) BackupTarget.googleDrive,
      };

  /// 新开的云端还没有当前内容的备份，不能因为内容没变就跳过；关掉的，之前的失败
  /// 次数不该继续提示。
  static Future<void> _enabledChanged(BackupTarget target, bool enabled) =>
      enabled
          ? BackupStatusStore.invalidate(target)
          : BackupStatusStore.clear(target);

  // ── 统一上传入口 ────────────────────────────────────────────────────

  /// 将备份内容上传到 [targets]，返回成功的那些。
  ///
  /// [zipBytes]  加密备份 zip 字节
  /// [fileName]  备份文件名（见 autoBackupFileName）
  /// [vaultId]   写入这份备份的库，轮转只删这个库的文件
  ///
  /// 某个云端超过 [uploadTimeout] 或上一批还没结束时算失败，不会一直挂起。
  static Future<Set<BackupTarget>> upload(
    Uint8List zipBytes,
    String fileName, {
    required String vaultId,
    required Set<BackupTarget> targets,
  }) async {
    final succeeded = <BackupTarget>{};
    await Future.wait([
      for (final MapEntry(key: target, value: lane) in _lanes.entries)
        if (targets.contains(target))
          _uploadTo(target, lane, zipBytes, fileName, vaultId).then((ok) {
            if (ok) succeeded.add(target);
          }),
    ]);
    return succeeded;
  }

  static Future<bool> _uploadTo(
    BackupTarget target,
    _UploadLane lane,
    Uint8List zipBytes,
    String fileName,
    String vaultId,
  ) {
    final startedAt = lane.startedAt;
    if (lane.running && startedAt != null) {
      if (DateTime.now().difference(startedAt) <
          uploadTimeout * _abandonAfterTimeouts) {
        debugPrint('Upload to ${target.name} skipped: still running');
        return Future.value(false);
      }
      debugPrint('Upload to ${target.name}: giving up on a stalled upload');
    }
    final generation = ++lane.generation;
    lane
      ..running = true
      ..startedAt = DateTime.now()
      ..timedOut = false;
    return _runUpload(target, lane, zipBytes, fileName, vaultId, generation)
        .timeout(
      uploadTimeout,
      onTimeout: () {
        if (generation == lane.generation) {
          lane.timedOut = true;
          if (lane.close != null) {
            unawaited(_setGDriveIssue(GDriveIssue.offline));
          }
          lane.close?.call();
        }
        return false;
      },
    );
  }

  /// 一批上传的完整过程。超时后还会继续跑到底，由这里负责删临时文件和解除占用。
  static Future<bool> _runUpload(
    BackupTarget target,
    _UploadLane lane,
    Uint8List zipBytes,
    String fileName,
    String vaultId,
    int generation,
  ) async {
    File? tmpFile;
    try {
      // 写入临时文件供上传使用。前缀带目标和 microseconds，防止并发的上传互相覆盖
      final tmpDir = await getTemporaryDirectory();
      final file = File(
        '${tmpDir.path}/cloud_${target.name}_'
        '${DateTime.now().microsecondsSinceEpoch}_$fileName',
      );
      tmpFile = file;
      await file.writeAsBytes(zipBytes);

      return target == BackupTarget.iCloud
          ? await _uploadToICloud(file.path, fileName, vaultId)
          : await _uploadToGDrive(file, fileName, vaultId, lane, generation);
    } catch (e, st) {
      debugPrint('Upload to ${target.name} failed: $e\n$st');
      return false;
    } finally {
      try {
        if (tmpFile != null && await tmpFile.exists()) await tmpFile.delete();
      } catch (e, st) {
        debugPrint('Deleting cloud temp file failed: $e\n$st');
      }
      // 被放弃的那一批不能解除新一批的占用
      if (generation == lane.generation) lane.running = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // iCloud Drive
  // ═══════════════════════════════════════════════════════════════════
  //
  // iOS 的 Runner target 已开通容器 iCloud.com.asen.password；macOS 还没有。

  static Future<bool> _uploadToICloud(
    String localFilePath,
    String fileName,
    String vaultId,
  ) async {
    try {
      if (_useNativeICloud) {
        final ok = await _backupChannel.invokeMethod<bool>(
          'iosICloudWriteBackup',
          {
            'containerId': _iCloudContainerId,
            'fileName': fileName,
            'sourcePath': localFilePath,
          },
        );
        if (ok != true) return false;
      } else {
        await ICloudStorage.upload(
          filePath: localFilePath,
          destinationRelativePath: '$_iCloudBackupDir$fileName',
          containerId: _iCloudContainerId,
        );
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_iCloudLastFileKey, fileName);
      await _rotateICloudBackups(vaultId, fileName);
      return true;
    } catch (e, st) {
      debugPrint('iCloud upload failed: $e\n$st');
      return false;
    }
  }

  static const MethodChannel _backupChannel = MethodChannel(
    'com.sen.password_vault/backup_storage',
  );

  static bool get _useNativeICloud =>
      debugNativeICloudOverride ?? Platform.isIOS;

  /// 测试里在非 iOS 上走 iOS 的原生通道。
  @visibleForTesting
  static bool? debugNativeICloudOverride;

  /// 上次写进 iCloud 的备份有没有传到云端。没开启、还没写过或查不到时返回 null。
  /// 顺便记下空间不足从什么时候开始，首页据此提醒。
  static Future<ICloudUploadState?> iCloudUploadState() async {
    if (!_useNativeICloud || !await isICloudEnabled()) return null;
    final prefs = await SharedPreferences.getInstance();
    final fileName = prefs.getString(_iCloudLastFileKey);
    if (fileName == null) return null;
    try {
      final name = await _backupChannel.invokeMethod<String>(
        'iosICloudUploadState',
        {'containerId': _iCloudContainerId, 'fileName': fileName},
      );
      final state = ICloudUploadState.values.asNameMap()[name];
      if (state == ICloudUploadState.quotaExceeded) {
        await BackupStatusStore.markICloudFull();
      } else if (state == ICloudUploadState.uploaded) {
        // 只有真的传上去才算好了：每次写新备份后，都会先有一阵是“等待上传”
        await BackupStatusStore.clearICloudFull();
      }
      return state;
    } catch (e) {
      debugPrint('iCloud upload state failed: ${e.runtimeType}');
      return null;
    }
  }

  /// 测试里替换 iCloud 探测结果。
  @visibleForTesting
  static Future<bool> Function()? debugICloudUsableOverride;

  /// iCloud 现在能不能用（A6）：系统登录了 iCloud、iCloud Drive 打开、安装包也
  /// 开通了 iCloud 容器。不能用时设置页和配置弹窗不显示 iCloud 的入口。
  ///
  /// iOS 走原生探测（ubiquityIdentityToken + 容器 URL，后者在后台线程取，可能
  /// 要一会儿）；原生侧没有这个方法（旧安装包）或 macOS 上退回 [verifyICloudAvailable]。
  static Future<bool> isICloudUsable() async {
    final override = debugICloudUsableOverride;
    if (override != null) return override();
    if (!isICloudAvailable) return false;
    if (Platform.isIOS) {
      try {
        final ok = await _backupChannel.invokeMethod<bool>(
          'iosICloudAvailable',
          {'containerId': _iCloudContainerId},
        );
        return ok ?? false;
      } on MissingPluginException {
        // 落到下面的 gather 探测
      } catch (e) {
        debugPrint('iCloud probe failed: ${e.runtimeType}');
        return false;
      }
    }
    return verifyICloudAvailable();
  }

  /// 验证 iCloud 容器是否可用（账号已登录、capability 已配置）
  ///
  /// 用于开启开关前的快速可达性检查，避免用户打开后备份静默失败。
  static Future<bool> verifyICloudAvailable() async {
    if (!isICloudAvailable) return false;
    try {
      await ICloudStorage.gather(containerId: _iCloudContainerId);
      return true;
    } catch (e, st) {
      debugPrint('iCloud container unavailable: $e\n$st');
      return false;
    }
  }

  /// 列出 iCloud 里的备份（[_iCloudBackupDir] 下的 .pvbak）。
  static Future<List<CloudBackupFile>> listICloudBackups() async {
    if (!isICloudAvailable) return const [];
    final files = await ICloudStorage.gather(containerId: _iCloudContainerId);
    return [
      for (final f in files)
        if (_iCloudBackupName(f.relativePath) case final name?
            when name.endsWith('.pvbak'))
          CloudBackupFile(
            id: name,
            name: name,
            size: f.sizeInBytes,
            modified: f.contentChangeDate,
          ),
    ];
  }

  /// 直接放在 [_iCloudBackupDir] 下的文件返回文件名，其他位置的返回 null。
  ///
  /// 插件给的是网址编码后的路径，下载和删除时却按普通路径拼，中文名或带空格的不
  /// 解码就找不到文件。
  static String? _iCloudBackupName(String relativePath) {
    final String path;
    try {
      path = Uri.decodeComponent(relativePath);
    } catch (_) {
      // 编码不完整时抛 ArgumentError，解出来不是 UTF-8 时抛 FormatException
      return null;
    }
    if (!path.startsWith(_iCloudBackupDir)) return null;
    final name = path.substring(_iCloudBackupDir.length);
    return name.isEmpty || name.contains('/') ? null : name;
  }

  /// 下载 iCloud 里的一个备份（[CloudBackupFile.id] 是文件名）。
  static Future<Uint8List> downloadICloudBackup(String name) async {
    if (name.contains('/') || !name.endsWith('.pvbak')) {
      throw ArgumentError.value(name, 'name');
    }
    final tmpDir = await getTemporaryDirectory();
    final file = File(
      '${tmpDir.path}/cloud_${DateTime.now().microsecondsSinceEpoch}_$name',
    );
    StreamSubscription<double>? progress;
    try {
      // 不传 onProgress 的话 download 不等下载完就返回
      final done = Completer<void>();
      await ICloudStorage.download(
        containerId: _iCloudContainerId,
        relativePath: '$_iCloudBackupDir$name',
        destinationFilePath: file.path,
        onProgress: (stream) {
          progress = stream.listen(
            (_) {},
            onDone: () {
              if (!done.isCompleted) done.complete();
            },
            onError: (Object e) {
              if (!done.isCompleted) done.completeError(e);
            },
            cancelOnError: true,
          );
        },
      );
      await done.future.timeout(uploadTimeout);
      return await file.readAsBytes();
    } finally {
      // 超时后插件还在等这个文件，不停掉的话之后又会写出一份临时文件
      await progress?.cancel();
      try {
        if (await file.exists()) await file.delete();
      } catch (_) {}
    }
  }

  /// 按 [selectBackupsToDelete] 的规则轮转 iCloud 里本库的自动备份。
  ///
  /// 已上传的和只存在本机的分开算：空间满了以后新备份一直传不上去，合在一起算的话
  /// 它们会把云端仅有的旧备份挤掉。没上传的也照同样的规则留，不会越积越多。
  static Future<void> _rotateICloudBackups(
    String vaultId,
    String justWritten,
  ) async {
    try {
      final files = await ICloudStorage.gather(
        containerId: _iCloudContainerId,
      );
      final uploaded = <String>[];
      final localOnly = <String>[];
      for (final f in files) {
        final name = _iCloudBackupName(f.relativePath);
        if (name == null || name == justWritten) continue;
        (f.isUploaded ? uploaded : localOnly).add(name);
      }
      final toDelete = [
        ...selectBackupsToDelete(uploaded, vaultId: vaultId),
        ...selectBackupsToDelete(
          localOnly,
          vaultId: vaultId,
          justWritten: justWritten,
        ),
      ];
      for (final name in toDelete) {
        await ICloudStorage.delete(
          containerId: _iCloudContainerId,
          relativePath: '$_iCloudBackupDir$name',
        );
      }
    } catch (e, st) {
      debugPrint('iCloud backup rotation failed: $e\n$st');
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // Google Drive
  // ═══════════════════════════════════════════════════════════════════
  //
  // 后台项目是 keystow，只申请 drive.file：只能看到 App 自己建的文件。客户端 ID
  // 的配置见 [isGDriveAvailable]。

  static GoogleSignIn? _googleSignIn;

  static GoogleSignIn get _signIn => _googleSignIn ??= GoogleSignIn(
        scopes: [drive.DriveApi.driveFileScope],
      );

  /// 测试用：登录对象是静态的，会把排队的调用和账号带到下一个用例。
  @visibleForTesting
  static void debugResetGoogleSignIn() {
    _googleSignIn = null;
    _accountTurn = null;
    _signingIn = false;
    _restoreOnlyEmail = null;
  }

  // 登录、登出和取令牌要一个一个来：插件取令牌时只认原生侧当前的账号，和换账号同时进行
  // 的话，拿着旧账号会取到新账号的令牌，备份就传到别人那里去了。
  static Future<void>? _accountTurn;

  static Future<T> _inAccountTurn<T>(Future<T> Function() action) {
    final previous = _accountTurn;
    final run = previous == null ? action() : previous.then((_) => action());
    late final Future<void> turn;
    turn = run.then<void>((_) {}, onError: (_) {}).whenComplete(() {
      if (identical(_accountTurn, turn)) _accountTurn = null;
    });
    _accountTurn = turn;
    return run;
  }

  /// 登录页正开着。用户可能要看很久，这期间备份不等，直接算没成功。
  static bool _signingIn = false;

  /// 在恢复页登录了另一个账号，只用来看备份。这期间不上传，也不改备份账号的任何记录。
  static String? _restoreOnlyEmail;

  /// 在恢复页登录的账号不是备份用的那个时，是它的邮箱；否则为 null。
  static String? get restoreOnlyEmail => _restoreOnlyEmail;

  static Future<String?> _backupAccountId() async =>
      (await SharedPreferences.getInstance()).getString(_gDriveAccountKey);

  static Future<void> _setBackupAccount(String? id) async {
    final prefs = await SharedPreferences.getInstance();
    if (id == null) {
      await prefs.remove(_gDriveAccountKey);
    } else {
      await prefs.setString(_gDriveAccountKey, id);
    }
  }

  static Future<void>? _googleSignInRegistration;

  /// iOS 上 Google 登录插件不在启动时注册（注册就会创建原生登录单例和网络会话，
  /// 而 App 平时不碰网络），第一次用到时由这里通知原生侧注册。其他平台什么都不做。
  /// 用 [_signIn] 之前都要先等它。
  static Future<void> _ensureGoogleSignInRegistered() {
    if (!Platform.isIOS) return Future.value();
    return _googleSignInRegistration ??= () async {
      try {
        await _backupChannel.invokeMethod<bool>(
          'iosEnsureGoogleSignInRegistered',
        );
      } on MissingPluginException {
        // 旧安装包的原生侧没有这个方法，插件在启动时已经注册了
      }
    }();
  }

  /// 登录 Google 账号并确认拿到了云盘权限。
  ///
  /// 登录页开着时放宽自动锁定：输密码、过两步验证很容易超过锁定时间，锁了之后
  /// 登录结果没人接。
  ///
  /// 在设置里登录就是同意以后备份到这个账号。[forRestore] 是在恢复页登录：开着备份、
  /// 登录的又不是备份用的那个账号时，只用它看备份，见 [restoreOnlyEmail]，要不要改用它
  /// 备份由用户决定（[backUpToRestoreAccount]）。
  static Future<GoogleSignInOutcome> signInGoogle({bool forRestore = false}) =>
      AutoLockHold.during(() async {
        if (!isGDriveAvailable || _signingIn) return GoogleSignInOutcome.failed;
        _signingIn = true;
        try {
          return await _inAccountTurn(() => _signInGoogle(forRestore));
        } finally {
          _signingIn = false;
        }
      });

  static Future<GoogleSignInOutcome> _signInGoogle(bool forRestore) async {
    try {
      await _ensureGoogleSignInRegistered();
      final backupOn = await isGDriveEnabled();
      var backupAccount = await _backupAccountId();
      if (backupOn && backupAccount == null) {
        // 旧版本没记是哪个账号。登录之前已经登着的就是它；没有登着的，也不能把接下来
        // 在恢复页登录的当成它
        backupAccount = _signIn.currentUser?.id ?? '';
        await _setBackupAccount(backupAccount);
      }
      if (await _storedGDriveIssue() == GDriveIssue.signInRequired) {
        // 插件还记着旧账号时 signIn() 直接返回它，不会弹出登录页
        await _signIn.signOut();
      }
      final account = await _signIn.signIn();
      if (account == null) return GoogleSignInOutcome.canceled;
      // 授权页上云盘权限是单独的勾选框，没勾也算登录成功。已有权限时这一步
      // 直接返回 true，没有时会再弹一次授权页
      if (!await _signIn.requestScopes([drive.DriveApi.driveFileScope])) {
        if (!backupOn) {
          // 插件还记着这个账号的话，再点登录不会弹出选账号，登错了就换不了
          await _signOutGoogle();
        } else if (backupAccount != account.id &&
            (forRestore || backupAccount != '')) {
          await _leaveOtherAccount();
        }
        return GoogleSignInOutcome.permissionDenied;
      }
      if (forRestore && backupOn && backupAccount != account.id) {
        _restoreOnlyEmail = account.email;
        await _setGDriveIssue(GDriveIssue.signInRequired);
        return GoogleSignInOutcome.success;
      }
      _restoreOnlyEmail = null;
      await _useForBackup(forRestore && !backupOn ? null : account.id);
      return GoogleSignInOutcome.success;
    } catch (e, st) {
      debugPrint('Google sign-in failed: $e\n$st');
      return _gDriveIssueOf(e) == GDriveIssue.offline
          ? GoogleSignInOutcome.offline
          : GoogleSignInOutcome.failed;
    }
  }

  /// 以后备份到 [accountId]。它可能和之前的不是同一个，那边还没有备份。
  static Future<void> _useForBackup(String? accountId) async {
    await _forgetGDriveBackup();
    await _setBackupAccount(accountId);
    await _setGDriveIssue(null);
  }

  /// 用户同意以后也备份到在恢复页登录的账号。那个账号已经不在登录状态时返回 false。
  static Future<bool> backUpToRestoreAccount() => _inAccountTurn(() async {
        final account = _signIn.currentUser;
        if (_restoreOnlyEmail == null || account == null) return false;
        _restoreOnlyEmail = null;
        await _useForBackup(account.id);
        return true;
      });

  /// 离开恢复页：只为看备份登录的账号要登出，不留着登录状态。备份仍属于原来的账号，
  /// 它的记录都不动，等用户重新登录。
  static Future<void> endRestoreSignIn() => _inAccountTurn(() async {
        if (!await isGDriveEnabled()) {
          await _signOutGoogle();
        } else if (_restoreOnlyEmail != null) {
          await _leaveOtherAccount();
        }
      });

  static Future<void> _leaveOtherAccount() async {
    try {
      await _signIn.signOut();
    } catch (e, st) {
      debugPrint('Google sign-out failed: $e\n$st');
    }
    _restoreOnlyEmail = null;
    await _setGDriveIssue(GDriveIssue.signInRequired);
  }

  /// 登出 Google 账号
  static Future<void> signOutGoogle() => _inAccountTurn(_signOutGoogle);

  static Future<void> _signOutGoogle() async {
    try {
      await _ensureGoogleSignInRegistered();
      await _signIn.signOut();
    } catch (e, st) {
      debugPrint('Google sign-out failed: $e\n$st');
    }
    _restoreOnlyEmail = null;
    await _useForBackup(null);
  }

  /// 换一次备份账号加一。正在往上一个账号传的那份不能记成新账号的。
  static int _accountEpoch = 0;

  /// 清掉属于上一个账号的记录：文件夹、上次传的文件、内容指纹。
  static Future<void> _forgetGDriveBackup() async {
    _accountEpoch++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_gDriveFolderIdKey);
    await prefs.remove(_gDriveLastFileIdKey);
    await BackupStatusStore.invalidate(BackupTarget.googleDrive);
  }

  /// Google Drive 现在有什么问题，没有时返回 null。不会弹出登录界面。
  static Future<GDriveIssue?> gDriveIssue() async {
    final stored = await _storedGDriveIssue();
    // 撤销授权后插件仍记着账号，静默登录看不出来，以上次请求的结果为准
    if (_signingIn || (stored?.needsSignIn ?? false)) return stored;
    try {
      await _ensureGoogleSignInRegistered();
      // 一直没结果时按断网算，别让恢复页一直转圈。插件自己也排队，这之后登录、登出
      // 仍要等它有结果
      await _inAccountTurn(
        () async => _requireGoogleAccount(forBackup: await isGDriveEnabled())
            .timeout(stallTimeout),
      );
      return stored;
    } catch (e) {
      debugPrint('Google silent sign-in failed: $e');
      return _gDriveIssueOf(e);
    }
  }

  static Future<GDriveIssue?> _storedGDriveIssue() async {
    final prefs = await SharedPreferences.getInstance();
    return GDriveIssue.values.asNameMap()[prefs.getString(_gDriveIssueKey)];
  }

  static Future<void> _setGDriveIssue(GDriveIssue? issue) async {
    final prefs = await SharedPreferences.getInstance();
    if (issue == null) {
      await prefs.remove(_gDriveIssueKey);
    } else {
      await prefs.setString(_gDriveIssueKey, issue.name);
    }
  }

  static GDriveIssue _gDriveIssueOf(Object error) {
    switch (error) {
      case GDriveException(:final issue):
        return issue;
      case AccessDeniedException(:final message):
        return message.contains('insufficient_scope')
            ? GDriveIssue.permissionMissing
            : GDriveIssue.signInRequired;
      case drive.DetailedApiRequestError(status: 401):
        return GDriveIssue.signInRequired;
      case drive.DetailedApiRequestError(status: 403, :final errors):
        final reasons = {for (final e in errors) e.reason};
        if (reasons.contains('storageQuotaExceeded')) {
          return GDriveIssue.quotaExceeded;
        }
        return reasons.contains('insufficientPermissions')
            ? GDriveIssue.permissionMissing
            : GDriveIssue.other;
      case IOException() || TimeoutException():
        return GDriveIssue.offline;
      case PlatformException(:final code, :final message):
        // iOS 插件只看错误码不看 domain：AppAuth 的“网络错误”和“用户取消”都是 -5，
        // 断网会报成 sign_in_canceled，只能靠 message 里的 domain 分辨
        if (message == 'org.openid.appauth.general' &&
            code == GoogleSignIn.kSignInCanceledError) {
          return GDriveIssue.offline;
        }
        // 刷新令牌被拒：授权已撤销或过期
        if (message == 'org.openid.appauth.oauth_token') {
          return GDriveIssue.signInRequired;
        }
        // Android 取令牌时断网，GoogleAuthUtil 抛的 IOException 是这个内容
        if (message == 'NetworkError') return GDriveIssue.offline;
        return switch (code) {
          GoogleSignIn.kNetworkError => GDriveIssue.offline,
          GoogleSignIn.kSignInRequiredError ||
          'user_recoverable_auth' ||
          'failed_to_recover_auth' =>
            GDriveIssue.signInRequired,
          _ => GDriveIssue.other,
        };
      default:
        return GDriveIssue.other;
    }
  }

  /// 现在登录的账号。[forBackup] 时必须是用户同意用来备份的那个。在 [_inAccountTurn]
  /// 里调用。
  ///
  /// 看备份看到一半 App 被杀的话，下次启动原生侧登录的还是看的那个账号，所以每次都要核对。
  static Future<GoogleSignInAccount> _requireGoogleAccount({
    required bool forBackup,
  }) async {
    if (forBackup && _restoreOnlyEmail != null) {
      throw const GDriveException(GDriveIssue.signInRequired);
    }
    final account = _signIn.currentUser ??
        await _signIn.signInSilently(suppressErrors: false);
    if (account == null) {
      throw const GDriveException(GDriveIssue.signInRequired);
    }
    if (forBackup) {
      final expected = await _backupAccountId();
      if (expected == null) {
        // 旧版本没记是哪个账号，那时一直用的就是现在这个
        await _setBackupAccount(account.id);
      } else if (expected != account.id) {
        await _setGDriveIssue(GDriveIssue.signInRequired);
        throw const GDriveException(GDriveIssue.signInRequired);
      }
    }
    return account;
  }

  static Future<(GoogleSignInAccount, AuthClient?)> _openGoogleClient(
    bool forBackup,
  ) async {
    // 原生请求可能没有回音（比如中途登出了），不能一直占着，后面连登录都登不了
    final account =
        await _requireGoogleAccount(forBackup: forBackup).timeout(stallTimeout);
    final client = await _signIn.authenticatedClient().timeout(
          stallTimeout,
          // Android 上授权被撤销时，插件会打开系统的授权页等用户操作，不是网络问题
          onTimeout: () => throw GDriveException(
            defaultTargetPlatform == TargetPlatform.android
                ? GDriveIssue.signInRequired
                : GDriveIssue.offline,
          ),
        );
    return (account, client);
  }

  /// 测试里替换 Drive 接口，登录仍走插件通道。
  @visibleForTesting
  static drive.DriveApi? debugDriveApiOverride;

  /// 登录后用 Drive 接口做 [action]，失败时抛 [GDriveException]。
  ///
  /// Android 会给出已经失效的缓存令牌，所以第一次被拒时清掉缓存再试一次，还不行
  /// 才算登录失效。[isStale] 返回 true 后不再发请求，也不再记录结果。
  ///
  /// [forBackup] 是备份要用的：登录着别的账号、或登录页正开着时不做。
  static Future<T> _withDrive<T>(
    Future<T> Function(drive.DriveApi api) action, {
    bool forBackup = true,
    bool Function()? isStale,
    void Function(void Function() close)? onOpen,
  }) async {
    Future<T> attempt() async {
      if (forBackup && _signingIn) {
        throw const GDriveException(GDriveIssue.signInRequired);
      }
      final (account, client) =
          await _inAccountTurn(() => _openGoogleClient(forBackup));
      if (client == null) {
        throw const GDriveException(GDriveIssue.signInRequired);
      }
      // authenticatedClient 不关底层 http.Client，这里的 close 中止不了在途请求，
      // 只能让后面的请求不再发出。重复 close 会抛异常。
      var closed = false;
      void close() {
        if (closed) return;
        closed = true;
        client.close();
      }

      onOpen?.call(close);
      try {
        return await action(debugDriveApiOverride ?? drive.DriveApi(client));
      } on AccessDeniedException {
        await account.clearAuthCache();
        rethrow;
      } finally {
        close();
      }
    }

    // 只是看看别的账号时，结果和备份用的账号无关，不能改它的状态
    bool otherAccount() => _signingIn || _restoreOnlyEmail != null;
    final startedOnOther = otherAccount();
    bool skipRecord() =>
        startedOnOther || otherAccount() || (isStale?.call() ?? false);
    try {
      await _ensureGoogleSignInRegistered();
      T result;
      try {
        result = await attempt();
      } on AccessDeniedException {
        if (isStale?.call() ?? false) rethrow;
        result = await attempt();
      }
      if (!skipRecord()) await _setGDriveIssue(null);
      return result;
    } catch (e, st) {
      debugPrint('Google Drive request failed: $e\n$st');
      final issue = _gDriveIssueOf(e);
      if (!skipRecord()) await _setGDriveIssue(issue);
      throw GDriveException(issue);
    }
  }

  static Future<bool> _uploadToGDrive(
    File localFile,
    String fileName,
    String vaultId,
    _UploadLane lane,
    int generation,
  ) async {
    void Function()? close;
    final epoch = _accountEpoch;
    bool isStale() => lane.isStale(generation) || epoch != _accountEpoch;
    try {
      return await _withDrive(
        isStale: isStale,
        onOpen: (c) => lane.close = close = c,
        (api) async {
          // 查找或创建备份文件夹。close() 拦不住后续请求，超时或被放弃后不能再
          // 上传、轮转
          if (isStale()) return false;
          final folderId = await _getOrCreateDriveFolder(api);
          if (folderId == null || isStale()) return false;

          final created = await api.files.create(
            drive.File()
              ..name = fileName
              ..parents = [folderId],
            uploadMedia: drive.Media(
              localFile.openRead(),
              await localFile.length(),
            ),
          );
          if (isStale()) return false;
          if (created.id case final id?) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString(_gDriveLastFileIdKey, id);
          }

          await _rotateDriveBackups(api, folderId, vaultId, fileName);
          return true;
        },
      );
    } on GDriveException {
      return false;
    } finally {
      if (identical(lane.close, close)) lane.close = null;
    }
  }

  /// 上次传到 Google Drive 的备份已经不在了（用户在网页上删了，或进了回收站）。
  ///
  /// 没网、登录失效这些查不到的情况都返回 false，不能当成不在。旧版本没记文件 id，
  /// 核对不了，返回 true，补传一份后就有记录了。
  static Future<bool> isGDriveBackupMissing() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_gDriveLastFileIdKey);
    if (id == null) return true;
    var timedOut = false;
    try {
      final missing = await _withDrive(
        isStale: () => timedOut,
        (api) async {
          try {
            final file =
                await api.files.get(id, $fields: 'id,trashed') as drive.File;
            return file.trashed ?? false;
          } on drive.DetailedApiRequestError catch (e) {
            if (e.status == 404) return true;
            rethrow;
          }
        },
      ).timeout(stallTimeout, onTimeout: () {
        timedOut = true;
        return false;
      });
      // 补传也可能失败，不清掉的话自动备份会以为已经有了，不再补
      if (missing) await BackupStatusStore.invalidate(BackupTarget.googleDrive);
      return missing;
    } on GDriveException {
      return false;
    }
  }

  /// 列出 Google Drive 备份文件夹里的备份。还没有文件夹时返回空列表。
  /// 失败时抛 [GDriveException]。
  static Future<List<CloudBackupFile>> listDriveBackups() async {
    if (!isGDriveAvailable) return const [];
    // 看别的账号时不能用、也不能改备份账号的文件夹记录
    final other = _restoreOnlyEmail != null;
    return _withDrive(forBackup: !other && await isGDriveEnabled(),
        (api) async {
      final folderId = await _getOrCreateDriveFolder(
        api,
        create: false,
        remember: !other,
      );
      if (folderId == null) return const [];
      final files = await _listDriveBackups(
        api,
        folderId,
        fields: 'nextPageToken, files(id, name, size, modifiedTime)',
      );
      return [
        for (final f in files)
          if (f.id != null && (f.name ?? '').endsWith('.pvbak'))
            CloudBackupFile(
              id: f.id!,
              name: f.name!,
              size: int.tryParse(f.size ?? ''),
              modified: f.modifiedTime,
            ),
      ];
    });
  }

  /// 下载 Google Drive 里的一个备份（[CloudBackupFile.id] 是文件 id）。
  /// 失败时抛 [GDriveException]。
  static Future<Uint8List> downloadDriveBackup(String fileId) async =>
      _withDrive(
          forBackup: _restoreOnlyEmail == null && await isGDriveEnabled(),
          (api) async {
        final media = await api.files
            .get(fileId, downloadOptions: drive.DownloadOptions.fullMedia)
            .timeout(stallTimeout) as drive.Media;
        final builder = BytesBuilder(copy: false);
        await for (final chunk in media.stream.timeout(stallTimeout)) {
          builder.add(chunk);
        }
        return builder.takeBytes();
      });

  static Future<String?> _getOrCreateDriveFolder(
    drive.DriveApi api, {
    bool create = true,
    bool remember = true,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    // 1. 优先复用本地缓存的 folder id（首次创建时存入），
    //    避免按名称全局查找误命中用户云盘里已有的同名目录
    final cachedId = remember ? prefs.getString(_gDriveFolderIdKey) : null;
    if (cachedId != null && cachedId.isNotEmpty) {
      try {
        final existing = await api.files.get(
          cachedId,
          $fields: 'id,trashed,mimeType',
        ) as drive.File;
        final isFolder =
            existing.mimeType == 'application/vnd.google-apps.folder';
        if (isFolder && existing.trashed != true) {
          return existing.id;
        }
      } on drive.DetailedApiRequestError catch (e) {
        // 只有 404 说明文件夹没了（或换了账号）。没网之类的错误要抛出去，否则会
        // 丢掉缓存，再建一个重复的文件夹
        if (e.status != 404) rethrow;
      }
      // 缓存失效（被删除/移入回收站/不再是文件夹），清掉走重建分支
      await prefs.remove(_gDriveFolderIdKey);
    }

    // 2. 兼容老用户：通过 appProperties 私有标记定位之前由本应用创建的文件夹。
    //    appProperties 仅创建它的应用可见，不会与同名用户目录冲突。
    //    查询失败不能当成“没有”，同样会建出重复的文件夹。
    final markerQuery =
        "mimeType = 'application/vnd.google-apps.folder' and trashed = false "
        "and appProperties has { key='app' and value='$_gDriveAppMarker' }";
    final result = await api.files.list(q: markerQuery, spaces: 'drive');
    final id = result.files?.firstOrNull?.id;
    if (id != null) {
      if (remember) await prefs.setString(_gDriveFolderIdKey, id);
      return id;
    }

    // 3. 都没找到，创建新文件夹（带 appProperties 标记），id 写入缓存
    if (!create) return null;
    final folder = drive.File()
      ..name = _gDriveFolderName
      ..mimeType = 'application/vnd.google-apps.folder'
      ..appProperties = {'app': _gDriveAppMarker};
    final created = await api.files.create(folder);
    final newId = created.id;
    if (newId != null) {
      await prefs.setString(_gDriveFolderIdKey, newId);
    }
    return newId;
  }

  /// 列出备份文件夹里的备份文件（不含子文件夹），翻完所有页。
  static Future<List<drive.File>> _listDriveBackups(
    drive.DriveApi api,
    String folderId, {
    String fields = 'nextPageToken, files(id, name)',
  }) async {
    // 限定 mimeType 为非 folder，避免误删文件夹。不按扩展名过滤：Drive 的
    // name contains 只做前缀匹配，调用方自己按文件名筛
    final query = "'$folderId' in parents "
        "and mimeType != 'application/vnd.google-apps.folder' and trashed = false";
    final files = <drive.File>[];
    String? pageToken;
    do {
      final result = await api.files.list(
        q: query,
        spaces: 'drive',
        pageSize: 1000,
        pageToken: pageToken,
        $fields: fields,
      );
      files.addAll(result.files ?? const []);
      pageToken = result.nextPageToken;
    } while (pageToken != null && pageToken.isNotEmpty);
    return files;
  }

  /// 按 [selectBackupsToDelete] 的规则轮转 Drive 里本库的自动备份
  static Future<void> _rotateDriveBackups(
    drive.DriveApi api,
    String folderId,
    String vaultId,
    String justWritten,
  ) async {
    try {
      final files = await _listDriveBackups(api, folderId);
      final toDelete = selectBackupsToDelete(
        [for (final f in files) f.name ?? ''],
        vaultId: vaultId,
        justWritten: justWritten,
      ).toSet();
      for (final f in files) {
        final id = f.id;
        if (id != null && toDelete.contains(f.name)) {
          await api.files.delete(id);
        }
      }
    } catch (e, st) {
      debugPrint('Google Drive backup rotation failed: $e\n$st');
    }
  }
}
