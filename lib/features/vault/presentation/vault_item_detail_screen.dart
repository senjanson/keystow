import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:otp/otp.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/crypto/password_generator.dart';
import '../../../core/security/clipboard_service.dart';
import '../../../core/theme/glass.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/vault_item_model.dart';
import '../providers/vault_providers.dart';
import 'widgets/vault_item_icon.dart';

class VaultItemDetailScreen extends ConsumerStatefulWidget {
  final String itemId;
  const VaultItemDetailScreen({super.key, required this.itemId});

  @override
  ConsumerState<VaultItemDetailScreen> createState() =>
      _VaultItemDetailScreenState();
}

class _VaultItemDetailScreenState
    extends ConsumerState<VaultItemDetailScreen> {
  bool _usageRecorded = false;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final detailAsync = ref.watch(vaultItemDetailProvider(widget.itemId));

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: detailAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: GlassColors.ink,
            ),
          ),
          error: (e, _) => Center(
            child: Text(loc.vaultDetailLoadError(e.toString()),
                style: const TextStyle(color: GlassColors.ink55)),
          ),
          data: (detail) {
            if (detail == null) {
              return Center(
                child: Text(loc.vaultDetailNotFound,
                    style: const TextStyle(color: GlassColors.ink55)),
              );
            }
            if (!_usageRecorded) {
              _usageRecorded = true;
              ref
                  .read(vaultRepositoryProvider)
                  ?.recordUsage(widget.itemId)
                  .catchError((_) {});
            }
            return _DetailView(detail: detail);
          },
        ),
      ),
    );
  }
}

class _DetailView extends ConsumerWidget {
  final VaultItemDetail detail;
  const _DetailView({required this.detail});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final item = detail.item;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          // 顶栏
          Padding(
            padding: const EdgeInsets.fromLTRB(kHPadding, 8, kHPadding, 6),
            child: Row(
              children: [
                GlassPill(
                  onTap: () => context.canPop()
                      ? context.pop()
                      : context.go('/vault'),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.arrow_back_rounded,
                        size: 16,
                        color: GlassColors.ink60,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        loc.navVault,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: GlassColors.ink60,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                GlassPill(
                  onTap: () async {
                    final repo = ref.read(vaultRepositoryProvider);
                    await repo?.toggleFavorite(item);
                    ref.invalidate(vaultItemDetailProvider(item.id));
                  },
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Icon(
                    item.isFavorite
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 17,
                    color: item.isFavorite
                        ? GlassColors.ink
                        : GlassColors.ink60,
                  ),
                ),
                const SizedBox(width: 6),
                GlassPill(
                  onTap: () =>
                      context.push('/vault/${item.id}/edit', extra: detail),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    loc.commonEdit,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: GlassColors.ink60,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                _MoreMenu(detail: detail),
              ],
            ),
          ),

          // Hero
          Padding(
            padding: const EdgeInsets.fromLTRB(kHPadding, 14, kHPadding, 12),
            child: _Hero(detail: detail),
          ),

          // 字段区
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: _buildFields(context, detail),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildFields(BuildContext context, VaultItemDetail detail) {
    switch (detail.item.type) {
      case VaultItemType.login:
        return _loginSections(context, detail);
      case VaultItemType.card:
        return _cardSections(context, detail);
      case VaultItemType.identity:
        return _identitySections(context, detail);
      case VaultItemType.secureNote:
        return _noteSections(context, detail);
    }
  }

  List<Widget> _loginSections(BuildContext context, VaultItemDetail detail) {
    final loc = AppLocalizations.of(context);
    final d = detail.loginData ?? const LoginData();
    final widgets = <Widget>[];
    final credentials = <Widget>[];

    if (d.urls.isNotEmpty) {
      credentials.add(_FieldRow(
        icon: Icons.link_rounded,
        label: loc.vaultDetailFieldWebsite,
        value: d.urls.first,
        mono: true,
        copyable: true,
        launchable: true,
      ));
    }
    if (d.username != null && d.username!.isNotEmpty) {
      credentials.add(_FieldRow(
        icon: Icons.person_outline_rounded,
        label: loc.vaultEditFieldUsername,
        value: d.username!,
        mono: true,
        copyable: true,
      ));
    }
    if (d.password != null && d.password!.isNotEmpty) {
      credentials.add(_PasswordFieldRow(
        value: d.password!,
        label: loc.vaultEditFieldPassword,
      ));
    }
    if (d.totp != null && d.totp!.isNotEmpty) {
      credentials.add(_TotpRow(secret: d.totp!));
    }

    if (credentials.isNotEmpty) {
      widgets.add(_SectionHeader(label: loc.vaultDetailSectionCredentials));
      widgets.add(GlassCard(
        padding: EdgeInsets.zero,
        child: _DividedColumn(children: credentials),
      ));
    }

    if (d.notes != null && d.notes!.isNotEmpty) {
      widgets.add(_SectionHeader(label: loc.vaultEditSectionNotes));
      widgets.add(GlassCard(
        padding: EdgeInsets.zero,
        child: _FieldRow(
          icon: Icons.note_outlined,
          label: loc.vaultEditFieldNote,
          value: d.notes!,
        ),
      ));
    }

    if (d.customFields.isNotEmpty) {
      widgets.add(_SectionHeader(label: loc.vaultDetailSectionCustom));
      widgets.add(GlassCard(
        padding: EdgeInsets.zero,
        child: _DividedColumn(
          children: [
            for (final f in d.customFields)
              _FieldRow(
                icon: Icons.tune_rounded,
                label: f.name,
                value: f.value,
                obscure: f.hidden,
                copyable: true,
              ),
          ],
        ),
      ));
    }

    widgets.add(_SectionHeader(label: loc.vaultDetailSectionHistory));
    widgets.add(_HistoryCard(item: detail.item));
    return widgets;
  }

  List<Widget> _cardSections(BuildContext context, VaultItemDetail detail) {
    final loc = AppLocalizations.of(context);
    final d = detail.cardData ?? const CardData();
    final rows = <Widget>[];
    if ((d.cardholderName ?? '').isNotEmpty) {
      rows.add(_FieldRow(
        icon: Icons.person_outline_rounded,
        label: loc.vaultEditFieldCardholder,
        value: d.cardholderName!,
        copyable: true,
      ));
    }
    if ((d.number ?? '').isNotEmpty) {
      rows.add(_FieldRow(
        icon: Icons.credit_card_rounded,
        label: loc.vaultEditFieldCardNumber,
        value: d.number!,
        mono: true,
        copyable: true,
      ));
    }
    if ((d.brand ?? '').isNotEmpty) {
      rows.add(_FieldRow(
        icon: Icons.payment_rounded,
        label: loc.vaultEditFieldCardBrand,
        value: d.brand!,
      ));
    }
    if (d.expMonth != null || d.expYear != null) {
      rows.add(_FieldRow(
        icon: Icons.calendar_today_outlined,
        label: loc.vaultDetailFieldExpiry,
        value: '${d.expMonth ?? '--'} / ${d.expYear ?? '--'}',
        mono: true,
      ));
    }
    if ((d.cvv ?? '').isNotEmpty) {
      rows.add(_PasswordFieldRow(
        value: d.cvv!,
        label: loc.vaultEditFieldCvv,
      ));
    }

    return [
      if (rows.isNotEmpty) ...[
        _SectionHeader(label: loc.vaultEditSectionCard),
        GlassCard(
          padding: EdgeInsets.zero,
          child: _DividedColumn(children: rows),
        ),
      ],
      if ((d.notes ?? '').isNotEmpty) ...[
        _SectionHeader(label: loc.vaultEditSectionNotes),
        GlassCard(
          padding: EdgeInsets.zero,
          child: _FieldRow(
            icon: Icons.note_outlined,
            label: loc.vaultEditFieldNote,
            value: d.notes!,
          ),
        ),
      ],
      _SectionHeader(label: loc.vaultDetailSectionHistory),
      _HistoryCard(item: detail.item),
    ];
  }

  List<Widget> _identitySections(
      BuildContext context, VaultItemDetail detail) {
    final loc = AppLocalizations.of(context);
    final d = detail.identityData ?? const IdentityData();
    final rows = <Widget>[];
    if ((d.firstName ?? '').isNotEmpty || (d.lastName ?? '').isNotEmpty) {
      rows.add(_FieldRow(
        icon: Icons.badge_outlined,
        label: loc.vaultDetailFieldName,
        value: '${d.firstName ?? ''} ${d.lastName ?? ''}'.trim(),
        copyable: true,
      ));
    }
    if ((d.email ?? '').isNotEmpty) {
      rows.add(_FieldRow(
        icon: Icons.alternate_email_rounded,
        label: loc.vaultEditFieldEmail,
        value: d.email!,
        mono: true,
        copyable: true,
      ));
    }
    if ((d.phone ?? '').isNotEmpty) {
      rows.add(_FieldRow(
        icon: Icons.phone_outlined,
        label: loc.vaultEditFieldPhone,
        value: d.phone!,
        mono: true,
        copyable: true,
      ));
    }
    if ((d.address ?? '').isNotEmpty) {
      rows.add(_FieldRow(
        icon: Icons.location_on_outlined,
        label: loc.vaultEditFieldAddress,
        value: d.address!,
      ));
    }
    return [
      if (rows.isNotEmpty) ...[
        _SectionHeader(label: loc.vaultEditSectionIdentity),
        GlassCard(
          padding: EdgeInsets.zero,
          child: _DividedColumn(children: rows),
        ),
      ],
      if ((d.notes ?? '').isNotEmpty) ...[
        _SectionHeader(label: loc.vaultEditSectionNotes),
        GlassCard(
          padding: EdgeInsets.zero,
          child: _FieldRow(
            icon: Icons.note_outlined,
            label: loc.vaultEditFieldNote,
            value: d.notes!,
          ),
        ),
      ],
      _SectionHeader(label: loc.vaultDetailSectionHistory),
      _HistoryCard(item: detail.item),
    ];
  }

  List<Widget> _noteSections(BuildContext context, VaultItemDetail detail) {
    final loc = AppLocalizations.of(context);
    final d = detail.secureNoteData ?? const SecureNoteData(notes: '');
    return [
      _SectionHeader(label: loc.vaultEditSectionNoteContent),
      GlassCard(
        padding: EdgeInsets.zero,
        child: _FieldRow(
          icon: Icons.note_outlined,
          label: loc.vaultDetailFieldContent,
          value: d.notes,
        ),
      ),
      _SectionHeader(label: loc.vaultDetailSectionHistory),
      _HistoryCard(item: detail.item),
    ];
  }
}

// ── Hero ──────────────────────────────────────────────────────────────

class _Hero extends StatelessWidget {
  final VaultItemDetail detail;
  const _Hero({required this.detail});

  @override
  Widget build(BuildContext context) {
    final item = detail.item;
    final pwd = detail.loginData?.password;
    final strength =
        (pwd != null && pwd.isNotEmpty) ? PasswordGenerator.evaluate(pwd) : null;

    final firstUrl = detail.loginData?.urls.firstOrNull;
    final showSubtitle = (firstUrl != null && firstUrl.isNotEmpty) ||
        (item.subtitle != null && item.subtitle!.isNotEmpty);

    return Column(
      children: [
        VaultItemIcon(
          iconType: item.iconType,
          iconValue: item.iconValue,
          itemType: item.type,
          size: 68,
        ),
        const SizedBox(height: 10),
        Text(
          item.title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: GlassColors.ink,
          ),
        ),
        if (showSubtitle) ...[
          const SizedBox(height: 2),
          Text(
            firstUrl ?? item.subtitle ?? '',
            style: const TextStyle(
              fontSize: 12.5,
              color: GlassColors.ink45,
              fontFamily: kMonoFamily,
            ),
          ),
        ],
        if (strength != null) ...[
          const SizedBox(height: 8),
          _StrengthChip(strength: strength),
        ],
      ],
    );
  }
}

class _StrengthChip extends StatelessWidget {
  final PasswordStrength strength;
  const _StrengthChip({required this.strength});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final (label, color) = switch (strength) {
      PasswordStrength.weak => (loc.authSetupStrengthWeak, GlassColors.warn),
      PasswordStrength.fair =>
        (loc.authSetupStrengthFair, const Color(0xFFCB8C40)),
      PasswordStrength.strong => (loc.authSetupStrengthStrong, GlassColors.ok),
      PasswordStrength.veryStrong =>
        (loc.authSetupStrengthVeryStrong, GlassColors.ok),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: GlassColors.ink05,
        borderRadius: BorderRadius.circular(kPillRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: GlassColors.ink60,
              letterSpacing: -0.1,
            ),
          ),
        ],
      ),
    );
  }
}

// ── 段标题 ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding + 4, 12, kHPadding + 4, 6),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: GlassColors.ink40,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

// ── 列：行间细分割线 ─────────────────────────────────────────────────

class _DividedColumn extends StatelessWidget {
  final List<Widget> children;
  const _DividedColumn({required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < children.length; i++)
          Container(
            decoration: BoxDecoration(
              border: i == children.length - 1
                  ? null
                  : const Border(
                      bottom:
                          BorderSide(color: GlassColors.ink06, width: 0.5),
                    ),
            ),
            child: children[i],
          ),
      ],
    );
  }
}

// ── 字段行：左 icon + 上 label / 下 value + 右操作 ───────────────────

class _FieldRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool mono;
  final bool obscure;
  final bool copyable;
  final bool launchable;

  const _FieldRow({
    required this.icon,
    required this.label,
    required this.value,
    this.mono = false,
    this.obscure = false,
    this.copyable = false,
    this.launchable = false,
  });

  @override
  Widget build(BuildContext context) {
    final display = obscure ? '•' * 12 : value;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: GlassColors.ink45),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: GlassColors.ink40,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  display,
                  maxLines: 6,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: GlassColors.ink,
                    fontFamily: mono ? kMonoFamily : null,
                    letterSpacing: mono ? -0.1 : -0.2,
                  ),
                ),
              ],
            ),
          ),
          if (launchable)
            _ActionIcon(
              icon: Icons.open_in_new_rounded,
              onTap: () async {
                var raw = value.trim();
                if (!raw.startsWith('http://') &&
                    !raw.startsWith('https://')) {
                  raw = 'https://$raw';
                }
                final uri = Uri.tryParse(raw);
                if (uri != null) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
            ),
          if (copyable)
            _ActionIcon(
              icon: Icons.content_copy_rounded,
              onTap: () => _copy(context, value, label),
            ),
        ],
      ),
    );
  }
}

Future<void> _copy(BuildContext context, String value, String label) async {
  final loc = AppLocalizations.of(context);
  await ClipboardService.copyWithAutoClear(value);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(loc.vaultDetailCopiedAutoClear(label))),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _ActionIcon({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(left: 4),
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: GlassColors.ink05,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 14, color: GlassColors.ink60),
      ),
    );
  }
}

// ── 密码字段：带显隐 ─────────────────────────────────────────────────

class _PasswordFieldRow extends StatefulWidget {
  final String value;
  final String label;
  const _PasswordFieldRow({
    required this.value,
    required this.label,
  });

  @override
  State<_PasswordFieldRow> createState() => _PasswordFieldRowState();
}

class _PasswordFieldRowState extends State<_PasswordFieldRow> {
  bool _show = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.lock_outline_rounded,
              size: 18, color: GlassColors.ink45),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.label.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: GlassColors.ink40,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _show ? widget.value : '•' * 12,
                  style: const TextStyle(
                    fontSize: 14,
                    color: GlassColors.ink,
                    fontFamily: kMonoFamily,
                    letterSpacing: -0.1,
                  ),
                ),
              ],
            ),
          ),
          _ActionIcon(
            icon: _show
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            onTap: () => setState(() => _show = !_show),
          ),
          _ActionIcon(
            icon: Icons.content_copy_rounded,
            onTap: () => _copy(context, widget.value, widget.label),
          ),
        ],
      ),
    );
  }
}

// ── TOTP 行（实时刷新 + 倒计时环） ────────────────────────────────────

class _TotpRow extends StatefulWidget {
  final String secret;
  const _TotpRow({required this.secret});

  @override
  State<_TotpRow> createState() => _TotpRowState();
}

class _TotpRowState extends State<_TotpRow> {
  late Timer _timer;
  String _code = '------';
  int _secondsLeft = 30;

  @override
  void initState() {
    super.initState();
    _update();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _update());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _update() {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final secondsLeft = 30 - ((nowMs ~/ 1000) % 30);
    String code;
    try {
      final clean =
          widget.secret.replaceAll(RegExp(r'\s+'), '').toUpperCase();
      code = OTP.generateTOTPCodeString(
        clean,
        nowMs,
        length: 6,
        interval: 30,
        algorithm: Algorithm.SHA1,
        isGoogle: true,
      );
    } catch (_) {
      code = '';
    }
    if (mounted) {
      setState(() {
        _code = code;
        _secondsLeft = secondsLeft;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final rawCode = _code.isEmpty ? loc.vaultDetailTotpInvalidKey : _code;
    final display = _code.length == 6
        ? '${_code.substring(0, 3)} ${_code.substring(3)}'
        : rawCode;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.timer_outlined,
              size: 18, color: GlassColors.ink45),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.vaultEditFieldTotp,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: GlassColors.ink40,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  display,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: GlassColors.ink,
                    fontFamily: kMonoFamily,
                    letterSpacing: 4,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 32,
            height: 32,
            child: CustomPaint(
              painter: _TotpRingPainter(_secondsLeft / 30),
              child: Center(
                child: Text(
                  '$_secondsLeft',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: GlassColors.ink,
                    fontFamily: kMonoFamily,
                  ),
                ),
              ),
            ),
          ),
          _ActionIcon(
            icon: Icons.content_copy_rounded,
            onTap: () => _copy(context, _code, loc.vaultEditFieldTotp),
          ),
        ],
      ),
    );
  }
}

class _TotpRingPainter extends CustomPainter {
  final double pct;
  _TotpRingPainter(this.pct);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = 13.0;
    final track = Paint()
      ..color = GlassColors.ink08
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    final progress = Paint()
      ..color = GlassColors.ink
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(Offset(cx, cy), r, track);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      -math.pi / 2,
      pct * 2 * math.pi,
      false,
      progress,
    );
  }

  @override
  bool shouldRepaint(covariant _TotpRingPainter old) => old.pct != pct;
}

// ── 历史卡：最近使用 / 修改 / 创建 ───────────────────────────────────

class _HistoryCard extends StatelessWidget {
  final VaultItemModel item;
  const _HistoryCard({required this.item});

  String _format(BuildContext context, int? ms) {
    final loc = AppLocalizations.of(context);
    if (ms == null) return '—';
    final dt = DateTime.fromMillisecondsSinceEpoch(ms);
    final now = DateTime.now();
    if (now.difference(dt).inDays < 1) {
      final h = now.difference(dt).inHours;
      if (h < 1) {
        final m = now.difference(dt).inMinutes;
        return m <= 0
            ? loc.vaultDetailTimeJustNow
            : loc.vaultDetailTimeMinutesAgo(m);
      }
      return loc.vaultDetailTimeHoursAgo(h);
    }
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final rows = [
      (loc.vaultDetailHistoryLastUsed, _format(context, item.lastUsedAt)),
      (loc.vaultDetailHistoryModified, _format(context, item.updatedAt)),
      (loc.vaultDetailHistoryCreated, _format(context, item.createdAt)),
    ];

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                border: i == rows.length - 1
                    ? null
                    : const Border(
                        bottom: BorderSide(
                            color: GlassColors.ink06, width: 0.5),
                      ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      rows[i].$1,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: GlassColors.ink55,
                      ),
                    ),
                  ),
                  Text(
                    rows[i].$2,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: GlassColors.ink,
                      fontFamily: kMonoFamily,
                      fontFeatures: [FontFeature.tabularFigures()],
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

// ── 更多菜单 ──────────────────────────────────────────────────────────

class _MoreMenu extends ConsumerWidget {
  final VaultItemDetail detail;
  const _MoreMenu({required this.detail});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    return PopupMenuButton<String>(
      tooltip: loc.vaultDetailMoreTooltip,
      offset: const Offset(0, 36),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      itemBuilder: (_) => [
        PopupMenuItem(value: 'delete', child: Text(loc.commonDelete)),
      ],
      onSelected: (v) async {
        if (v == 'delete') {
          final ok = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              title: Text(loc.vaultDetailDeleteTitle),
              content: Text(loc.vaultDetailDeleteContent(detail.item.title)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(loc.commonCancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(loc.commonDelete,
                      style: const TextStyle(color: GlassColors.warn)),
                ),
              ],
            ),
          );
          if (ok == true && context.mounted) {
            final repo = ref.read(vaultRepositoryProvider);
            await repo?.delete(detail.item.id);
            if (context.mounted) context.pop();
          }
        }
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(kPillRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            constraints:
                const BoxConstraints(minWidth: 32, minHeight: 32),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: GlassColors.glassPillFill,
              borderRadius: BorderRadius.circular(kPillRadius),
              border: Border.all(color: GlassColors.ink08, width: 0.5),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.more_horiz_rounded,
              size: 17,
              color: GlassColors.ink60,
            ),
          ),
        ),
      ),
    );
  }
}
