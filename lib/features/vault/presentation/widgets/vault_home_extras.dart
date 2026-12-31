import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/layout/duo_layout.dart';
import '../../../../core/theme/glass.dart';
import '../../../../core/theme/keys/key_art.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../settings/providers/backup_health_provider.dart';
import '../../domain/vault_item_model.dart';
import '../../providers/password_health_provider.dart';
import '../../providers/vault_book_provider.dart';
import '../../providers/vault_providers.dart';
import '../../providers/vault_sync_provider.dart';
import 'vault_duo.dart';

/// 首页列表上方的附加块：「最近使用」色板和提醒条（备份失败 / 密码健康）。
///
/// 两个组件都自带左右 [kHPadding] 和底部 [_kGap] 间距，不可见时返回
/// `SizedBox.shrink()`，不占任何空间。

/// 色板之间、色板和提醒条之间的间距
const double _kGap = 10;

/// 提醒条里一行的最小高度
const double _kAlertRowMinHeight = 48;

/// 「最近使用」最多显示的条数
const int _kRecentMaxCount = 3;

/// 小色板的高度；大色板占两行加一个间距
const double _kTileHeight = 116;

/// 设计稿里小色板的宽度，钥匙的横坐标按它给，实际更宽时跟着行尾走
const double _kTileDesignWidth = 176;

/// 条目那把钥匙的颜色。只看条目 id 和图标名，不碰任何保密内容。
KeyPalette vaultKeyPalette(VaultItemModel item) => KeyPalette.of(
      itemId: item.id,
      brandKey: item.iconType == VaultIconType.preset ? item.iconValue : null,
    );

// ── 备份连续失败的提示（B6） ──────────────────────────────────────────
/// 本地或云端备份连续失败达到阈值，或 iCloud 空间不足好几天时提示，点一下去设置页
/// 查看。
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
      icon: Icons.cloud_off_rounded,
      text: health.keepsFailing
          ? loc.vaultListBackupFailingBanner(health.consecutiveFailures)
          : loc.settingsICloudQuotaExceeded,
      onTap: () => context.push('/settings'),
    );
  }
}

// ── 首页提醒条 ────────────────────────────────────────────────────────
/// 最多两行：备份连续失败、密码健康问题（弱密码 / 重复密码）。
///
/// 健康报告只取已有结果，加载中或出错时不显示那一行，不阻塞首页。
/// 两行都没有时整块不显示。
class VaultAlertCard extends ConsumerWidget {
  const VaultAlertCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showBackup = ref.watch(backupHealthProvider).needsAttention;
    final report = ref.watch(passwordHealthReportProvider).valueOrNull;
    final weakCount = report?.weak.length ?? 0;
    final reusedCount = report?.reusedGroups.length ?? 0;
    final showHealth = weakCount > 0 || reusedCount > 0;
    final conflicts = ref.watch(vaultSyncStateProvider)?.conflicts ?? 0;
    if (!showBackup && !showHealth && conflicts == 0) {
      return const SizedBox.shrink();
    }

    final skin = context.skin;
    final loc = AppLocalizations.of(context);
    final rows = <Widget>[
      if (conflicts > 0)
        _AlertRow(
          icon: Icons.swap_vert_rounded,
          text: loc.syncConflictsBanner(conflicts),
          onTap: () => context.push('/conflicts'),
        ),
      if (showBackup) const BackupAlertBanner(),
      if (showHealth)
        _AlertRow(
          icon: Icons.error_outline_rounded,
          text: [
            if (weakCount > 0) loc.vaultListHealthWeak(weakCount),
            if (reusedCount > 0) loc.vaultListHealthReused(reusedCount),
          ].join(' · '),
          onTap: () => context.push('/health'),
        ),
    ];
    return Padding(
      padding: VaultHomeMetrics.of(context).insets(bottom: _kGap),
      child: Material(
        color: skin.noticeFill,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, row) in rows.indexed) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: 16,
                  endIndent: 16,
                  color: skin.onNoticeFill.withValues(alpha: .14),
                ),
              row,
            ],
          ],
        ),
      ),
    );
  }
}

/// 提醒条里的一行：图标 + 文字 + 箭头，整行可点。文字放不下就折行，不截断。
class _AlertRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const _AlertRow({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ink = context.skin.onNoticeFill;
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _kAlertRowMinHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: ink),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      text,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.4,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.chevron_right_rounded, size: 22, color: ink),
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
/// 最近用过的条目，最多 3 块色板，点一下进详情。
///
/// 3 个：左边一块占两行，右边上下两块；2 个：并排两块；1 个：一整条；没有就不显示。
class VaultRecentlyUsedRow extends ConsumerWidget {
  const VaultRecentlyUsedRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(vaultListProvider).valueOrNull ?? const [];
    final recent = items
        .where((e) => e.lastUsedAt != null && e.deletedAt == null)
        .toList()
      ..sort((a, b) => b.lastUsedAt!.compareTo(a.lastUsedAt!));
    if (recent.isEmpty) return const SizedBox.shrink();
    final shown = recent.take(_kRecentMaxCount).toList();

    // 系统字号调大时色板跟着长高、钥匙跟着下移，文字不会压到钥匙上
    final scaler = MediaQuery.textScalerOf(context);
    final extra = (scaler.scale(48) - 48).clamp(0.0, 200.0);
    final height = _kTileHeight + extra;

    final topPose = KeyPose(143, 74 + extra, 42, .56);
    // 比设计稿小一点、靠下一点：时间文字比稿子里的“今天”长
    final bottomPose = KeyPose(133, 71 + extra, 62, .66);

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: AppLocalizations.of(context).vaultListRecentlyUsed,
      child: Padding(
        padding: VaultHomeMetrics.of(context).insets(bottom: _kGap),
        child: LayoutBuilder(builder: (context, c) {
          final duo = DuoLayout.of(context);
          if (duo.isDuo) return _duoTiles(shown, c.maxWidth, extra, duo.isTall);
          final half = (c.maxWidth - _kGap) / 2;
          return switch (shown) {
            [final only] => _RecentTile(
                item: only,
                size: Size(c.maxWidth, height + 8),
                designWidth: 362,
                pose: KeyPose(276, 56 + extra, 62, .8),
                titleSize: 24,
              ),
            [final a, final b] => Row(
                children: [
                  _RecentTile(
                    item: a,
                    size: Size(half, height),
                    pose: topPose,
                  ),
                  const SizedBox(width: _kGap),
                  _RecentTile(
                    item: b,
                    size: Size(half, height),
                    pose: bottomPose,
                  ),
                ],
              ),
            _ => Row(
                children: [
                  _RecentTile(
                    item: shown[0],
                    size: Size(half, height * 2 + _kGap),
                    pose: KeyPose(98, 128 + extra, -38, .98),
                  ),
                  const SizedBox(width: _kGap),
                  Column(
                    children: [
                      _RecentTile(
                        item: shown[1],
                        size: Size(half, height),
                        pose: topPose,
                      ),
                      const SizedBox(height: _kGap),
                      _RecentTile(
                        item: shown[2],
                        size: Size(half, height),
                        pose: bottomPose,
                      ),
                    ],
                  ),
                ],
              ),
          };
        }),
      ),
    );
  }

  /// Duo 上并排一行：合上时屏幕矮，只写名字；展开竖放时第一块宽一些。
  Widget _duoTiles(
    List<VaultItemModel> shown,
    double width,
    double extra,
    bool tall,
  ) {
    final gap = tall ? 12.0 : 8.0;
    final flex = [
      for (var i = 0; i < shown.length; i++) tall && i == 0 ? 1.25 : 1.0,
    ];
    final unit =
        (width - gap * (shown.length - 1)) / flex.reduce((a, b) => a + b);
    return Row(
      children: [
        for (final (i, item) in shown.indexed) ...[
          if (i > 0) SizedBox(width: gap),
          _RecentTile(
            item: item,
            size: Size(unit * flex[i], (tall ? 232 : 124) + extra),
            designWidth: !tall
                ? 113
                : i == 0
                    ? 236
                    : 182,
            pose: !tall
                ? KeyPose(66, 72 + extra, -38, .55)
                : i == 0
                    ? KeyPose(132, 120 + extra, -38, 1)
                    : KeyPose(100, 126 + extra, -38, .9),
            titleSize: tall ? 21 : 18,
            showTime: tall,
            radius: tall ? 28 : 24,
          ),
        ],
      ],
    );
  }
}

/// 一块色板：左上角名字和一行小字，钥匙伸出边缘的部分被圆角裁掉。
class _RecentTile extends ConsumerWidget {
  final VaultItemModel item;
  final Size size;
  final KeyPose pose;
  final double designWidth;
  final double titleSize;
  final bool showTime;
  final double radius;

  const _RecentTile({
    required this.item,
    required this.size,
    required this.pose,
    this.designWidth = _kTileDesignWidth,
    this.titleSize = 19,
    this.showTime = true,
    this.radius = 26,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = vaultKeyPalette(item);
    final sub = _subtitle(context);
    return GlassTapTarget(
      label: item.title,
      onTap: () => openVaultItem(context, ref, item.id),
      child: Container(
        width: size.width,
        height: size.height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: palette.ground,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: Stack(
          children: [
            KeyArt(
              shape: KeyShape.forId(item.id),
              palette: palette,
              size: size,
              pose: KeyPose(
                pose.x + size.width - designWidth,
                pose.y,
                pose.angle,
                pose.scale,
              ),
              shadowOpacity: palette.isDark ? .3 : .16,
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 12, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FitTitle(
                    item.title,
                    style: context.userTitle(
                      titleSize,
                      height: 1.26,
                      color: palette.ink,
                    ),
                  ),
                  if (showTime) ...[
                    const SizedBox(height: 1),
                    ConstrainedBox(
                      // 小字只到钥匙柄之前
                      constraints: BoxConstraints(maxWidth: size.width * .5),
                      // 时间文字放不下时缩小，不截断
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          sub,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.38,
                            fontWeight: FontWeight.w600,
                            color: palette.ink.withValues(alpha: .82),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 银行卡显示副标题（尾号），其他条目显示上次使用的时间。
  String _subtitle(BuildContext context) {
    if (item.type == VaultItemType.card && item.subtitle != null) {
      return item.subtitle!;
    }
    return vaultLastUsedText(context, item.lastUsedAt!);
  }
}

/// 上次使用的时间：一天内说多久以前，再早写日期。
String vaultLastUsedText(BuildContext context, int lastUsedAt) {
  final loc = AppLocalizations.of(context);
  final used = DateTime.fromMillisecondsSinceEpoch(lastUsedAt);
  final diff = DateTime.now().difference(used);
  if (diff.inMinutes < 1) return loc.vaultDetailTimeJustNow;
  if (diff.inHours < 1) return loc.vaultDetailTimeMinutesAgo(diff.inMinutes);
  if (diff.inDays < 1) return loc.vaultDetailTimeHoursAgo(diff.inHours);
  final m = MaterialLocalizations.of(context);
  return diff.inDays < 365
      ? m.formatShortMonthDay(used)
      : m.formatCompactDate(used);
}
