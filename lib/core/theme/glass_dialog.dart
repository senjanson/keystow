import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../layout/duo_layout.dart';
import 'glass.dart';

/// 弹窗外壳：贴着屏幕底部的大圆角卡片，标题靠行首，按钮是整块的。
///
/// 从上到下：[art] 或头部图标、标题、副标题、[body]（放不下时滚动）、[footer]、按钮。
/// body 放不下时显示滚动条，下面还有内容时下沿淡出，看得出能往下滚。
class GlassDialog extends StatefulWidget {
  /// body 下沿的淡出层，测试用
  static const moreBelowKey = ValueKey('glass-dialog-more-below');

  final Widget headerIcon;
  final Color headerIconBg;
  final double headerIconRadius;

  /// 头图，例如即将删除的那把钥匙。有它就不显示头部图标。
  final Widget? art;
  final String title;
  final String? subtitle;
  final Widget? body;

  /// 固定在按钮上方、不随 [body] 滚动的内容。键盘弹起时 body 会被压缩成可滚动
  /// 区域，放在 body 末尾的错误提示就看不到了，这类内容要放在这里。
  final Widget? footer;
  final List<GlassDialogAction> actions;

  const GlassDialog({
    super.key,
    required this.headerIcon,
    required this.headerIconBg,
    this.headerIconRadius = 14,
    this.art,
    required this.title,
    this.subtitle,
    this.body,
    this.footer,
    required this.actions,
  });

  @override
  State<GlassDialog> createState() => _GlassDialogState();
}

class _GlassDialogState extends State<GlassDialog> {
  // 横放的 Duo 弹出键盘时换成左右两栏，输入框搬过去不能丢焦点
  final _bodyKey = GlobalKey();
  final _footerKey = GlobalKey();
  final _actionsKey = GlobalKey();

  /// `showDialog` 已经让开了安全区，这里只算剩下要让的
  static EdgeInsets _duoInsets(BuildContext context) {
    final duo = DuoLayout.of(context);
    // `Dialog` 自己会加上键盘的高度
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final away = duoOverlayInsets(duo, keyboard: keyboard);
    return EdgeInsets.fromLTRB(
      away.left,
      math.max(0, away.top - duo.safe.top),
      away.right,
      math.max(0, away.bottom - keyboard),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 键盘弹起后留给弹窗的高度只剩一半左右，收起头部图标，把地方让给输入框
    final keyboardUp = MediaQuery.viewInsetsOf(context).bottom > 0;
    final duo = DuoLayout.of(context);
    // 高度不够：弹出键盘，或 Duo 横放、只占下半屏
    final compact =
        keyboardUp || duo.form == DuoForm.closedWide || duo.isLaptop;
    final low =
        keyboardUp && widget.body != null && duo.form == DuoForm.closedWide;
    final outer = context.skin;
    // 深色弹窗的底色比页面亮，次要按钮、输入框、图标底也要跟着亮一档才看得出来
    final skin =
        outer.isDark ? outer.copyWith(fillSubtle: _darkDialogFill) : outer;
    const side = 22.0;
    final theme = Theme.of(context);
    final header = Padding(
      padding: EdgeInsets.fromLTRB(side, compact ? 16 : 22, side, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!compact && widget.art == null) ...[
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: widget.headerIconBg == outer.fillSubtle
                    ? skin.fillSubtle
                    : widget.headerIconBg,
                borderRadius: BorderRadius.circular(widget.headerIconRadius),
              ),
              alignment: Alignment.center,
              child: widget.headerIcon,
            ),
            const SizedBox(height: 14),
          ],
          Semantics(
            header: true,
            child: FitTitle(
              widget.title,
              maxLines: 3,
              style: context.appTitle(
                compact ? 22 : 26,
                color: skin.textPrimary,
              ),
            ),
          ),
          if (widget.subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              widget.subtitle!,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: skin.textTertiary,
              ),
            ),
          ],
        ],
      ),
    );
    final body = widget.body == null
        ? null
        : KeyedSubtree(key: _bodyKey, child: widget.body!);
    final footer = widget.footer == null
        ? null
        : KeyedSubtree(key: _footerKey, child: widget.footer!);
    final actions = widget.actions.isEmpty
        ? null
        : _DialogActions(key: _actionsKey, actions: widget.actions);
    final dialogBg = skin.isDark ? skin.surface : skin.bg;
    final dialog = Dialog(
      alignment: DuoLayout.of(context).isDesktop
          ? Alignment.center
          : Alignment.bottomCenter,
      backgroundColor: dialogBg,
      elevation: 0,
      insetPadding: const EdgeInsets.all(10) + _duoInsets(context),
      // 折叠、转屏时窗口马上变窄，边距还慢慢收的话，中间几帧弹窗会被挤扁
      insetAnimationDuration: DuoLayout.of(context).isDuo
          ? Duration.zero
          : const Duration(milliseconds: 100),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(34)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: low ? 580 : 420),
        child: low
            ? _lowBody(header, body!, footer, actions, dialogBg)
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!compact && widget.art != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: widget.art,
                    ),
                  header,
                  if (body != null)
                    Flexible(
                      child: _FadingScroll(
                        color: dialogBg,
                        padding: const EdgeInsets.symmetric(horizontal: side),
                        child: body,
                      ),
                    ),
                  if (footer != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: side),
                      child: footer,
                    ),
                  if (actions != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                      child: actions,
                    ),
                ],
              ),
      ),
    );
    if (!outer.isDark) return dialog;
    return Theme(
      data: theme.copyWith(
        extensions: [
          ...theme.extensions.values.where((e) => e is! AppSkin),
          skin,
        ],
      ),
      child: dialog,
    );
  }

  /// 高度只剩 200 左右：左边标题和按钮，右边输入框和错误提示，两边各自滚动
  Widget _lowBody(
    Widget header,
    Widget body,
    Widget? footer,
    Widget? actions,
    Color background,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                header,
                if (actions != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    child: actions,
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: _FadingScroll(
                  color: background,
                  padding: const EdgeInsetsDirectional.fromSTEB(0, 16, 20, 0),
                  child: body,
                ),
              ),
              if (footer != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 20),
                  child: footer,
                ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }
}

const _darkDialogFill = Color(0xFF2E2B38);

/// 弹窗里放不下时滚动的内容：一直显示滚动条，上下还有内容的那一边淡出到 [color]。
/// 不然长说明（俄语“完成 iOS 设置”）最后几行刚好停在按钮上沿，像是被按钮挡住。
class _FadingScroll extends StatefulWidget {
  final Color color;
  final EdgeInsetsGeometry padding;
  final Widget child;

  const _FadingScroll({
    required this.color,
    required this.padding,
    required this.child,
  });

  @override
  State<_FadingScroll> createState() => _FadingScrollState();
}

class _FadingScrollState extends State<_FadingScroll> {
  static const double _fade = 28;

  final _controller = ScrollController();
  bool _above = false;
  bool _below = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _sync(ScrollMetrics m) {
    final above = m.extentBefore > 1;
    final below = m.extentAfter > 1;
    if (above == _above && below == _below) return;
    setState(() {
      _above = above;
      _below = below;
    });
  }

  @override
  Widget build(BuildContext context) {
    // 第一次排好后才知道放不放得下
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      final p = _controller.position;
      if (p.hasContentDimensions && p.hasViewportDimension) _sync(p);
    });
    Widget edge(Alignment from, Alignment to, {Key? key}) => IgnorePointer(
          key: key,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: from,
                end: to,
                colors: [widget.color.withValues(alpha: 0), widget.color],
              ),
            ),
          ),
        );
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) {
        _sync(n.metrics);
        return false;
      },
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (n) {
          _sync(n.metrics);
          return false;
        },
        child: Scrollbar(
          controller: _controller,
          thumbVisibility: _above || _below,
          child: Stack(
            children: [
              SingleChildScrollView(
                controller: _controller,
                padding: widget.padding,
                child: widget.child,
              ),
              if (_above)
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: _fade,
                  child: edge(Alignment.bottomCenter, Alignment.topCenter),
                ),
              if (_below)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: _fade,
                  child: edge(
                    Alignment.topCenter,
                    Alignment.bottomCenter,
                    key: GlassDialog.moreBelowKey,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 两个按钮的文字都放得下时并排，否则上下排、主操作在上。
class _DialogActions extends StatelessWidget {
  final List<GlassDialogAction> actions;
  const _DialogActions({super.key, required this.actions});

  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final style =
          DefaultTextStyle.of(context).style.merge(context.appTitle(17));
      bool fits(GlassDialogAction a) {
        final painter = TextPainter(
          text: TextSpan(text: a.label, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final width = painter.width + 28 + (a.leading == null ? 0 : 31);
        painter.dispose();
        return width <= (c.maxWidth - _gap) / 2;
      }

      if (actions.length == 1) return actions.single;
      if (actions.length == 2 && actions.every(fits)) {
        return Row(
          children: [
            Expanded(child: actions[0]),
            const SizedBox(width: _gap),
            Expanded(child: actions[1]),
          ],
        );
      }
      final stacked = actions.length == 2 ? actions.reversed : actions;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final a in stacked) ...[
            if (a != stacked.first) const SizedBox(height: 8),
            a,
          ],
        ],
      );
    });
  }
}

/// 弹窗头部图标，[showGlassConfirm] 用。
///
/// 只记图标形状和语气（[danger]），颜色按皮肤取：[bgOf] / [colorOf]。
class GlassDialogIcon {
  final IconData icon;

  /// 警示（删除、出错）用 `skin.danger`，其余用主文字色
  final bool danger;
  final double radius;
  final double size;
  const GlassDialogIcon({
    required this.icon,
    this.danger = false,
    required this.radius,
    required this.size,
  });

  /// 图标底板颜色
  Color bgOf(AppSkin skin) =>
      danger ? skin.danger.withValues(alpha: 0.12) : skin.fillSubtle;

  /// 图标颜色
  Color colorOf(AppSkin skin) => danger ? skin.danger : skin.textPrimary;

  /// 按当前皮肤画好的图标
  Widget iconOf(AppSkin skin) => Icon(icon, size: size, color: colorOf(skin));

  static const warn = GlassDialogIcon(
    icon: Icons.error_outline_rounded,
    danger: true,
    radius: 14,
    size: 22,
  );
  static const info = GlassDialogIcon(
    icon: Icons.info_outline_rounded,
    radius: 14,
    size: 20,
  );
  static const trash = GlassDialogIcon(
    icon: Icons.delete_outline_rounded,
    danger: true,
    radius: 14,
    size: 22,
  );
  static const lock = GlassDialogIcon(
    icon: Icons.lock_outline_rounded,
    radius: 14,
    size: 20,
  );
  static const cloud = GlassDialogIcon(
    icon: Icons.cloud_outlined,
    radius: 14,
    size: 20,
  );
}

/// 确认框，点确认返回 `true`。
Future<bool> showGlassConfirm({
  required BuildContext context,
  required String title,
  required String content,
  String? subtitle,
  // 不给就只有一个按钮
  String? cancelLabel,
  required String confirmLabel,
  bool destructive = false,
  GlassDialogIcon? icon,
  Widget? art,
}) async {
  final spec =
      icon ?? (destructive ? GlassDialogIcon.warn : GlassDialogIcon.info);
  final skin = context.skin;
  final result = await showDialog<bool>(
    context: context,
    barrierColor: skin.scrim,
    builder: (ctx) => GlassDialog(
      headerIconBg: spec.bgOf(skin),
      headerIconRadius: spec.radius,
      headerIcon: spec.iconOf(skin),
      art: art,
      title: title,
      subtitle: subtitle,
      body: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          content,
          style: TextStyle(
            fontSize: 15,
            height: 1.5,
            fontWeight: FontWeight.w500,
            color: skin.textTertiary,
          ),
        ),
      ),
      actions: [
        if (cancelLabel != null)
          GlassDialogAction(
            label: cancelLabel,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
        GlassDialogAction(
          label: confirmLabel,
          emphasized: true,
          color: destructive ? skin.danger : null,
          onPressed: () => Navigator.of(ctx).pop(true),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// [GlassDialog] 里的按钮。[emphasized] 是主操作；主操作给了 [color]
/// （一般是 `skin.danger`）时用朱红底。
class GlassDialogAction extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool emphasized;
  final Color? color;
  final Widget? leading;

  const GlassDialogAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.emphasized = false,
    this.color,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return KeyButton(
      label: label,
      onPressed: onPressed,
      leading: leading,
      style: !emphasized
          ? KeyButtonStyle.quiet
          : color != null
              ? KeyButtonStyle.accent
              : KeyButtonStyle.strong,
      foreground: emphasized || onPressed == null ? null : color,
    );
  }
}
