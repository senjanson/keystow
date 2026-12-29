import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/glass.dart';
import '../theme/keys/key_art.dart';
import 'duo_layout.dart';

/// 各形态下头图的尺寸，照设计稿。
class _TileSpec {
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

  const _TileSpec({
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

  static const open = _TileSpec(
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

  static const closed = _TileSpec(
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
  static const closedWide = _TileSpec(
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

  static const tall = _TileSpec(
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

  /// 界面稿 D1：标题 38、卡片上沿 196，都除以 0.88
  static const desktop = _TileSpec(
    titleSize: 43,
    titleTop: 70,
    titleStart: 34,
    cardTop: 222,
    cardSide: 22,
    barTop: 22,
    barStart: 22,
    barEnd: 22,
    keyEnd: 182,
    keyY: 118,
    keyScale: 1.27,
  );

  static _TileSpec of(DuoForm form) => switch (form) {
        DuoForm.closed => closed,
        DuoForm.closedWide => closedWide,
        DuoForm.tall => tall,
        DuoForm.desktop => desktop,
        DuoForm.open || DuoForm.phone => open,
      };
}

/// 各种柄宽窄不同，按柄宽折算，画出来差不多大。
double fitKeyBow(KeyShape shape, double scale) =>
    (75 / (shape.body.getBounds().width / 2)).clamp(1.1, 1.7) / 1.36 * scale;

/// 整块色块：上面大钥匙和标题，下面一张圆角信息卡。卡的位置不动，内容在卡里滚。
///
/// 条目详情展开时是右页，合上和展开竖放时是单独的页面；电脑上设置、设备的右页也用它。
class BookTile extends StatelessWidget {
  final String title;

  /// 空字符串时不留位置；还在解密时传空格，免得标题下面跳一下
  final String subtitle;
  final KeyShape shape;
  final KeyPalette palette;
  final Color ground;
  final Widget? leading;
  final List<Widget> actions;
  final ScrollController? controller;

  /// 标题是用户写的内容（条目名、设备名）。App 自己的文案用裁过字的特粗字体，
  /// 说明可以折行
  final bool userText;

  /// 说明也是用户写的内容。不传时和 [userText] 一样
  final bool? userSubtitle;

  /// 固定在信息卡底部，上面有一条细线
  final Widget? footer;

  /// 信息卡的内容，左右边距自己留
  final Widget child;

  const BookTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.shape,
    required this.palette,
    required this.ground,
    this.leading,
    this.actions = const [],
    this.controller,
    this.userText = true,
    this.userSubtitle,
    this.footer,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final duo = DuoLayout.of(context);
    final spec = _TileSpec.of(duo.form);
    final padding = MediaQuery.viewPaddingOf(context);
    final status = duoStatusInsets(duo);
    // 标题本身已经很大，不跟着系统字号无限放大；卡里的内容不限制
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    final titleStyle = (userText ? context.userTitle : context.appTitle)(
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

    final userSubtitle = this.userSubtitle ?? userText;
    final subtitleLines = userSubtitle ? 1 : 2;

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
              : measure(subtitle, subtitleStyle, subtitleLines);
          final textBottom =
              spec.titleTop + titleBox.height + subtitleBox.height;

          final half = shape.body.getBounds().width / 2;
          // 钥匙是斜着的，方的柄会比 half 再伸出来一点
          final gap = duo.isDesktop ? 22 : 8;
          final big = fitKeyBow(shape, spec.keyScale);
          var cardTop = math.max(spec.cardTop, textBottom + 16);
          var pose =
              KeyPose(width - spec.keyEnd, spec.keyY, spec.keyAngle, big);
          final textEnd =
              spec.titleStart + math.max(titleBox.width, subtitleBox.width);
          // 标题右边还剩多宽，折算成钥匙最大能画多大
          final room = (width - 12 - textEnd - gap) / 2 / half;
          if (textEnd <= pose.x - half * big - gap) {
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
                          maxLines: subtitleLines,
                          overflow: TextOverflow.ellipsis,
                          textDirection:
                              userSubtitle ? TextDirection.ltr : null,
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
                bottom: math.max(duo.isDesktop ? 22 : 16, padding.bottom - 5),
                child: _InfoCard(
                    controller: controller, footer: footer, child: child),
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
                  child: BookTileBar(leading: leading, actions: actions),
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
class BookTileBar extends StatelessWidget {
  final Widget? leading;
  final List<Widget> actions;
  const BookTileBar({super.key, this.leading, required this.actions});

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
  final Widget? footer;
  final Widget child;
  const _InfoCard({
    required this.controller,
    required this.footer,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final body = BookFade(
      // 合上横放时卡很矮，渐隐太高会盖住验证码
      height: DuoLayout.of(context).form == DuoForm.closedWide ? 20 : 40,
      child: SingleChildScrollView(
        controller: controller,
        padding: const EdgeInsets.only(top: 18, bottom: 28),
        child: child,
      ),
    );
    final footer = this.footer;
    return Material(
      color: context.skin.bg,
      borderRadius: BorderRadius.circular(30),
      clipBehavior: Clip.antiAlias,
      child: footer == null
          ? body
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: body),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 22),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: context.skin.divider),
                    ),
                  ),
                  child: footer,
                ),
              ],
            ),
    );
  }
}

/// 底部从透明渐变到页面底色，内容滚到边上时不会被一刀切断。
class BookFade extends StatelessWidget {
  final double height;
  final Widget child;
  const BookFade({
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
