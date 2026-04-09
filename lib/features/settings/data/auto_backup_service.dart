import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
class AutoBackupService {
  static Timer? _debounceTimer;
  static bool _backingUp = false;

  // ── 配置 ──────────────────────────────────────────────────────────

  /// 根据当前平台返回默认备份目录路径
  ///
  /// - iOS / Android：应用 Documents 目录
  /// - macOS / Windows / Linux：~/Documents/PasswordVault Backups
  static Future<String> getDefaultBackupDirectory() async {
    final docsDir = await getApplicationDocumentsDirectory();
    if (Platform.isIOS || Platform.isAndroid) {
      return docsDir.path;
    }
    return p.join(docsDir.path, 'PasswordVault Backups');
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
  static void scheduleBackup(VaultRepository repo, Uint8List fieldKey) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDuration, () {
      _performBackup(repo, fieldKey);
    });
  }

  /// 取消尚未开始的自动备份（如用户在防抖期间锁定）
  static void cancelPendingBackup() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
  }

  /// 立即执行一次备份（设置页手动触发用）
  static Future<bool> backupNow(
    VaultRepository repo,
    Uint8List fieldKey,
  ) async {
    cancelPendingBackup();
    return _performBackup(repo, fieldKey);
  }

  // ── 内部 ──────────────────────────────────────────────────────────

  static Future<bool> _performBackup(
    VaultRepository repo,
    Uint8List fieldKey,
  ) async {
    if (_backingUp) return false;
    _backingUp = true;

    try {
      final dir = await getBackupDirectory();
      final hasCloud = await _hasCloudEnabled();

      // 本地目录和云备份都未配置，跳过
      if (dir == null && !hasCloud) return false;

      // 生成加密备份 JSON（复用 BackupService 逻辑）
      final backupJson = await BackupService.generateBackupJson(repo, fieldKey);

      final ts = DateTime.now()
          .toIso8601String()
          .replaceAll(':', '-')
          .replaceAll('.', '-')
          .substring(0, 19);
      final fileName = 'pv_auto_$ts.pvbak';

      // 本地备份
      if (dir != null) {
        final directory = Directory(dir);
        if (await directory.exists()) {
          final file = File('$dir/$fileName');
          await file.writeAsString(backupJson);
          await _rotateBackups(directory);
        }
      }

      // 云备份
      if (hasCloud) {
        final uploaded = await CloudBackupService.uploadIfEnabled(
          backupJson,
          fileName,
        );
        if (!uploaded) {
          debugPrint('Auto backup cloud upload failed for $fileName');
          return false;
        }
      }

      return true;
    } catch (e, st) {
      debugPrint('Auto backup failed: $e\n$st');
      return false;
    } finally {
      _backingUp = false;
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
