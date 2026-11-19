import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/crypto/password_generator.dart';
import '../../../core/crypto/totp.dart';
import '../../../core/security/clipboard_service.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/glass_dialog.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/person_name.dart';
import '../domain/url_host.dart';
import '../domain/vault_item_model.dart';
import '../providers/vault_providers.dart';
import 'widgets/card_number.dart';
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
  bool _openingEdit = false;

  /// 进编辑页前重新读库：屏幕上这份 detail 是进入详情时取的，可能已过期，
  /// 拿它保存会把期间的改动写回旧值。
  Future<void> _openEdit() async {
    if (_openingEdit) return;
    _openingEdit = true;
    final loc = AppLocalizations.of(context);
    try {
      final fresh =
          await ref.read(vaultRepositoryProvider)?.getDetail(widget.itemId);
      if (!mounted) return;
      if (fresh == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(loc.vaultDetailNotFound)),
        );
        return;
      }
      await context.push('/vault/${widget.itemId}/edit', extra: fresh);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(loc.vaultDetailLoadError(e.toString()))),
        );
      }
    } finally {
      _openingEdit = false;
    }
  }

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
          error: (e, _) =>
              _MessageView(message: loc.vaultDetailLoadError(e.toString())),
          data: (detail) {
            if (detail == null) {
              return _MessageView(message: loc.vaultDetailNotFound);
            }
            if (!_usageRecorded) {
              _usageRecorded = true;
              ref
                  .read(vaultRepositoryProvider)
                  ?.recordUsage(widget.itemId)
                  .catchError((_) {});
            }
            return _DetailView(detail: detail, onEdit: _openEdit);
          },
        ),
      ),
    );
  }
}

class _BackPill extends StatelessWidget {
  const _BackPill();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return GlassPill(
      onTap: () => context.canPop() ? context.pop() : context.go('/vault'),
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
    );
  }
}

/// 读取失败或条目不存在时的页面。macOS 没有返回手势，不留按钮就退不出去。
class _MessageView extends StatelessWidget {
  final String message;
  const _MessageView({required this.message});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(kHPadding, 8, kHPadding, 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: _BackPill(),
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                message,
                style: const TextStyle(color: GlassColors.ink55),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailView extends ConsumerWidget {
  final VaultItemDetail detail;
  final VoidCallback onEdit;
  const _DetailView({required this.detail, required this.onEdit});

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
                const _BackPill(),
                const Spacer(),
                _HitArea(
                  label: item.isFavorite
                      ? loc.vaultA11yUnfavorite
                      : loc.vaultA11yFavorite,
                  onTap: () async {
                    final repo = ref.read(vaultRepositoryProvider);
                    await repo?.toggleFavorite(item);
                    if (context.mounted) {
                      ref.invalidate(vaultItemDetailProvider(item.id));
                    }
                  },
                  child: GlassPill(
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
                ),
                const SizedBox(width: 6),
                GlassPill(
                  onTap: onEdit,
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

    for (final url in d.urls) {
      if (url.trim().isEmpty) continue;
      credentials.add(_FieldRow(
        icon: Icons.link_rounded,
        label: loc.vaultDetailFieldWebsite,
        value: url,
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
        key: const ValueKey('login-password'),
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
          maxLines: null,
          copyable: true,
        ),
      ));
    }

    widgets.addAll(_customFieldSections(loc, d.customFields));

    if (d.passwordHistory.isNotEmpty) {
      widgets.add(
        _SectionHeader(label: loc.vaultDetailSectionPasswordHistory),
      );
      widgets.add(_PasswordHistoryCard(history: d.passwordHistory));
    }

    widgets.add(_SectionHeader(label: loc.vaultDetailSectionHistory));
    widgets.add(_HistoryCard(item: detail.item));
    return widgets;
  }

  /// 自定义字段段：四种条目共用。隐藏的字段用带显隐的行。
  List<Widget> _customFieldSections(
    AppLocalizations loc,
    List<CustomField> fields,
  ) {
    if (fields.isEmpty) return const [];
    return [
      _SectionHeader(label: loc.vaultDetailSectionCustom),
      GlassCard(
        padding: EdgeInsets.zero,
        child: _DividedColumn(
          children: [
            for (final (i, f) in fields.indexed)
              if (f.hidden)
                // 按字段加 key：前面的字段被删掉后，后面的行挪上来，不能沿用别的字段的“已显示”
                _PasswordFieldRow(
                  key: ValueKey('custom-$i-${f.name}'),
                  icon: Icons.tune_rounded,
                  value: f.value,
                  label: f.name,
                )
              else
                _FieldRow(
                  key: ValueKey('custom-$i-${f.name}'),
                  icon: Icons.tune_rounded,
                  label: f.name,
                  value: f.value,
                  maxLines: null,
                  copyable: true,
                ),
          ],
        ),
      ),
    ];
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
      // 和 CVV 一样默认遮挡：卡号加有效期就足够在不少地方付款了。
      // 按字段加 key：卡号被删掉后，CVV 行挪到这个位置，不能沿用卡号的“已显示”
      rows.add(_PasswordFieldRow(
        key: const ValueKey('card-number'),
        icon: Icons.credit_card_rounded,
        value: d.number!,
        label: loc.vaultEditFieldCardNumber,
        shownText: groupCardNumber(d.number!),
        hiddenText: maskCardNumber(d.number!),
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
        key: const ValueKey('card-cvv'),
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
            maxLines: null,
            copyable: true,
          ),
        ),
      ],
      ..._customFieldSections(loc, d.customFields),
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
        value: formatPersonName(d.firstName, d.lastName),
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
        maxLines: null,
        copyable: true,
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
            maxLines: null,
            copyable: true,
          ),
        ),
      ],
      ..._customFieldSections(loc, d.customFields),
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
          maxLines: null,
          copyable: d.notes.isNotEmpty,
        ),
      ),
      ..._customFieldSections(loc, d.customFields),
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

    final firstUrl = detail.loginData?.urls
        .firstWhere((u) => u.trim().isNotEmpty, orElse: () => '');
    // 头部只放主机名，完整网址在下面的字段里
    final subtitle = (firstUrl != null && firstUrl.isNotEmpty)
        ? urlHost(firstUrl)
        : (item.subtitle ?? '');
    final showSubtitle = subtitle.isNotEmpty;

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
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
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
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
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
  final bool copyable;
  final bool launchable;

  /// null 表示不限行数（备注、地址这类内容不能截断）
  final int? maxLines;

  const _FieldRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.mono = false,
    this.copyable = false,
    this.launchable = false,
    this.maxLines = 6,
  });

  @override
  Widget build(BuildContext context) {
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
                  value,
                  maxLines: maxLines,
                  overflow: maxLines == null ? null : TextOverflow.ellipsis,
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
              semanticLabel: AppLocalizations.of(context).vaultA11yOpenUrl,
              onTap: () => _openUrl(context, value),
            ),
          if (copyable)
            _ActionIcon(
              icon: Icons.content_copy_rounded,
              semanticLabel: '${AppLocalizations.of(context).commonCopy} $label',
              onTap: () => _copy(context, value, label),
            ),
        ],
      ),
    );
  }
}

/// 条目网址允许打开的 scheme。条目可能来自导入文件，这里只放行白名单：
/// javascript:、file:、data:、intent: 以及其他 App 的自定义 scheme 一律不打开。
const _launchableSchemes = {'http', 'https', 'ftp', 'ftps', 'sftp', 'ssh'};

/// `scheme:` 开头视为已写 scheme；`example.com:8443` 这种 host:port 不算。
final _explicitSchemePattern =
    RegExp(r'^[a-zA-Z][a-zA-Z0-9+.\-]*:(?!\d+(?:[/?#]|$))');

/// 解析条目里保存的网址，不能打开时返回 null。没写 scheme 的按 https 处理。
Uri? _parseLaunchableUrl(String raw) {
  final value = raw.trim();
  if (value.isEmpty) return null;
  final hasScheme = _explicitSchemePattern.hasMatch(value);
  // Uri 会把 scheme 转成小写，HTTPS:// 也能匹配白名单
  final uri = Uri.tryParse(hasScheme ? value : 'https://$value');
  if (uri == null || uri.host.isEmpty) return null;
  return _launchableSchemes.contains(uri.scheme) ? uri : null;
}

Future<void> _openUrl(BuildContext context, String value) async {
  final loc = AppLocalizations.of(context);
  final uri = _parseLaunchableUrl(value);
  var opened = false;
  if (uri != null) {
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
  }
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(loc.vaultDetailOpenUrlFailed)),
    );
  }
}

Future<void> _copy(BuildContext context, String value, String label) async {
  final loc = AppLocalizations.of(context);
  final copied = await ClipboardService.copyWithAutoClear(value);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          copied
              ? loc.vaultDetailCopiedAutoClear(label)
              : loc.snackCopyFailed(label),
        ),
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;
  const _ActionIcon({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // 看得见的方块还是 28，点击区扩到 40（两个按钮之间的 4 像素间距算在点击区里）
    return _HitArea(
      label: semanticLabel,
      onTap: onTap,
      margin: const EdgeInsets.only(left: 4),
      child: Container(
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

/// 给小图标按钮扩大点击区并加读屏标签，看得见的部分 [child] 大小不变。
///
/// 点击区至少 40×40，[child] 居中。[margin] 是原来按钮之间的间距，
/// 算进点击区，不会让一排按钮变宽。
class _HitArea extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Widget child;
  final EdgeInsets margin;

  const _HitArea({
    required this.label,
    required this.onTap,
    required this.child,
    this.margin = EdgeInsets.zero,
  });

  static const double minSize = 40;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: margin,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: minSize - margin.horizontal,
              minHeight: minSize,
            ),
            child: Center(widthFactor: 1, heightFactor: 1, child: child),
          ),
        ),
      ),
    );
  }
}

// ── 密码字段：带显隐 ─────────────────────────────────────────────────

class _PasswordFieldRow extends StatefulWidget {
  final String value;
  final String label;
  final IconData icon;

  /// 显示和遮挡时的文字；不传时分别是 [value] 和一串圆点。复制的始终是 [value]。
  final String? shownText;
  final String? hiddenText;

  const _PasswordFieldRow({
    super.key,
    required this.value,
    required this.label,
    this.icon = Icons.lock_outline_rounded,
    this.shownText,
    this.hiddenText,
  });

  @override
  State<_PasswordFieldRow> createState() => _PasswordFieldRowState();
}

class _PasswordFieldRowState extends State<_PasswordFieldRow> {
  bool _show = false;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Icon(widget.icon, size: 18, color: GlassColors.ink45),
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
                  _show
                      ? (widget.shownText ?? widget.value)
                      : (widget.hiddenText ?? '•' * 12),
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
            semanticLabel:
                '${_show ? loc.vaultA11yHide : loc.vaultA11yShow} ${widget.label}',
            onTap: () => setState(() => _show = !_show),
          ),
          _ActionIcon(
            icon: Icons.content_copy_rounded,
            semanticLabel: '${loc.commonCopy} ${widget.label}',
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
  TotpConfig? _config;
  String _code = '';
  int _secondsLeft = 0;

  @override
  void initState() {
    super.initState();
    _config = TotpConfig.tryParse(widget.secret);
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(_refresh);
    });
  }

  @override
  void didUpdateWidget(covariant _TotpRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.secret != widget.secret) {
      _config = TotpConfig.tryParse(widget.secret);
      _refresh();
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _refresh() {
    final config = _config;
    if (config == null) {
      _code = '';
      _secondsLeft = 0;
      return;
    }
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    _code = config.generate(nowMs);
    _secondsLeft = config.secondsLeft(nowMs);
  }

  /// 从中间分成两段，6 位仍是 123 456，8 位是 1234 5678。
  String _formatCode(String code) {
    if (code.length < 4) return code;
    final mid = code.length ~/ 2;
    return '${code.substring(0, mid)} ${code.substring(mid)}';
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final config = _config;
    final display =
        config == null ? loc.vaultDetailTotpInvalidKey : _formatCode(_code);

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
                // 位数多时缩小显示，避免换行
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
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
                ),
              ],
            ),
          ),
          if (config != null) ...[
            SizedBox(
              width: 32,
              height: 32,
              child: CustomPaint(
                painter: _TotpRingPainter(_secondsLeft / config.period),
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
              semanticLabel: '${loc.commonCopy} ${loc.vaultEditFieldTotp}',
              onTap: () => _copy(context, _code, loc.vaultEditFieldTotp),
            ),
          ],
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

// ── 密码历史：默认收起，展开后每条可显示 / 复制 ──────────────────────

String _formatDateTime(int ms) {
  final dt = DateTime.fromMillisecondsSinceEpoch(ms);
  String two(int v) => v.toString().padLeft(2, '0');
  return '${dt.year}-${two(dt.month)}-${two(dt.day)} '
      '${two(dt.hour)}:${two(dt.minute)}';
}

class _PasswordHistoryCard extends StatefulWidget {
  final List<PasswordHistoryEntry> history;
  const _PasswordHistoryCard({required this.history});

  @override
  State<_PasswordHistoryCard> createState() => _PasswordHistoryCardState();
}

class _PasswordHistoryCardState extends State<_PasswordHistoryCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final history = widget.history;
    return GlassCard(
      padding: EdgeInsets.zero,
      child: _DividedColumn(
        children: [
          if (_expanded)
            for (final (i, e) in history.indexed)
              _PasswordFieldRow(
                // 按时间加 key：保存后历史往后挪一位，显示状态不能跟着位置走
                key: ValueKey('history-${e.changedAt}-$i'),
                icon: Icons.history_rounded,
                value: e.password,
                label: loc.vaultDetailPasswordHistoryEntry(
                  _formatDateTime(e.changedAt),
                ),
              ),
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    const Icon(
                      Icons.history_rounded,
                      size: 18,
                      color: GlassColors.ink45,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _expanded
                            ? loc.vaultDetailPasswordHistoryHide
                            : loc.vaultDetailPasswordHistoryShow(
                                history.length),
                        style: const TextStyle(
                          fontSize: 14,
                          color: GlassColors.ink,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                    Icon(
                      _expanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      size: 18,
                      color: GlassColors.ink40,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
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
          final ok = await showGlassConfirm(
            context: context,
            // 和列表左滑删除用同一套文案：删的不一定是密码，而且是进废纸篓
            title: loc.vaultListTrashDialogTitle,
            content: loc.vaultListTrashDialogContent(detail.item.title),
            cancelLabel: loc.commonCancel,
            confirmLabel: loc.vaultListTrashConfirm,
            destructive: true,
            icon: GlassDialogIcon.trash,
          );
          if (ok && context.mounted) {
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
