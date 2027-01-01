import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/crypto/password_generator.dart';
import '../../../../core/layout/desktop_keys.dart';
import '../../../../core/layout/duo_layout.dart';
import '../../../../core/security/secret_copy.dart';
import '../../../../core/theme/glass.dart';
import '../../../../core/theme/keys/key_art.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../providers/generator_providers.dart';

/// 卡片的配色和钥匙。**只由模式和长度设置决定**，绝不能用生成出来的密码算，
/// 否则等于把密码的特征画在屏幕上。
class GeneratorCardLook {
  final KeyPalette palette;
  final KeyBow bow;
  final String _seed;

  const GeneratorCardLook._(this.palette, this.bow, this._seed);

  factory GeneratorCardLook.random(int length) =>
      GeneratorCardLook._(KeyPalette.mint, KeyBow.quad, 'random$length');

  factory GeneratorCardLook.passphrase(int words) =>
      GeneratorCardLook._(KeyPalette.yellow, KeyBow.square, 'words$words');

  factory GeneratorCardLook.pin(int length) =>
      GeneratorCardLook._(KeyPalette.blue, KeyBow.ring, 'pin$length');

  // 钥匙轮廓要做布尔运算，拖滑块时不能每帧重算。种类就是各模式的长度档位，不会涨
  static final _shapes = <String, KeyShape>{};
  KeyShape get shape => _shapes[_seed] ??= KeyShape.build(bow, 'gen$_seed');

  /// 色块的颜色，深色皮肤下压暗一点
  Color groundOf(BuildContext context) => context.skin.isDark
      ? Color.alphaBlend(const Color(0x14000000), palette.ground)
      : palette.ground;
}

/// 生成结果：钥匙、密码、强度、复制和刷新。生成器页签和编辑页的弹窗共用。
class GeneratorCard extends StatelessWidget {
  final String password;
  final GeneratorCardLook look;
  final VoidCallback? onCopy;
  final VoidCallback onRefresh;

  /// 刚复制过：说明那一行换成“已复制”（弹窗挡住了提示条，只能写在卡片里）
  final bool copied;

  /// 弹窗里地方小，钥匙画小一点
  final bool compact;

  /// 钥匙那一块的高度，矮屏幕上用。不传就按 [compact] 取默认值
  final double? artHeight;

  const GeneratorCard({
    super.key,
    required this.password,
    required this.look,
    required this.onCopy,
    required this.onRefresh,
    this.copied = false,
    this.compact = false,
    this.artHeight,
  });

  @override
  Widget build(BuildContext context) {
    final palette = look.palette;
    final ground = look.groundOf(context);
    final duo = DuoLayout.of(context);
    final artHeight = this.artHeight ?? (compact ? 108.0 : 158.0);
    // 指定了高度时按弹窗里的比例缩放
    final k = artHeight / 108;
    final pose = this.artHeight != null
        ? artHeight < 60
            ? KeyPose(44, artHeight - 25, -90, .36)
            : KeyPose(64 * k, artHeight - 58 * k, -90, .7 * k)
        : compact
            ? KeyPose(64, artHeight - 58, -90, .7)
            : KeyPose(84, artHeight - 84, -90, 1);
    final readout = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GeneratorReadout(
        password: password,
        ink: palette.ink,
        copied: copied,
        large: duo.isTall && !compact,
      ),
    );
    final actions = Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
      child: GeneratorActions(
        look: look,
        onCopy: onCopy,
        onRefresh: onRefresh,
        copied: copied,
      ),
    );
    // 合上横放时屏幕很矮：钥匙放到行首，结果和按钮在它旁边
    final wide = duo.form == DuoForm.closedWide && !compact;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: ground,
        borderRadius: BorderRadius.circular(32),
      ),
      child: wide
          ? Stack(
              children: [
                Positioned.fill(
                  child: KeyArt(
                    shape: look.shape,
                    palette: palette,
                    pose: const KeyPose(100, 62, 24, .92),
                    size: Size.infinite,
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 176, top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [readout, actions],
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: artHeight,
                  // 横放：柄在行首。上下翻一次，齿才朝下
                  child: Transform.flip(
                    flipY: true,
                    child: KeyArt(
                      shape: look.shape,
                      palette: palette,
                      pose: pose,
                      size: Size.infinite,
                      shadowOffset: const Offset(-9, 9),
                    ),
                  ),
                ),
                readout,
                actions,
              ],
            ),
    );
  }
}

/// iPhone Duo 展开后，整页（或上半屏）都是结果：大钥匙，密码在下面。
///
/// 铺满父组件。[actions] 为 null 时不带按钮，由调用方放在别处。
class GeneratorStage extends StatelessWidget {
  final String password;
  final GeneratorCardLook look;
  final Widget? actions;

  /// 左上角的标题，只有上下两半的排法需要。有标题时钥匙横放
  final String? title;

  /// 电脑上的排法（界面稿 D11）：钥匙横放在上面，密码在中间，不贴底
  final bool desktop;

  const GeneratorStage({
    super.key,
    required this.password,
    required this.look,
    this.actions,
    this.title,
    this.desktop = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = look.palette;
    final safe = MediaQuery.paddingOf(context);
    final upright = title == null;
    if (desktop) return _desktop(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(
          child: upright
              ? KeyArt(
                  shape: look.shape,
                  palette: palette,
                  pose: KeyPose(safe.left + 228, 118, 38, 1.75),
                  size: Size.infinite,
                  shadowOpacity: .15,
                )
              : LayoutBuilder(
                  // 横放，整幅再上下翻一次，齿朝下
                  builder: (context, c) => Transform.flip(
                    flipY: true,
                    child: KeyArt(
                      shape: look.shape,
                      palette: palette,
                      pose: KeyPose(150, c.maxHeight - 204, -90, 1.6),
                      size: Size.infinite,
                      shadowOpacity: .15,
                      shadowOffset: const Offset(-9, 9),
                    ),
                  ),
                ),
        ),
        if (title case final title?)
          PositionedDirectional(
            start: 28,
            // 右上角是状态栏
            end: 160,
            top: 24,
            child: Semantics(
              header: true,
              child: FitTitle(
                title,
                style: context.appTitle(36, color: palette.ink),
              ),
            ),
          ),
        Positioned(
          left: safe.left + (upright ? 24 : 28),
          right: safe.right + (upright ? 24 : 28),
          bottom: math.max(safe.bottom, upright ? 34 : 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GeneratorReadout(
                password: password,
                ink: palette.ink,
                large: true,
              ),
              if (actions != null) ...[const SizedBox(height: 16), actions!],
            ],
          ),
        ),
      ],
    );
  }

  Widget _desktop(BuildContext context) => LayoutBuilder(
        builder: (context, c) {
          // 窗口矮时钥匙先让位，密码和按钮始终看得全
          final top = math.min(412.0, math.max(200.0, c.maxHeight - 330));
          final scale = (top / 412).clamp(.6, 1.0);
          return Stack(
            fit: StackFit.expand,
            children: [
              ClipRect(
                child: Transform.flip(
                  flipY: true,
                  child: KeyArt(
                    shape: look.shape,
                    palette: look.palette,
                    pose: KeyPose(
                      205 * scale,
                      c.maxHeight - 216 * scale,
                      -94,
                      1.7 * scale,
                    ),
                    size: Size.infinite,
                    shadowOpacity: .15,
                    shadowOffset: const Offset(-9, 9),
                  ),
                ),
              ),
              Positioned(
                left: 38,
                right: 38,
                top: top,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GeneratorReadout(
                      password: password,
                      ink: look.palette.ink,
                      large: true,
                    ),
                    if (actions != null) ...[
                      const SizedBox(height: 32),
                      actions!,
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      );
}

/// 密码、强度和一行说明。
class GeneratorReadout extends StatelessWidget {
  final String password;
  final Color ink;
  final bool copied;

  /// 整页展示时用更大的字
  final bool large;

  const GeneratorReadout({
    super.key,
    required this.password,
    required this.ink,
    this.copied = false,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          label: loc.genGeneratedLabel,
          child: _PasswordText(password: password, ink: ink, large: large),
        ),
        const SizedBox(height: 10),
        _Strength(password: password, ink: ink),
        const SizedBox(height: 3),
        Semantics(
          liveRegion: copied,
          child: Text(
            copied ? loc.genCopiedSnack : _info(loc),
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              fontWeight: copied ? FontWeight.w700 : FontWeight.w600,
              color: ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }

  /// 助记词先说几个单词，其余只说位数和熵
  String _info(AppLocalizations loc) {
    if (password.isEmpty) return '—';
    final words = PasswordGenerator.passphraseWordCount(password);
    final entropy = loc.genEntropyHint(
      password.length,
      PasswordGenerator.estimateGeneratedBits(password),
    );
    return words == null ? entropy : '${loc.genWordCount(words)} · $entropy';
  }
}

/// 复制和换一个。默认放在色块上，[onGround] 为 false 时放在页面底色上。
class GeneratorActions extends StatelessWidget {
  final GeneratorCardLook look;
  final VoidCallback? onCopy;
  final VoidCallback onRefresh;
  final bool copied;
  final bool onGround;
  final double height;

  /// 电脑上中间多一个“用它新建条目”，按钮上写快捷键
  final VoidCallback? onNewItem;

  const GeneratorActions({
    super.key,
    required this.look,
    required this.onCopy,
    required this.onRefresh,
    this.copied = false,
    this.onGround = true,
    this.height = 54,
    this.onNewItem,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final desktop = DuoLayout.of(context).isDesktop;
    final ink = onGround ? look.palette.ink : skin.textPrimary;
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: KeyButton(
            label: loc.commonCopy,
            minHeight: height,
            shortcut: desktop ? desktopKeyLabel('C') : null,
            fill: onGround ? ink : skin.strongFill,
            foreground: onGround ? look.groundOf(context) : skin.onStrongFill,
            leading: copied ? const Icon(Icons.check_rounded) : null,
            onPressed: onCopy,
          ),
        ),
        if (onNewItem != null) ...[
          const SizedBox(width: 11),
          Flexible(
            flex: 2,
            child: KeyButton(
              label: loc.desktopGenNewItem,
              minHeight: height,
              fill: tileButtonFill(ink),
              foreground: ink,
              onPressed: onNewItem,
            ),
          ),
        ],
        SizedBox(width: desktop ? 11 : 8),
        Semantics(
          button: true,
          label: desktop
              ? loc.desktopGenAnother(desktopKeyLabel('R'))
              : loc.vaultA11yRefresh,
          excludeSemantics: true,
          onTap: onRefresh,
          child: Material(
            color: onGround
                ? tileButtonFill(ink)
                : skin.isDark
                    ? skin.fillStrong
                    : skin.fillSubtle,
            borderRadius: BorderRadius.circular(19),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onRefresh,
              child: SizedBox.square(
                dimension: height,
                child: Icon(Icons.refresh_rounded, size: 24, color: ink),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 密码本身。随机密码用等宽字体，数字蓝、符号红；助记词是单词，用界面字体。
///
/// 至少占两行的高度，长密码缩小字号塞进同样的高度：否则拖长度滑块时
/// 卡片忽高忽低，手指下面的滑块跟着跑。
class _PasswordText extends ConsumerWidget {
  final String password;
  final Color ink;
  final bool large;
  const _PasswordText({
    required this.password,
    required this.ink,
    required this.large,
  });

  static const _digit = Color(0xFF0B4FC4);
  static const _symbol = Color(0xFFA81A24);

  /// 字号和行高：28 号两行、22 号三行、18 和 16 号四行、14 号五行，高度都是 76 左右。
  /// 系统会在标点后面换行，符号多的长密码行数比按字数算的多
  static const _sizes = [
    (28.0, 38.0),
    (22.0, 25.4),
    (18.0, 19.0),
    (16.0, 19.0),
    (14.0, 15.2),
  ];
  static const _boxHeight = 77.0;

  /// 整页展示时用的几档，高度不超过 97
  static const _largeSizes = [
    (36.0, 45.0),
    (34.0, 44.0),
    (32.0, 42.0),
    (30.0, 40.0),
    (24.0, 30.0),
    (20.0, 24.0),
    (17.0, 20.0),
  ];
  static const _largeBoxHeight = 97.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 先拿到：复制完这张卡片可能已经不在了
    final history = ref.read(generatorHistoryProvider.notifier);
    final words = PasswordGenerator.passphraseWordCount(password) != null;
    // 纯数字没有东西要区分，不上色
    final plain = words || !password.contains(RegExp(r'[^0-9]'));
    TextStyle styleOf((double, double) s) => words
        ? context.userTitle(s.$1 - 1, color: ink, height: s.$2 / (s.$1 - 1))
        : TextStyle(
            fontFamily: kMonoFamily,
            fontSize: s.$1,
            height: s.$2 / s.$1,
            fontWeight: FontWeight.w700,
            letterSpacing: .5,
            color: ink,
          );
    final text = password.isEmpty ? '—' : password;
    final scaler = MediaQuery.textScalerOf(context);
    final sizes = large ? _largeSizes : _sizes;
    final boxHeight = scaler.scale(large ? _largeBoxHeight : _boxHeight);

    return LayoutBuilder(builder: (context, c) {
      var style = styleOf(sizes.last);
      // 整页展示时一行放得下就不折行：等宽字体在标点处断开，两行会长短悬殊
      final candidates = [
        if (large)
          for (final s in sizes)
            if (s.$1 >= 30) (s, true),
        for (final s in sizes) (s, false),
      ];
      for (final (s, single) in candidates) {
        final painter = TextPainter(
          text: TextSpan(
            text: text,
            style: DefaultTextStyle.of(context).style.merge(styleOf(s)),
          ),
          textDirection: TextDirection.ltr,
          textScaler: scaler,
          // 可选中的文字右边给光标留了几个像素
        )..layout(maxWidth: c.maxWidth - 4);
        final fits =
            painter.height <= (single ? scaler.scale(s.$2) * 1.5 : boxHeight);
        painter.dispose();
        if (fits) {
          style = styleOf(s);
          break;
        }
      }
      return ConstrainedBox(
        constraints: BoxConstraints(minHeight: boxHeight),
        child: Align(
          alignment: AlignmentDirectional.bottomStart,
          heightFactor: 1,
          child: SecretCopy(
            // 整个复制出去多半是拿去注册了，和点“复制”一样写历史
            onCopied: (copied) {
              if (copied == password) history.remember(copied);
            },
            child: SelectableText.rich(
              TextSpan(
                style: style,
                children: plain
                    ? [TextSpan(text: text)]
                    : [
                        for (final ch in text.split(''))
                          TextSpan(text: ch, style: _colorOf(ch)),
                      ],
              ),
              contextMenuBuilder: SecretCopy.menu,
              // 密码不跟着界面方向翻，只是整块靠行首
              textDirection: TextDirection.ltr,
              textAlign: Directionality.of(context) == TextDirection.rtl
                  ? TextAlign.right
                  : TextAlign.left,
            ),
          ),
        ),
      );
    });
  }

  TextStyle? _colorOf(String ch) {
    final code = ch.codeUnitAt(0);
    if (code >= 0x30 && code <= 0x39) return const TextStyle(color: _digit);
    final letter =
        (code >= 0x41 && code <= 0x5A) || (code >= 0x61 && code <= 0x7A);
    return letter ? null : const TextStyle(color: _symbol);
  }
}

class _Strength extends StatelessWidget {
  final String password;
  final Color ink;
  const _Strength({required this.password, required this.ink});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final (label, filled) =
        switch (PasswordGenerator.evaluateGenerated(password)) {
      PasswordStrength.weak => (loc.authSetupStrengthWeak, 1),
      PasswordStrength.fair => (loc.authSetupStrengthFair, 2),
      PasswordStrength.strong => (loc.authSetupStrengthStrong, 4),
      PasswordStrength.veryStrong => (loc.authSetupStrengthVeryStrong, 5),
    };
    return Semantics(
      container: true,
      label: '${loc.genStrengthLabel} $label',
      excludeSemantics: true,
      child: Row(
        children: [
          for (var i = 0; i < 5; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: i < filled ? ink : ink.withValues(alpha: .2),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ],
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.33,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
        ],
      ),
    );
  }
}
