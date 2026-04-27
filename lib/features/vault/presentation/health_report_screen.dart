import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/crypto/password_generator.dart';
import '../../../core/theme/glass.dart';
import '../domain/vault_item_model.dart';
import '../providers/vault_providers.dart';
import 'widgets/vault_item_icon.dart';

// ── Provider ──────────────────────────────────────────────────────────────────

final _healthReportProvider = FutureProvider<_HealthReport>((ref) async {
  final repo = ref.watch(vaultRepositoryProvider);
  if (repo == null) {
    return const _HealthReport(weak: [], duplicate: [], total: 0);
  }

  final allItems = await ref.watch(vaultListProvider.future);
  final loginItems =
      allItems.where((i) => i.type == VaultItemType.login).toList();

  final details = await Future.wait(
    loginItems.map((item) => repo.getDetail(item.id)),
  );

  final weak = <VaultItemModel>[];
  final passwordMap = <String, List<String>>{};

  for (var i = 0; i < loginItems.length; i++) {
    final detail = details[i];
    final password = detail?.loginData?.password;
    if (password == null || password.isEmpty) continue;

    final strength = PasswordGenerator.evaluate(password);
    if (strength == PasswordStrength.weak ||
        strength == PasswordStrength.fair) {
      weak.add(loginItems[i]);
    }

    passwordMap.putIfAbsent(password, () => []).add(loginItems[i].id);
  }

  final duplicateIds = passwordMap.values
      .where((ids) => ids.length > 1)
      .expand((ids) => ids)
      .toSet();

  final duplicate =
      loginItems.where((i) => duplicateIds.contains(i.id)).toList();

  return _HealthReport(
    weak: weak,
    duplicate: duplicate,
    total: allItems.length,
  );
});

class _HealthReport {
  final List<VaultItemModel> weak;
  final List<VaultItemModel> duplicate;
  final int total;

  const _HealthReport({
    required this.weak,
    required this.duplicate,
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
    return ids.length;
  }

  /// 简化评分：满分 100，每个问题扣 (100/total) 分（封顶）
  int get score {
    if (total == 0) return 100;
    final ratio = totalIssues / total;
    return (100 * (1 - ratio)).clamp(0, 100).round();
  }

  /// 标题（"All clear" / "Good, but…" / "Needs attention"）
  (String en, String cn) get headline {
    if (totalIssues == 0) return ('All clear', '一切正常');
    if (score >= 70) return ('Good, but…', '还不错，但…');
    return ('Needs attention', '需要关注');
  }
}

// ── Severity 颜色（与设计稿对齐） ──────────────────────────────────────────

const _sevCritical = Color(0xFFCB6940); // ≈ oklch(0.55 0.15 30)
const _sevWeak = Color(0xFFCD8146); // ≈ oklch(0.62 0.12 40)
const _sevWarn = Color(0xFFB59650); // ≈ oklch(0.70 0.08 80)

// ── Screen ────────────────────────────────────────────────────────────────────

class HealthReportScreen extends ConsumerWidget {
  const HealthReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                    GlassIconPill(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => context.canPop()
                          ? context.pop()
                          : context.go('/vault'),
                    ),
                    const Spacer(),
                    Column(
                      children: const [
                        Text(
                          'Password Health',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: GlassColors.ink,
                          ),
                        ),
                        Text(
                          '密码健康',
                          style: TextStyle(
                            fontSize: 10,
                            color: GlassColors.ink40,
                          ),
                        ),
                      ],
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
                  loading: () => const _LoadingView(),
                  error: (e, _) => Center(
                    child: Text(
                      '扫描失败：$e',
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
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: GlassColors.ink,
            ),
          ),
          SizedBox(height: 14),
          Text(
            '正在扫描密码库…',
            style: TextStyle(fontSize: 12, color: GlassColors.ink45),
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
    final weakOnly = report.weak.where((w) => !report.duplicate.contains(w));
    final issues = [
      for (final i in report.duplicate)
        _IssueRow(item: i, kindEn: 'Reused', kindCn: '重复使用', sev: _sevWarn),
      for (final i in weakOnly)
        _IssueRow(item: i, kindEn: 'Weak', kindCn: '弱密码', sev: _sevWeak),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 24),
      children: [
        _ScoreCard(report: report),
        const SizedBox(height: 16),

        // 3 个统计卡
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: kHPadding),
          child: Row(
            children: [
              Expanded(
                child: _StatChip(
                  count: 0,
                  en: 'Breached',
                  cn: '泄露',
                  color: _sevCritical,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatChip(
                  count: report.weak.length,
                  en: 'Weak',
                  cn: '弱',
                  color: _sevWeak,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatChip(
                  count: report.duplicate.length,
                  en: 'Reused',
                  cn: '重复',
                  color: _sevWarn,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Issues 段落
        Padding(
          padding: const EdgeInsets.fromLTRB(kHPadding + 4, 0, kHPadding + 4, 6),
          child: Row(
            children: [
              const Text(
                'ISSUES',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: GlassColors.ink40,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(width: 4),
              const Text(
                '问题',
                style: TextStyle(
                  fontSize: 10.5,
                  color: GlassColors.ink30,
                ),
              ),
              const Spacer(),
              Text(
                '${issues.length} items',
                style: const TextStyle(
                  fontSize: 10,
                  color: GlassColors.ink35,
                  fontFamily: kMonoFamily,
                ),
              ),
            ],
          ),
        ),

        if (issues.isEmpty)
          const _EmptyIssues()
        else
          GlassCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (int i = 0; i < issues.length; i++)
                  _IssueTile(
                    row: issues[i],
                    isLast: i == issues.length - 1,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

// ── Score Card：左 donut + 右标题 ─────────────────────────────────────────────

class _ScoreCard extends StatelessWidget {
  final _HealthReport report;
  const _ScoreCard({required this.report});

  @override
  Widget build(BuildContext context) {
    final (en, cn) = report.headline;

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
                    const Text(
                      'OF 100',
                      style: TextStyle(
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
                  en,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                    color: GlassColors.ink,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  cn,
                  style: const TextStyle(
                    fontSize: 13,
                    color: GlassColors.ink55,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${report.totalIssues} of ${report.total} items need attention.',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: GlassColors.ink50,
                    height: 1.5,
                  ),
                ),
                Text(
                  '${report.total} 项中有 ${report.totalIssues} 项需要关注。',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: GlassColors.ink40,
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
    final radius = 52.0;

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
  final String en;
  final String cn;
  final Color color;

  const _StatChip({
    required this.count,
    required this.en,
    required this.cn,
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
            en,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          Text(
            cn,
            style: const TextStyle(
              fontSize: 10,
              color: GlassColors.ink40,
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
  final String kindEn;
  final String kindCn;
  final Color sev;
  const _IssueRow({
    required this.item,
    required this.kindEn,
    required this.kindCn,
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
                        row.kindEn,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: row.sev,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        row.kindCn,
                        style: const TextStyle(
                          fontSize: 11,
                          color: GlassColors.ink35,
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding, 12, kHPadding, 0),
      child: GlassCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Column(
          children: const [
            Icon(
              Icons.verified_outlined,
              size: 36,
              color: GlassColors.ok,
            ),
            SizedBox(height: 10),
            Text(
              'All clear',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: GlassColors.ink,
              ),
            ),
            SizedBox(height: 2),
            Text(
              '未发现弱密码或重复密码',
              style: TextStyle(fontSize: 12, color: GlassColors.ink45),
            ),
          ],
        ),
      ),
    );
  }
}
