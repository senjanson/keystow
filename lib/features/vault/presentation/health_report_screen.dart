import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/locale/user_error.dart';
import '../../../core/theme/glass.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/password_health.dart';
import '../domain/vault_item_model.dart';
import '../providers/vault_providers.dart';
import 'widgets/vault_item_icon.dart';

// ── Provider ──────────────────────────────────────────────────────────────────

final _healthReportProvider = FutureProvider<_HealthReport>((ref) async {
  final repo = ref.watch(vaultRepositoryProvider);
  if (repo == null) {
    return const _HealthReport(
      weak: [],
      reusedGroups: [],
      unreadable: [],
      total: 0,
    );
  }

  final allItems = await ref.watch(vaultListProvider.future);
  final loginItems =
      allItems.where((i) => i.type == VaultItemType.login).toList();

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

  return _HealthReport(
    weak: health.weak,
    reusedGroups: health.reusedGroups,
    unreadable: loginItems.where((i) => unreadableIds.contains(i.id)).toList(),
    total: loginItems.length,
  );
});

class _HealthReport {
  final List<VaultItemModel> weak;

  /// 按密码分组的重复使用条目，每组用的是同一个密码
  final List<List<VaultItemModel>> reusedGroups;

  /// 解密或解析失败的条目。它们的密码没检查过，不能算作健康。
  final List<VaultItemModel> unreadable;
  final int total;

  List<VaultItemModel> get duplicate => [for (final g in reusedGroups) ...g];

  const _HealthReport({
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

// ── Severity 颜色（与设计稿对齐） ──────────────────────────────────────────

const _sevWeak = Color(0xFFCD8146); // ≈ oklch(0.62 0.12 40)
const _sevWarn = Color(0xFFB59650); // ≈ oklch(0.70 0.08 80)

// ── Screen ────────────────────────────────────────────────────────────────────

class HealthReportScreen extends ConsumerWidget {
  const HealthReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final reportAsync = ref.watch(_healthReportProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // 顶栏
              Padding(
                padding: const EdgeInsets.fromLTRB(kHPadding, 8, kHPadding, 6),
                child: Row(
                  children: [
                    // 作为底部页签打开时没有上一页，不显示返回箭头；占位保留，
                    // 标题才能居中
                    Visibility(
                      visible: GoRouter.maybeOf(context)?.canPop() ??
                          Navigator.canPop(context),
                      maintainSize: true,
                      maintainAnimation: true,
                      maintainState: true,
                      child: GlassIconPill(
                        icon: Icons.arrow_back_rounded,
                        onTap: () {
                          final router = GoRouter.maybeOf(context);
                          if (router != null) {
                            router.pop();
                          } else {
                            Navigator.maybePop(context);
                          }
                        },
                      ),
                    ),
                    const Spacer(),
                    Text(
                      loc.vaultHealthTitle,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: GlassColors.ink,
                      ),
                    ),
                    const Spacer(),
                    GlassIconPill(
                      icon: Icons.refresh_rounded,
                      onTap: () => ref.invalidate(_healthReportProvider),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: reportAsync.when(
                  // 点开条目会记录使用并触发重新扫描，这里切成加载态的话
                  // 列表被卸载，返回时滚动位置就丢了
                  skipLoadingOnReload: true,
                  loading: () => const _LoadingView(),
                  error: (e, st) => Center(
                    child: Text(
                      userErrorMessage(loc, e, st, 'health report'),
                      style: const TextStyle(color: GlassColors.ink55),
                    ),
                  ),
                  data: (report) => _ReportBody(report: report),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: GlassColors.ink,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            loc.vaultHealthScanning,
            style: const TextStyle(fontSize: 12, color: GlassColors.ink45),
          ),
        ],
      ),
    );
  }
}

// ── 主体 ──────────────────────────────────────────────────────────────────────

class _ReportBody extends StatelessWidget {
  final _HealthReport report;
  const _ReportBody({required this.report});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final weakIds = {for (final w in report.weak) w.id};
    final duplicateIds = {for (final d in report.duplicate) d.id};
    final weakOnly = report.weak.where((w) => !duplicateIds.contains(w.id));
    // 读不出的和只是弱密码的放一张卡
    final singles = [
      for (final i in report.unreadable)
        _IssueRow(item: i, kind: loc.vaultHealthKindUnreadable, sev: _sevWeak),
      for (final i in weakOnly)
        _IssueRow(item: i, kind: loc.vaultHealthKindWeak, sev: _sevWeak),
    ];
    // 重复的按密码分组，每组一张卡，看得出谁和谁用了同一个密码
    final groups = [
      for (final group in report.reusedGroups)
        [
          for (final i in group)
            // 既弱又重复的两个问题都要标出来，只标“重复”的话改成不重复后还是弱密码
            if (weakIds.contains(i.id))
              _IssueRow(
                item: i,
                kind:
                    '${loc.vaultHealthKindWeak} · ${loc.vaultHealthKindReused}',
                sev: _sevWeak,
              )
            else
              _IssueRow(
                item: i,
                kind: loc.vaultHealthKindReused,
                sev: _sevWarn,
              ),
        ],
    ];
    final issueCount =
        singles.length + groups.fold<int>(0, (n, g) => n + g.length);

    return ListView(
      // 底部 padding 里有浮动导航栏的高度
      padding: EdgeInsets.fromLTRB(
        0,
        16,
        0,
        MediaQuery.paddingOf(context).bottom + 24,
      ),
      children: [
        _ScoreCard(report: report),
        const SizedBox(height: 16),

        // 统计卡
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: kHPadding),
          child: Row(
            children: [
              Expanded(
                child: _StatChip(
                  count: report.weak.length,
                  label: loc.vaultHealthStatWeak,
                  color: _sevWeak,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatChip(
                  count: report.duplicate.length,
                  label: loc.vaultHealthStatReused,
                  color: _sevWarn,
                ),
              ),
              if (report.unreadable.isNotEmpty) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: _StatChip(
                    count: report.unreadable.length,
                    label: loc.vaultHealthKindUnreadable,
                    color: _sevWeak,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Issues 段落
        Padding(
          padding: const EdgeInsets.fromLTRB(kHPadding + 4, 0, kHPadding + 4, 6),
          child: Row(
            children: [
              Text(
                loc.vaultHealthIssuesSectionLabel.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: GlassColors.ink40,
                  letterSpacing: 0.6,
                ),
              ),
              const Spacer(),
              Text(
                loc.vaultHealthIssuesCount(issueCount),
                style: const TextStyle(
                  fontSize: 10,
                  color: GlassColors.ink35,
                  fontFamily: kMonoFamily,
                ),
              ),
            ],
          ),
        ),

        if (issueCount == 0) const _EmptyIssues(),
        if (singles.isNotEmpty) _IssueCard(rows: singles),
        for (final (gi, group) in groups.indexed) ...[
          Padding(
            padding: EdgeInsets.fromLTRB(
              kHPadding + 4,
              singles.isEmpty && gi == 0 ? 0 : 14,
              kHPadding + 4,
              6,
            ),
            child: Text(
              loc.vaultHealthReusedGroup(group.length),
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: GlassColors.ink45,
              ),
            ),
          ),
          _IssueCard(rows: group),
        ],
      ],
    );
  }
}

class _IssueCard extends StatelessWidget {
  final List<_IssueRow> rows;
  const _IssueCard({required this.rows});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++)
            _IssueTile(row: rows[i], isLast: i == rows.length - 1),
        ],
      ),
    );
  }
}

// ── Score Card：左 donut + 右标题 ─────────────────────────────────────────────

class _ScoreCard extends StatelessWidget {
  final _HealthReport report;
  const _ScoreCard({required this.report});

  String _headline(AppLocalizations loc) {
    if (report.totalIssues == 0) return loc.vaultHealthHeadlineAllClear;
    if (report.score >= 70) return loc.vaultHealthHeadlineGood;
    return loc.vaultHealthHeadlineNeedsAttention;
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            height: 120,
            child: CustomPaint(
              painter: _ScoreDonutPainter(report.score),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${report.score}',
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                        color: GlassColors.ink,
                        height: 1.0,
                        fontFamily: kMonoFamily,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      loc.vaultHealthScoreOf100,
                      style: const TextStyle(
                        fontSize: 9,
                        letterSpacing: 1.0,
                        color: GlassColors.ink40,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _headline(loc),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                    color: GlassColors.ink,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  loc.vaultHealthNeedsAttentionDetail(
                    report.totalIssues,
                    report.total,
                  ),
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: GlassColors.ink50,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreDonutPainter extends CustomPainter {
  final int score;
  _ScoreDonutPainter(this.score);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    const radius = 52.0;

    final track = Paint()
      ..color = GlassColors.ink08
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke;

    final progress = Paint()
      ..color = GlassColors.ink
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(Offset(cx, cy), radius, track);
    final sweep = (score / 100) * 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: radius),
      -math.pi / 2,
      sweep,
      false,
      progress,
    );
  }

  @override
  bool shouldRepaint(covariant _ScoreDonutPainter old) => old.score != score;
}

// ── 统计 Chip ─────────────────────────────────────────────────────────────────

class _StatChip extends StatelessWidget {
  final int count;
  final String label;
  final Color color;

  const _StatChip({
    required this.count,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            count.toString().padLeft(2, '0'),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: GlassColors.ink,
              height: 1.0,
              fontFamily: kMonoFamily,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Issue 行模型 + tile ───────────────────────────────────────────────────────

class _IssueRow {
  final VaultItemModel item;
  final String kind;
  final Color sev;
  const _IssueRow({
    required this.item,
    required this.kind,
    required this.sev,
  });
}

class _IssueTile extends StatelessWidget {
  final _IssueRow row;
  final bool isLast;
  const _IssueTile({required this.row, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/vault/${row.item.id}'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(
                  bottom: BorderSide(color: GlassColors.ink06, width: 0.5),
                ),
        ),
        child: Row(
          children: [
            VaultItemIcon(
              iconType: row.item.iconType,
              iconValue: row.item.iconValue,
              itemType: row.item.type,
              size: 36,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      color: GlassColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: row.sev,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        row.kind,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: row.sev,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: GlassColors.ink22,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyIssues extends StatelessWidget {
  const _EmptyIssues();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding, 12, kHPadding, 0),
      child: GlassCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Column(
          children: [
            const Icon(
              Icons.verified_outlined,
              size: 36,
              color: GlassColors.ok,
            ),
            const SizedBox(height: 10),
            Text(
              loc.vaultHealthAllClearTitle,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: GlassColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              loc.vaultHealthAllClearSubtitle,
              style: const TextStyle(fontSize: 12, color: GlassColors.ink45),
            ),
          ],
        ),
      ),
    );
  }
}
