import 'dart:async';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../categories/data/category_repository.dart';
import '../../vault/data/vault_repository.dart';
import 'backup_service.dart';
import 'cloud_backup_service.dart';

const _backupDirKey = 'auto_backup_directory';
const _maxBackups = 5;
const _debounceDuration = Duration(seconds: 5);

/// 自动备份服务
///
/// 数据变更后自动将加密 .pvbak 写入用户选择的外部目录，
/// 保留最近 [_maxBackups] 份，自动轮转删除旧备份。
///
/// 备份文件命名：pv_auto_2026-04-09T12-30-00.pvbak（按时间戳排序）。
///
/// 并发模型：
///   - 至多一个备份在途（`_currentBackup`）；
///   - 在途期间新的 `scheduleBackup` 会被缓存到 `_pending`，
///     当前备份完成后自动重新走防抖调度，保证最后一次变更必被备份；
///   - `SessionManager.lock()` 调用 [waitForIdle] 以等待在途备份完成，
///     防止 fieldKey 被清零 / db 被关闭导致备份使用已失效资源。
class AutoBackupService {
  static Timer? _debounceTimer;
  static Future<bool>? _currentBackup;
  static _PendingBackup? _pending;
  // 自增序号，保证同一毫秒内多次写入文件名也不冲突
  static int _fileNameSeq = 0;

  // ── 配置 ──────────────────────────────────────────────────────────

  /// 默认备份目录（未手动配置时的 fallback 写入目标）
  ///
  /// 策略：尽量选择对用户可见、便于手动拷走的位置，同时无需额外权限请求。
  ///
  /// - **Android**：`getExternalStorageDirectory()` → `/storage/emulated/0/Android/data/<pkg>/files/PasswordVault Backups`
  ///   通过文件管理器可见，无需权限；该路径仍随 APP 卸载被系统清理，
  ///   用户如需卸载前保留备份，应手动拷贝走或选择公共存储。
  /// - **iOS**：`getApplicationDocumentsDirectory()/PasswordVault Backups`
  ///   由于 Info.plist 设置了 `UIFileSharingEnabled` + `LSSupportsOpeningDocumentsInPlace`，
  ///   该目录在"文件"App 下的"我的 iPhone / Password Vault"可见，可手动导出。
  ///   卸载同样会清理；iCloud 云备份是更安全的长期保险。
  /// - **macOS（sandbox）**：`~/Library/Containers/<bundle>/Data/Documents/PasswordVault Backups`
  ///   在 Finder 里通过"前往 > 前往文件夹"可访问，也在设置里可替换为任意外部目录。
  /// - **Windows / Linux**：`~/Documents/PasswordVault Backups`，不受 APP 生命周期影响。
  static Future<String> getDefaultBackupDirectory() async {
    if (Platform.isAndroid) {
      // Android 首选外部储存（文件管理器可见，用户易于访问）
      try {
        final externalDir = await getExternalStorageDirectory();
        if (externalDir != null) {
          return p.join(externalDir.path, 'PasswordVault Backups');
        }
      } catch (_) {
        // fallback 到 documents
      }
    }
    final docsDir = await getApplicationDocumentsDirectory();
    return p.join(docsDir.path, 'PasswordVault Backups');
  }

  /// 判断指定目录是否位于 APP 沙盒内（卸载会被系统删除）
  ///
  /// 用于设置页向用户展示警告：选了一个沙盒内目录时提示"卸载 APP 会丢失"。
  static Future<bool> isInsideSandbox(String path) async {
    try {
      final supportDir = await getApplicationSupportDirectory();
      final docsDir = await getApplicationDocumentsDirectory();
      final cacheDir = await getApplicationCacheDirectory();
      final tmpDir = await getTemporaryDirectory();
      final normalized = p.normalize(path);
      bool under(Directory dir) =>
          p.isWithin(p.normalize(dir.path), normalized) ||
          p.equals(p.normalize(dir.path), normalized);
      return under(supportDir) ||
          under(docsDir) ||
          under(cacheDir) ||
          under(tmpDir);
    } catch (_) {
      return false;
    }
  }

  /// 获取已配置的备份目录路径（null 表示未配置，用户未主动开启自动备份）
  static Future<String?> getBackupDirectory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_backupDirKey);
  }

  /// 设置备份目录路径（传 null 清除配置）
  static Future<void> setBackupDirectory(String? path) async {
    final prefs = await SharedPreferences.getInstance();
    if (path == null) {
      await prefs.remove(_backupDirKey);
    } else {
      await prefs.setString(_backupDirKey, path);
    }
  }

  // ── 触发 ──────────────────────────────────────────────────────────

  /// 调度一次自动备份（5 秒防抖，批量操作只触发一次）
  ///
  /// 若当前已有备份在途，此次调度被缓存到 [_pending]，等在途备份完成后
  /// 自动重新走防抖调度，保证最后一次数据变更必定会被备份。
  static void scheduleBackup(
    VaultRepository repo,
    CategoryRepository categoryRepo,
    Uint8List fieldKey,
  ) {
    if (_currentBackup != null) {
      _pending = _PendingBackup(repo, categoryRepo, fieldKey);
      return;
    }
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDuration, () {
      _startBackup(repo, categoryRepo, fieldKey);
    });
  }

  /// 取消尚未开始的自动备份（如用户在防抖期间锁定）
  ///
  /// 注意：不会取消已在途的备份，只清理 debounce timer 与 pending 队列。
  /// 若需等待在途备份完成再继续，请使用 [waitForIdle]。
  static void cancelPendingBackup() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _pending = null;
  }

  /// 等待在途备份完成并清空所有待处理调度
  ///
  /// 供 [SessionManager.lock] 调用：锁定流程会清零 fieldKey 并关闭数据库，
  /// 若此时有备份在途会访问已失效的资源，必须先等它跑完。
  static Future<void> waitForIdle() async {
    cancelPendingBackup();
    final inFlight = _currentBackup;
    if (inFlight != null) {
      try {
        await inFlight;
      } catch (_) {
        // 在途备份的异常已在 _performBackup 内部 debugPrint，忽略
      }
    }
  }

  /// 立即执行一次备份（设置页手动触发用）
  ///
  /// 若当前已有备份在途，会先等待其完成再执行新的一次。
  static Future<bool> backupNow(
    VaultRepository repo,
    CategoryRepository categoryRepo,
    Uint8List fieldKey,
  ) async {
    cancelPendingBackup();
    final inFlight = _currentBackup;
    if (inFlight != null) {
      try {
        await inFlight;
      } catch (_) {}
    }
    return _startBackup(repo, categoryRepo, fieldKey);
  }

  // ── 内部 ──────────────────────────────────────────────────────────

  /// 启动一次备份并登记为 [_currentBackup]；完成后若有 pending 则重新调度
  static Future<bool> _startBackup(
    VaultRepository repo,
    CategoryRepository categoryRepo,
    Uint8List fieldKey,
  ) {
    final future = _performBackup(repo, categoryRepo, fieldKey);
    _currentBackup = future;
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

  static Future<bool> _performBackup(
    VaultRepository repo,
    CategoryRepository categoryRepo,
    Uint8List fieldKey,
  ) async {
    try {
      final savedDir = await getBackupDirectory();
      final hasCloud = await _hasCloudEnabled();
      // 用户未手动配置目录时，fallback 到默认目录（详见 getDefaultBackupDirectory）。
      // 默认目录为 APP 可访问的外部位置（Android external / iOS Files app 可见），
      // 但仍可能随 APP 卸载被系统清理。设置页已向用户清晰告知此限制，
      // 云备份（iCloud / Google Drive）是抵御卸载场景的正解。
      final dir = savedDir ?? await getDefaultBackupDirectory();

      // 生成加密备份 zip（复用 BackupService 逻辑）
      final zipBytes =
          await BackupService.generateBackupBytes(repo, categoryRepo, fieldKey);

      // 备份前先在内存中验证 zip 可解析（防止写入损坏内容覆盖已有备份）
      if (!_verifyZipBytes(zipBytes)) {
        debugPrint('[AutoBackup] 生成的 zip 字节校验失败，放弃写入');
        return false;
      }

      // 毫秒 + 自增序号，确保同一毫秒内多次调用也不冲突
      // 格式示例：2026-04-10T12-30-45-123-0001
      String pad2(int v) => v.toString().padLeft(2, '0');
      String pad3(int v) => v.toString().padLeft(3, '0');
      String pad4(int v) => v.toString().padLeft(4, '0');
      final now = DateTime.now();
      _fileNameSeq = (_fileNameSeq + 1) & 0xFFFF;
      final ts = '${now.year}-${pad2(now.month)}-${pad2(now.day)}'
          'T${pad2(now.hour)}-${pad2(now.minute)}-${pad2(now.second)}'
          '-${pad3(now.millisecond)}'
          '-${pad4(_fileNameSeq)}';
      final fileName = 'pv_auto_$ts.pvbak';

      // 本地备份：先写 .tmp，flush 落盘后再原子 rename，最后验证落盘内容。
      // 整个过程任一环节失败都不会影响已有备份文件。
      // 未显式配置目录时走默认目录（自动创建）；用户选的外部目录若被系统侧
      // 移除则直接放弃，避免在挂载点原位置创建同名空目录。
      bool localOk = false;
      try {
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
            await _rotateBackups(directory);
          }
        }
      } catch (e, st) {
        debugPrint('[AutoBackup] 本地写入失败: $e\n$st');
      }

      // 云备份
      bool cloudOk = true;
      if (hasCloud) {
        try {
          cloudOk = await CloudBackupService.uploadIfEnabled(
            zipBytes,
            fileName,
          );
          if (!cloudOk) {
            debugPrint('[AutoBackup] 云上传失败: $fileName');
          }
        } catch (e, st) {
          debugPrint('[AutoBackup] 云上传异常: $e\n$st');
          cloudOk = false;
        }
      }

      return localOk && cloudOk;
    } catch (e, st) {
      debugPrint('[AutoBackup] 备份失败: $e\n$st');
      return false;
    }
  }

  // ── 原子写入 + 完整性校验 ──────────────────────────────────────────

  /// 清理备份目录下残留的临时文件（.tmp）
  ///
  /// 供启动时调用，避免上次进程被 kill 时遗留的 .tmp 积累。
  /// 同时清理用户已配置目录与默认目录（可能都用过）。
  static Future<void> cleanupStaleTempFiles() async {
    final seen = <String>{};
    final savedDir = await getBackupDirectory();
    if (savedDir != null) seen.add(savedDir);
    try {
      seen.add(await getDefaultBackupDirectory());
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

  static Future<bool> _hasCloudEnabled() async {
    if (CloudBackupService.isICloudAvailable &&
        await CloudBackupService.isICloudEnabled()) {
      return true;
    }
    return CloudBackupService.isGDriveEnabled();
  }

  /// 保留最近 [_maxBackups] 份自动备份，删除更早的
  static Future<void> _rotateBackups(Directory dir) async {
    final entities = await dir.list().toList();
    final backups = entities
        .whereType<File>()
        .where((f) {
          final name = f.uri.pathSegments.last;
          return name.startsWith('pv_auto_') && name.endsWith('.pvbak');
        })
        .toList();

    if (backups.length <= _maxBackups) return;

    // 按文件名排序（内含时间戳，最旧的在前）
    backups.sort((a, b) => a.path.compareTo(b.path));
    final toDelete = backups.sublist(0, backups.length - _maxBackups);
    for (final f in toDelete) {
      await f.delete();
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
