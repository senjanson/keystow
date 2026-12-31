import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 备份目标：本地目录（含 iOS 选的文件夹、Android 公共目录）和两个云端。
enum BackupTarget { local, iCloud, googleDrive }

/// 一次备份里某个目标的结果。
enum BackupTargetOutcome {
  /// 写入成功。
  success,

  /// 写入失败。
  failed,

  /// 内容和上次成功写入的一样，没有再写。
  upToDate,

  /// 这个目标没有启用（例如 iOS 只开了 iCloud、没选文件夹；或者没开云备份）。
  notConfigured,
}

/// 一次备份（自动或“立即备份”）的结果。没列出的目标就是没启用。
class BackupRunResult {
  final Map<BackupTarget, BackupTargetOutcome> outcomes;

  const BackupRunResult(this.outcomes);

  /// 一个目标都没有启用（iOS 还没完成配置），什么也没做。
  static const notConfigured = BackupRunResult({});

  /// 备份没能进行（生成失败、会话中途被锁定等），全都算失败。
  static const failedAll = BackupRunResult({
    BackupTarget.local: BackupTargetOutcome.failed,
    BackupTarget.iCloud: BackupTargetOutcome.failed,
    BackupTarget.googleDrive: BackupTargetOutcome.failed,
  });

  BackupTargetOutcome of(BackupTarget target) =>
      outcomes[target] ?? BackupTargetOutcome.notConfigured;

  BackupTargetOutcome get local => of(BackupTarget.local);
  BackupTargetOutcome get iCloud => of(BackupTarget.iCloud);
  BackupTargetOutcome get googleDrive => of(BackupTarget.googleDrive);

  /// 启用了的目标。
  List<BackupTarget> get configured => [
        for (final t in BackupTarget.values)
          if (of(t) != BackupTargetOutcome.notConfigured) t,
      ];

  List<BackupTarget> get failed => [
        for (final t in BackupTarget.values)
          if (of(t) == BackupTargetOutcome.failed) t,
      ];

  bool get anyFailed => failed.isNotEmpty;

  bool get nothingConfigured => configured.isEmpty;

  /// 所有启用的目标都已经有当前内容的备份。
  bool get ok => !anyFailed && !nothingConfigured;

  /// 这次确实写了新备份。
  bool get wroteAnything =>
      outcomes.values.contains(BackupTargetOutcome.success);

  /// 内容没变，所有启用的目标都不需要再写。
  bool get upToDate => ok && !wroteAnything;

  @override
  String toString() => 'BackupRunResult($outcomes)';
}

/// 某个目标的备份状态。
class BackupTargetStatus {
  /// 上次成功写入的时间。
  final DateTime? lastSuccessAt;

  /// 从上次成功以来连续失败的次数。
  final int consecutiveFailures;

  const BackupTargetStatus({this.lastSuccessAt, this.consecutiveFailures = 0});

  bool get lastFailed => consecutiveFailures > 0;
}

/// 各个目标的备份状态。
class BackupStatus {
  final Map<BackupTarget, BackupTargetStatus> targets;

  /// iCloud 空间不足是从什么时候开始的，没有这个问题时为 null。写进 iCloud 只代表
  /// 存到了本机，传不上去不算失败，要单独记。
  final DateTime? iCloudFullSince;

  const BackupStatus([this.targets = const {}, this.iCloudFullSince]);

  BackupTargetStatus of(BackupTarget target) =>
      targets[target] ?? const BackupTargetStatus();

  BackupTargetStatus get local => of(BackupTarget.local);
  BackupTargetStatus get iCloud => of(BackupTarget.iCloud);
  BackupTargetStatus get googleDrive => of(BackupTarget.googleDrive);

  /// 上次备份失败的目标。
  List<BackupTarget> get failing => [
        for (final t in BackupTarget.values)
          if (of(t).lastFailed) t,
      ];
}

/// 备份状态的持久化（SharedPreferences）。
///
/// 每个目标分开记：成功时间、连续失败次数、上次成功写入的内容指纹。指纹用来
/// 判断“内容没变就不写新备份”：它是加密前内容的 HMAC，备份文件每次加密的字节
/// 都不一样，不能拿来比。
class BackupStatusStore {
  BackupStatusStore._();

  /// 旧版本只有这一个布尔值。继续写它，降级回旧版本时设置页的提示还对。
  static const legacyLastFailedKey = 'auto_backup_last_failed';

  /// 旧版本两个云端合记在 `cloud` 下，那时只有 iCloud 能用，所以归 iCloud。
  static String _keyName(BackupTarget t) => switch (t) {
        BackupTarget.local => 'local',
        BackupTarget.iCloud => 'cloud',
        BackupTarget.googleDrive => 'gdrive',
      };

  static String _successKey(BackupTarget t) =>
      'backup_${_keyName(t)}_last_success';
  static String _failCountKey(BackupTarget t) =>
      'backup_${_keyName(t)}_fail_count';
  static String _fingerprintKey(BackupTarget t) =>
      'backup_${_keyName(t)}_fingerprint';
  static String _lastFileKey(BackupTarget t) =>
      'backup_${_keyName(t)}_last_file';

  static const _iCloudFullSinceKey = 'backup_cloud_full_since';

  static bool _anyFailCount(SharedPreferences prefs) =>
      BackupTarget.values.any((t) => (prefs.getInt(_failCountKey(t)) ?? 0) > 0);

  /// 状态每变一次加一。设置页和首页据此刷新。
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static Future<BackupStatus> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      BackupTargetStatus readTarget(BackupTarget t) {
        final ms = prefs.getInt(_successKey(t));
        return BackupTargetStatus(
          lastSuccessAt:
              ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms),
          consecutiveFailures: prefs.getInt(_failCountKey(t)) ?? 0,
        );
      }

      final targets = {for (final t in BackupTarget.values) t: readTarget(t)};
      // 升级前最后一次失败只记在旧的布尔值里，没法分清是哪个目标，算在本地上
      if (!targets.values.any((t) => t.lastFailed) &&
          (prefs.getBool(legacyLastFailedKey) ?? false)) {
        targets[BackupTarget.local] = BackupTargetStatus(
          lastSuccessAt: targets[BackupTarget.local]?.lastSuccessAt,
          consecutiveFailures: 1,
        );
      }
      final fullSince = prefs.getInt(_iCloudFullSinceKey);
      return BackupStatus(
        targets,
        fullSince == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(fullSince),
      );
    } catch (e) {
      debugPrint('[BackupStatus] 读取失败: ${e.runtimeType}');
      return const BackupStatus();
    }
  }

  static Future<String?> fingerprint(BackupTarget target) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_fingerprintKey(target));
    } catch (_) {
      return null;
    }
  }

  /// 上次成功写入的备份文件名。指纹只说明这份内容备份过，文件还在不在要拿
  /// 这个名字去备份目录里核对。旧版本没记，返回 null。
  static Future<String?> lastFileName(BackupTarget target) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_lastFileKey(target));
    } catch (_) {
      return null;
    }
  }

  /// 换了备份目录、开关了云备份或换了账号后调用：新位置还没有当前内容的备份，
  /// 下次不能因为内容没变就跳过。
  static Future<void> invalidate(BackupTarget target) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_fingerprintKey(target));
      await prefs.remove(_lastFileKey(target));
    } catch (e) {
      debugPrint('[BackupStatus] 清除指纹失败: ${e.runtimeType}');
    }
  }

  /// 记下一个目标的结果。[upToDate] 和 [notConfigured] 不改变状态。
  static Future<void> record(
    BackupTarget target,
    BackupTargetOutcome outcome, {
    String? fingerprint,
    String? fileName,
    DateTime? now,
  }) async {
    if (outcome == BackupTargetOutcome.upToDate ||
        outcome == BackupTargetOutcome.notConfigured) {
      return;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      if (outcome == BackupTargetOutcome.success) {
        await prefs.setInt(
          _successKey(target),
          (now ?? DateTime.now()).millisecondsSinceEpoch,
        );
        await prefs.setInt(_failCountKey(target), 0);
        if (fingerprint != null) {
          await prefs.setString(_fingerprintKey(target), fingerprint);
        }
        if (fileName != null) {
          await prefs.setString(_lastFileKey(target), fileName);
        }
      } else {
        await prefs.setInt(
          _failCountKey(target),
          (prefs.getInt(_failCountKey(target)) ?? 0) + 1,
        );
      }
      await prefs.setBool(legacyLastFailedKey, _anyFailCount(prefs));
    } catch (e, st) {
      debugPrint('[BackupStatus] 记录备份结果失败: $e\n$st');
    }
    revision.value++;
  }

  /// 记下 iCloud 空间不足。已经记过的不改，这样才知道持续了多久。
  static Future<void> markICloudFull({DateTime? now}) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey(_iCloudFullSinceKey)) return;
    await prefs.setInt(
      _iCloudFullSinceKey,
      (now ?? DateTime.now()).millisecondsSinceEpoch,
    );
    revision.value++;
  }

  static Future<void> clearICloudFull() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_iCloudFullSinceKey)) return;
    await prefs.remove(_iCloudFullSinceKey);
    revision.value++;
  }

  /// 关掉某个云备份后，它之前的失败次数不再有意义，不能一直在首页提示。
  static Future<void> clear(BackupTarget target) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_failCountKey(target));
      await prefs.remove(_fingerprintKey(target));
      await prefs.remove(_lastFileKey(target));
      if (target == BackupTarget.iCloud) await prefs.remove(_iCloudFullSinceKey);
      await prefs.setBool(legacyLastFailedKey, _anyFailCount(prefs));
    } catch (e) {
      debugPrint('[BackupStatus] 清除状态失败: ${e.runtimeType}');
    }
    revision.value++;
  }
}
