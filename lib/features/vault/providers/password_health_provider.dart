import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/password_health.dart';
import '../domain/vault_item_model.dart';
import 'vault_providers.dart';

/// 密码健康汇总：健康页和首页提醒位共用。
///
/// 扫描要解密所有登录条目，所以只在登录条目的 `(id, updatedAt)` 集合变化时重扫。
/// 「记录使用」只改 `lastUsedAt`，也会让 [vaultListProvider] 发出新列表，但不会触发重扫。
/// 状态里只留条目和分组，不留密码明文。
final passwordHealthReportProvider =
    FutureProvider<PasswordHealthReport>((ref) async {
  final repo = ref.watch(vaultRepositoryProvider);
  if (repo == null) return PasswordHealthReport.empty;

  final snapshot = await ref.watch(
    vaultListProvider.selectAsync(_LoginSnapshot.from),
  );
  final loginItems = snapshot.items;

  final unreadableIds = <String>{};
  final details = await Future.wait(
    loginItems.map((item) async {
      try {
        return await repo.getDetail(item.id);
      } catch (e) {
        // 只记异常类型：jsonDecode 的 FormatException 文本会带上解密后的内容
        debugPrint('Health report skipped ${item.id}: ${e.runtimeType}');
        unreadableIds.add(item.id);
        return null;
      }
    }),
  );

  // 只把“弱”算问题，“一般”不算：和详情页的强度标签一致
  final health = analyzePasswords([
    for (var i = 0; i < loginItems.length; i++)
      (loginItems[i], details[i]?.loginData?.password),
  ]);

  return PasswordHealthReport(
    weak: health.weak,
    reusedGroups: health.reusedGroups,
    unreadable: loginItems.where((i) => unreadableIds.contains(i.id)).toList(),
    total: loginItems.length,
  );
});

/// 登录条目快照：相等性只看 `(id, updatedAt)`，用来决定要不要重扫。
class _LoginSnapshot {
  final List<VaultItemModel> items;
  final List<(String, int)> _keys;

  _LoginSnapshot(this.items)
      : _keys = [for (final i in items) (i.id, i.updatedAt)];

  static _LoginSnapshot from(List<VaultItemModel> all) => _LoginSnapshot(
        all.where((i) => i.type == VaultItemType.login).toList(),
      );

  @override
  bool operator ==(Object other) =>
      other is _LoginSnapshot && listEquals(other._keys, _keys);

  @override
  int get hashCode => Object.hashAll(_keys);
}

class PasswordHealthReport {
  final List<VaultItemModel> weak;

  /// 按密码分组的重复使用条目，每组用的是同一个密码
  final List<List<VaultItemModel>> reusedGroups;

  /// 解密或解析失败的条目。它们的密码没检查过，不能算作健康。
  final List<VaultItemModel> unreadable;
  final int total;

  static const empty = PasswordHealthReport(
    weak: [],
    reusedGroups: [],
    unreadable: [],
    total: 0,
  );

  List<VaultItemModel> get duplicate => [for (final g in reusedGroups) ...g];

  const PasswordHealthReport({
    required this.weak,
    required this.reusedGroups,
    required this.unreadable,
    required this.total,
  });

  /// 去重：同时为弱密码和重复密码的条目只计一次
  int get totalIssues {
    final ids = <String>{};
    for (final i in weak) {
      ids.add(i.id);
    }
    for (final i in duplicate) {
      ids.add(i.id);
    }
    for (final i in unreadable) {
      ids.add(i.id);
    }
    return ids.length;
  }

  /// 简化评分：满分 100，每个问题扣 (100/total) 分（封顶）
  int get score {
    if (total == 0) return 100;
    final ratio = totalIssues / total;
    final rounded = (100 * (1 - ratio)).clamp(0, 100).round();
    // 条目多时一两个问题会被四舍五入掉；有问题就不能显示满分
    return totalIssues > 0 && rounded == 100 ? 99 : rounded;
  }
}
