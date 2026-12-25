import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/layout/duo_layout.dart';
import '../../../../core/theme/glass.dart';
import '../../../../core/theme/keys/key_art.dart';
import 'vault_duo.dart';

/// 各形态下头图的尺寸，照设计稿。
class _HeroSpec {
  final double titleSize;
  final double titleTop;
  final double titleStart;
  final double subtitleSize;

  /// 信息卡的上沿和左右边距；标题折行时上沿往下让
  final double cardTop;
  final double cardSide;

  final double barTop;
  final double barStart;
  final double barEnd;

  /// 大钥匙的位置，横坐标从行尾往回量
  final double keyEnd;
  final double keyY;
  final double keyAngle;
  final double keyScale;

  const _HeroSpec({
    required this.titleSize,
    required this.titleTop,
    required this.titleStart,
    this.subtitleSize = 16,
    required this.cardTop,
    required this.cardSide,
    required this.barTop,
    required this.barStart,
    required this.barEnd,
    required this.keyEnd,
    required this.keyY,
    this.keyAngle = 52,
    required this.keyScale,
  });

  static const open = _HeroSpec(
    titleSize: 50,
    titleTop: 88,
    titleStart: 24,
    cardTop: 246,
    cardSide: 16,
    barTop: 26,
    barStart: 20,
    barEnd: 20,
    keyEnd: 113,
    keyY: 128,
    keyScale: 1.36,
  );

  static const closed = _HeroSpec(
    titleSize: 44,
    titleTop: 82,
    titleStart: 22,
    subtitleSize: 15,
    cardTop: 250,
    cardSide: 10,
    barTop: 24,
    barStart: 20,
    barEnd: 10,
    keyEnd: 124,
    keyY: 120,
    keyScale: 1.25,
  );

  /// 只有 466 高：头图压矮，首屏要能看到密码和复制按钮
  static const closedWide = _HeroSpec(
    titleSize: 40,
    titleTop: 72,
    titleStart: 24,
    subtitleSize: 15,
    cardTop: 158,
    cardSide: 12,
    barTop: 22,
    barStart: 20,
    barEnd: 20,
    keyEnd: 236,
    keyY: 84,
    keyAngle: 62,
    keyScale: 1.05,
  );

  static const tall = _HeroSpec(
    titleSize: 62,
    titleTop: 110,
    titleStart: 32,
    subtitleSize: 17,
    cardTop: 330,
    cardSide: 28,
    barTop: 24,
    barStart: 28,
    barEnd: 12,
    keyEnd: 190,
    keyY: 182,
    keyScale: 1.9,
  );

  static _HeroSpec of(DuoForm form) => switch (form) {
        DuoForm.closed => closed,
        DuoForm.closedWide => closedWide,
        DuoForm.tall => tall,
        DuoForm.open || DuoForm.desktop || DuoForm.phone => open,
      };
}

/// 各种柄宽窄不同，按柄宽折算，画出来差不多大。
double _fitBow(KeyShape shape, double scale) =>
    (75 / (shape.body.getBounds().width / 2)).clamp(1.1, 1.7) / 1.36 * scale;

/// 条目详情的整块色块：上面大钥匙和标题，下面一张圆角信息卡。
///
/// 展开时是右页，合上和展开竖放时是单独的详情页。卡的位置不动，内容在卡里滚。
class VaultItemDuoHero extends StatelessWidget {
  final String title;

  /// 空字符串时不留位置；还在解密时传空格，免得标题下面跳一下
  final String subtitle;
  final KeyShape shape;
  final KeyPalette palette;
  final Color ground;
  final Widget? leading;
  final List<Widget> actions;
  final ScrollController? controller;

  /// 信息卡的内容
  final Widget child;

  const VaultItemDuoHero({
    super.key,
    required this.title,
    required this.subtitle,
    required this.shape,
    required this.palette,
    required this.ground,
    this.leading,
    required this.actions,
    this.controller,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final duo = DuoLayout.of(context);
    final spec = _HeroSpec.of(duo.form);
    final padding = MediaQuery.viewPaddingOf(context);
    final status = duoStatusInsets(duo);
    // 标题本身已经很大，不跟着系统字号无限放大；卡里的内容不限制
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    final titleStyle = context.userTitle(
      spec.titleSize,
      color: palette.ink,
      height: 1.2,
      letterSpacing: spec.titleSize > 50 ? -2 : -1.2,
    );
    final subtitleStyle = TextStyle(
      fontSize: spec.subtitleSize,
      height: 1.4,
      fontWeight: FontWeight.w600,
      color: palette.ink,
    );

    return ColoredBox(
      color: ground,
      child: Padding(
        // 状态条和折痕在两侧，内容让开，色块铺满
        padding: EdgeInsets.only(left: padding.left, right: padding.right),
        child: LayoutBuilder(builder: (context, c) {
          final width = c.maxWidth;
          final maxText = width - spec.titleStart - 20;
          Size measure(String text, TextStyle style, int lines) {
            final painter = TextPainter(
              text: TextSpan(
                text: text,
                style: DefaultTextStyle.of(context).style.merge(style),
              ),
              textDirection: Directionality.of(context),
              textScaler: scaler,
              maxLines: lines,
            )..layout(maxWidth: maxText);
            final size = painter.size;
            final cut = lines == 1 && painter.didExceedMaxLines;
            painter.dispose();
            // 和 FitTitle 折行后的字号一致
            return cut && style == titleStyle
                ? measure(
                    text,
                    style.copyWith(
                      fontSize: spec.titleSize * .78,
                      height: 1.16,
                    ),
                    2,
                  )
                : size;
          }

          final titleBox = measure(title, titleStyle, 1);
          final subtitleBox = subtitle.isEmpty
              ? Size.zero
              : measure(subtitle, subtitleStyle, 1);
          final textBottom =
              spec.titleTop + titleBox.height + subtitleBox.height;

          final half = shape.body.getBounds().width / 2;
          final big = _fitBow(shape, spec.keyScale);
          var cardTop = math.max(spec.cardTop, textBottom + 16);
          var pose =
              KeyPose(width - spec.keyEnd, spec.keyY, spec.keyAngle, big);
          final textEnd =
              spec.titleStart + math.max(titleBox.width, subtitleBox.width);
          // 标题右边还剩多宽，折算成钥匙最大能画多大
          final room = (width - 12 - textEnd - 8) / 2 / half;
          if (textEnd <= pose.x - half * big - 8) {
            // 放得下，照设计稿
          } else if (room >= big * .75) {
            final scale = math.min(room, big);
            pose = KeyPose(
              width - 12 - half * scale,
              spec.keyY,
              spec.keyAngle,
              scale,
            );
          } else {
            // 标题伸到钥匙下面会看不清：钥匙缩小，挪到文字下面露半截
            cardTop = math.max(cardTop, textBottom + 76);
            final small = ((cardTop - textBottom) / 1.7 / half).clamp(.5, big);
            pose = KeyPose(
              width - 40 - half * small,
              textBottom + 8 + half * small,
              58,
              small,
            );
          }

          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: cardTop + 30,
                // 钥匙插进信息卡里，齿不能从卡的旁边又露出来
                child: ClipRect(
                  child: KeyArt(
                    shape: shape,
                    palette: palette,
                    pose: pose,
                    size: Size(width, cardTop + 30),
                    shadowOpacity: palette.isDark ? .3 : .17,
                  ),
                ),
              ),
              PositionedDirectional(
                top: spec.titleTop,
                start: spec.titleStart,
                end: 20,
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: FitTitle(title, style: titleStyle),
                      ),
                      if (subtitle.isNotEmpty)
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textDirection: TextDirection.ltr,
                          style: subtitleStyle,
                        ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: spec.cardSide,
                right: spec.cardSide,
                top: cardTop,
                bottom: math.max(16, padding.bottom - 5),
                child: _InfoCard(controller: controller, child: child),
              ),
              Positioned(
                top: spec.barTop,
                left: status.left,
                right: status.right,
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: spec.barStart,
                    end: spec.barEnd,
                  ),
                  child: VaultDuoBar(leading: leading, actions: actions),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

/// 色块顶上的一行按钮：返回在行首，其余靠行尾。
class VaultDuoBar extends StatelessWidget {
  final Widget? leading;
  final List<Widget> actions;
  const VaultDuoBar({super.key, this.leading, required this.actions});

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Row(
        children: [
          if (leading != null) leading!,
          const Spacer(),
          for (final (i, a) in actions.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            a,
          ],
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final ScrollController? controller;
  final Widget child;
  const _InfoCard({required this.controller, required this.child});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.skin.bg,
      borderRadius: BorderRadius.circular(30),
      clipBehavior: Clip.antiAlias,
      child: VaultFadedBottom(
        // 合上横放时卡很矮，渐隐太高会盖住验证码
        height: DuoLayout.of(context).form == DuoForm.closedWide ? 20 : 40,
        child: SingleChildScrollView(
          controller: controller,
          padding: const EdgeInsets.only(top: 18, bottom: 28),
          child: child,
        ),
      ),
    );
  }
}

/// 底部从透明渐变到页面底色，内容滚到边上时不会被一刀切断。
class VaultFadedBottom extends StatelessWidget {
  final double height;
  final Widget child;
  const VaultFadedBottom({
    super.key,
    required this.height,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final bg = context.skin.bg;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: height,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [bg.withValues(alpha: 0), bg],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 展开时单独打开的详情（例如从健康报告进来）的左页：一整页色块当封面。
class VaultItemCover extends StatelessWidget {
  final String title;
  final String subtitle;
  final KeyShape shape;
  final KeyPalette palette;
  final Widget leading;
  final List<Widget> actions;

  const VaultItemCover({
    super.key,
    required this.title,
    required this.subtitle,
    required this.shape,
    required this.palette,
    required this.leading,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.viewPaddingOf(context);
    return Padding(
      padding: EdgeInsets.only(left: padding.left, right: padding.right),
      child: LayoutBuilder(
        builder: (context, c) => Stack(
          fit: StackFit.expand,
          children: [
            KeyArt(
              shape: shape,
              palette: palette,
              // 齿朝行尾，行首下面的角落留给标题
              pose: KeyPose(152, 206, -44, _fitBow(shape, 1.7)),
              size: c.biggest,
              shadowOpacity: palette.isDark ? .3 : .17,
            ),
            PositionedDirectional(
              top: 26,
              start: 28,
              end: 20,
              child: VaultDuoBar(leading: leading, actions: actions),
            ),
            PositionedDirectional(
              start: 28,
              end: 20,
              bottom: math.max(28, padding.bottom + 8),
              child: VaultDuoTitle(
                title: title,
                subtitle: subtitle,
                ink: palette.ink,
                size: 60,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 特粗大标题加一行小字。
class VaultDuoTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color ink;
  final double size;
  const VaultDuoTitle({
    super.key,
    required this.title,
    required this.subtitle,
    required this.ink,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: FitTitle(
              title,
              style: context.userTitle(
                size,
                color: ink,
                height: 1.2,
                letterSpacing: -2,
              ),
            ),
          ),
          if (subtitle.isNotEmpty)
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontSize: 17,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: ink,
              ),
            ),
        ],
      ),
    );
  }
}

/// 半开立着时上半屏的色块：钥匙横放，下面标题，行尾放密码。
class VaultItemLaptopTop extends StatelessWidget {
  final String title;
  final String subtitle;
  final KeyShape shape;
  final KeyPalette palette;
  final Widget leading;
  final List<Widget> actions;
  final Widget? secret;

  const VaultItemLaptopTop({
    super.key,
    required this.title,
    required this.subtitle,
    required this.shape,
    required this.palette,
    required this.leading,
    required this.actions,
    required this.secret,
  });

  static const double _keyY = 176;

  @override
  Widget build(BuildContext context) {
    final status = duoStatusInsets(DuoLayout.of(context));
    return LayoutBuilder(
      builder: (context, c) => Stack(
        fit: StackFit.expand,
        children: [
          // 上下翻过来，齿朝下
          Transform.flip(
            flipY: true,
            child: KeyArt(
              shape: shape,
              palette: palette,
              pose: KeyPose(
                170,
                c.maxHeight - _keyY,
                -90,
                _fitBow(shape, 1.95),
              ),
              size: c.biggest,
              shadowOpacity: palette.isDark ? .3 : .17,
            ),
          ),
          Positioned(
            top: 24,
            left: status.left,
            right: status.right,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 28, end: 12),
              child: VaultDuoBar(leading: leading, actions: actions),
            ),
          ),
          Positioned(
            left: 32,
            right: 32,
            bottom: 16,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: VaultDuoTitle(
                    title: title,
                    subtitle: subtitle,
                    ink: palette.ink,
                    size: 60,
                  ),
                ),
                if (secret != null) ...[const SizedBox(width: 16), secret!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
