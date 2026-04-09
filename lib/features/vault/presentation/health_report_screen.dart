import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/crypto/password_generator.dart';
import '../domain/vault_item_model.dart';
import '../providers/vault_providers.dart';

// ── Provider ──────────────────────────────────────────────────────────────────

final _healthReportProvider = FutureProvider<_HealthReport>((ref) async {
  final repo = ref.watch(vaultRepositoryProvider);
  if (repo == null) return const _HealthReport(weak: [], duplicate: []);

  final allItems = await ref.watch(vaultListProvider.future);
  final loginItems = allItems.where((i) => i.type == VaultItemType.login).toList();

  // 并发解密所有 login 条目
  final details = await Future.wait(
    loginItems.map((item) => repo.getDetail(item.id)),
  );

  final weak = <VaultItemModel>[];
  // password → list of item ids
  final passwordMap = <String, List<String>>{};

  for (var i = 0; i < loginItems.length; i++) {
    final detail = details[i];
    final password = detail?.loginData?.password;
    if (password == null || password.isEmpty) continue;

    // 弱密码检测
    final strength = PasswordGenerator.evaluate(password);
    if (strength == PasswordStrength.weak || strength == PasswordStrength.fair) {
      weak.add(loginItems[i]);
    }

    // 重复密码检测（用明文 password 做 key）
    passwordMap.putIfAbsent(password, () => []).add(loginItems[i].id);
  }

  final duplicateIds = passwordMap.values
      .where((ids) => ids.length > 1)
      .expand((ids) => ids)
      .toSet();

  final duplicate = loginItems.where((i) => duplicateIds.contains(i.id)).toList();

  return _HealthReport(weak: weak, duplicate: duplicate);
});

class _HealthReport {
  final List<VaultItemModel> weak;
  final List<VaultItemModel> duplicate;

  const _HealthReport({required this.weak, required this.duplicate});

  /// 去重计算总问题数（同时为弱密码和重复密码的条目只计一次）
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
}

// ── Screen ────────────────────────────────────────────────────────────────────

class HealthReportScreen extends ConsumerWidget {
  const HealthReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportAsync = ref.watch(_healthReportProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('密码库健康报告'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: '重新扫描',
            onPressed: () => ref.invalidate(_healthReportProvider),
          ),
        ],
      ),
      body: reportAsync.when(
        loading: () => const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('正在扫描密码库…'),
            ],
          ),
        ),
        error: (e, _) => Center(child: Text('扫描失败：$e')),
        data: (report) => _ReportBody(report: report),
      ),
    );
  }
}

class _ReportBody extends StatelessWidget {
  final _HealthReport report;

  const _ReportBody({required this.report});

  @override
  Widget build(BuildContext context) {
    if (report.totalIssues == 0) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified_user, size: 64, color: Colors.green),
            SizedBox(height: 16),
            Text(
              '一切正常',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            Text('未发现弱密码或重复密码', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView(
      children: [
        _SummaryBanner(report: report),
        if (report.weak.isNotEmpty) ...[
          _SectionHeader(
            icon: Icons.warning_amber_rounded,
            color: Colors.orange,
            title: '弱密码',
            count: report.weak.length,
          ),
          ...report.weak.map((item) => _ItemTile(item: item)),
        ],
        if (report.duplicate.isNotEmpty) ...[
          _SectionHeader(
            icon: Icons.copy_all,
            color: Colors.red,
            title: '重复密码',
            count: report.duplicate.length,
          ),
          ...report.duplicate.map((item) => _ItemTile(item: item)),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}

class _SummaryBanner extends StatelessWidget {
  final _HealthReport report;

  const _SummaryBanner({required this.report});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: cs.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.shield_outlined, color: cs.onErrorContainer, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '发现 ${report.totalIssues} 个问题',
                  style: TextStyle(
                    color: cs.onErrorContainer,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '弱密码 ${report.weak.length} 个 · 重复密码 ${report.duplicate.length} 个',
                  style: TextStyle(
                    color: cs.onErrorContainer.withValues(alpha: 0.8),
                    fontSize: 13,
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

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final int count;

  const _SectionHeader({
    required this.icon,
    required this.color,
    required this.title,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(
            '$title（$count）',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  final VaultItemModel item;

  const _ItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.lock_outline),
      title: Text(item.title),
      subtitle: item.subtitle != null ? Text(item.subtitle!) : null,
      trailing: const Icon(Icons.chevron_right, size: 18),
      dense: true,
      onTap: () => context.push('/vault/${item.id}'),
    );
  }
}
