import 'package:flutter/material.dart';

import '../../../../core/crypto/password_generator.dart';
import '../../../../core/theme/glass.dart';
import '../../../../core/theme/keys/key_art.dart';
import '../../../../l10n/generated/app_localizations.dart';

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

  const GeneratorCard({
    super.key,
    required this.password,
    required this.look,
    required this.onCopy,
    required this.onRefresh,
    this.copied = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final palette = look.palette;
    final ink = palette.ink;
    final ground = context.skin.isDark
        ? Color.alphaBlend(const Color(0x14000000), palette.ground)
        : palette.ground;
    final artHeight = compact ? 108.0 : 158.0;
    final scale = compact ? .7 : 1.0;
    final keyY = compact ? 58.0 : 84.0;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: ground,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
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
                pose: KeyPose(
                  compact ? 64 : 84,
                  artHeight - keyY,
                  -90,
                  scale,
                ),
                size: Size.infinite,
                shadowOffset: const Offset(-9, 9),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  container: true,
                  label: loc.genGeneratedLabel,
                  child: _PasswordText(password: password, ink: ink),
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
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
            child: Row(
              children: [
                Expanded(
                  child: KeyButton(
                    label: loc.commonCopy,
                    minHeight: 54,
                    fill: ink,
                    foreground: ground,
                    leading: copied ? const Icon(Icons.check_rounded) : null,
                    onPressed: onCopy,
                  ),
                ),
                const SizedBox(width: 8),
                Semantics(
                  button: true,
                  label: loc.vaultA11yRefresh,
                  excludeSemantics: true,
                  onTap: onRefresh,
                  child: Material(
                    color: tileButtonFill(ink),
                    borderRadius: BorderRadius.circular(19),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onRefresh,
                      child: SizedBox.square(
                        dimension: 54,
                        child: Icon(
                          Icons.refresh_rounded,
                          size: 24,
                          color: ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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

/// 密码本身。随机密码用等宽字体，数字蓝、符号红；助记词是单词，用界面字体。
///
/// 至少占两行的高度，长密码缩小字号塞进同样的高度：否则拖长度滑块时
/// 卡片忽高忽低，手指下面的滑块跟着跑。
class _PasswordText extends StatelessWidget {
  final String password;
  final Color ink;
  const _PasswordText({required this.password, required this.ink});

  static const _digit = Color(0xFF0B4FC4);
  static const _symbol = Color(0xFFA81A24);

  /// 字号和行高：28 号两行、22 号三行、18 号四行，高度都是 76 左右
  static const _sizes = [(28.0, 38.0), (22.0, 25.4), (18.0, 19.0)];
  static const _boxHeight = 77.0;

  @override
  Widget build(BuildContext context) {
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
    final boxHeight = scaler.scale(_boxHeight);

    return LayoutBuilder(builder: (context, c) {
      var style = styleOf(_sizes.last);
      for (final s in _sizes) {
        final painter = TextPainter(
          text: TextSpan(
            text: text,
            style: DefaultTextStyle.of(context).style.merge(styleOf(s)),
          ),
          textDirection: TextDirection.ltr,
          textScaler: scaler,
          // 可选中的文字右边给光标留了几个像素
        )..layout(maxWidth: c.maxWidth - 4);
        final fits = painter.height <= boxHeight;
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
            // 密码不跟着界面方向翻，只是整块靠行首
            textDirection: TextDirection.ltr,
            textAlign: Directionality.of(context) == TextDirection.rtl
                ? TextAlign.right
                : TextAlign.left,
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
