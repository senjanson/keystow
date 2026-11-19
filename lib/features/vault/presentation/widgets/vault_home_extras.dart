import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/glass.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../settings/providers/backup_health_provider.dart';
import '../../domain/vault_item_model.dart';
import '../../providers/password_health_provider.dart';
import '../../providers/vault_providers.dart';
import 'vault_item_icon.dart';

/// 首页列表上方的附加块：提醒卡片（备份失败 / 密码健康）和「最近使用」横排。
///
/// 两个组件都自带左右 [kHPadding] 和底部 12 间距，不可见时返回
/// `SizedBox.shrink()`，不占任何空间。

/// 提醒卡片里一行的最小高度
const double _kAlertRowMinHeight = 44;

/// 「最近使用」至少有这么多条才显示
const int _kRecentMinCount = 3;

/// 「最近使用」最多显示的条数
const int _kRecentMaxCount = 6;

/// 「最近使用」每项的宽度
const double _kRecentItemWidth = 68;

/// 「最近使用」图标边长
const double _kRecentIconSize = 40;

// ── 备份连续失败的提示（B6） ──────────────────────────────────────────
/// 本地或云端备份连续失败达到阈值时提示，点一下去设置页查看。
///
/// 作为 [VaultAlertCard] 里的一行使用；条件不满足时返回 `SizedBox.shrink()`。
class BackupAlertBanner extends ConsumerWidget {
  const BackupAlertBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(backupHealthProvider);
    if (!health.needsAttention) return const SizedBox.shrink();
    final loc = AppLocalizations.of(context);
    return _AlertRow(
      icon: Icons.warning_amber_rounded,
      iconColor: context.skin.warning,
      text: loc.vaultListBackupFailingBanner(health.consecutiveFailures),
      onTap: () => context.push('/settings'),
    );
  }
}

// ── 首页提醒卡片 ──────────────────────────────────────────────────────
/// 一张卡片最多两行：备份连续失败、密码健康问题（弱密码 / 重复密码）。
///
/// 健康报告只取已有结果，加载中或出错时不显示那一行，不阻塞首页。
/// 两行都没有时整张卡不显示。
class VaultAlertCard extends ConsumerWidget {
  const VaultAlertCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showBackup = ref.watch(backupHealthProvider).needsAttention;
    final report = ref.watch(passwordHealthReportProvider).valueOrNull;
    final weakCount = report?.weak.length ?? 0;
    final reusedCount = report?.reusedGroups.length ?? 0;
    final showHealth = weakCount > 0 || reusedCount > 0;
    if (!showBackup && !showHealth) return const SizedBox.shrink();

    final skin = context.skin;
    final loc = AppLocalizations.of(context);
    final rows = <Widget>[
      if (showBackup) const BackupAlertBanner(),
      if (showHealth)
        _AlertRow(
          icon: Icons.gpp_maybe_outlined,
          iconColor: skin.warning,
          text: [
            if (weakCount > 0) loc.vaultListHealthWeak(weakCount),
            if (reusedCount > 0) loc.vaultListHealthReused(reusedCount),
          ].join(' · '),
          onTap: () => context.push('/health'),
        ),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 0.5,
                  thickness: 0.5,
                  indent: 40,
                  color: skin.divider,
                ),
              rows[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// 提醒卡片里的一行：状态图标 + 文字 + 箭头，整行可点。
class _AlertRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String text;
  final VoidCallback onTap;

  const _AlertRow({
    required this.icon,
    required this.iconColor,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Semantics(
      button: true,
      // 卡片本身没有 Material，水波纹要画在这一层才看得见
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _kAlertRowMinHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Icon(icon, size: 18, color: iconColor),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: skin.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: skin.textDisabled,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── 最近使用 ─────────────────────────────────────────────────────────
/// 按最近使用时间倒序显示最多 6 个条目，横向滚动，点一下进详情。
///
/// 用过的条目不足 3 个时不显示。
class VaultRecentlyUsedRow extends ConsumerWidget {
  const VaultRecentlyUsedRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(vaultListProvider).valueOrNull ?? const [];
    final recent = items
        .where((e) => e.lastUsedAt != null && e.deletedAt == null)
        .toList()
      ..sort((a, b) => b.lastUsedAt!.compareTo(a.lastUsedAt!));
    if (recent.length < _kRecentMinCount) return const SizedBox.shrink();
    final shown = recent.take(_kRecentMaxCount).toList();

    final skin = context.skin;
    final loc = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            // 和首页分组标题左边对齐
            padding:
                const EdgeInsets.fromLTRB(kHPadding + 2, 0, kHPadding + 2, 8),
            child: Text(
              loc.vaultListRecentlyUsed,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: skin.textTertiary,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: kHPadding),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < shown.length; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  _RecentItem(item: shown[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentItem extends StatelessWidget {
  final VaultItemModel item;

  const _RecentItem({required this.item});

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return GlassTapTarget(
      label: item.title,
      onTap: () => context.push('/vault/${item.id}'),
      child: SizedBox(
        width: _kRecentItemWidth,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              VaultItemIcon(
                iconType: item.iconType,
                iconValue: item.iconValue,
                itemType: item.type,
                size: _kRecentIconSize,
              ),
              const SizedBox(height: 6),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: skin.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
