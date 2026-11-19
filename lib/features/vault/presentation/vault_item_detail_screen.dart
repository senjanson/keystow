import 'dart:async';
import 'dart:math' as math;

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

class _VaultItemDetailScreenState extends ConsumerState<VaultItemDetailScreen> {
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
          loading: () => Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: context.skin.accent,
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

/// 返回按钮：只有图标。能退就退，退不了（直接打开的详情页）回密码库首页。
class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return GlassIconButton(
      icon: Icons.arrow_back_rounded,
      label: AppLocalizations.of(context).vaultA11yBack,
      onTap: () => context.canPop() ? context.pop() : context.go('/vault'),
    );
  }
}

/// 顶栏外层：和 [GlassPageHeader] 一样，左右少 3 留给按钮自带的透明点按区，高 44。
class _TopBar extends StatelessWidget {
  final List<Widget> children;
  const _TopBar({required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding - 3, 4, kHPadding - 3, 2),
      child: SizedBox(
        height: 44,
        child: Row(children: children),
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
          const _TopBar(children: [_BackButton()]),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: kHPadding),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: context.skin.textSecondary,
                  ),
                ),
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
    final skin = context.skin;
    final item = detail.item;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          // 顶栏：返回、收藏、编辑、更多
          _TopBar(
            children: [
              const _BackButton(),
              const Spacer(),
              GlassTapTarget(
                label: item.isFavorite
                    ? loc.vaultA11yUnfavorite
                    : loc.vaultA11yFavorite,
                onTap: () => _toggleFavorite(context, ref),
                child: Padding(
                  padding: GlassIconButton.hitPadding,
                  child: GlassPill(
                    onTap: () => _toggleFavorite(context, ref),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Icon(
                      item.isFavorite
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: 17,
                      color: item.isFavorite
                          ? skin.textPrimary
                          : skin.textSecondary,
                    ),
                  ),
                ),
              ),
              GlassTapTarget(
                label: loc.commonEdit,
                onTap: onEdit,
                child: Padding(
                  padding: GlassIconButton.hitPadding,
                  child: GlassPill(
                    onTap: onEdit,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      loc.commonEdit,
                      style: TextStyle(
                        fontSize: 13,
                        color: skin.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
              _MoreMenu(detail: detail),
            ],
          ),

          // 头部跟字段一起滚动
          Expanded(
            child: ListView(
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom + 24,
              ),
              children: [
                Padding(
                  padding:
                      const EdgeInsets.fromLTRB(kHPadding, 8, kHPadding, 4),
                  child: _Hero(detail: detail),
                ),
                ..._buildFields(context, detail),
                _HistoryFooter(item: item),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleFavorite(BuildContext context, WidgetRef ref) async {
    final item = detail.item;
    final repo = ref.read(vaultRepositoryProvider);
    await repo?.toggleFavorite(item);
    if (context.mounted) {
      ref.invalidate(vaultItemDetailProvider(item.id));
    }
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
        showStrength: true,
      ));
    }

    if (credentials.isNotEmpty) {
      widgets.add(_SectionHeader(label: loc.vaultDetailSectionCredentials));
      widgets.add(GlassCard(
        padding: EdgeInsets.zero,
        child: _DividedColumn(children: credentials),
      ));
    }

    // 验证码单独一张卡，紧跟在凭据后面
    if (d.totp != null && d.totp!.isNotEmpty) {
      widgets.add(SizedBox(height: credentials.isEmpty ? 8 : 12));
      widgets.add(_TotpCard(secret: d.totp!));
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
    ];
  }

  List<Widget> _identitySections(BuildContext context, VaultItemDetail detail) {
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
    ];
  }
}

// ── Hero：左图标、右标题和网址 ────────────────────────────────────────

class _Hero extends StatelessWidget {
  final VaultItemDetail detail;
  const _Hero({required this.detail});

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final item = detail.item;

    final firstUrl = detail.loginData?.urls
        .firstWhere((u) => u.trim().isNotEmpty, orElse: () => '');
    // 头部只放主机名，完整网址在下面的字段里
    final subtitle = (firstUrl != null && firstUrl.isNotEmpty)
        ? urlHost(firstUrl)
        : (item.subtitle ?? '');
    final showSubtitle = subtitle.isNotEmpty;

    return Row(
      children: [
        VaultItemIcon(
          iconType: item.iconType,
          iconValue: item.iconValue,
          itemType: item.type,
          size: 48,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                  height: 1.2,
                  color: skin.textPrimary,
                ),
              ),
              if (showSubtitle) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: skin.textTertiary,
                    fontFamily: kMonoFamily,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ── 密码强度条：细条 + 文字 ──────────────────────────────────────────

class _StrengthBar extends StatelessWidget {
  final PasswordStrength strength;
  const _StrengthBar({required this.strength});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final (label, color, fraction) = switch (strength) {
      PasswordStrength.weak => (loc.authSetupStrengthWeak, skin.danger, 0.25),
      PasswordStrength.fair => (loc.authSetupStrengthFair, skin.warning, 0.5),
      PasswordStrength.strong => (
          loc.authSetupStrengthStrong,
          skin.success,
          0.75
        ),
      PasswordStrength.veryStrong => (
          loc.authSetupStrengthVeryStrong,
          skin.success,
          1.0
        ),
    };
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(kPillRadius),
            child: SizedBox(
              height: 3,
              child: Stack(
                children: [
                  Positioned.fill(child: ColoredBox(color: skin.fillSubtle)),
                  FractionallySizedBox(
                    widthFactor: fraction,
                    heightFactor: 1,
                    child: ColoredBox(color: color),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${loc.authSetupStrengthLabel} · $label',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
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
      padding: const EdgeInsets.fromLTRB(kHPadding + 4, 16, kHPadding + 4, 6),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: context.skin.textTertiary,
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
    final divider = context.skin.divider;
    return Column(
      children: [
        for (int i = 0; i < children.length; i++)
          Container(
            decoration: BoxDecoration(
              border: i == children.length - 1
                  ? null
                  : Border(
                      bottom: BorderSide(color: divider, width: 0.5),
                    ),
            ),
            child: children[i],
          ),
      ],
    );
  }
}

// ── 字段行：左 icon + 上 label / 下 value + 右操作 ───────────────────

/// 行的公共外壳：最小高 44；[onTap] 不为空时整行可点（点了复制）。
///
/// 外包 `Semantics(container: true)`，行里的文字合成一个读屏节点，
/// 右侧独立按钮自己再包一层 container，不会并进这一行。
class _RowShell extends StatelessWidget {
  final VoidCallback? onTap;
  final Widget child;

  /// 读屏提示（例如「复制」），只在可点时给
  final String? hint;

  const _RowShell({required this.onTap, required this.child, this.hint});

  /// 左右 16，和其他页面卡片里的 GlassRow 一致
  static const padding = EdgeInsets.symmetric(horizontal: 16, vertical: 10);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: onTap != null,
      hint: onTap != null ? hint : null,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// 字段行左侧图标
class _LeadingIcon extends StatelessWidget {
  final IconData icon;
  const _LeadingIcon(this.icon);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Icon(icon, size: 18, color: context.skin.textTertiary),
    );
  }
}

/// 字段标签（值上面那行小字）
class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: context.skin.textTertiary,
        letterSpacing: 0.4,
      ),
    );
  }
}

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
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return _RowShell(
      onTap: copyable ? () => _copy(context, value, label) : null,
      hint: loc.commonCopy,
      child: Row(
        children: [
          _LeadingIcon(icon),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _FieldLabel(label),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: maxLines,
                  overflow: maxLines == null ? null : TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    color: skin.textPrimary,
                    fontFamily: mono ? kMonoFamily : null,
                    letterSpacing: mono ? -0.1 : -0.2,
                  ),
                ),
              ],
            ),
          ),
          if (launchable)
            _RowButton(
              icon: Icons.open_in_new_rounded,
              semanticLabel: loc.vaultA11yOpenUrl,
              onTap: () => _openUrl(context, value),
            ),
          if (copyable) const _CopyHint(),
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

/// 行内独立按钮（打开网址、显示/隐藏）：看得见的方块 28，点按区 40×40。
///
/// 外包 `Semantics(container: true)`，否则读屏标签会并进整行节点；
/// 手势比外层整行的 `InkWell` 更深，点它不会同时触发整行复制。
class _RowButton extends StatelessWidget {
  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;
  const _RowButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Semantics(
      container: true,
      child: GlassTapTarget(
        label: semanticLabel,
        onTap: onTap,
        child: SizedBox.square(
          dimension: kMinTapTarget,
          child: Center(
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: skin.fillSubtle,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 14, color: skin.textSecondary),
            ),
          ),
        ),
      ),
    );
  }
}

/// 整行可复制时右侧的复制图标：只是提示，不单独响应点按，读屏也不读。
class _CopyHint extends StatelessWidget {
  const _CopyHint();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: ExcludeSemantics(
        child: Icon(
          Icons.content_copy_rounded,
          size: 15,
          color: context.skin.textDisabled,
        ),
      ),
    );
  }
}

// ── 密码字段：整行复制，显隐单独点 ───────────────────────────────────

class _PasswordFieldRow extends StatefulWidget {
  final String value;
  final String label;
  final IconData icon;

  /// 显示和遮挡时的文字；不传时分别是 [value] 和一串圆点。复制的始终是 [value]。
  final String? shownText;
  final String? hiddenText;

  /// 在值下面画强度条（只给登录条目的当前密码）
  final bool showStrength;

  const _PasswordFieldRow({
    super.key,
    required this.value,
    required this.label,
    this.icon = Icons.lock_outline_rounded,
    this.shownText,
    this.hiddenText,
    this.showStrength = false,
  });

  @override
  State<_PasswordFieldRow> createState() => _PasswordFieldRowState();
}

class _PasswordFieldRowState extends State<_PasswordFieldRow> {
  bool _show = false;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final strength =
        widget.showStrength ? PasswordGenerator.evaluate(widget.value) : null;
    return _RowShell(
      onTap: () => _copy(context, widget.value, widget.label),
      hint: loc.commonCopy,
      child: Row(
        children: [
          _LeadingIcon(widget.icon),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _FieldLabel(widget.label),
                const SizedBox(height: 2),
                Text(
                  _show
                      ? (widget.shownText ?? widget.value)
                      : (widget.hiddenText ?? '•' * 12),
                  style: TextStyle(
                    fontSize: 15,
                    color: skin.textPrimary,
                    fontFamily: kMonoFamily,
                    letterSpacing: -0.1,
                  ),
                ),
                if (strength != null) ...[
                  const SizedBox(height: 8),
                  _StrengthBar(strength: strength),
                ],
              ],
            ),
          ),
          _RowButton(
            icon: _show
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            semanticLabel:
                '${_show ? loc.vaultA11yHide : loc.vaultA11yShow} ${widget.label}',
            onTap: () => setState(() => _show = !_show),
          ),
          const _CopyHint(),
        ],
      ),
    );
  }
}

// ── 验证码卡片（实时刷新 + 倒计时环，整卡点了复制当前验证码） ─────────

class _TotpCard extends StatefulWidget {
  final String secret;
  const _TotpCard({required this.secret});

  @override
  State<_TotpCard> createState() => _TotpCardState();
}

class _TotpCardState extends State<_TotpCard> {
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
  void didUpdateWidget(covariant _TotpCard oldWidget) {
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
    final skin = context.skin;
    final config = _config;
    final label = loc.vaultDetailTotpCode;
    final display =
        config == null ? loc.vaultDetailTotpInvalidKey : _formatCode(_code);

    return GlassCard(
      padding: EdgeInsets.zero,
      child: Semantics(
        container: true,
        button: config != null,
        hint: config != null ? loc.commonCopy : null,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            // 复制的是点下那一刻的验证码，不是密钥
            onTap: config == null ? null : () => _copy(context, _code, label),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.timer_outlined,
                              size: 15,
                              color: skin.textTertiary,
                            ),
                            const SizedBox(width: 6),
                            Flexible(child: _FieldLabel(label)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        // 位数多时缩小显示，避免换行
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            display,
                            style: TextStyle(
                              fontSize: config == null ? 15 : 28,
                              fontWeight: FontWeight.w600,
                              color: skin.textPrimary,
                              fontFamily: kMonoFamily,
                              letterSpacing: config == null ? 0 : 4,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (config != null) ...[
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 40,
                      height: 40,
                      child: CustomPaint(
                        painter: _TotpRingPainter(
                          pct: _secondsLeft / config.period,
                          track: skin.fillSubtle,
                          progress: skin.textPrimary,
                        ),
                        child: Center(
                          child: Text(
                            '$_secondsLeft',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: skin.textPrimary,
                              fontFamily: kMonoFamily,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const _CopyHint(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TotpRingPainter extends CustomPainter {
  final double pct;
  final Color track;
  final Color progress;
  _TotpRingPainter({
    required this.pct,
    required this.track,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const stroke = 2.5;
    final r = math.min(size.width, size.height) / 2 - stroke;
    final trackPaint = Paint()
      ..color = track
      ..strokeWidth = stroke
      ..style = PaintingStyle.stroke;
    final progressPaint = Paint()
      ..color = progress
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, r, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r),
      -math.pi / 2,
      pct * 2 * math.pi,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TotpRingPainter old) =>
      old.pct != pct || old.track != track || old.progress != progress;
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
    final skin = context.skin;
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
          _RowShell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              children: [
                const _LeadingIcon(Icons.history_rounded),
                Expanded(
                  child: Text(
                    _expanded
                        ? loc.vaultDetailPasswordHistoryHide
                        : loc.vaultDetailPasswordHistoryShow(history.length),
                    style: TextStyle(
                      fontSize: 15,
                      color: skin.textPrimary,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                Icon(
                  _expanded
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  size: 18,
                  color: skin.textTertiary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── 页面底部：创建 · 修改 · 最近使用 ────────────────────────────────

class _HistoryFooter extends StatelessWidget {
  final VaultItemModel item;
  const _HistoryFooter({required this.item});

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
    final parts = [
      '${loc.vaultDetailHistoryCreated} ${_format(context, item.createdAt)}',
      '${loc.vaultDetailHistoryModified} ${_format(context, item.updatedAt)}',
      '${loc.vaultDetailHistoryLastUsed} ${_format(context, item.lastUsedAt)}',
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding, 24, kHPadding, 0),
      child: Text(
        parts.join('  ·  '),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12,
          color: context.skin.textTertiary,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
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
      // 药丸外留一圈透明边，整块点按区不小于 40
      child: const Padding(
        padding: GlassIconButton.hitPadding,
        child: GlassIconPill(icon: Icons.more_horiz_rounded),
      ),
    );
  }
}
