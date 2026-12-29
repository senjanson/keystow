import 'package:flutter/material.dart';

/// 自己画边框的输入框外面包一层：点边缘、图标旁边的空白也能输入。
///
/// 输入框比画出来的框矮，不包的话点到上下边缘没有反应；光标已经在框里时，点那里还会
/// 被当成点了外面而失去焦点，接着打的字全部丢掉。
class FieldTapTarget extends StatelessWidget {
  final Widget child;
  const FieldTapTarget({super.key, required this.child});

  static void _focus(BuildContext context) {
    EditableTextState? field;
    void visit(Element e) {
      if (field != null) return;
      if (e is StatefulElement && e.state is EditableTextState) {
        field = e.state as EditableTextState;
      } else {
        e.visitChildren(visit);
      }
    }

    context.visitChildElements(visit);
    // 不用 focusNode.requestFocus：电脑上那样会全选已经输入的内容
    field?.requestKeyboard();
  }

  @override
  Widget build(BuildContext context) => TextFieldTapRegion(
        child: MouseRegion(
          cursor: SystemMouseCursors.text,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: () => _focus(context),
            child: child,
          ),
        ),
      );
}
