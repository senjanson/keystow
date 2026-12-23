import 'package:flutter/material.dart';

/// 滚动内容在底边淡出到 [color]，不会贴着下面的按钮被切断。
/// 内容底部至少留 [height] 的空白，滚到头时最后一行才不会发虚。
class FadeBottom extends StatelessWidget {
  final Color color;
  final Widget child;

  const FadeBottom({super.key, required this.color, required this.child});

  static const height = 20.0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        PositionedDirectional(
          start: 0,
          end: 0,
          bottom: 0,
          height: height,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [color, color.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
