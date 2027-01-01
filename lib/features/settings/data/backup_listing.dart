import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import 'auto_backup_service.dart';
import 'backup_rotation.dart';
import 'cloud_backup_service.dart';

/// 备份放在哪里（恢复页按来源分组）。
enum BackupSource { local, iCloud, googleDrive }

/// 恢复页列表里的一个备份文件。
class BackupListEntry {
  final BackupSource source;

  /// 读文件用：本地是路径或原生侧给的 id，iCloud 是文件名，Drive 是文件 id。
  final String id;
  final String name;
  final int? size;

  /// 备份时间：自动备份取文件名里的时间，其他文件取修改时间。
  final DateTime? time;

  /// 写入它的库：自动备份的新命名才有。
  final String? vaultId;

  const BackupListEntry({
    required this.source,
    required this.id,
    required this.name,
    this.size,
    this.time,
    this.vaultId,
  });

  bool get isAutoBackup => name.startsWith(kAutoBackupPrefix);
}

/// 列出和读取可以恢复的备份（B7）：备份目录（Android 公共目录 / 自定义目录、
/// iOS 选的文件夹）和云端（iCloud、Google Drive）。
class BackupListing {
  BackupListing._();

  static const MethodChannel _channel = MethodChannel(
    'com.sen.password_vault/backup_storage',
  );

  static BackupListEntry _entry(
    BackupSource source,
    String id,
    String name,
    int? size,
    DateTime? modified,
  ) {
    final parsed = AutoBackupName.parse(name);
    return BackupListEntry(
      source: source,
      id: id,
      name: name,
      size: size,
      time: parsed?.time ?? modified,
      vaultId: parsed?.vaultId,
    );
  }

  /// 新的在前；没有时间的放最后。排的是副本：目录不存在时传进来的是 const 空列表，
  /// 原地排序会抛异常，恢复页就显示成“读取失败”而不是“没有找到备份”。
  static List<BackupListEntry> _sorted(List<BackupListEntry> entries) =>
      [...entries]..sort((a, b) {
          final ta = a.time;
          final tb = b.time;
          if (ta == null && tb == null) return b.name.compareTo(a.name);
          if (ta == null) return 1;
          if (tb == null) return -1;
          return tb.compareTo(ta);
        });

  @visibleForTesting
  static bool? debugIsAndroidOverride;

  /// 本机列表可能漏掉重装前的备份：Android 没另选目录时写在公共 Downloads 里，
  /// 系统只让 App 列出本次安装自己写的文件。卸载重装后以前的备份还在，但列不
  /// 出来，要用系统文件选择器去选。
  static Future<bool> localListMayMissEarlierInstalls() async {
    if (!(debugIsAndroidOverride ?? Platform.isAndroid)) return false;
    return await AutoBackupService.getBackupDirectory() == null;
  }

  /// 备份目录里的备份。没配置目录（iOS 只开了 iCloud）时返回空列表。
  static Future<List<BackupListEntry>> listLocal() async {
    if (AutoBackupService.isIos) {
      final raw =
          await _channel.invokeListMethod<dynamic>('iosListBackupFiles');
      return _sorted(_fromNative(raw, idFromName: true));
    }
    final savedDir = await AutoBackupService.getBackupDirectory();
    if (savedDir == null && Platform.isAndroid) {
      final raw =
          await _channel.invokeListMethod<dynamic>('listAndroidPublicBackups');
      return _sorted(_fromNative(raw, idFromName: false));
    }
    final dir = savedDir ?? await AutoBackupService.getDefaultBackupDirectory();
    if (dir == null) return const [];
    return _sorted(await listDirectory(Directory(dir)));
  }

  static List<BackupListEntry> _fromNative(
    List<dynamic>? raw, {
    required bool idFromName,
  }) {
    final entries = <BackupListEntry>[];
    for (final item in raw ?? const []) {
      if (item is! Map) continue;
      final name = item['name'];
      if (name is! String || !name.endsWith(kBackupExtension)) continue;
      final id = idFromName ? name : item['id'];
      if (id is! String) continue;
      final size = item['size'];
      final modified = item['modified'];
      entries.add(_entry(
        BackupSource.local,
        id,
        name,
        size is int ? size : null,
        modified is int ? DateTime.fromMillisecondsSinceEpoch(modified) : null,
      ));
    }
    return entries;
  }

  /// 目录里的 .pvbak（不进子目录）。
  @visibleForTesting
  static Future<List<BackupListEntry>> listDirectory(Directory dir) async {
    if (!await dir.exists()) return const [];
    final entries = <BackupListEntry>[];
    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      final name = p.basename(entity.path);
      if (!name.endsWith(kBackupExtension)) continue;
      try {
        final stat = await entity.stat();
        entries.add(_entry(
          BackupSource.local,
          entity.path,
          name,
          stat.size,
          stat.modified,
        ));
      } catch (e) {
        debugPrint('[BackupListing] 读取文件信息失败: ${e.runtimeType}');
      }
    }
    return entries;
  }

  static Future<List<BackupListEntry>> listICloud() async {
    final files = await CloudBackupService.listICloudBackups();
    return _sorted([
      for (final f in files)
        _entry(BackupSource.iCloud, f.id, f.name, f.size, f.modified),
    ]);
  }

  static Future<List<BackupListEntry>> listGoogleDrive() async {
    final files = await CloudBackupService.listDriveBackups();
    return _sorted([
      for (final f in files)
        _entry(BackupSource.googleDrive, f.id, f.name, f.size, f.modified),
    ]);
  }

  /// 读出备份文件的字节。读不到时抛异常。
  static Future<Uint8List> read(BackupListEntry entry) async {
    switch (entry.source) {
      case BackupSource.iCloud:
        return CloudBackupService.downloadICloudBackup(entry.id);
      case BackupSource.googleDrive:
        return CloudBackupService.downloadDriveBackup(entry.id);
      case BackupSource.local:
        if (AutoBackupService.isIos) {
          final bytes = await _channel.invokeMethod<Uint8List>(
            'iosReadBackupFile',
            {'fileName': entry.id},
          );
          if (bytes == null) throw const FileSystemException('read failed');
          return bytes;
        }
        if (Platform.isAndroid && entry.id.startsWith('ms:')) {
          final bytes = await _channel.invokeMethod<Uint8List>(
            'readAndroidPublicBackup',
            {'id': entry.id},
          );
          if (bytes == null) throw const FileSystemException('read failed');
          return bytes;
        }
        return File(entry.id).readAsBytes();
    }
  }
}
