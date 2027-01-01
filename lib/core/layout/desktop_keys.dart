import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/screen_adapter.dart';

/// 电脑上一个页面的快捷键，手机上不起作用。
///
/// 不靠焦点：点了空白处、关了弹窗之后焦点会落到别处，`Shortcuts` 就收不到按键了。
/// 页面被弹窗或别的页面盖住时不处理。后打开的页面优先，回调返回 false 时再问下一个。
class DesktopKeys extends StatefulWidget {
  final Map<SingleActivator, bool Function()> bindings;
  final Widget child;

  const DesktopKeys({super.key, required this.bindings, required this.child});

  /// 光标在输入框里，或者选中了页面上的文字：⌘C、上下键这些留给它
  static bool get typing => _editable != null;

  /// 光标在能改的输入框里，或者有选中的文字
  static bool get ownsCopy {
    final editable = _editable;
    if (editable == null) return false;
    return !editable.widget.readOnly ||
        !editable.textEditingValue.selection.isCollapsed;
  }

  /// 输入法正在选字，还没上屏
  static bool get _composing {
    final composing = _editable?.textEditingValue.composing;
    return composing != null && composing.isValid && !composing.isCollapsed;
  }

  static EditableTextState? get _editable {
    final context = FocusManager.instance.primaryFocus?.context;
    if (context == null) return null;
    if (context is StatefulElement && context.state is EditableTextState) {
      return context.state as EditableTextState;
    }
    return context.findAncestorStateOfType<EditableTextState>();
  }

  @override
  State<DesktopKeys> createState() => _DesktopKeysState();
}

class _DesktopKeysState extends State<DesktopKeys> {
  static final _pages = <_DesktopKeysState>[];

  static KeyEventResult _handle(KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final composing = DesktopKeys._composing;
    for (final page in _pages.reversed.toList()) {
      if (!page.mounted || !page._onTop) continue;
      for (final MapEntry(:key, :value) in page.widget.bindings.entries) {
        // 正在选字：Esc 取消候选、上下键翻候选，都是输入法的
        if (composing && !key.meta && !key.control) continue;
        if (key.accepts(event, HardwareKeyboard.instance) && value()) {
          return KeyEventResult.handled;
        }
      }
    }
    return KeyEventResult.ignored;
  }

  /// 自己和外面每一层页面都没被盖住
  bool get _onTop {
    BuildContext? at = context;
    while (at != null) {
      final route = ModalRoute.of(at);
      if (route == null) return true;
      if (!route.isCurrent) return false;
      at = route.navigator?.context;
    }
    return true;
  }

  @override
  void initState() {
    super.initState();
    if (!ScreenAdapter.isDesktop) return;
    if (_pages.isEmpty) {
      FocusManager.instance.addEarlyKeyEventHandler(_handle);
    }
    _pages.add(this);
  }

  @override
  void dispose() {
    if (_pages.remove(this) && _pages.isEmpty) {
      FocusManager.instance.removeEarlyKeyEventHandler(_handle);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Mac 上是 ⌘，Windows、Linux 上是 Ctrl。
SingleActivator desktopKey(LogicalKeyboardKey key) {
  final mac = ScreenAdapter.usesCommandKey;
  return SingleActivator(key, meta: mac, control: !mac);
}

/// 界面上写的快捷键，例如“⌘F”。
String desktopKeyLabel(String key) =>
    ScreenAdapter.usesCommandKey ? '⌘$key' : 'Ctrl+$key';
