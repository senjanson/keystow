import 'package:flutter/widgets.dart';

/// 在输入框里打字时调用 [onTyping]。
///
/// 软键盘的字走输入法，不产生触摸和按键事件，只能看当前输入框的文字和光标变没变。
class TypingActivity {
  TypingActivity(this.onTyping) {
    FocusManager.instance.addListener(_follow);
    _follow();
  }

  final VoidCallback onTyping;
  TextEditingController? _field;

  /// 焦点换了：改看新的输入框
  void _follow() {
    final context = FocusManager.instance.primaryFocus?.context;
    final field = context != null && context.mounted
        ? context
            .findAncestorStateOfType<EditableTextState>()
            ?.widget
            .controller
        : null;
    if (identical(field, _field)) return;
    _field?.removeListener(onTyping);
    _field = field?..addListener(onTyping);
  }

  void dispose() {
    FocusManager.instance.removeListener(_follow);
    _field?.removeListener(onTyping);
    _field = null;
  }
}
