import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/crypto/password_generator.dart';
import '../../../core/crypto/totp.dart';
import '../../../core/security/clipboard_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/glass_dialog.dart';
import '../../../core/theme/keys/key_art.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/person_name.dart';
import '../domain/url_host.dart';
import '../domain/vault_item_model.dart';
import '../providers/vault_providers.dart';
import 'widgets/card_number.dart';
import 'widgets/vault_item_detail_hero.dart';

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
      backgroundColor: context.skin.bg,
      body: detailAsync.when(
        loading: () => Center(
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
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
    );
  }
}

/// 能退就退，退不了（直接打开的详情页）回密码库首页。
void _back(BuildContext context) =>
    context.canPop() ? context.pop() : context.go('/vault');

/// 读取失败或条目不存在时的页面。macOS 没有返回手势，不留按钮就退不出去。
class _MessageView extends StatelessWidget {
  final String message;
  const _MessageView({required this.message});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(kHPadding, 4, kHPadding, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: GlassIconButton(
                icon: Icons.arrow_back_rounded,
                label: AppLocalizations.of(context).vaultA11yBack,
                onTap: () => _back(context),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(kHPadding),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                    color: context.skin.textTertiary,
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

/// 面板内容的左右边距
const double _kSide = 22;

class _DetailView extends ConsumerWidget {
  final VaultItemDetail detail;
  final VoidCallback onEdit;
  const _DetailView({required this.detail, required this.onEdit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = detail.item;
    final skin = context.skin;
    // 钥匙的样子只由编号和图标名决定，不能传入任何条目内容
    final palette = KeyPalette.of(
      itemId: item.id,
      brandKey: item.iconType == VaultIconType.preset ? item.iconValue : null,
    );
    final ground = skin.isDark
        ? Color.alphaBlend(const Color(0x14000000), palette.ground)
        : palette.ground;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // 状态栏压在色块上，图标颜色跟色块深浅走，不跟界面深浅走
      value: AppTheme.overlayStyleFor(skin).copyWith(
        statusBarIconBrightness:
            palette.isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness:
            palette.isDark ? Brightness.dark : Brightness.light,
      ),
      child: VaultItemDetailScroll(
        hero: VaultItemDetailHero(
          title: item.title,
          subtitle: _subtitle,
          shape: KeyShape.forId(item.id),
          palette: palette,
          ground: ground,
          isFavorite: item.isFavorite,
          onBack: () => _back(context),
          onToggleFavorite: () => _toggleFavorite(context, ref),
          onEdit: onEdit,
          more: _MoreMenu(detail: detail, ink: palette.ink),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ..._sections(AppLocalizations.of(context), ground, palette),
            _TimesCard(item: item),
          ],
        ),
      ),
    );
  }

  /// 标题下面一行：登录是主机名，银行卡是卡组织，其余是条目自己的副标题
  String get _subtitle {
    final url = detail.loginData?.urls
        .firstWhere((u) => u.trim().isNotEmpty, orElse: () => '');
    if (url != null && url.isNotEmpty) return urlHost(url);
    final brand = detail.cardData?.brand ?? '';
    if (brand.isNotEmpty) return brand;
    return detail.item.subtitle ?? '';
  }

  Future<void> _toggleFavorite(BuildContext context, WidgetRef ref) async {
    final item = detail.item;
    final repo = ref.read(vaultRepositoryProvider);
    await repo?.toggleFavorite(item);
    if (context.mounted) {
      ref.invalidate(vaultItemDetailProvider(item.id));
    }
  }

  List<Widget> _sections(
    AppLocalizations loc,
    Color ground,
    KeyPalette palette,
  ) =>
      switch (detail.item.type) {
        VaultItemType.login => _loginSections(loc, ground, palette.ink),
        VaultItemType.card => _cardSections(loc, ground, palette.ink),
        VaultItemType.identity => _identitySections(loc),
        VaultItemType.secureNote => _noteSections(loc),
      };

  List<Widget> _loginSections(AppLocalizations loc, Color ground, Color ink) {
    final d = detail.loginData ?? const LoginData();
    final password = d.password ?? '';
    final totp = d.totp ?? '';
    return [
      if (password.isNotEmpty)
        _SecretBlock(
          key: const ValueKey('login-password'),
          value: password,
          label: loc.vaultEditFieldPassword,
          copyLabel: loc.vaultListQuickCopyCopyPassword,
          showStrength: true,
        ),
      if (totp.isNotEmpty)
        Padding(
          key: const ValueKey('login-totp'),
          padding: EdgeInsets.fromLTRB(
            kHPadding,
            password.isEmpty ? 0 : 10,
            kHPadding,
            0,
          ),
          child: _TotpBlock(secret: totp, ground: ground, ink: ink),
        ),
      _Rows(
        children: [
          if ((d.username ?? '').isNotEmpty)
            _FieldRow(
              label: loc.vaultEditFieldUsername,
              value: d.username!,
              ltr: true,
              copyable: true,
            ),
          for (final url in d.urls)
            if (url.trim().isNotEmpty)
              _FieldRow(
                label: loc.vaultDetailFieldWebsite,
                value: url,
                ltr: true,
                copyable: true,
                launchable: true,
              ),
        ],
      ),
      ..._notesSection(loc, d.notes),
      ..._customFieldSections(loc, d.customFields),
      if (d.passwordHistory.isNotEmpty)
        _PasswordHistory(history: d.passwordHistory),
    ];
  }

  List<Widget> _notesSection(AppLocalizations loc, String? notes) => [
        if ((notes ?? '').isNotEmpty) ...[
          _SectionTitle(label: loc.vaultEditSectionNotes),
          _LongText(text: notes!, copyLabel: loc.vaultEditFieldNote),
        ],
      ];

  /// 自定义字段段：四种条目共用。隐藏的字段用带显隐的行。
  List<Widget> _customFieldSections(
    AppLocalizations loc,
    List<CustomField> fields,
  ) {
    if (fields.isEmpty) return const [];
    return [
      _SectionTitle(label: loc.vaultDetailSectionCustom),
      _Rows(
        gap: 0,
        children: [
          for (final (i, f) in fields.indexed)
            if (f.hidden)
              // 按字段加 key：前面的字段被删掉后，后面的行挪上来，不能沿用别的字段的“已显示”
              _SecretRow(
                key: ValueKey('custom-$i-${f.name}'),
                value: f.value,
                label: f.name,
              )
            else
              _FieldRow(
                key: ValueKey('custom-$i-${f.name}'),
                label: f.name,
                value: f.value,
                maxLines: null,
                copyable: true,
              ),
        ],
      ),
    ];
  }

  List<Widget> _cardSections(AppLocalizations loc, Color ground, Color ink) {
    final d = detail.cardData ?? const CardData();
    final number = d.number ?? '';
    final hasExpiry = d.expMonth != null || d.expYear != null;
    final hasCvv = (d.cvv ?? '').isNotEmpty;
    return [
      if (number.isNotEmpty)
        // 和 CVV 一样默认遮挡：卡号加有效期就足够在不少地方付款了。
        // 按字段加 key：卡号被删掉后，下面的内容挪到这个位置，不能沿用卡号的“已显示”
        _SecretBlock(
          key: const ValueKey('card-number'),
          value: number,
          label: loc.vaultEditFieldCardNumber,
          copyLabel: loc.vaultListQuickCopyCopyCardNumber,
          shownText: groupCardNumber(number),
          hiddenText: maskCardNumber(number),
        ),
      if (hasExpiry || hasCvv)
        Padding(
          key: const ValueKey('card-tiles'),
          padding: EdgeInsets.fromLTRB(
            kHPadding,
            number.isEmpty ? 0 : 10,
            kHPadding,
            0,
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (hasExpiry)
                  Expanded(
                    child: _Tile(
                      ground: ground,
                      ink: ink,
                      label: loc.vaultDetailFieldExpiry,
                      text: '${d.expMonth ?? '--'} / ${d.expYear ?? '--'}',
                    ),
                  ),
                if (hasExpiry && hasCvv) const SizedBox(width: 10),
                if (hasCvv)
                  Expanded(
                    key: const ValueKey('card-cvv'),
                    child: _CvvTile(cvv: d.cvv!, ground: ground, ink: ink),
                  ),
              ],
            ),
          ),
        ),
      _Rows(
        children: [
          if ((d.cardholderName ?? '').isNotEmpty)
            _FieldRow(
              label: loc.vaultEditFieldCardholder,
              value: d.cardholderName!,
              copyable: true,
            ),
          if ((d.brand ?? '').isNotEmpty)
            _FieldRow(label: loc.vaultEditFieldCardBrand, value: d.brand!),
        ],
      ),
      ..._notesSection(loc, d.notes),
      ..._customFieldSections(loc, d.customFields),
    ];
  }

  List<Widget> _identitySections(AppLocalizations loc) {
    final d = detail.identityData ?? const IdentityData();
    final name = formatPersonName(d.firstName, d.lastName);
    return [
      if (name.isNotEmpty) _NameBlock(name: name),
      _Rows(
        children: [
          if ((d.email ?? '').isNotEmpty)
            _FieldRow(
              label: loc.vaultEditFieldEmail,
              value: d.email!,
              ltr: true,
              copyable: true,
            ),
          if ((d.phone ?? '').isNotEmpty)
            _FieldRow(
              label: loc.vaultEditFieldPhone,
              value: d.phone!,
              ltr: true,
              copyable: true,
            ),
          if ((d.address ?? '').isNotEmpty)
            _FieldRow(
              label: loc.vaultEditFieldAddress,
              value: d.address!,
              maxLines: null,
              copyable: true,
            ),
        ],
      ),
      ..._notesSection(loc, d.notes),
      ..._customFieldSections(loc, d.customFields),
    ];
  }

  List<Widget> _noteSections(AppLocalizations loc) {
    final d = detail.secureNoteData ?? const SecureNoteData(notes: '');
    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: _kSide),
        child: _FieldLabel(loc.vaultDetailFieldContent),
      ),
      if (d.notes.isNotEmpty)
        _LongText(
          text: d.notes,
          copyLabel: loc.vaultDetailFieldContent,
          large: true,
        ),
      ..._customFieldSections(loc, d.customFields),
    ];
  }
}

// ── 密码、卡号：大字 + 复制按钮 + 显隐按钮 ──────────────────────────

/// 遮挡时的文字。圆点个数固定，不透露实际长度。
const String _kMask = '••••••••••••';

/// 密码字符分色：数字和符号各一种颜色，字母用主文字色。
TextSpan _secretSpan(AppSkin skin, String text) {
  final digit = RegExp(r'\d');
  final symbol = RegExp(r'[^\p{L}\p{M}\d\s•]', unicode: true);
  return TextSpan(
    children: [
      for (final ch in text.characters)
        TextSpan(
          text: ch,
          style: digit.hasMatch(ch)
              ? TextStyle(color: skin.passwordDigit)
              : symbol.hasMatch(ch)
                  ? TextStyle(color: skin.passwordSymbol)
                  : null,
        ),
    ],
  );
}

/// 折成长度相近的几行，10 个字以内不折。自动折行会在连字符处断开，几行长短不一。
String _splitSecret(String text, int perLine) {
  final chars = text.characters.toList();
  if (chars.length <= math.min(10, perLine)) return text;
  final lines = math.max(2, (chars.length / perLine).ceil());
  final per = (chars.length / lines).ceil();
  return [
    for (var i = 0; i < chars.length; i += per)
      chars.sublist(i, math.min(i + per, chars.length)).join(),
  ].join('\n');
}

class _SecretBlock extends StatefulWidget {
  final String value;
  final String label;
  final String copyLabel;

  /// 按 4 位分组的卡号；不传时按密码显示。复制的始终是 [value]。
  final String? shownText;
  final String? hiddenText;

  /// 标签行尾画强度（只给登录条目的当前密码）
  final bool showStrength;

  const _SecretBlock({
    super.key,
    required this.value,
    required this.label,
    required this.copyLabel,
    this.shownText,
    this.hiddenText,
    this.showStrength = false,
  });

  @override
  State<_SecretBlock> createState() => _SecretBlockState();
}

class _SecretBlockState extends State<_SecretBlock> {
  bool _show = false;

  static const _style = TextStyle(
    fontFamily: kMonoFamily,
    fontSize: 31,
    height: 40 / 31,
    fontWeight: FontWeight.w700,
    letterSpacing: 1,
  );

  Widget _text(BuildContext context) {
    final grouped = widget.shownText != null;
    final text = _show
        ? (widget.shownText ?? widget.value)
        : (widget.hiddenText ?? _kMask);
    return LayoutBuilder(builder: (context, c) {
      final painter = TextPainter(
        text: TextSpan(
          text: '0',
          style: DefaultTextStyle.of(context).style.merge(_style),
        ),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final charWidth = painter.width;
      painter.dispose();
      final perLine = math.max(1, ((c.maxWidth - 1) / charWidth).floor());
      final span = grouped
          ? TextSpan(text: text)
          : _secretSpan(context.skin, _splitSecret(text, perLine));
      return ConstrainedBox(
        // 卡号靠组间空格折行，收窄到每行两组
        constraints: BoxConstraints(
          maxWidth: grouped ? math.min(c.maxWidth, charWidth * 11) : c.maxWidth,
        ),
        child: Text.rich(
          span,
          // 折行是为了好认，读屏要读完整的一串
          semanticsLabel: text,
          textDirection: TextDirection.ltr,
          textWidthBasis: TextWidthBasis.longestLine,
          style: _style.copyWith(color: context.skin.textPrimary),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    void copy() => _copy(context, widget.value, widget.label);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RowShell(
          onTap: copy,
          hint: loc.commonCopy,
          padding: const EdgeInsets.fromLTRB(_kSide, 0, _kSide, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: _FieldLabel(widget.label)),
                  if (widget.showStrength)
                    _Strength(PasswordGenerator.evaluate(widget.value)),
                ],
              ),
              const SizedBox(height: 8),
              _text(context),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(kHPadding, 8, kHPadding, 0),
          child: Row(
            children: [
              Expanded(
                child: KeyButton(
                  label: widget.copyLabel,
                  onPressed: copy,
                  minHeight: 54,
                ),
              ),
              const SizedBox(width: 8),
              GlassTapTarget(
                label: _revealLabel(loc, _show, widget.label),
                onTap: () => setState(() => _show = !_show),
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: context.skin.fillSubtle,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    _revealIcon(_show),
                    size: 22,
                    color: context.skin.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

IconData _revealIcon(bool shown) =>
    shown ? Icons.visibility_off_outlined : Icons.visibility_outlined;

String _revealLabel(AppLocalizations loc, bool shown, String field) =>
    '${shown ? loc.vaultA11yHide : loc.vaultA11yShow} $field';

/// 密码强度：四小格加文字
class _Strength extends StatelessWidget {
  final PasswordStrength strength;
  const _Strength(this.strength);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final (label, color, filled) = switch (strength) {
      PasswordStrength.weak => (loc.authSetupStrengthWeak, skin.danger, 1),
      PasswordStrength.fair => (loc.authSetupStrengthFair, skin.warning, 2),
      PasswordStrength.strong => (loc.authSetupStrengthStrong, skin.success, 3),
      PasswordStrength.veryStrong => (
          loc.authSetupStrengthVeryStrong,
          skin.success,
          4
        ),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 4; i++)
          Container(
            width: 14,
            height: 6,
            margin: const EdgeInsetsDirectional.only(end: 3),
            decoration: BoxDecoration(
              color: i < filled ? color : skin.fillStrong,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        const SizedBox(width: 4),
        Text(
          label,
          semanticsLabel: '${loc.authSetupStrengthLabel} · $label',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: skin.textTertiary,
          ),
        ),
      ],
    );
  }
}

// ── 色块：有效期、CVV、验证码 ────────────────────────────────────────

/// 和头图同色的小色块，上面小标签、下面大字。[onTap] 不为空时整块可点（点了复制）。
class _Tile extends StatelessWidget {
  final Color ground;
  final Color ink;
  final String label;
  final String text;
  final double textSize;
  final double letterSpacing;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _Tile({
    required this.ground,
    required this.ink,
    required this.label,
    required this.text,
    this.textSize = 29,
    this.letterSpacing = 0,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: onTap != null,
      hint: onTap != null ? AppLocalizations.of(context).commonCopy : null,
      child: Material(
        color: ground,
        borderRadius: BorderRadius.circular(kCardRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 84),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                16,
                11,
                trailing == null ? 16 : 6,
                11,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        // 位数多、字号大时缩小显示，避免换行
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            text,
                            textDirection: TextDirection.ltr,
                            style: TextStyle(
                              fontSize: textSize,
                              height: 1.15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: letterSpacing,
                              color: ink,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CvvTile extends StatefulWidget {
  final String cvv;
  final Color ground;
  final Color ink;
  const _CvvTile({
    required this.cvv,
    required this.ground,
    required this.ink,
  });

  @override
  State<_CvvTile> createState() => _CvvTileState();
}

class _CvvTileState extends State<_CvvTile> {
  bool _show = false;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final label = loc.vaultEditFieldCvv;
    return _Tile(
      ground: widget.ground,
      ink: widget.ink,
      label: label,
      text: _show ? widget.cvv : '•••',
      onTap: () => _copy(context, widget.cvv, label),
      trailing: _RowButton(
        icon: _revealIcon(_show),
        semanticLabel: _revealLabel(loc, _show, label),
        color: widget.ink,
        onTap: () => setState(() => _show = !_show),
      ),
    );
  }
}

/// 验证码：每秒刷新，整块点了复制当前验证码
class _TotpBlock extends StatefulWidget {
  final String secret;
  final Color ground;
  final Color ink;
  const _TotpBlock({
    required this.secret,
    required this.ground,
    required this.ink,
  });

  @override
  State<_TotpBlock> createState() => _TotpBlockState();
}

class _TotpBlockState extends State<_TotpBlock> {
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
  void didUpdateWidget(covariant _TotpBlock oldWidget) {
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
    final label = loc.vaultDetailTotpCode;
    if (config == null) {
      return _Tile(
        ground: widget.ground,
        ink: widget.ink,
        label: label,
        text: loc.vaultDetailTotpInvalidKey,
        textSize: 20,
      );
    }
    return _Tile(
      ground: widget.ground,
      ink: widget.ink,
      label: label,
      text: _formatCode(_code),
      textSize: 38,
      letterSpacing: 1,
      // 复制的是点下那一刻的验证码，不是密钥
      onTap: () => _copy(context, _code, label),
      trailing: Padding(
        padding: const EdgeInsetsDirectional.only(start: 12, end: 12),
        child: SizedBox.square(
          dimension: 46,
          // 每秒走一小格，走完就停：一直连续转会让屏幕不停重画
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: _secondsLeft / config.period),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            builder: (context, value, child) => CustomPaint(
              painter: _TotpRingPainter(pct: value, color: widget.ink),
              child: child,
            ),
            child: Center(
              child: Text(
                '$_secondsLeft',
                // 圆环大小固定，数字不跟着系统字号放大
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: widget.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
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
  final Color color;
  _TotpRingPainter({required this.pct, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 5.0;
    final center = size.center(Offset.zero);
    final r = (size.shortestSide - stroke) / 2;
    final paint = Paint()
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas
      ..drawCircle(center, r, paint..color = color.withValues(alpha: .17))
      ..drawArc(
        Rect.fromCircle(center: center, radius: r),
        -math.pi / 2,
        pct * 2 * math.pi,
        false,
        paint..color = color,
      );
  }

  @override
  bool shouldRepaint(covariant _TotpRingPainter old) =>
      old.pct != pct || old.color != color;
}

// ── 段标题和正文 ─────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String label;
  final Widget? trailing;
  const _SectionTitle({required this.label, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(_kSide, 12, _kSide, 0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinTapTarget),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  label,
                  style: context.appTitle(
                    20,
                    color: context.skin.textPrimary,
                  ),
                ),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  heightFactor: 1,
                  child: trailing!,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 备注这类大段文字，不截断，点了复制。
class _LongText extends StatelessWidget {
  final String text;
  final String copyLabel;
  final bool large;
  const _LongText({
    required this.text,
    required this.copyLabel,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    return _RowShell(
      onTap: () => _copy(context, text, copyLabel),
      hint: AppLocalizations.of(context).commonCopy,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                text,
                style: TextStyle(
                  fontSize: large ? 18 : 16,
                  height: 1.6,
                  fontWeight: FontWeight.w500,
                  color: context.skin.textPrimary,
                ),
              ),
            ),
          ),
          const _CopyHint(),
        ],
      ),
    );
  }
}

/// 身份条目的姓名大字
class _NameBlock extends StatelessWidget {
  final String name;
  const _NameBlock({required this.name});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final label = loc.vaultDetailFieldName;
    return _RowShell(
      onTap: () => _copy(context, name, label),
      hint: loc.commonCopy,
      padding: const EdgeInsetsDirectional.only(start: _kSide, end: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FieldLabel(label),
                const SizedBox(height: 4),
                Text(
                  name,
                  style: context.userTitle(
                    31,
                    color: context.skin.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const _CopyHint(),
        ],
      ),
    );
  }
}

// ── 字段行 ────────────────────────────────────────────────────────────

/// 一组字段行，行间细分割线
class _Rows extends StatelessWidget {
  final List<Widget> children;

  /// 和上面大块内容的间距
  final double gap;
  const _Rows({required this.children, this.gap = 10});

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: gap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0)
              Divider(
                // 和行一样按内容加 key，行增减时不打乱后面各行的状态
                key: ValueKey('divider-${child.key ?? i}'),
                height: 1,
                thickness: 1,
                indent: _kSide,
                endIndent: _kSide,
                color: context.skin.divider,
              ),
            child,
          ],
        ],
      ),
    );
  }
}

/// 行的公共外壳；[onTap] 不为空时整行可点（点了复制）。
///
/// 外包 `Semantics(container: true)`，行里的文字合成一个读屏节点，
/// 行尾独立按钮自己再包一层 container，不会并进这一行。
class _RowShell extends StatelessWidget {
  final VoidCallback? onTap;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double minHeight;

  /// 读屏提示（例如「复制」），只在可点时给
  final String? hint;

  const _RowShell({
    required this.onTap,
    required this.child,
    this.hint,
    this.minHeight = 0,
    // 行尾图标自带留白，少留 10 才能和文字边对齐
    this.padding = const EdgeInsetsDirectional.only(start: _kSide, end: 12),
  });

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
            constraints: BoxConstraints(minHeight: minHeight),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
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
      label,
      style: TextStyle(
        fontSize: 13,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: context.skin.textTertiary,
      ),
    );
  }
}

/// 一行：小标签、值、行尾操作
class _ValueRow extends StatelessWidget {
  final Widget label;
  final Widget value;
  final List<Widget> trailing;
  final VoidCallback? onCopy;
  const _ValueRow({
    required this.label,
    required this.value,
    required this.trailing,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return _RowShell(
      onTap: onCopy,
      hint: AppLocalizations.of(context).commonCopy,
      minHeight: 63,
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                top: 10,
                bottom: 10,
                end: trailing.isEmpty ? 10 : 0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [label, const SizedBox(height: 1), value],
              ),
            ),
          ),
          ...trailing,
          if (onCopy != null) const _CopyHint(),
        ],
      ),
    );
  }
}

class _FieldRow extends StatelessWidget {
  final String label;
  final String value;
  final bool copyable;
  final bool launchable;

  /// 网址、邮箱、电话：从右往左的界面里也从左往右显示
  final bool ltr;

  /// null 表示不限行数（地址、自定义字段这类内容不能截断）
  final int? maxLines;

  const _FieldRow({
    super.key,
    required this.label,
    required this.value,
    this.copyable = false,
    this.launchable = false,
    this.ltr = false,
    this.maxLines = 6,
  });

  @override
  Widget build(BuildContext context) {
    return _ValueRow(
      onCopy: copyable ? () => _copy(context, value, label) : null,
      label: _FieldLabel(label),
      value: Text(
        value,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
        textDirection: ltr ? TextDirection.ltr : null,
        textWidthBasis: TextWidthBasis.longestLine,
        style: TextStyle(
          fontSize: 16,
          height: 1.375,
          fontWeight: FontWeight.w700,
          color: context.skin.textPrimary,
        ),
      ),
      trailing: [
        if (launchable)
          _RowButton(
            icon: Icons.arrow_outward_rounded,
            semanticLabel: AppLocalizations.of(context).vaultA11yOpenUrl,
            onTap: () => _openUrl(context, value),
          ),
      ],
    );
  }
}

/// 默认遮挡的一行：隐藏的自定义字段、旧密码。整行复制，显隐单独点。
class _SecretRow extends StatefulWidget {
  final String value;
  final String label;

  const _SecretRow({super.key, required this.value, required this.label});

  @override
  State<_SecretRow> createState() => _SecretRowState();
}

class _SecretRowState extends State<_SecretRow> {
  bool _show = false;

  @override
  Widget build(BuildContext context) {
    return _ValueRow(
      onCopy: () => _copy(context, widget.value, widget.label),
      label: _FieldLabel(widget.label),
      value: Text.rich(
        _secretSpan(context.skin, _show ? widget.value : _kMask),
        textDirection: TextDirection.ltr,
        textWidthBasis: TextWidthBasis.longestLine,
        style: TextStyle(
          fontFamily: kMonoFamily,
          fontSize: 16,
          height: 1.375,
          fontWeight: FontWeight.w700,
          color: context.skin.textPrimary,
        ),
      ),
      trailing: [
        _RowButton(
          icon: _revealIcon(_show),
          semanticLabel: _revealLabel(
            AppLocalizations.of(context),
            _show,
            widget.label,
          ),
          onTap: () => setState(() => _show = !_show),
        ),
      ],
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

/// 行内独立按钮（打开网址、显示/隐藏），点按区 44 见方。
///
/// 外包 `Semantics(container: true)`，否则读屏标签会并进整行节点；
/// 手势比外层整行的 `InkWell` 更深，点它不会同时触发整行复制。
class _RowButton extends StatelessWidget {
  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;
  final Color? color;
  const _RowButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      child: GlassTapTarget(
        label: semanticLabel,
        onTap: onTap,
        child: SizedBox.square(
          dimension: kMinTapTarget,
          child: Icon(
            icon,
            size: 21,
            color: color ?? context.skin.textTertiary,
          ),
        ),
      ),
    );
  }
}

/// 整行可复制时行尾的复制图标：只是提示，不单独响应点按，读屏也不读。
class _CopyHint extends StatelessWidget {
  const _CopyHint();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: kMinTapTarget,
        child: Icon(
          Icons.content_copy_rounded,
          size: 19,
          color: context.skin.textTertiary,
        ),
      ),
    );
  }
}

// ── 密码历史：默认收起，展开后每条可显示 / 复制 ──────────────────────

class _PasswordHistory extends StatefulWidget {
  final List<PasswordHistoryEntry> history;
  const _PasswordHistory({required this.history});

  @override
  State<_PasswordHistory> createState() => _PasswordHistoryState();
}

class _PasswordHistoryState extends State<_PasswordHistory> {
  bool _expanded = false;

  String _date(BuildContext context, int ms) {
    final dt = DateTime.fromMillisecondsSinceEpoch(ms);
    final m = MaterialLocalizations.of(context);
    return '${m.formatShortDate(dt)} '
        '${m.formatTimeOfDay(TimeOfDay.fromDateTime(dt), alwaysUse24HourFormat: true)}';
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final history = widget.history;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(
          label: loc.vaultDetailSectionPasswordHistory,
          trailing: Semantics(
            container: true,
            button: true,
            child: InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              borderRadius: BorderRadius.circular(12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: kMinTapTarget),
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(
                    _expanded
                        ? loc.vaultDetailPasswordHistoryHide
                        : loc.vaultDetailPasswordHistoryShow(history.length),
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: context.skin.textTertiary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_expanded)
          _Rows(
            gap: 0,
            children: [
              for (final (i, e) in history.indexed)
                _SecretRow(
                  // 按时间加 key：保存后历史往后挪一位，显示状态不能跟着位置走
                  key: ValueKey('history-${e.changedAt}-$i'),
                  value: e.password,
                  label: loc.vaultDetailPasswordHistoryEntry(
                    _date(context, e.changedAt),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

// ── 页面底部：创建、修改、最近使用 ──────────────────────────────────

class _TimesCard extends StatelessWidget {
  final VaultItemModel item;
  const _TimesCard({required this.item});

  String _format(BuildContext context, int? ms) {
    final loc = AppLocalizations.of(context);
    if (ms == null) return '—';
    final dt = DateTime.fromMillisecondsSinceEpoch(ms);
    final ago = DateTime.now().difference(dt);
    if (ago.inDays < 1) {
      if (ago.inHours >= 1) return loc.vaultDetailTimeHoursAgo(ago.inHours);
      final m = ago.inMinutes;
      return m <= 0
          ? loc.vaultDetailTimeJustNow
          : loc.vaultDetailTimeMinutesAgo(m);
    }
    return MaterialLocalizations.of(context).formatShortDate(dt);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return Container(
      margin: const EdgeInsets.fromLTRB(kHPadding, 20, kHPadding, 0),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: skin.fillSubtle,
        borderRadius: BorderRadius.circular(kCardRadius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, (label, ms)) in [
            (loc.vaultDetailHistoryCreated, item.createdAt),
            (loc.vaultDetailHistoryModified, item.updatedAt),
            (loc.vaultDetailHistoryLastUsed, item.lastUsedAt),
          ].indexed) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        fontWeight: FontWeight.w500,
                        color: skin.textTertiary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    // 日期放不下就缩小，不把“日”折到下一行
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _format(context, ms),
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.35,
                          fontWeight: FontWeight.w700,
                          color: skin.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── 更多菜单 ──────────────────────────────────────────────────────────

class _MoreMenu extends ConsumerWidget {
  final VaultItemDetail detail;

  /// 色块上的文字色
  final Color ink;
  const _MoreMenu({required this.detail, required this.ink});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    return PopupMenuButton<String>(
      tooltip: loc.vaultDetailMoreTooltip,
      offset: const Offset(0, 50),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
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
            art: _TrashArt(itemId: detail.item.id),
          );
          if (ok && context.mounted) {
            final repo = ref.read(vaultRepositoryProvider);
            await repo?.delete(detail.item.id);
            if (context.mounted) context.pop();
          }
        }
      },
      child: GlassIconPill(
        icon: Icons.more_horiz_rounded,
        color: tileButtonFill(ink),
        iconColor: ink,
      ),
    );
  }
}

/// 删除确认的头图：同一把钥匙褪成灰色
class _TrashArt extends StatelessWidget {
  final String itemId;
  const _TrashArt({required this.itemId});

  @override
  Widget build(BuildContext context) {
    final palette = KeyPalette.faded(context.skin.brightness);
    return Container(
      height: 150,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.ground,
        borderRadius: BorderRadius.circular(24),
      ),
      child: LayoutBuilder(
        builder: (context, c) => KeyArt(
          shape: KeyShape.forId(itemId),
          palette: palette,
          pose: const KeyPose(128, 66, -72, .86),
          size: Size(c.maxWidth, 150),
          shadowOpacity: .12,
        ),
      ),
    );
  }
}
