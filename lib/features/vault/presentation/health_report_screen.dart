import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/locale/user_error.dart';
import '../../../core/theme/glass.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/vault_item_model.dart';
import '../providers/password_health_provider.dart';
import 'widgets/vault_item_icon.dart';

// 问题等级颜色：弱密码、无法读取用 skin.danger，重复使用用 skin.warning

// ── Screen ────────────────────────────────────────────────────────────────────

class HealthReportScreen extends ConsumerWidget {
  const HealthReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final reportAsync = ref.watch(passwordHealthReportProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              GlassPageHeader(
                title: loc.vaultHealthTitle,
                actions: [
                  GlassIconButton(
                    icon: Icons.refresh_rounded,
                    label: loc.vaultA11yRefresh,
                    onTap: () => ref.invalidate(passwordHealthReportProvider),
                  ),
                ],
              ),
              Expanded(
                child: reportAsync.when(
                  // 条目被修改或点刷新都会重新扫描，这里切成加载态的话
                  // 列表被卸载，返回时滚动位置就丢了
                  skipLoadingOnReload: true,
                  loading: () => const _LoadingView(),
                  error: (e, st) => Center(
                    child: Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: kHPadding),
                      child: Text(
                        userErrorMessage(loc, e, st, 'health report'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: context.skin.textSecondary,
                        ),
                      ),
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
    final skin = context.skin;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: skin.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            loc.vaultHealthScanning,
            style: TextStyle(fontSize: 12, color: skin.textTertiary),
          ),
        ],
      ),
    );
  }
}

// ── 主体 ──────────────────────────────────────────────────────────────────────

class _ReportBody extends StatelessWidget {
  final PasswordHealthReport report;
  const _ReportBody({required this.report});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final sevWeak = skin.danger;
    final sevWarn = skin.warning;
    final weakIds = {for (final w in report.weak) w.id};
    final duplicateIds = {for (final d in report.duplicate) d.id};
    final weakOnly = report.weak.where((w) => !duplicateIds.contains(w.id));
    // 读不出的和只是弱密码的放一张卡
    final singles = [
      for (final i in report.unreadable)
        _IssueRow(item: i, kind: loc.vaultHealthKindUnreadable, sev: sevWeak),
      for (final i in weakOnly)
        _IssueRow(item: i, kind: loc.vaultHealthKindWeak, sev: sevWeak),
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
                sev: sevWeak,
              )
            else
              _IssueRow(
                item: i,
                kind: loc.vaultHealthKindReused,
                sev: sevWarn,
              ),
        ],
    ];
    final issueCount =
        singles.length + groups.fold<int>(0, (n, g) => n + g.length);

    return ListView(
      // 二级页不在 MainShell 里，底部只留安全区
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
                  color: sevWeak,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatChip(
                  count: report.duplicate.length,
                  label: loc.vaultHealthStatReused,
                  color: sevWarn,
                ),
              ),
              if (report.unreadable.isNotEmpty) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: _StatChip(
                    count: report.unreadable.length,
                    label: loc.vaultHealthKindUnreadable,
                    color: sevWeak,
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
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: skin.textTertiary,
                  letterSpacing: 0.6,
                ),
              ),
              const Spacer(),
              Text(
                loc.vaultHealthIssuesCount(issueCount),
                style: TextStyle(
                  fontSize: 12,
                  color: skin.textTertiary,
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
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: skin.textTertiary,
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
  final PasswordHealthReport report;
  const _ScoreCard({required this.report});

  String _headline(AppLocalizations loc) {
    if (report.totalIssues == 0) return loc.vaultHealthHeadlineAllClear;
    if (report.score >= 70) return loc.vaultHealthHeadlineGood;
    return loc.vaultHealthHeadlineNeedsAttention;
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            height: 120,
            child: CustomPaint(
              painter: _ScoreDonutPainter(
                report.score,
                track: skin.fillSubtle,
                progress: skin.accent,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${report.score}',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                        color: skin.textPrimary,
                        height: 1.0,
                        fontFamily: kMonoFamily,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      loc.vaultHealthScoreOf100,
                      style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 0.6,
                        color: skin.textTertiary,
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
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                    color: skin.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  loc.vaultHealthNeedsAttentionDetail(
                    report.totalIssues,
                    report.total,
                  ),
                  style: TextStyle(
                    fontSize: 13,
                    color: skin.textSecondary,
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
  final Color trackColor;
  final Color progressColor;
  _ScoreDonutPainter(
    this.score, {
    required Color track,
    required Color progress,
  })  : trackColor = track,
        progressColor = progress;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    const radius = 52.0;

    final track = Paint()
      ..color = trackColor
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke;

    final progress = Paint()
      ..color = progressColor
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
  bool shouldRepaint(covariant _ScoreDonutPainter old) =>
      old.score != score ||
      old.trackColor != trackColor ||
      old.progressColor != progressColor;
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
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            count.toString().padLeft(2, '0'),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: context.skin.textPrimary,
              height: 1.0,
              fontFamily: kMonoFamily,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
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
    final skin = context.skin;
    return InkWell(
      onTap: () => context.push('/vault/${row.item.id}'),
      child: Container(
        // 卡片内左右 16，和同类卡片里的 GlassRow 对齐
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: BoxDecoration(
          border: isLast
              ? null
              : Border(
                  bottom: BorderSide(color: skin.divider, width: 0.5),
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
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: skin.textPrimary,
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
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: row.sev,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: skin.textDisabled,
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
    final skin = context.skin;
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding, 12, kHPadding, 0),
      child: GlassCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Column(
          children: [
            Icon(
              Icons.verified_outlined,
              size: 36,
              color: skin.success,
            ),
            const SizedBox(height: 10),
            Text(
              loc.vaultHealthAllClearTitle,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: skin.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              loc.vaultHealthAllClearSubtitle,
              style: TextStyle(fontSize: 12, color: skin.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}
