import 'vault_id.dart';

/// 自动备份的文件名和轮转规则（A3 / B11）。
///
/// 文件名：`pv_auto_u<UTC 时间戳>-<序号>_<库 ID>.pvbak`，例如
/// `pv_auto_u2026-04-10T12-30-45-123-0001_0123456789ab.pvbak`。
/// - 时间戳在库 ID 前面：同一个目录里不管哪个库、哪个版本写的，按文件名排序都是
///   时间顺序，旧版本 App 的轮转（只按文件名排序）不会因为新命名先删我们的文件。
/// - 库 ID 区分同一个目录里不同密码库写的备份：轮转只删本库的文件。
///
/// 旧命名（`pv_auto_u<时间戳>.pvbak`、更早的本地时间 `pv_auto_<时间戳>.pvbak`）
/// 不带 ID，分不清是哪个库写的，轮转一律不删。
///
/// 保留规则（Dart、Android、iOS 三处必须一致）：
/// - 最近 [kKeepRecentBackups] 份；
/// - 再加最近 [kKeepDailyBackupDays] 个有备份的日子（按文件名里的 UTC 日期）
///   各自最新的一份；
/// - 刚写入的那一份永远不删：系统时间回拨后它的时间戳比已有的旧，不排除的话
///   写完就被当成最旧的删掉。
///
/// “最近 7 个有备份的日子”包含了“最近 7 天里每天一份”：日历窗口里的日子都在其中，
/// 隔了很久才再改数据时也不会把之前每天的备份一下删光。最多保留 3 + 7 份。
const int kKeepRecentBackups = 3;
const int kKeepDailyBackupDays = 7;

const String kAutoBackupPrefix = 'pv_auto_';
const String kBackupExtension = '.pvbak';

/// 新命名：时间戳 + 库 ID。
final RegExp _ownName = RegExp(
  r'^pv_auto_u(\d{4})-(\d{2})-(\d{2})T(\d{2})-(\d{2})-(\d{2})-(\d{3})-\d{4}'
  r'_([0-9a-f]{12})\.pvbak$',
);

/// 上一版：UTC 时间戳，不带库 ID。
final RegExp _legacyUtcName = RegExp(
  r'^pv_auto_u(\d{4})-(\d{2})-(\d{2})T(\d{2})-(\d{2})-(\d{2})-(\d{3})-\d{4}\.pvbak$',
);

/// 更早的版本：本地时间，不带库 ID。
final RegExp _legacyLocalName = RegExp(
  r'^pv_auto_(\d{4})-(\d{2})-(\d{2})T(\d{2})-(\d{2})-(\d{2})(?:-(\d{3}))?(?:-\d+)?\.pvbak$',
);

String _pad(int v, int width) => v.toString().padLeft(width, '0');

/// 生成自动备份文件名。[utc] 必须是 UTC 时间，[seq] 取 0..9999。
String autoBackupFileName(DateTime utc, int seq, String vaultId) {
  assert(utc.isUtc);
  assert(vaultIdPattern.hasMatch(vaultId));
  final ts = '${_pad(utc.year, 4)}-${_pad(utc.month, 2)}-${_pad(utc.day, 2)}'
      'T${_pad(utc.hour, 2)}-${_pad(utc.minute, 2)}-${_pad(utc.second, 2)}'
      '-${_pad(utc.millisecond, 3)}-${_pad(seq % 10000, 4)}';
  return '${kAutoBackupPrefix}u${ts}_$vaultId$kBackupExtension';
}

/// 从文件名里解析出的信息，供恢复列表显示和轮转判断。
class AutoBackupName {
  /// 写入时间。旧的本地时间命名按本地时间解析。
  final DateTime time;

  /// 写入它的库；旧命名为 null。
  final String? vaultId;

  const AutoBackupName(this.time, this.vaultId);

  static AutoBackupName? parse(String name) {
    DateTime build(RegExpMatch m, {required bool utc}) {
      final parts = [
        for (var i = 1; i <= 7; i++) int.tryParse(m[i] ?? '') ?? 0
      ];
      return utc
          ? DateTime.utc(parts[0], parts[1], parts[2], parts[3], parts[4],
              parts[5], parts[6])
          : DateTime(parts[0], parts[1], parts[2], parts[3], parts[4], parts[5],
              parts[6]);
    }

    final own = _ownName.firstMatch(name);
    if (own != null) return AutoBackupName(build(own, utc: true), own[8]);
    final utc = _legacyUtcName.firstMatch(name);
    if (utc != null) return AutoBackupName(build(utc, utc: true), null);
    final local = _legacyLocalName.firstMatch(name);
    if (local != null) return AutoBackupName(build(local, utc: false), null);
    return null;
  }
}

/// 文件名是不是 [vaultId] 这个库按新命名写的自动备份。
bool isOwnAutoBackup(String name, String vaultId) {
  final m = _ownName.firstMatch(name);
  return m != null && m[8] == vaultId;
}

/// 按保留规则挑出要删除的文件名。
///
/// 只考虑 [vaultId] 这个库按新命名写的文件，其他文件原样保留；[justWritten]
/// （刚写入的那一份）永远不删；云端列表有延迟、[names] 里还没有它时，也算进保留
/// 份数。[vaultId] 不合法时什么都不删。
List<String> selectBackupsToDelete(
  Iterable<String> names, {
  required String vaultId,
  String? justWritten,
}) {
  if (!vaultIdPattern.hasMatch(vaultId)) return const [];
  final own = {...names, if (justWritten != null) justWritten}
      .where((n) => isOwnAutoBackup(n, vaultId))
      .toList()
    // 时间戳定长，文件名排序就是时间顺序；最新的在前
    ..sort((a, b) => b.compareTo(a));

  final keep = <String>{...own.take(kKeepRecentBackups)};
  final days = <String>{};
  for (final name in own) {
    // pv_auto_u 之后的 10 个字符是 UTC 日期 yyyy-MM-dd
    final day = name.substring(9, 19);
    if (days.contains(day)) continue;
    if (days.length >= kKeepDailyBackupDays) break;
    days.add(day);
    keep.add(name);
  }
  if (justWritten != null) keep.add(justWritten);
  return [
    for (final name in own)
      if (!keep.contains(name)) name,
  ];
}
