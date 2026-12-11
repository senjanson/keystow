import 'dart:async';
import 'dart:io';
import 'dart:typed_data' show BytesBuilder;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:icloud_storage/icloud_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backup_rotation.dart';
import 'backup_status.dart';

const _iCloudEnabledKey = 'cloud_icloud_enabled';
const _gDriveEnabledKey = 'cloud_gdrive_enabled';
const _gDriveFolderIdKey = 'cloud_gdrive_folder_id';
const _iCloudContainerId = 'iCloud.com.asen.password';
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

/// 云备份服务（iCloud Drive + Google Drive）
///
/// 默认关闭，用户在设置中手动开启。
/// 开启后，每次自动备份完成时同步上传加密 .pvbak 到云端。
/// 备份文件本身已用 AES-256-GCM 加密，上传到云端也是安全的。
class CloudBackupService {
  /// 网络卡住时不能永远占着“备份在途”，否则后续备份全部排队，改主密码也会一直等
  @visibleForTesting
  static Duration uploadTimeout = const Duration(minutes: 2);

  // 超时只是调用方不再等，底层上传还在跑，这期间临时文件不能删，也不能再发一批。
  // 但 Google 的 client 关不掉底层请求，它可能永远不结束，所以占用超过
  // [_abandonAfterTimeouts] 个超时就放弃那一批，否则重启前所有云上传都会被拒。
  static const _abandonAfterTimeouts = 5;
  static int _uploadGeneration = 0;
  static bool _uploadRunning = false;
  static DateTime? _uploadStartedAt;
  static bool _uploadTimedOut = false;
  static void Function()? _closeDriveClient;

  /// [generation] 那一批已超时或已被放弃，不该再发请求。
  static bool _isStale(int generation) =>
      generation != _uploadGeneration || _uploadTimedOut;

  // ── 平台检测 ────────────────────────────────────────────────────────

  /// iCloud 仅在 iOS / macOS 上可用
  static bool get isICloudAvailable => Platform.isIOS || Platform.isMacOS;

  /// Google Drive 暂时在所有平台都不提供入口：还没有在 Google Cloud 后台登记
  /// OAuth 凭据（下个版本做）。Android 上没有凭据时登录只会失败；iOS / macOS 的
  /// Info.plist 没配 GIDClientID，发起登录时原生 SDK 抛 NSException，插件捕获后
  /// 又重新抛出，Dart 的 try/catch 接不住，App 直接闪退。
  ///
  /// 登记好之后：Android 配了 Android 类型的凭据就可以放开；iOS / macOS 要先把
  /// iOS 类型凭据的客户端 ID 配进 Info.plist。
  static bool get isGDriveAvailable => debugGDriveAvailableOverride ?? false;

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
    await _cloudSettingsChanged();
  }

  static Future<bool> isGDriveEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_gDriveEnabledKey) ?? false;
  }

  static Future<void> setGDriveEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_gDriveEnabledKey, enabled);
    await _cloudSettingsChanged();
  }

  /// 开关云备份后：新开的云端还没有当前内容的备份，不能因为内容没变就跳过；
  /// 全关了的话，之前的失败次数不该继续提示。
  static Future<void> _cloudSettingsChanged() async {
    final anyEnabled = (isICloudAvailable && await isICloudEnabled()) ||
        await isGDriveEnabled();
    if (anyEnabled) {
      await BackupStatusStore.invalidate(BackupTarget.cloud);
    } else {
      await BackupStatusStore.clear(BackupTarget.cloud);
    }
  }

  // ── 统一上传入口 ────────────────────────────────────────────────────

  /// 将备份内容上传到已启用的云服务
  ///
  /// [zipBytes]  加密备份 zip 字节
  /// [fileName]  备份文件名（见 autoBackupFileName）
  /// [vaultId]   写入这份备份的库，轮转只删这个库的文件
  ///
  /// 超过 [uploadTimeout] 或上一批还没结束时返回 false，不会一直挂起。
  static Future<bool> uploadIfEnabled(
    Uint8List zipBytes,
    String fileName, {
    required String vaultId,
  }) {
    final startedAt = _uploadStartedAt;
    if (_uploadRunning && startedAt != null) {
      if (DateTime.now().difference(startedAt) <
          uploadTimeout * _abandonAfterTimeouts) {
        debugPrint('Cloud upload skipped: previous upload still running');
        return Future.value(false);
      }
      debugPrint('Cloud upload: giving up on a stalled upload');
    }
    final generation = ++_uploadGeneration;
    _uploadRunning = true;
    _uploadStartedAt = DateTime.now();
    _uploadTimedOut = false;
    return _runUpload(zipBytes, fileName, vaultId, generation).timeout(
      uploadTimeout,
      onTimeout: () {
        if (generation == _uploadGeneration) {
          _uploadTimedOut = true;
          _closeDriveClient?.call();
        }
        return false;
      },
    );
  }

  /// 一批上传的完整过程。超时后还会继续跑到底，由这里负责删临时文件和解除占用。
  static Future<bool> _runUpload(
    Uint8List zipBytes,
    String fileName,
    String vaultId,
    int generation,
  ) async {
    File? tmpFile;
    try {
      final useICloud = isICloudAvailable && await isICloudEnabled();
      final useGDrive = await isGDriveEnabled();
      if (!useICloud && !useGDrive) return true;

      // 写入临时文件供上传使用
      // 前缀 microseconds 防止同一 fileName 的并发上传互相覆盖
      final tmpDir = await getTemporaryDirectory();
      final file = File(
        '${tmpDir.path}/cloud_${DateTime.now().microsecondsSinceEpoch}_$fileName',
      );
      tmpFile = file;
      await file.writeAsBytes(zipBytes);

      final results = await Future.wait([
        if (useICloud) _uploadToICloud(file.path, fileName, vaultId),
        if (useGDrive) _uploadToGDrive(file, fileName, vaultId, generation),
      ]);
      return results.every((ok) => ok);
    } catch (e, st) {
      debugPrint('Cloud upload failed: $e\n$st');
      return false;
    } finally {
      try {
        if (tmpFile != null && await tmpFile.exists()) await tmpFile.delete();
      } catch (e, st) {
        debugPrint('Deleting cloud temp file failed: $e\n$st');
      }
      // 被放弃的那一批不能解除新一批的占用
      if (generation == _uploadGeneration) _uploadRunning = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // iCloud Drive
  // ═══════════════════════════════════════════════════════════════════
  //
  // 前提：Xcode 中为 iOS / macOS target 启用 iCloud capability，
  // 并添加容器 iCloud.com.asen.password。

  static Future<bool> _uploadToICloud(
    String localFilePath,
    String fileName,
    String vaultId,
  ) async {
    try {
      await ICloudStorage.upload(
        filePath: localFilePath,
        destinationRelativePath: 'backups/$fileName',
        containerId: _iCloudContainerId,
      );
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

  /// 列出 iCloud 里的备份（backups/ 下的 .pvbak）。
  static Future<List<CloudBackupFile>> listICloudBackups() async {
    if (!isICloudAvailable) return const [];
    final files = await ICloudStorage.gather(containerId: _iCloudContainerId);
    return [
      for (final f in files)
        if (f.relativePath.startsWith('backups/') &&
            f.relativePath.endsWith('.pvbak') &&
            !f.relativePath.substring('backups/'.length).contains('/'))
          CloudBackupFile(
            id: f.relativePath.substring('backups/'.length),
            name: f.relativePath.substring('backups/'.length),
            size: f.sizeInBytes,
            modified: f.contentChangeDate,
          ),
    ];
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
    try {
      // 不传 onProgress 的话 download 不等下载完就返回
      final done = Completer<void>();
      await ICloudStorage.download(
        containerId: _iCloudContainerId,
        relativePath: 'backups/$name',
        destinationFilePath: file.path,
        onProgress: (stream) {
          stream.listen(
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
      try {
        if (await file.exists()) await file.delete();
      } catch (_) {}
    }
  }

  /// 按 [selectBackupsToDelete] 的规则轮转 iCloud 里本库的自动备份
  static Future<void> _rotateICloudBackups(
    String vaultId,
    String justWritten,
  ) async {
    try {
      final files = await ICloudStorage.gather(
        containerId: _iCloudContainerId,
      );
      final names = [
        for (final f in files)
          if (f.relativePath.startsWith('backups/') &&
              !f.relativePath.substring('backups/'.length).contains('/'))
            f.relativePath.substring('backups/'.length),
      ];
      final toDelete = selectBackupsToDelete(
        names,
        vaultId: vaultId,
        justWritten: justWritten,
      );
      for (final name in toDelete) {
        await ICloudStorage.delete(
          containerId: _iCloudContainerId,
          relativePath: 'backups/$name',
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
  // 前提：
  // 1. Google Cloud Console 创建项目并启用 Drive API
  // 2. 创建 OAuth 2.0 客户端 ID（Android / iOS）
  // 3. Android: google-services.json 放入 android/app/
  // 4. iOS: GoogleService-Info.plist + URL scheme 配置

  static GoogleSignIn? _googleSignIn;

  static GoogleSignIn get _signIn => _googleSignIn ??= GoogleSignIn(
        scopes: [drive.DriveApi.driveFileScope],
      );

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

  /// 登录 Google 账号（设置页开启 Google Drive 时调用）
  static Future<bool> signInGoogle() async {
    if (!isGDriveAvailable) return false;
    try {
      await _ensureGoogleSignInRegistered();
      final account = await _signIn.signIn();
      return account != null;
    } catch (e, st) {
      debugPrint('Google sign-in failed: $e\n$st');
      return false;
    }
  }

  /// 登出 Google 账号
  static Future<void> signOutGoogle() async {
    try {
      await _ensureGoogleSignInRegistered();
      await _signIn.signOut();
    } catch (e, st) {
      debugPrint('Google sign-out failed: $e\n$st');
    }
    // 切换账号后，缓存的 folder id 属于上一个账号，必须清掉
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_gDriveFolderIdKey);
    await BackupStatusStore.invalidate(BackupTarget.cloud);
  }

  /// 检查 Google 是否已登录
  static Future<bool> isGoogleSignedIn() async {
    await _ensureGoogleSignInRegistered();
    return _signIn.currentUser != null || await _signIn.isSignedIn();
  }

  /// 静默验证 Google 登录态是否仍然有效
  ///
  /// 用于启动时检测用户是否在外部（系统设置/网页）登出，
  /// 或 token 已失效。调用不会弹出登录 UI。
  static Future<bool> verifyGoogleSession() async {
    try {
      await _ensureGoogleSignInRegistered();
      final account = _signIn.currentUser ?? await _signIn.signInSilently();
      return account != null;
    } catch (e, st) {
      debugPrint('Google silent sign-in failed: $e\n$st');
      return false;
    }
  }

  static Future<bool> _uploadToGDrive(
    File localFile,
    String fileName,
    String vaultId,
    int generation,
  ) async {
    await _ensureGoogleSignInRegistered();
    var account = _signIn.currentUser;
    account ??= await _signIn.signInSilently();
    if (account == null || _isStale(generation)) return false;

    final client = await _signIn.authenticatedClient();
    if (client == null) return false;

    // authenticatedClient 不关底层 http.Client，这里的 close 中止不了在途请求，
    // 只能让后面的请求不再发出。重复 close 会抛异常。
    var closed = false;
    void closeClient() {
      if (closed) return;
      closed = true;
      client.close();
    }

    if (_isStale(generation)) {
      closeClient();
      return false;
    }
    _closeDriveClient = closeClient;

    try {
      final api = drive.DriveApi(client);

      // 查找或创建备份文件夹
      final folderId = await _getOrCreateDriveFolder(api);
      // close() 拦不住后续请求，超时或被放弃后不能再上传、轮转
      if (folderId == null || _isStale(generation)) return false;

      // 上传
      final driveFile = drive.File()
        ..name = fileName
        ..parents = [folderId];

      final media = drive.Media(
        localFile.openRead(),
        await localFile.length(),
      );

      await api.files.create(driveFile, uploadMedia: media);
      if (_isStale(generation)) return false;

      // 轮转旧备份
      await _rotateDriveBackups(api, folderId, vaultId, fileName);
      return true;
    } catch (e, st) {
      debugPrint('Google Drive upload failed: $e\n$st');
      return false;
    } finally {
      if (identical(_closeDriveClient, closeClient)) _closeDriveClient = null;
      closeClient();
    }
  }

  /// 列出 Google Drive 备份文件夹里的备份。还没有文件夹时返回空列表。
  static Future<List<CloudBackupFile>> listDriveBackups() async {
    if (!isGDriveAvailable) return const [];
    await _ensureGoogleSignInRegistered();
    final account = _signIn.currentUser ?? await _signIn.signInSilently();
    if (account == null) throw const CloudSignInRequiredException();
    final client = await _signIn.authenticatedClient();
    if (client == null) throw const CloudSignInRequiredException();
    try {
      final api = drive.DriveApi(client);
      final folderId = await _getOrCreateDriveFolder(api, create: false);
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
    } finally {
      client.close();
    }
  }

  /// 下载 Google Drive 里的一个备份（[CloudBackupFile.id] 是文件 id）。
  static Future<Uint8List> downloadDriveBackup(String fileId) async {
    await _ensureGoogleSignInRegistered();
    final account = _signIn.currentUser ?? await _signIn.signInSilently();
    if (account == null) throw const CloudSignInRequiredException();
    final client = await _signIn.authenticatedClient();
    if (client == null) throw const CloudSignInRequiredException();
    try {
      final api = drive.DriveApi(client);
      final media = await api.files.get(
        fileId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      ) as drive.Media;
      final builder = BytesBuilder(copy: false);
      await for (final chunk in media.stream) {
        builder.add(chunk);
      }
      return builder.takeBytes();
    } finally {
      client.close();
    }
  }

  static Future<String?> _getOrCreateDriveFolder(
    drive.DriveApi api, {
    bool create = true,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    // 1. 优先复用本地缓存的 folder id（首次创建时存入），
    //    避免按名称全局查找误命中用户云盘里已有的同名目录
    final cachedId = prefs.getString(_gDriveFolderIdKey);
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
      } catch (e, st) {
        debugPrint('cached drive folder lookup failed: $e\n$st');
      }
      // 缓存失效（被删除/移入回收站/不再是文件夹），清掉走重建分支
      await prefs.remove(_gDriveFolderIdKey);
    }

    // 2. 兼容老用户：通过 appProperties 私有标记定位之前由本应用创建的文件夹。
    //    appProperties 仅创建它的应用可见，不会与同名用户目录冲突。
    try {
      final markerQuery =
          "mimeType = 'application/vnd.google-apps.folder' and trashed = false "
          "and appProperties has { key='app' and value='$_gDriveAppMarker' }";
      final result = await api.files.list(q: markerQuery, spaces: 'drive');
      final files = result.files;
      if (files != null && files.isNotEmpty) {
        final id = files.first.id;
        if (id != null) {
          await prefs.setString(_gDriveFolderIdKey, id);
          return id;
        }
      }
    } catch (e, st) {
      debugPrint('marker query failed: $e\n$st');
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

/// 云端需要重新登录才能列出或下载备份。
class CloudSignInRequiredException implements Exception {
  const CloudSignInRequiredException();
}
