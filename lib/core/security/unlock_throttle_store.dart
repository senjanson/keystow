import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../storage/vault_data_directory.dart';

/// 旧版本把失败次数和截止时间存在 SharedPreferences，升级后只在搬迁时读。
const _legacyFailuresKey = 'vault_unlock_failures';
const _legacyBlockedUntilKey = 'vault_unlock_blocked_until';

/// 连续输错主密码的次数和下次允许尝试的时间。
@immutable
class UnlockThrottleState {
  const UnlockThrottleState({this.failures = 0, this.blockedUntilMs});

  /// 没输错过。
  static const none = UnlockThrottleState();

  final int failures;

  /// 毫秒时间戳，在这之前不能再试；null 表示不用等。
  final int? blockedUntilMs;

  @override
  bool operator ==(Object other) =>
      other is UnlockThrottleState &&
      other.failures == failures &&
      other.blockedUntilMs == blockedUntilMs;

  @override
  int get hashCode => Object.hash(failures, blockedUntilMs);

  @override
  String toString() => 'UnlockThrottleState($failures, $blockedUntilMs)';
}

// 解锁失败记录放在密码库目录下的 `vault.db.throttle`，不放 SharedPreferences：
// iOS 上这个目录在 App Group 容器里，自动填充扩展和主 App 要共用同一份计数，
// 不然在扩展里可以绕过主 App 的等待时间，而扩展读不到主 App 的 UserDefaults。
//
// 内容是 JSON：`{"failures": 6, "blockedUntil": 1765432100000}`，不用等时没有
// `blockedUntil`。扩展（Swift）按同样的格式读写。没输错过时文件不存在。
//
// 写入是整文件原子替换。主 App 和扩展同时写时后写的生效，最多少记一次。

Future<File> _throttleFile() async {
  final dir = await vaultDataDirectory();
  return File(
    p.join(dir.path, '$vaultDatabaseFileName$unlockThrottleFileSuffix'),
  );
}

/// 读取解锁失败记录。
///
/// 第一次读时把旧版本存在 SharedPreferences 里的值搬进文件：先写文件再删旧值，
/// 中途被杀的话下次接着搬；文件已经在了就以文件为准，只清掉没删干净的旧值。
///
/// 不抛异常：文件读不了或内容坏了时退回旧值，旧值也没有就当没输错过，
/// 不能因为这份记录把解锁卡死。
Future<UnlockThrottleState> readUnlockThrottle() async {
  final prefs = await SharedPreferences.getInstance();
  final legacy = _readLegacy(prefs);
  try {
    final file = await _throttleFile();
    if (await file.exists()) {
      final state = _decode(await file.readAsString());
      await _removeLegacyQuietly(prefs);
      return state;
    }
    if (legacy == null) return UnlockThrottleState.none;
    await _writeFile(file, legacy);
    await _removeLegacyQuietly(prefs);
    return legacy;
  } catch (e) {
    debugPrint('Read unlock throttle failed: ${e.runtimeType}');
    return legacy ?? UnlockThrottleState.none;
  }
}

/// 原子地写入解锁失败记录：写临时文件并落盘，再 rename。
Future<void> writeUnlockThrottle(UnlockThrottleState state) async =>
    _writeFile(await _throttleFile(), state);

/// 解锁成功后清零：删掉文件，旧版本留在 SharedPreferences 里的值也一起删。
Future<void> clearUnlockThrottle() async {
  final file = await _throttleFile();
  if (await file.exists()) await file.delete();
  final prefs = await SharedPreferences.getInstance();
  if (_readLegacy(prefs) != null) {
    await prefs.remove(_legacyFailuresKey);
    await prefs.remove(_legacyBlockedUntilKey);
  }
}

Future<void> _writeFile(File file, UnlockThrottleState state) async {
  final tmp = File('${file.path}.tmp');
  await tmp.writeAsString(
    jsonEncode({
      'failures': state.failures,
      if (state.blockedUntilMs != null) 'blockedUntil': state.blockedUntilMs,
    }),
    flush: true,
  );
  await tmp.rename(file.path);
}

UnlockThrottleState _decode(String raw) {
  final json = jsonDecode(raw);
  if (json is! Map) throw const FormatException('not an object');
  // 扩展那边写出来的数字可能带小数点，按 num 读
  final failures = json['failures'];
  final blockedUntil = json['blockedUntil'];
  return UnlockThrottleState(
    failures: failures is num && failures > 0 ? failures.toInt() : 0,
    blockedUntilMs: blockedUntil is num ? blockedUntil.toInt() : null,
  );
}

UnlockThrottleState? _readLegacy(SharedPreferences prefs) {
  final failures = prefs.getInt(_legacyFailuresKey);
  final blockedUntil = prefs.getInt(_legacyBlockedUntilKey);
  if (failures == null && blockedUntil == null) return null;
  return UnlockThrottleState(
    failures: failures ?? 0,
    blockedUntilMs: blockedUntil,
  );
}

Future<void> _removeLegacyQuietly(SharedPreferences prefs) async {
  if (_readLegacy(prefs) == null) return;
  try {
    await prefs.remove(_legacyFailuresKey);
    await prefs.remove(_legacyBlockedUntilKey);
  } catch (e) {
    // 删不掉下次再删，文件已经是准的
    debugPrint('Remove legacy unlock throttle failed: ${e.runtimeType}');
  }
}
