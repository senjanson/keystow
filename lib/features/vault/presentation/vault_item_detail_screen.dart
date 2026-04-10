import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:otp/otp.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/security/clipboard_service.dart';
import '../../../core/theme/colors.dart';
import '../domain/vault_item_model.dart';
import '../providers/vault_providers.dart';
import '../presentation/widgets/vault_item_icon.dart';

class VaultItemDetailScreen extends ConsumerStatefulWidget {
  final String itemId;
  const VaultItemDetailScreen({super.key, required this.itemId});

  @override
  ConsumerState<VaultItemDetailScreen> createState() => _VaultItemDetailScreenState();
}

class _VaultItemDetailScreenState extends ConsumerState<VaultItemDetailScreen> {
  bool _usageRecorded = false;

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(vaultItemDetailProvider(widget.itemId));

    return detailAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('加载失败: $e')),
      ),
      data: (detail) {
        if (detail == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('密码不存在')),
          );
        }
        // 仅首次加载时记录使用，避免每次 rebuild 重复调用
        if (!_usageRecorded) {
          _usageRecorded = true;
          ref.read(vaultRepositoryProvider)?.recordUsage(widget.itemId).catchError((_) {});
        }
        return _DetailView(detail: detail);
      },
    );
  }
}

class _DetailView extends ConsumerWidget {
  final VaultItemDetail detail;
  const _DetailView({required this.detail});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = detail.item;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Row(
          children: [
            VaultItemIcon(
              iconType: item.iconType,
              iconValue: item.iconValue,
              itemType: item.type,
              size: 32,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(item.title, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(item.isFavorite ? Icons.star_rounded : Icons.star_outline),
            color: item.isFavorite ? colors.primary : null,
            onPressed: () async {
              final repo = ref.read(vaultRepositoryProvider);
              await repo?.toggleFavorite(item);
              // Provider 通过 Stream 自动刷新，但 detail 是 FutureProvider，需 invalidate
              ref.invalidate(vaultItemDetailProvider(item.id));
            },
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push('/vault/${item.id}/edit', extra: detail),
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'delete') {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('删除密码'),
                    content: Text('确定删除"${item.title}"？'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('取消'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text('删除', style: TextStyle(color: colors.error)),
                      ),
                    ],
                  ),
                );
                if (ok == true && context.mounted) {
                  final repo = ref.read(vaultRepositoryProvider);
                  await repo?.delete(item.id);
                  if (context.mounted) context.pop();
                }
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'delete',
                child: Text('删除', style: TextStyle(color: colors.error)),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildFields(context, colors, detail),
        ],
      ),
    );
  }

  Widget _buildFields(BuildContext context, dynamic colors, VaultItemDetail detail) {
    switch (detail.item.type) {
      case VaultItemType.login:
        return _LoginFields(detail: detail, colors: colors);
      case VaultItemType.card:
        return _CardFields(detail: detail, colors: colors);
      case VaultItemType.identity:
        return _IdentityFields(detail: detail, colors: colors);
      case VaultItemType.secureNote:
        return _SecureNoteFields(detail: detail, colors: colors);
    }
  }
}

// ── Login 字段 ───────────────────────────────────────────────────────

class _LoginFields extends StatefulWidget {
  final VaultItemDetail detail;
  final dynamic colors;
  const _LoginFields({required this.detail, required this.colors});

  @override
  State<_LoginFields> createState() => _LoginFieldsState();
}

class _LoginFieldsState extends State<_LoginFields> {
  bool _showPassword = false;

  @override
  Widget build(BuildContext context) {
    final d = widget.detail.loginData ?? const LoginData();
    return Column(
      children: [
        if (d.urls.isNotEmpty)
          _FieldCard(
            label: '网站',
            value: d.urls.first,
            colors: widget.colors,
            icon: Icons.language_outlined,
            canCopy: true,
            canLaunch: true,
          ),
        if (d.username != null && d.username!.isNotEmpty)
          _FieldCard(
            label: '用户名',
            value: d.username!,
            colors: widget.colors,
            icon: Icons.person_outline,
            canCopy: true,
          ),
        if (d.password != null && d.password!.isNotEmpty)
          _FieldCard(
            label: '密码',
            value: d.password!,
            colors: widget.colors,
            icon: Icons.lock_outline,
            canCopy: true,
            obscure: !_showPassword,
            trailing: IconButton(
              icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
              onPressed: () => setState(() => _showPassword = !_showPassword),
            ),
          ),
        if (d.totp != null && d.totp!.isNotEmpty)
          _TotpCard(secret: d.totp!, colors: widget.colors),
        if (d.notes != null && d.notes!.isNotEmpty)
          _FieldCard(
            label: '备注',
            value: d.notes!,
            colors: widget.colors,
            icon: Icons.note_outlined,
          ),
        for (final f in d.customFields)
          _FieldCard(
            label: f.name,
            value: f.value,
            colors: widget.colors,
            icon: Icons.tune_outlined,
            canCopy: true,
            obscure: f.hidden,
          ),
      ],
    );
  }
}

// ── Card 字段 ────────────────────────────────────────────────────────

class _CardFields extends StatefulWidget {
  final VaultItemDetail detail;
  final dynamic colors;
  const _CardFields({required this.detail, required this.colors});

  @override
  State<_CardFields> createState() => _CardFieldsState();
}

class _CardFieldsState extends State<_CardFields> {
  bool _showCvv = false;

  @override
  Widget build(BuildContext context) {
    final d = widget.detail.cardData ?? const CardData();
    return Column(
      children: [
        if (d.cardholderName != null && d.cardholderName!.isNotEmpty)
          _FieldCard(label: '持卡人', value: d.cardholderName!, colors: widget.colors, icon: Icons.person_outline, canCopy: true),
        if (d.number != null && d.number!.isNotEmpty)
          _FieldCard(label: '卡号', value: d.number!, colors: widget.colors, icon: Icons.credit_card_outlined, canCopy: true),
        if (d.brand != null && d.brand!.isNotEmpty)
          _FieldCard(label: '品牌', value: d.brand!, colors: widget.colors, icon: Icons.payment_outlined),
        if (d.expMonth != null || d.expYear != null)
          _FieldCard(
            label: '有效期',
            value: '${d.expMonth ?? '--'} / ${d.expYear ?? '--'}',
            colors: widget.colors,
            icon: Icons.calendar_today_outlined,
          ),
        if (d.cvv != null && d.cvv!.isNotEmpty)
          _FieldCard(
            label: 'CVV',
            value: d.cvv!,
            colors: widget.colors,
            icon: Icons.security_outlined,
            canCopy: true,
            obscure: !_showCvv,
            trailing: IconButton(
              icon: Icon(_showCvv ? Icons.visibility_off_outlined : Icons.visibility_outlined),
              onPressed: () => setState(() => _showCvv = !_showCvv),
            ),
          ),
        if (d.notes != null && d.notes!.isNotEmpty)
          _FieldCard(label: '备注', value: d.notes!, colors: widget.colors, icon: Icons.note_outlined),
      ],
    );
  }
}

// ── Identity 字段 ────────────────────────────────────────────────────

class _IdentityFields extends StatelessWidget {
  final VaultItemDetail detail;
  final dynamic colors;
  const _IdentityFields({required this.detail, required this.colors});

  @override
  Widget build(BuildContext context) {
    final d = detail.identityData ?? const IdentityData();
    return Column(
      children: [
        if ((d.firstName ?? '').isNotEmpty || (d.lastName ?? '').isNotEmpty)
          _FieldCard(
            label: '姓名',
            value: '${d.firstName ?? ''} ${d.lastName ?? ''}'.trim(),
            colors: colors,
            icon: Icons.badge_outlined,
            canCopy: true,
          ),
        if (d.email != null && d.email!.isNotEmpty)
          _FieldCard(label: '邮箱', value: d.email!, colors: colors, icon: Icons.email_outlined, canCopy: true),
        if (d.phone != null && d.phone!.isNotEmpty)
          _FieldCard(label: '手机', value: d.phone!, colors: colors, icon: Icons.phone_outlined, canCopy: true),
        if (d.address != null && d.address!.isNotEmpty)
          _FieldCard(label: '地址', value: d.address!, colors: colors, icon: Icons.location_on_outlined),
        if (d.notes != null && d.notes!.isNotEmpty)
          _FieldCard(label: '备注', value: d.notes!, colors: colors, icon: Icons.note_outlined),
      ],
    );
  }
}

// ── SecureNote 字段 ──────────────────────────────────────────────────

class _SecureNoteFields extends StatelessWidget {
  final VaultItemDetail detail;
  final dynamic colors;
  const _SecureNoteFields({required this.detail, required this.colors});

  @override
  Widget build(BuildContext context) {
    final d = detail.secureNoteData ?? const SecureNoteData(notes: '');
    return _FieldCard(label: '备注内容', value: d.notes, colors: colors, icon: Icons.note_outlined);
  }
}

// ── TOTP 实时码卡片 ──────────────────────────────────────────────────

class _TotpCard extends StatefulWidget {
  final String secret;
  final dynamic colors;
  const _TotpCard({required this.secret, required this.colors});

  @override
  State<_TotpCard> createState() => _TotpCardState();
}

class _TotpCardState extends State<_TotpCard> {
  late Timer _timer;
  String _code = '------';
  int _secondsLeft = 30;

  @override
  void initState() {
    super.initState();
    _update();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _update());
  }

  void _update() {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final secondsLeft = 30 - ((nowMs ~/ 1000) % 30);
    String code;
    try {
      // secret 可能含空格（用户从 Authenticator App 复制时带入），去除后再用
      final cleanSecret = widget.secret.replaceAll(RegExp(r'\s+'), '').toUpperCase();
      code = OTP.generateTOTPCodeString(
        cleanSecret,
        nowMs,
        length: 6,
        interval: 30,
        algorithm: Algorithm.SHA1,
        isGoogle: true,
      );
    } catch (_) {
      code = '无效密钥';
    }
    if (mounted) {
      setState(() {
        _code = code;
        _secondsLeft = secondsLeft;
      });
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    // 剩余时间 ≤ 5 秒时变红提示即将刷新
    final isUrgent = _secondsLeft <= 5;
    final ringColor = isUrgent ? colors.error : colors.primary;
    // 格式化为 "XXX XXX"
    final displayCode = _code.length == 6
        ? '${_code.substring(0, 3)} ${_code.substring(3)}'
        : _code;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.token_outlined, size: 18, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOTP 验证码',
                  style: TextStyle(
                    fontSize: 11,
                    color: colors.onSurface.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  displayCode,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 4,
                    color: isUrgent ? colors.error : null,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          // 倒计时环
          SizedBox(
            width: 32,
            height: 32,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: _secondsLeft / 30,
                  strokeWidth: 3,
                  color: ringColor,
                  backgroundColor: colors.onSurface.withValues(alpha: 0.1),
                ),
                Text(
                  '$_secondsLeft',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: ringColor,
                  ),
                ),
              ],
            ),
          ),
          // 复制按钮（复制纯数字码，不含空格）
          IconButton(
            icon: const Icon(Icons.copy_outlined, size: 18),
            onPressed: () async {
              await ClipboardService.copyWithAutoClear(_code);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('已复制验证码（30秒后自动清除）'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

// ── 通用字段卡片 ─────────────────────────────────────────────────────

class _FieldCard extends StatelessWidget {
  final String label;
  final String value;
  final dynamic colors;
  final IconData icon;
  final bool canCopy;
  final bool canLaunch;
  final bool obscure;
  final Widget? trailing;

  const _FieldCard({
    required this.label,
    required this.value,
    required this.colors,
    required this.icon,
    this.canCopy = false,
    this.canLaunch = false,
    this.obscure = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final displayValue = obscure ? '•' * (value.length.clamp(8, 16)) : value;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: colors.onSurface.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  displayValue,
                  style: const TextStyle(fontSize: 15),
                ),
              ],
            ),
          ),
          if (canLaunch)
            IconButton(
              icon: const Icon(Icons.open_in_new_outlined, size: 18),
              tooltip: '在浏览器中打开',
              onPressed: () async {
                var raw = value.trim();
                if (!raw.startsWith('http://') && !raw.startsWith('https://')) {
                  raw = 'https://$raw';
                }
                final uri = Uri.tryParse(raw);
                if (uri != null) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
            ),
          if (trailing != null) trailing!,
          if (canCopy)
            IconButton(
              icon: const Icon(Icons.copy_outlined, size: 18),
              onPressed: () async {
                await ClipboardService.copyWithAutoClear(value);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('已复制 $label（30秒后自动清除）'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
            ),
        ],
      ),
    );
  }
}
