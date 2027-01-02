import 'dart:async';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../categories/data/category_repository.dart';
import '../../vault/data/vault_repository.dart';
import 'backup_listing.dart';
import 'backup_rotation.dart';
import 'backup_service.dart';
import 'backup_status.dart';
import 'cloud_backup_service.dart';
import 'export_file.dart';

const _backupDirKey = 'auto_backup_directory';

/// 有改动还没备份。只记在内存里的话，改完 5 秒内 App 被杀或备份失败，下次启动
/// 不会补做，要等下一次改数据。
const _unbackedChangesKey = 'auto_backup_unbacked_changes';
const _debounceDuration = Duration(seconds: 5);
const _androidPublicBackupSubdir = 'PasswordVault Backups';

/// 选中的备份目录在 App 自己的容器里：卸载 App 时备份会一起被删。
class BackupDirInsideAppException implements Exception {
  const BackupDirInsideAppException();
}

/// 自动备份服务
///
/// 数据变更后自动将加密 .pvbak 写入用户选择的外部目录，按 backup_rotation.dart
/// 的规则轮转（最近 3 份 + 最近 7 个有备份的日子各 1 份），只删本库写的文件。
///
/// 备份文件命名见 [autoBackupFileName]：`pv_auto_u<UTC 时间戳>_<库 ID>.pvbak`。
///
/// 并发模型：
///   - 至多一个备份在途（`_currentBackup`）；
///   - 在途期间新的 `scheduleBackup` 会被缓存到 `_pending`，
///     当前备份完成后自动重新走防抖调度，保证最后一次变更必被备份；
///   - `SessionManager.lock()` 调用 [waitForIdle] 以等待在途备份完成，
///     防止 fieldKey 被清零 / db 被关闭导致备份使用已失效资源。
class AutoBackupService {
  static const MethodChannel _backupChannel = MethodChannel(
    'com.sen.password_vault/backup_storage',
  );
  static Timer? _debounceTimer;
  static Future<BackupRunResult>? _currentBackup;
  static _PendingBackup? _pending;
  static _PendingBackup? _scheduled;
  // 自增序号，保证同一毫秒内多次写入文件名也不冲突
  static int _fileNameSeq = 0;

  /// 每次有改动加一。备份成功时若期间没有新改动，才清掉“有改动没备份”的标记。
  static int _changeSeq = 0;

  /// 换一次本地备份文件夹加一。正在往上一个文件夹写的那份不能记成新文件夹的。
  static int _localEpoch = 0;

  // ── 配置 ──────────────────────────────────────────────────────────

  /// 默认备份目录（未手动配置时的 fallback 写入目标）
  ///
  /// 策略：尽量选择对用户可见、便于手动拷走的位置，同时无需额外权限请求。
  ///
  /// - **Android**：系统公共下载目录 `Downloads/PasswordVault Backups`
  ///   通过原生 MediaStore 写入公共存储，已生成的备份文件不会随 APP 卸载被清理。
  /// - **iOS**：`getApplicationDocumentsDirectory()/PasswordVault Backups`
  ///   由于 Info.plist 设置了 `UIFileSharingEnabled` + `LSSupportsOpeningDocumentsInPlace`，
  ///   该目录在"文件"App 下的"我的 iPhone / Keystow"可见，可手动导出。
  ///   卸载同样会清理；iCloud 云备份是更安全的长期保险。
  /// - **macOS（sandbox）**：`~/Library/Containers/<bundle>/Data/Documents/PasswordVault Backups`
  ///   在 Finder 里通过"前往 > 前往文件夹"可访问，也在设置里可替换为任意外部目录。
  /// - **Windows / Linux**：`~/Documents/PasswordVault Backups`，不受 APP 生命周期影响。
  static Future<String?> getDefaultBackupDirectory() async {
    // iOS 上不再维护"默认备份目录"：自动备份必须通过 UIDocumentPicker 选一个
    // 外部目录（或仅依赖 iCloud），不再在沙盒内创建 PasswordVault Backups 目录。
    if (isIos) return null;
    if (Platform.isAndroid) {
      try {
        final dir = await _backupChannel.invokeMethod<String>(
          'getAndroidPublicBackupDir',
        );
        if (dir != null && dir.isNotEmpty) {
          return dir;
        }
      } catch (_) {
        // fallback 到 app-specific external，至少保持可写
      }
      try {
        final externalDir = await getExternalStorageDirectory();
        if (externalDir != null) {
          return p.join(externalDir.path, _androidPublicBackupSubdir);
        }
      } catch (_) {
        // fallback 到 documents
      }
    }
    final docsDir = await _documentsDirectory();
    return p.join(docsDir.path, _androidPublicBackupSubdir);
  }

  /// Linux 上靠 xdg-user-dir 这个命令查“文档”在哪，精简安装的系统没有它，就用默认位置
  static Future<Directory> _documentsDirectory() async {
    try {
      return await getApplicationDocumentsDirectory();
    } on MissingPlatformDirectoryException {
      final home = Platform.environment['HOME'] ?? '';
      if (home.isEmpty) rethrow;
      return Directory(p.join(home, 'Documents'));
    }
  }

  /// 判断指定目录是否位于 APP 沙盒内（卸载会被系统删除）
  ///
  /// 用于设置页向用户展示警告：选了一个沙盒内目录时提示"卸载 APP 会丢失"。
  /// iOS 上 [path] 只是显示名，实际判断的是原生侧保存的 bookmark 指向哪里：
  /// 系统目录选择器默认就停在 App 自己的 Documents，用户很容易直接选中它。
  static Future<bool> isInsideSandbox(String path) async {
    if (isIos) {
      // 新选的目录在原生侧就被拒绝了；这里查的是旧版本留下的配置
      try {
        return await _backupChannel
                .invokeMethod<bool>('iosIsBackupDirectoryInsideApp') ??
            false;
      } catch (_) {
        return false;
      }
    }
    try {
      final supportDir = await getApplicationSupportDirectory();
      final docsDir = await _documentsDirectory();
      final cacheDir = await getApplicationCacheDirectory();
      final tmpDir = await getTemporaryDirectory();
      // 这两个 API 只有 Android 支持，其他平台会抛异常，整个判断就失效了
      final externalDir =
          Platform.isAndroid ? await getExternalStorageDirectory() : null;
      final externalDirs =
          Platform.isAndroid ? await getExternalStorageDirectories() : null;
      final normalized = p.normalize(path);
      bool under(Directory dir) =>
          p.isWithin(p.normalize(dir.path), normalized) ||
          p.equals(p.normalize(dir.path), normalized);
      return under(supportDir) ||
          // Windows、Linux 上这是用户自己的“文档”，卸载 App 不会删
          (!Platform.isWindows && !Platform.isLinux && under(docsDir)) ||
          under(cacheDir) ||
          under(tmpDir) ||
          (externalDir != null && under(externalDir)) ||
          (externalDirs?.any(under) ?? false);
    } catch (_) {
      return false;
    }
  }

  @visibleForTesting
  static bool? debugIsMacOverride;

  static bool get _isMac => debugIsMacOverride ?? Platform.isMacOS;

  @visibleForTesting
  static bool? debugIsIosOverride;

  static bool get isIos => debugIsIosOverride ?? Platform.isIOS;

  /// 获取已配置的备份目录路径（null 表示未配置，用户未主动开启自动备份）
  ///
  /// iOS 上返回的是 security-scoped bookmark 指向目录的显示名，仅供 UI 展示；
  /// 真正的读写必须走 [_backupChannel] 的原生通道。
  ///
  /// macOS 上重开 App 后要先恢复沙盒授权才能读写，所以用到目录的地方都要从这里取。
  static Future<String?> getBackupDirectory() async {
    if (isIos) {
      try {
        final name = await _backupChannel
            .invokeMethod<String>('iosGetBackupDirectoryDisplayName');
        if (name != null && name.isNotEmpty) return name;
      } catch (_) {}
      return null;
    }
    final prefs = await SharedPreferences.getInstance();
    final dir = prefs.getString(_backupDirKey);
    if (dir == null || !_isMac) return dir;
    final opened = await _openMacBackupDir(dir);
    if (opened == null || opened == dir) return dir;
    // 用户给文件夹改了名或挪了位置，授权跟着文件夹走
    await prefs.setString(_backupDirKey, opened);
    return opened;
  }

  /// 恢复 macOS 沙盒对所选文件夹的授权，返回它现在的位置；恢复不了时返回 null。
  static Future<String?> _openMacBackupDir(String dir) async {
    try {
      return await _backupChannel.invokeMethod<String>(
        'macOpenBackupDirectory',
        {'path': dir},
      );
    } on MissingPluginException {
      return dir;
    } catch (e) {
      debugPrint('[AutoBackup] 恢复文件夹授权失败: ${e.runtimeType}');
      return null;
    }
  }

  /// iOS、macOS：选过文件夹，但现在打不开（授权失效、被删掉，或者移动硬盘没接上、网盘连
  /// 不上），要提示用户。
  static Future<bool> backupDirectoryLost() async {
    if (isIos) {
      try {
        return await _backupChannel
                .invokeMethod<bool>('iosIsBackupDirectoryUnavailable') ??
            false;
      } catch (_) {
        return false;
      }
    }
    if (!_isMac) return false;
    final prefs = await SharedPreferences.getInstance();
    final dir = prefs.getString(_backupDirKey);
    return dir != null && await _openMacBackupDir(dir) == null;
  }

  /// iOS 专用：弹出系统目录选择器，创建并持久化 security-scoped bookmark
  ///
  /// 返回用户可见的目录显示名；用户取消或失败返回 null。
  /// 选中的目录由原生侧负责维护 bookmark，后续写入/列目录/轮转全部通过通道。
  ///
  /// 选的是 App 自己的目录时抛 [BackupDirInsideAppException]，原有配置不变。
  static Future<String?> iosPickBackupDirectory() async {
    if (!isIos) return null;
    try {
      final res = await _backupChannel
          .invokeMapMethod<String, dynamic>('iosPickBackupDirectory');
      if (res == null) return null;
      final name = res['displayName'] as String?;
      if (name == null || name.isEmpty) return null;
      // 新目录里还没有当前内容的备份，下次不能因为内容没变就跳过
      _localEpoch++;
      await BackupStatusStore.invalidate(BackupTarget.local);
      return name;
    } on PlatformException catch (e) {
      if (e.code == 'INSIDE_APP_CONTAINER') {
        throw const BackupDirInsideAppException();
      }
      debugPrint('[AutoBackup] iOS 选择目录失败: ${e.code}');
      return null;
    } catch (e, st) {
      debugPrint('[AutoBackup] iOS 选择目录失败: $e\n$st');
      return null;
    }
  }

  /// iOS 专用：检测原生侧是否已存在可用 bookmark
  static Future<bool> _iosHasBookmark() async {
    if (!isIos) return false;
    try {
      final has =
          await _backupChannel.invokeMethod<bool>('iosHasBackupDirectory');
      return has ?? false;
    } catch (_) {
      return false;
    }
  }

  /// iOS 上是否已完成自动备份的安全配置
  ///
  /// 满足以下任一条件即视为已配置：
  /// - 开启 iCloud 或 Google Drive 备份
  /// - 通过系统目录选择器选了一个外部目录（原生侧已持久化 bookmark）
  ///
  /// Android/macOS/Windows/Linux 默认返回 true。
  static Future<bool> isAutoBackupConfigured() async {
    if (!isIos) return true;
    return (await CloudBackupService.enabledTargets()).isNotEmpty ||
        await _iosHasBookmark();
  }

  /// 设置备份目录路径（传 null 清除配置）
  ///
  /// iOS 上传 null 会同步清除原生侧持久化的 bookmark；非 null 路径仅在非 iOS
  /// 平台生效（iOS 的目录必须通过 [iosPickBackupDirectory] 走系统 Picker 选取）。
  ///
  /// macOS 上存不下这个文件夹的授权时返回 false，原有配置不变：重开 App 后就写不进去了。
  static Future<bool> setBackupDirectory(String? path) async {
    if (_isMac) {
      try {
        final ok = await _backupChannel.invokeMethod<bool>(
          'macSaveBackupDirectory',
          {'path': path},
        );
        if (ok != true) return false;
      } on MissingPluginException {
        // 测试环境没有原生侧
      } catch (e) {
        debugPrint('[AutoBackup] 保存文件夹授权失败: ${e.runtimeType}');
        return false;
      }
    }
    if (isIos) {
      if (path == null) {
        try {
          await _backupChannel.invokeMethod<bool>('iosClearBackupDirectory');
        } catch (e, st) {
          debugPrint('[AutoBackup] iOS 清除 bookmark 失败: $e\n$st');
        }
      }
    } else {
      final prefs = await SharedPreferences.getInstance();
      if (path == null) {
        await prefs.remove(_backupDirKey);
      } else {
        await prefs.setString(_backupDirKey, path);
      }
    }
    // 在换好之后：这之前开始的备份写的都可能是旧目录
    _localEpoch++;
    if (path == null) {
      // 之前那个目录失败过几次不再有意义，不能一直在首页提示
      await BackupStatusStore.clear(BackupTarget.local);
    } else {
      // 换了目录，新目录里还没有当前内容的备份，下次不能因为内容没变就跳过
      await BackupStatusStore.invalidate(BackupTarget.local);
    }
    return true;
  }

  /// 选完自定义目录后当场试写（B12）：写一个临时文件、读回来、删掉。
  ///
  /// Android 上选到的目录不一定能写（SD 卡、只读挂载、没有“所有文件”权限的
  /// 外部目录等），不试的话会提示“已设置”，之后每次自动备份都失败。
  static Future<bool> probeWritable(String dirPath) async {
    final probe = File(p.join(
      dirPath,
      '.pv_write_test_${DateTime.now().microsecondsSinceEpoch}',
    ));
    const content = [0x70, 0x76];
    try {
      await Directory(dirPath).create(recursive: true);
      await probe.writeAsBytes(content, flush: true);
      final back = await probe.readAsBytes();
      return back.length == content.length &&
          back[0] == content[0] &&
          back[1] == content[1];
    } catch (e) {
      debugPrint('[AutoBackup] 目录不可写: ${e.runtimeType}');
      return false;
    } finally {
      try {
        if (await probe.exists()) await probe.delete();
      } catch (_) {}
    }
  }

  /// 最近一次备份是否失败（本地或云端）。自动备份在后台跑，失败了用户看不到，
  /// 设置页据此提示。
  static Future<bool> lastBackupFailed() async {
    return (await BackupStatusStore.read()).failing.isNotEmpty;
  }

  /// 上次有改动还没备份成功（包括 App 在备份前被杀）。解锁后据此补做一次。
  static Future<bool> hasUnbackedChanges() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_unbackedChangesKey) ?? false;
    } catch (e) {
      debugPrint('[AutoBackup] 读取待备份标记失败: ${e.runtimeType}');
      return false;
    }
  }

  /// 上次写入的本地备份文件已经不在备份目录里（被用户或清理工具删了）。解锁后
  /// 据此补写一份：内容没变时不会有别的时机重新备份，这期间卸载就没有备份可用。
  static Future<bool> localBackupMissing() async {
    if (isIos && !await _iosHasBookmark()) return false;
    // 还没成功备份过，或刚换了目录：有改动或选完目录时自然会备份，不归这里管
    if (await BackupStatusStore.fingerprint(BackupTarget.local) == null) {
      return false;
    }
    return _lastLocalBackupMissing();
  }

  /// 说不准的情况（读取出错、用户选的目录暂时不在，比如外接盘没插上）一律当作
  /// 文件还在：这时也写不进去，只会白白记一次失败。
  static Future<bool> _lastLocalBackupMissing() async {
    try {
      final name = await BackupStatusStore.lastFileName(BackupTarget.local);
      // 旧版本没记文件名，核对不了：补写一份，之后就有记录了
      if (name == null) return true;
      final savedDir = await getBackupDirectory();
      if (isIos || (savedDir == null && Platform.isAndroid)) {
        final entries = await BackupListing.listLocal();
        return !entries.any((e) => e.name == name);
      }
      final dir = savedDir ?? await getDefaultBackupDirectory();
      if (dir == null) return false;
      if (savedDir != null && !await Directory(dir).exists()) return false;
      return !await File(p.join(dir, name)).exists();
    } catch (e) {
      debugPrint('[AutoBackup] 核对备份文件失败: ${e.runtimeType}');
      return false;
    }
  }

  /// 开了某个云备份，但那里还没成功备份过（首次备份失败，或 App 中途被杀）。解锁
  /// 后据此补传。
  static Future<bool> cloudNeverBackedUp() async {
    for (final target in await CloudBackupService.enabledTargets()) {
      if (await BackupStatusStore.fingerprint(target) == null) return true;
    }
    return false;
  }

  static Future<void> _setUnbackedChanges(bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_unbackedChangesKey, value);
    } catch (e) {
      debugPrint('[AutoBackup] 写入待备份标记失败: ${e.runtimeType}');
    }
  }

  /// 有改动要备份，但现在没法排：解锁后据 [hasUnbackedChanges] 补做。
  static Future<void> markUnbackedChanges() {
    _changeSeq++;
    return _setUnbackedChanges(true);
  }

  // ── 触发 ──────────────────────────────────────────────────────────

  /// 调度一次自动备份（5 秒防抖，批量操作只触发一次）
  ///
  /// 若当前已有备份在途，此次调度被缓存到 [_pending]，等在途备份完成后
  /// 自动重新走防抖调度，保证最后一次数据变更必定会被备份。
  ///
  /// 必须同步设置 [_scheduled] / [_debounceTimer] / [_pending]，否则
  /// [SessionManager.lock] 随后调用的 [waitForIdle] 会看不到这次调度，
  /// 等 lock 清零 fieldKey 之后调度才落地，触发已释放资源的使用。
  /// `isAutoBackupConfigured()` 的异步检查放在 [_performBackup] 内部，
  /// timer 回调里同步登记 [_currentBackup]，同样不留看不见的空档。
  static void scheduleBackup(
    VaultRepository repo,
    CategoryRepository categoryRepo,
    Uint8List fieldKey,
  ) {
    markUnbackedChanges().ignore();
    if (_currentBackup != null) {
      _pending = _PendingBackup(repo, categoryRepo, fieldKey);
      return;
    }
    _scheduled = _PendingBackup(repo, categoryRepo, fieldKey);
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDuration, () {
      final scheduled = _scheduled;
      _scheduled = null;
      _debounceTimer = null;
      if (scheduled == null) return;
      // 防抖期间可能已有备份在途（例如 backupNow 手动触发），避免并发启动
      if (_currentBackup != null) {
        _pending = scheduled;
        return;
      }
      _startBackup(
        scheduled.repo,
        scheduled.categoryRepo,
        scheduled.fieldKey,
      );
    });
  }

  /// 取消尚未开始的自动备份（如用户在防抖期间锁定）
  ///
  /// 注意：不会取消已在途的备份，只清理 debounce timer 与 pending 队列。
  /// 若需等待在途备份完成再继续，请使用 [waitForIdle]。
  static void cancelPendingBackup() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _scheduled = null;
    _pending = null;
  }

  /// 等待在途备份完成并清空所有待处理调度
  ///
  /// 供 [SessionManager.lock] 调用：若防抖计时器里还积压着最后一次修改，
  /// 这里会先强制执行，再等待所有在途/排队中的备份完成，避免锁库前丢最后一次数据。
  static Future<void> waitForIdle() async {
    // 调度路径可能未完成安全配置检查；lock 前这里兜底一次。
    // 未配置时直接清空所有待处理调度，避免用 lock 后的零化 fieldKey
    // 写入错误目录。
    final configured = await isAutoBackupConfigured();
    if (!configured) {
      cancelPendingBackup();
    }

    while (true) {
      final scheduled = _scheduled;
      if (_currentBackup == null && scheduled != null) {
        _debounceTimer?.cancel();
        _debounceTimer = null;
        _scheduled = null;
        try {
          await _startBackup(
            scheduled.repo,
            scheduled.categoryRepo,
            scheduled.fieldKey,
          );
        } catch (_) {}
        continue;
      }

      final inFlight = _currentBackup;
      if (inFlight != null) {
        try {
          await inFlight;
        } catch (_) {
          // 在途备份的异常已在 _performBackup 内部 debugPrint，忽略
        }
        continue;
      }

      if (_pending != null) {
        final pending = _pending!;
        _pending = null;
        try {
          await _startBackup(
              pending.repo, pending.categoryRepo, pending.fieldKey);
        } catch (_) {}
        continue;
      }

      break;
    }
  }

  /// 立即执行一次备份（设置页手动触发用）
  ///
  /// 若当前已有备份在途，会先等待其完成再执行新的一次。内容和上次成功写入的
  /// 一样、备份也都还在时不再写，结果是 [BackupRunResult.upToDate]。
  static Future<BackupRunResult> backupNow(
    VaultRepository repo,
    CategoryRepository categoryRepo,
    Uint8List fieldKey,
  ) async {
    if (!await isAutoBackupConfigured()) {
      debugPrint('[AutoBackup] 当前平台未完成安全配置，拒绝立即备份');
      return BackupRunResult.notConfigured;
    }
    // 先当作没备份，这一次成功才清掉：失败、被锁定或被杀掉时，解锁后会补做。在途的
    // 那次开始得早，不知道刚开的新位置，它成功了也不能清
    await markUnbackedChanges();
    cancelPendingBackup();
    // 连点时多个调用都在等同一个备份，它结束后不能一起启动：先结束的那个会把
    // _currentBackup 清空，waitForIdle 就看不到还在跑的另一个了。
    while (true) {
      final inFlight = _currentBackup;
      if (inFlight == null) break;
      try {
        await inFlight;
      } catch (_) {}
    }
    return _startBackup(repo, categoryRepo, fieldKey, checkDrive: true);
  }

  // ── 内部 ──────────────────────────────────────────────────────────

  /// 启动一次备份并登记为 [_currentBackup]；完成后若有 pending 则重新调度
  static Future<BackupRunResult> _startBackup(
    VaultRepository repo,
    CategoryRepository categoryRepo,
    Uint8List fieldKey, {
    bool checkDrive = false,
  }) {
    final seqAtStart = _changeSeq;
    final epochAtStart = _localEpoch;
    final future = _performBackup(repo, categoryRepo, fieldKey, checkDrive);
    _currentBackup = future;
    future.then((result) {
      // 备份途中又有改动的话，那次改动还没备份，标记留着。云端一直失败时也留着：
      // 解锁后会再试，内容没变时本地不会重复写
      if (result.ok &&
          _changeSeq == seqAtStart &&
          _localEpoch == epochAtStart) {
        _setUnbackedChanges(false).ignore();
      }
    }, onError: (_) {});
    future.whenComplete(() {
      _currentBackup = null;
      final pending = _pending;
      _pending = null;
      if (pending != null) {
        // 通过 scheduleBackup 重新排期，继续享受防抖合并
        scheduleBackup(pending.repo, pending.categoryRepo, pending.fieldKey);
      }
    });
    return future;
  }

  static Future<BackupRunResult> _performBackup(
    VaultRepository repo,
    CategoryRepository categoryRepo,
    Uint8List fieldKey,
    bool checkDrive,
  ) async {
    final localEpoch = _localEpoch;
    try {
      if (!await isAutoBackupConfigured()) {
        debugPrint('[AutoBackup] 当前平台未完成安全配置，跳过自动备份');
        return BackupRunResult.notConfigured;
      }
      final savedDir = await getBackupDirectory();
      final cloudTargets = await CloudBackupService.enabledTargets();
      // iOS 下没有"默认备份目录"，dir 只给非 iOS 分支使用
      final dir = savedDir ?? (await getDefaultBackupDirectory() ?? '');
      // iOS 只开了 iCloud、没选文件夹时没有本地目标
      final hasLocal = !isIos || await _iosHasBookmark();

      // 先读出内容算指纹：内容和上次成功写入的一样就不再写（B6）。云端一直失败
      // 时每次解锁都会补做一次，没有这一步就会反复写出相同的本地备份。
      // 指纹一样但文件已经被删掉的话还是要写。
      final prepared =
          await BackupService.prepareBackup(repo, categoryRepo, fieldKey);
      final needLocal = hasLocal &&
          (await BackupStatusStore.fingerprint(BackupTarget.local) !=
                  prepared.fingerprint ||
              await _lastLocalBackupMissing());
      final needCloud = {
        for (final target in cloudTargets)
          if (await BackupStatusStore.fingerprint(target) !=
                  prepared.fingerprint ||
              // iCloud 里的备份用户能在“文件”App 里看到，也就可能删掉
              (target == BackupTarget.iCloud &&
                  await CloudBackupService.iCloudUploadState() ==
                      ICloudUploadState.missing) ||
              // 查 Google Drive 要联网，用户自己点“立即备份”时才查
              (checkDrive &&
                  target == BackupTarget.googleDrive &&
                  await CloudBackupService.isGDriveBackupMissing()))
            target,
      };
      // 先都当作不用写，下面写了哪个再改哪个
      final outcomes = {
        if (hasLocal) BackupTarget.local: BackupTargetOutcome.upToDate,
        for (final target in cloudTargets) target: BackupTargetOutcome.upToDate,
      };
      if (!needLocal && needCloud.isEmpty) return BackupRunResult(outcomes);

      final zipBytes = await BackupService.encodeBackup(prepared, fieldKey);
      final vaultId = prepared.vaultId;

      // 备份前先在内存中验证 zip 可解析（防止写入损坏内容覆盖已有备份）
      if (!_verifyZipBytes(zipBytes)) {
        debugPrint('[AutoBackup] 生成的 zip 字节校验失败，放弃写入');
        if (needLocal) {
          outcomes[BackupTarget.local] = BackupTargetOutcome.failed;
        }
        for (final target in needCloud) {
          outcomes[target] = BackupTargetOutcome.failed;
        }
        return _record(
          BackupRunResult(outcomes),
          prepared.fingerprint,
          localEpoch: localEpoch,
        );
      }

      // 毫秒 + 自增序号，确保同一毫秒内多次调用也不冲突。
      // 必须用 UTC：所有轮转（含原生和云端）都按文件名排序。用本地时间的话，
      // 往西跨时区或夏令时回拨后，新备份排在最前面。轮转虽然不删刚写的那份，
      // 但下一次就会把它当成最旧的删掉。
      final now = DateTime.now().toUtc();
      // 必须用 % 10000 而不是 & 0xFFFF：超过 9999 后序号变成 5 位，文件名长度
      // 变化、字符串字典序与时间序错位，轮转会删错文件。
      _fileNameSeq = (_fileNameSeq + 1) % 10000;
      final fileName = autoBackupFileName(now, _fileNameSeq, vaultId);

      // 本地备份：
      // - iOS：只要原生侧有持久化 bookmark，就通过 MethodChannel 写入
      //   security-scoped 目录，原子写 + 读回校验 + 轮转全部在 Swift 侧完成。
      // - Android 默认目录：走原生 MediaStore，写入公共 Downloads，卸载后文件仍保留。
      // - 其他平台或用户自定义目录：继续走 .tmp -> flush -> rename 的原子写入。
      if (needLocal) {
        var localOk = false;
        try {
          if (isIos) {
            localOk = await _iosWriteBackupFile(fileName, zipBytes, vaultId);
            if (!localOk) {
              debugPrint('[AutoBackup] iOS 原生写入返回 false: $fileName');
            }
          } else if (savedDir == null && Platform.isAndroid) {
            localOk =
                await _writeAndroidPublicBackup(fileName, zipBytes, vaultId);
          } else {
            final directory = Directory(dir);
            final existed = await directory.exists();
            if (!existed) {
              if (savedDir != null) {
                // 用户显式选的目录已消失（外部盘弹出 / 路径被删），放弃
                debugPrint('[AutoBackup] 已配置目录不存在，跳过本地备份: $dir');
              } else {
                // 默认目录：允许自动创建
                await directory.create(recursive: true);
              }
            }
            if (await directory.exists()) {
              localOk = await _writeAtomicAndVerify(dir, fileName, zipBytes);
              if (localOk) {
                await rotateBackupsInDirectory(
                  directory,
                  vaultId: vaultId,
                  justWritten: fileName,
                );
              }
            }
          }
        } catch (e, st) {
          debugPrint('[AutoBackup] 本地写入失败: $e\n$st');
        }
        outcomes[BackupTarget.local] =
            localOk ? BackupTargetOutcome.success : BackupTargetOutcome.failed;
      }

      // 云备份
      if (needCloud.isNotEmpty) {
        var succeeded = const <BackupTarget>{};
        try {
          succeeded = await CloudBackupService.upload(
            zipBytes,
            fileName,
            vaultId: vaultId,
            targets: needCloud,
          );
        } catch (e, st) {
          debugPrint('[AutoBackup] 云上传异常: $e\n$st');
        }
        for (final target in needCloud) {
          final ok = succeeded.contains(target);
          if (!ok) debugPrint('[AutoBackup] ${target.name} 上传失败: $fileName');
          outcomes[target] =
              ok ? BackupTargetOutcome.success : BackupTargetOutcome.failed;
        }
      }

      return _record(
        BackupRunResult(outcomes),
        prepared.fingerprint,
        localEpoch: localEpoch,
        localFileName: fileName,
      );
    } catch (e, st) {
      debugPrint('[AutoBackup] 备份失败: $e\n$st');
      // 备份途中会话被锁定（密钥已清零）导致的失败不算：设置页会一直提示“上次
      // 备份失败”，其实只是没来得及。“有改动没备份”的标记还在，解锁后会补做
      if (fieldKey.every((b) => b == 0)) return BackupRunResult.failedAll;
      final cloudTargets = await CloudBackupService.enabledTargets()
          .catchError((_) => <BackupTarget>{});
      return _record(
        BackupRunResult({
          BackupTarget.local: BackupTargetOutcome.failed,
          for (final target in cloudTargets) target: BackupTargetOutcome.failed,
        }),
        null,
        localEpoch: localEpoch,
      );
    }
  }

  static Future<BackupRunResult> _record(
    BackupRunResult result,
    String? fingerprint, {
    required int localEpoch,
    String? localFileName,
  }) async {
    for (final MapEntry(key: target, value: outcome)
        in result.outcomes.entries) {
      if (target == BackupTarget.local && localEpoch != _localEpoch) continue;
      await BackupStatusStore.record(
        target,
        outcome,
        fingerprint: fingerprint,
        fileName: target == BackupTarget.local ? localFileName : null,
      );
    }
    return result;
  }

  // ── 原子写入 + 完整性校验 ──────────────────────────────────────────

  /// 清理备份目录下残留的临时文件（.tmp）
  ///
  /// 供启动时调用，避免上次进程被 kill 时遗留的 .tmp 积累。导入时被杀的话，文件选择器
  /// 留下的副本可能是明文，也一起清掉。
  /// 同时清理用户已配置目录与默认目录（可能都用过）。
  static Future<void> cleanupStaleTempFiles() async {
    await clearPickerCache();
    await _cleanupCacheResidue();
    if (isIos) {
      if (await _iosHasBookmark()) {
        try {
          await _backupChannel.invokeMethod<bool>('iosCleanupTempFiles');
        } catch (e, st) {
          debugPrint('[AutoBackup] iOS 清理临时文件失败: $e\n$st');
        }
      }
      return;
    }
    final seen = <String>{};
    final savedDir = await getBackupDirectory();
    if (savedDir != null) seen.add(savedDir);
    try {
      final def = await getDefaultBackupDirectory();
      if (def != null) seen.add(def);
    } catch (_) {}
    for (final dir in seen) {
      try {
        final directory = Directory(dir);
        if (!await directory.exists()) continue;
        await for (final entity in directory.list()) {
          if (entity is File) {
            final name = entity.uri.pathSegments.last;
            if (name.startsWith('pv_auto_') && name.endsWith('.pvbak.tmp')) {
              try {
                await entity.delete();
              } catch (_) {}
            }
          }
        }
      } catch (e, st) {
        debugPrint('[AutoBackup] 清理临时文件失败 ($dir): $e\n$st');
      }
    }
  }

  /// 清理缓存目录里导出和上传留下的文件，其中 CSV 和 JSON 导出是明文。
  ///
  /// 分享时进程被杀，删除临时文件的 finally 就跑不到；share_plus 在 Android 上
  /// 还会另存一份到 share_plus/，下次分享才清。刚启动时没有进行中的分享和上传。
  static Future<void> _cleanupCacheResidue() async {
    try {
      final tmp = await getTemporaryDirectory();
      for (final dir in [tmp, Directory(p.join(tmp.path, 'share_plus'))]) {
        if (!await dir.exists()) continue;
        await for (final entity in dir.list()) {
          if (entity is! File) continue;
          final name = p.basename(entity.path);
          final isResidue = (name.startsWith('passwords_export_') &&
                  (name.endsWith('.csv') || name.endsWith('.json'))) ||
              (name.startsWith('password_vault_backup_') &&
                  name.endsWith('.pvbak')) ||
              (name.startsWith('cloud_') && name.endsWith('.pvbak'));
          if (!isResidue) continue;
          try {
            await entity.delete();
          } catch (e, st) {
            debugPrint('[AutoBackup] 删除残留文件失败: $e\n$st');
          }
        }
      }
    } catch (e, st) {
      debugPrint('[AutoBackup] 清理缓存残留失败: $e\n$st');
    }
  }

  /// 原子写入：.tmp → flush → rename → 读回验证
  ///
  /// 任一环节失败都不会覆盖已有备份文件；rename 成功后若校验不过则删除目标文件
  /// 并返回 false（调用方据此判断不推进云上传/轮转）。
  static Future<bool> _writeAtomicAndVerify(
    String dir,
    String fileName,
    Uint8List zipBytes,
  ) async {
    final directory = Directory(dir);
    await directory.create(recursive: true);

    final targetPath = p.join(dir, fileName);
    final tmpPath = '$targetPath.tmp';
    final tmpFile = File(tmpPath);

    // 写入 tmp 并强制 flush 落盘
    RandomAccessFile? raf;
    try {
      raf = await tmpFile.open(mode: FileMode.write);
      await raf.writeFrom(zipBytes);
      await raf.flush();
    } catch (e, st) {
      debugPrint('[AutoBackup] tmp 写入失败: $e\n$st');
      try {
        if (await tmpFile.exists()) await tmpFile.delete();
      } catch (_) {}
      return false;
    } finally {
      try {
        await raf?.close();
      } catch (_) {}
    }

    // 读回 tmp 内容校验 zip 完整可解析
    try {
      final readBack = await tmpFile.readAsBytes();
      if (readBack.length != zipBytes.length || !_verifyZipBytes(readBack)) {
        debugPrint('[AutoBackup] tmp 读回校验失败');
        try {
          await tmpFile.delete();
        } catch (_) {}
        return false;
      }
    } catch (e, st) {
      debugPrint('[AutoBackup] tmp 读回异常: $e\n$st');
      try {
        if (await tmpFile.exists()) await tmpFile.delete();
      } catch (_) {}
      return false;
    }

    // rename 是同分区原子操作；若目标已存在会被替换
    try {
      await tmpFile.rename(targetPath);
    } catch (e, st) {
      debugPrint('[AutoBackup] rename 失败: $e\n$st');
      try {
        if (await tmpFile.exists()) await tmpFile.delete();
      } catch (_) {}
      return false;
    }

    return true;
  }

  /// 校验 zip 字节可完整解析且包含必需条目
  static bool _verifyZipBytes(Uint8List bytes) {
    try {
      final archive = ZipDecoder().decodeBytes(bytes);
      final data = archive.findFile('data.json');
      if (data == null) return false;
      final content = data.content as List<int>;
      return content.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// iOS：通过原生通道写入 security-scoped 目录（内部完成原子写 + 读回校验 + 轮转）
  static Future<bool> _iosWriteBackupFile(
    String fileName,
    Uint8List zipBytes,
    String vaultId,
  ) async {
    try {
      final ok = await _backupChannel.invokeMethod<bool>(
        'iosWriteBackupFile',
        {
          'fileName': fileName,
          'bytes': zipBytes,
          ..._nativeRotationArgs(vaultId),
        },
      );
      return ok ?? false;
    } catch (e, st) {
      debugPrint('[AutoBackup] iOS 写入异常: $e\n$st');
      return false;
    }
  }

  /// Android 默认目录：写入系统公共 Downloads/PasswordVault Backups
  ///
  /// 通过原生 MediaStore / 旧版公开目录实现，避免继续落在 `/Android/data/...`
  /// 这类会随卸载被删除的位置。
  static Future<bool> _writeAndroidPublicBackup(
    String fileName,
    Uint8List zipBytes,
    String vaultId,
  ) async {
    try {
      final ok = await _backupChannel
          .invokeMethod<bool>('writeAndroidPublicAutoBackup', {
        'fileName': fileName,
        'bytes': zipBytes,
        ..._nativeRotationArgs(vaultId),
      });
      return ok ?? false;
    } catch (e, st) {
      debugPrint('[AutoBackup] Android 公共目录写入失败: $e\n$st');
      return false;
    }
  }

  /// 原生轮转的参数。规则和 [selectBackupsToDelete] 一致，原生侧照着实现：
  /// 只看文件名带 [vaultId] 的新命名文件，刚写入的 fileName 不删。
  static Map<String, Object> _nativeRotationArgs(String vaultId) => {
        'vaultId': vaultId,
        'keepRecent': kKeepRecentBackups,
        'keepDays': kKeepDailyBackupDays,
      };

  /// 按 [selectBackupsToDelete] 的规则轮转 [dir] 里本库的自动备份。
  ///
  /// 别的库写的、旧命名（不带库 ID）的文件都不碰；[justWritten] 不删。
  @visibleForTesting
  static Future<void> rotateBackupsInDirectory(
    Directory dir, {
    required String vaultId,
    String? justWritten,
  }) async {
    final names = <String>[];
    await for (final entity in dir.list()) {
      if (entity is File) names.add(p.basename(entity.path));
    }
    final toDelete = selectBackupsToDelete(
      names,
      vaultId: vaultId,
      justWritten: justWritten,
    );
    for (final name in toDelete) {
      try {
        await File(p.join(dir.path, name)).delete();
      } catch (e) {
        debugPrint('[AutoBackup] 删除旧备份失败: $name (${e.runtimeType})');
      }
    }
  }
}

/// 在途备份完成前缓存的下一次调度请求
class _PendingBackup {
  final VaultRepository repo;
  final CategoryRepository categoryRepo;
  final Uint8List fieldKey;
  _PendingBackup(this.repo, this.categoryRepo, this.fieldKey);
}
