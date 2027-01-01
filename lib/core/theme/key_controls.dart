import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../layout/duo_layout.dart';
import 'app_skin.dart';
import 'app_text.dart';
import 'fit_label.dart';
import 'screen_adapter.dart';

/// 大按钮的几种轻重。
enum KeyButtonStyle {
  /// 最重：黑底白字（深色模式反过来），一屏一个
  strong,

  /// 朱红，用在新建、确认删除这类关键动作
  accent,

  /// 浅底，用在取消和次要动作
  quiet,
}

/// 整行大按钮。高度是下限，译文长时折两行、按钮跟着长高；长词放不下时整词缩小。
class KeyButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final KeyButtonStyle style;
  final Widget? leading;
  final double minHeight;

  /// 文字后面淡一点的快捷键，例如“⌘C”，只在电脑上传
  final String? shortcut;

  /// 放在彩色色块上时指定底色和文字色
  final Color? fill;
  final Color? foreground;

  /// 显示转圈，同时不可点
  final bool busy;

  const KeyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = KeyButtonStyle.strong,
    this.leading,
    this.minHeight = 56,
    this.shortcut,
    this.fill,
    this.foreground,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final enabled = onPressed != null && !busy;
    var (bg, fg) = switch (style) {
      KeyButtonStyle.strong => (skin.strongFill, skin.onStrongFill),
      KeyButtonStyle.accent => (skin.accent, skin.onAccent),
      KeyButtonStyle.quiet => (skin.fillSubtle, skin.textPrimary),
    };
    bg = fill ?? bg;
    fg = foreground ?? fg;
    if (!enabled && !busy) {
      bg = skin.fillSubtle;
      fg = skin.textTertiary;
    }
    return Semantics(
      button: true,
      enabled: enabled,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (busy)
                    SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: fg,
                      ),
                    )
                  else if (leading != null)
                    IconTheme.merge(
                      data: IconThemeData(color: fg, size: 22),
                      child: leading!,
                    ),
                  if (busy || leading != null) const SizedBox(width: 9),
                  Flexible(
                    // 系统字号很大时“Abbrechen”“Отменить”一行放不下：
                    // 整词缩小，不拆成“Abbreche / n”
                    child: FitLabel(
                      label,
                      style: context.appTitle(17, color: fg),
                    ),
                  ),
                  if (shortcut != null) ...[
                    const SizedBox(width: 8),
                    ExcludeSemantics(
                      child: Text(
                        shortcut!,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: fg.withValues(alpha: .6),
                        ),
                      ),
                    ),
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

/// 几选一的分段控件。文字放不下时先折成两行，再略缩小，不截断（见 [FitLabel]）。
///
/// 电脑上整排是一个焦点：Tab 停一次，左右键换。手机上不占焦点，
/// 否则键盘的“下一项”会停在这里。
class KeySegmented<T> extends StatefulWidget {
  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  const KeySegmented({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  /// 每一格的高度：至少 44，系统字号很大时放得下一行字。
  /// 各格等高，其中一格折成两行时同排的选中底色也一样大。
  static double itemHeight(BuildContext context) =>
      math.max(44, MediaQuery.textScalerOf(context).scale(15) * 1.25 + 12);

  @override
  State<KeySegmented<T>> createState() => _KeySegmentedState<T>();
}

/// 不用框架的 DirectionalFocusIntent：上下键发的也是它，会被一起接走
class _SegmentIntent extends Intent {
  final bool toRight;
  const _SegmentIntent({required this.toRight});
}

class _KeySegmentedState<T> extends State<KeySegmented<T>> {
  bool _focused = false;

  /// 按屏幕上的左右走，从右往左的语言里“右边”是前一项。到头就停
  void _move(bool toRight) {
    final forward =
        toRight == (Directionality.of(context) == TextDirection.ltr);
    final next = widget.options.indexWhere((o) => o.$1 == widget.value) +
        (forward ? 1 : -1);
    if (next < 0 || next >= widget.options.length) return;
    widget.onChanged(widget.options[next].$1);
  }

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final height = KeySegmented.itemHeight(context);
    final row = Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: skin.fillSubtle,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Row(
        children: [
          for (final (v, label) in widget.options)
            Expanded(
              child: Semantics(
                button: true,
                selected: v == widget.value,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => widget.onChanged(v),
                  child: AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    height: height,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: v == widget.value
                          ? (skin.isDark ? skin.fillStrong : skin.surface)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: FitLabel(
                      label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: v == widget.value
                            ? skin.textPrimary
                            : skin.textTertiary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    return FocusableActionDetector(
      enabled: ScreenAdapter.isDesktop,
      includeFocusSemantics: false,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowLeft):
            _SegmentIntent(toRight: false),
        SingleActivator(LogicalKeyboardKey.arrowRight):
            _SegmentIntent(toRight: true),
      },
      actions: {
        _SegmentIntent: CallbackAction<_SegmentIntent>(
          onInvoke: (intent) {
            _move(intent.toRight);
            return null;
          },
        ),
      },
      // 画在最上层，不会被选中的那一格盖住
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: _focused ? Border.all(color: skin.accent, width: 2) : null,
          borderRadius: BorderRadius.circular(19),
        ),
        child: row,
      ),
    );
  }
}

/// 底部弹层的外壳：离屏幕边 10，四角都是大圆角。
///
/// 用 `showModalBottomSheet(backgroundColor: Colors.transparent, elevation: 0,
/// isScrollControlled: true)` 打开，内容自己决定高度。
/// 从带底部导航的页面打开时再加 `useRootNavigator: true`，否则会被导航栏盖住。
class KeySheet extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const KeySheet({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final duo = DuoLayout.of(context);
    final sheet = Material(
      color: context.skin.isDark ? context.skin.surface : context.skin.bg,
      borderRadius: BorderRadius.circular(34),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
    // 用 useSafeArea 打开的弹层已经让过顶部安全区了，不再让一次
    final route = ModalRoute.of(context);
    final routeSafe = route is ModalBottomSheetRoute && route.useSafeArea;
    if (!duo.isDuo) {
      // 底部弹层把顶部安全区去掉了，这里读到的是 0。去弹层外面的导航层取，
      // 否则选项一多（语言列表），标题就顶到状态栏、压住灵动岛。
      final navigator = Navigator.maybeOf(context)?.context;
      final top = math.max(
        mq.viewPadding.top,
        navigator == null || routeSafe
            ? 0.0
            : MediaQuery.viewPaddingOf(navigator).top,
      );
      return Padding(
        padding: EdgeInsets.fromLTRB(
          10,
          top + 10,
          10,
          10 + mq.viewInsets.bottom,
        ),
        child: sheet,
      );
    }
    final away = duoOverlayInsets(duo, keyboard: mq.viewInsets.bottom);
    return GestureDetector(
      // 弹层只占一页，另一页上的空白也属于这个路由，点了要能关掉
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: () => Navigator.maybePop(context),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          away.left + duo.safe.left + 10,
          // 只按 Duo 自己的安全区让：竖放时状态栏在右上角，要让开；其他姿态
          // 状态栏在侧边，弹层可以排到顶（导航层里加的留白是给页面用的）
          math.max(away.top, routeSafe ? 0.0 : duo.safe.top) + 10,
          away.right + duo.safe.right + 10,
          math.max(away.bottom, mq.viewInsets.bottom) + 10,
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: GestureDetector(
              onTap: () {},
              excludeFromSemantics: true,
              child: sheet,
            ),
          ),
        ),
      ),
    );
  }
}
