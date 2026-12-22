import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:path_provider_foundation/path_provider_foundation.dart';

/// iOS 的 App Group ID，和 Runner.entitlements 里的保持一致。
///
/// 密码库文件和生物识别密钥都放在这个 App Group 下：
/// - 自动填充扩展要和主 App 共享密码库，只能通过 App Group；
/// - 默认的钥匙串访问组按 Team ID 划分，Team ID 变了就读不到；App Group 的 ID
///   和 Team ID 无关。
const iosAppGroupId = 'group.com.asen.password';

/// 数据库文件名。附属文件在它后面加后缀，见 [vaultDatabaseFileSuffixes]。
const vaultDatabaseFileName = 'vault.db';

/// 数据库主文件和所有附属文件的后缀：SQLite 的 WAL/SHM/journal、密钥记录
/// （salt 和验证块，也是修改主密码的恢复记录）和快照、明文库转换的临时文件、
/// 解锁失败记录、自动填充选项。搬迁目录时要整组一起搬。
const vaultDatabaseFileSuffixes = [
  '',
  '-wal',
  '-shm',
  '-journal',
  '.change',
  '.change.tmp',
  '.enc.tmp',
  '.bak',
  '.bak.tmp',
  unlockThrottleFileSuffix,
  '$unlockThrottleFileSuffix.tmp',
  autofillOptionsFileSuffix,
  '$autofillOptionsFileSuffix.tmp',
];

/// 解锁失败记录的后缀（`vault.db.throttle`），读写见 unlock_throttle_store.dart。
const unlockThrottleFileSuffix = '.throttle';

/// 自动填充选项的后缀（`vault.db.autofill`），读写见 autofill_options_store.dart。
const autofillOptionsFileSuffix = '.autofill';

/// 自定义图标目录名。
const customIconsDirName = 'custom_icons';

/// 搬到 App Group 后在旧目录留下的标记文件。
///
/// 放在旧目录而不是 SharedPreferences：iOS 的 UserDefaults 不保证写入马上落盘，
/// 标记丢了的话，App Group 失效时会把空的旧目录当成密码库目录。
const _movedMarkerName = '.vault_moved_to_app_group';

/// 密码库数据实际所在的位置。
class VaultDataLocation {
  const VaultDataLocation(this.directory, {required this.inAppGroup});

  final Directory directory;

  /// 是否在 App Group 容器里。为 true 时生物识别密钥也存 App Group 访问组。
  final bool inAppGroup;
}

/// App Group 不可用，但数据已经搬进去了。多半是这次构建没带上 App Group 权限
/// （签名账号没注册这个 App Group）。这时不能退回旧目录，否则会把空目录当成密码库。
class AppGroupUnavailableException implements Exception {
  const AppGroupUnavailableException();

  @override
  String toString() =>
      'AppGroupUnavailableException: vault data was moved to $iosAppGroupId, '
      'but this build cannot access the App Group container';
}

Future<VaultDataLocation>? _iosLocation;

/// 测试专用：替换 iOS 判断和 App Group 容器路径。
@visibleForTesting
bool? debugIsIOSOverride;

@visibleForTesting
Future<String?> Function()? debugAppGroupContainerPath;

/// 测试专用：清掉缓存的 iOS 位置。
@visibleForTesting
void debugResetVaultDataLocation() => _iosLocation = null;

/// 密码库数据目录（数据库、自定义图标）。
///
/// 非 iOS 平台就是 Application Support 目录。iOS 上第一次调用时会把旧 Application
/// Support 里的数据搬进 App Group 容器，结果在进程内缓存；必须在打开数据库之前调用，
/// 现有代码都通过它拿路径，自然满足。
Future<VaultDataLocation> vaultDataLocation() async {
  final isIOS = debugIsIOSOverride ?? Platform.isIOS;
  if (!isIOS) {
    return VaultDataLocation(
      await getApplicationSupportDirectory(),
      inAppGroup: false,
    );
  }
  final pending = _iosLocation ??= _resolveIosLocation();
  try {
    return await pending;
  } catch (_) {
    // 失败不缓存，下次调用再试
    if (identical(_iosLocation, pending)) _iosLocation = null;
    rethrow;
  }
}

/// [vaultDataLocation] 的目录。
Future<Directory> vaultDataDirectory() async =>
    (await vaultDataLocation()).directory;

Future<VaultDataLocation> _resolveIosLocation() async {
  final legacy = await getApplicationSupportDirectory();
  final containerPath = await (debugAppGroupContainerPath ??
      () => PathProviderFoundation()
          .getContainerPath(appGroupIdentifier: iosAppGroupId))();
  return resolveVaultDataLocation(
    legacyDir: legacy,
    appGroupContainerPath: containerPath,
  );
}

/// 决定数据目录并在需要时搬迁。
///
/// - App Group 容器可用：搬迁旧目录里的数据，返回容器里的 `Library/Application Support`；
/// - 不可用且从没搬过：继续用旧目录（比如还没在开发者后台注册 App Group 的构建）；
/// - 不可用但已经搬过：抛 [AppGroupUnavailableException]。
@visibleForTesting
Future<VaultDataLocation> resolveVaultDataLocation({
  required Directory legacyDir,
  required String? appGroupContainerPath,
}) async {
  final marker = File(p.join(legacyDir.path, _movedMarkerName));
  if (appGroupContainerPath == null) {
    if (await marker.exists()) throw const AppGroupUnavailableException();
    debugPrint('[Storage] App Group $iosAppGroupId 不可用，继续使用旧目录');
    return VaultDataLocation(legacyDir, inAppGroup: false);
  }

  final groupDir = Directory(
    p.join(appGroupContainerPath, 'Library', 'Application Support'),
  );
  await groupDir.create(recursive: true);
  await moveVaultFiles(from: legacyDir, to: groupDir);
  // 先搬完再写标记：中途崩溃的话下次启动接着搬
  if (!await marker.exists()) {
    await legacyDir.create(recursive: true);
    await marker.writeAsString(groupDir.path, flush: true);
  }
  return VaultDataLocation(groupDir, inAppGroup: true);
}

/// 把数据库整组文件和自定义图标从 [from] 搬到 [to]。
///
/// 可重复执行：已经搬过的文件在 [from] 里不存在，直接跳过。目标位置已有同名文件时
/// 不覆盖也不删除源文件，只记日志，保证任何情况下都不丢数据。
@visibleForTesting
Future<void> moveVaultFiles({
  required Directory from,
  required Directory to,
}) async {
  if (p.equals(from.path, to.path)) return;
  if (!await from.exists()) return;

  for (final suffix in vaultDatabaseFileSuffixes) {
    final name = '$vaultDatabaseFileName$suffix';
    await _moveFile(File(p.join(from.path, name)), p.join(to.path, name));
  }

  final iconsFrom = Directory(p.join(from.path, customIconsDirName));
  if (await iconsFrom.exists()) {
    final iconsTo = Directory(p.join(to.path, customIconsDirName));
    await iconsTo.create(recursive: true);
    await for (final entity in iconsFrom.list(followLinks: false)) {
      if (entity is! File) continue;
      await _moveFile(entity, p.join(iconsTo.path, p.basename(entity.path)));
    }
    if (await iconsFrom.list().isEmpty) await iconsFrom.delete();
  }
}

Future<void> _moveFile(File source, String targetPath) async {
  if (!await source.exists()) return;
  if (await File(targetPath).exists()) {
    debugPrint('[Storage] 目标已存在，保留源文件不动：${source.path}');
    return;
  }
  try {
    // App 沙盒和 App Group 容器在同一个卷上，rename 是原子的
    await source.rename(targetPath);
  } on FileSystemException {
    // 不在同一个卷时退回复制：先写临时文件并落盘，rename 到位后再删源文件
    final tmp = File('$targetPath.moving');
    await source.copy(tmp.path);
    final raf = await tmp.open(mode: FileMode.append);
    try {
      await raf.flush();
    } finally {
      await raf.close();
    }
    await tmp.rename(targetPath);
    await source.delete();
  }
}
