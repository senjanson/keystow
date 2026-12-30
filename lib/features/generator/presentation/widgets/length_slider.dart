import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/glass.dart';

/// 生成器的长度/词数滑块。生成器页签和编辑页的生成器弹窗共用，两边操作一致。
///
/// 只有内容，不带卡片和内边距，由调用方决定放在哪里。
class GeneratorLengthSlider extends StatelessWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  /// 滑块四周那圈的颜色，和所在页面或弹层的底色一致。默认页面底色。
  final Color? ringColor;

  const GeneratorLengthSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.ringColor,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: skin.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$value',
                style: context.userTitle(26, color: skin.textPrimary).copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 36,
          child: SliderTheme(
            data: SliderThemeData(
              trackHeight: 10,
              activeTrackColor: skin.textPrimary,
              inactiveTrackColor:
                  skin.isDark ? skin.fillStrong : skin.fillSubtle,
              thumbColor: skin.accent,
              overlayShape: SliderComponentShape.noOverlay,
              tickMarkShape: SliderTickMarkShape.noTickMark,
              trackShape: const _FullTrackShape(),
              thumbShape: _RingThumbShape(ringColor ?? skin.bg),
            ),
            child: _LengthSlider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              onChanged: (v) {
                if (v != value) onChanged(v);
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// [Slider] 自带一个一直开着的数值浮层，Flutter 3.44 把它登记给读屏后不会删，整个
/// 页面跟着留在内存里。Linux 一直开着读屏接口，每进一次生成器就多占不到 1 MB；别的
/// 系统开着读屏时也一样。所以给它单独一个 [Overlay]，不让框架登记，读屏内容自己写。
/// 上游主干已经修好，升级 Flutter 后可以直接用 [Slider]。
class _LengthSlider extends StatefulWidget {
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _LengthSlider({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  State<_LengthSlider> createState() => _LengthSliderState();
}

class _LengthSliderState extends State<_LengthSlider> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _step(int by) =>
      widget.onChanged((widget.value + by).clamp(widget.min, widget.max));

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    return ListenableBuilder(
      listenable: _focus,
      builder: (context, child) => Semantics(
        container: true,
        slider: true,
        enabled: true,
        focusable: true,
        focused: _focus.hasFocus,
        // 读几位，不读百分比
        value: '$value',
        increasedValue: '${math.min(value + 1, widget.max)}',
        decreasedValue: '${math.max(value - 1, widget.min)}',
        onIncrease: () => _step(1),
        onDecrease: () => _step(-1),
        onFocus: _focus.requestFocus,
        // 和 Slider 一样，只有 Windows 的读屏走到时要跟着拿焦点
        onDidGainAccessibilityFocus:
            Theme.of(context).platform == TargetPlatform.windows
                ? _focus.requestFocus
                : null,
        child: child,
      ),
      child: ExcludeSemantics(
        child: Overlay.wrap(
          clipBehavior: Clip.none,
          child: Slider(
            focusNode: _focus,
            value: value.toDouble(),
            min: widget.min.toDouble(),
            max: widget.max.toDouble(),
            divisions: widget.max - widget.min,
            onChanged: (v) => widget.onChanged(v.round()),
          ),
        ),
      ),
    );
  }
}

const double _thumbRadius = 16;

/// 轨道两端伸到滑块能到的最外侧，和上面的标签、数字左右对齐。
class _FullTrackShape extends SliderTrackShape with BaseSliderTrackShape {
  const _FullTrackShape();

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final track = Rect.fromLTWH(
      offset.dx,
      thumbCenter.dy - sliderTheme.trackHeight! / 2,
      parentBox.size.width,
      sliderTheme.trackHeight!,
    );
    final radius = Radius.circular(track.height / 2);
    final active = textDirection == TextDirection.rtl
        ? Rect.fromLTRB(thumbCenter.dx, track.top, track.right, track.bottom)
        : Rect.fromLTRB(track.left, track.top, thumbCenter.dx, track.bottom);
    context.canvas
      ..drawRRect(
        RRect.fromRectAndRadius(track, radius),
        Paint()..color = sliderTheme.inactiveTrackColor!,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(active, radius),
        Paint()..color = sliderTheme.activeTrackColor!,
      );
  }
}

/// 朱红圆滑块，外面留一圈底色，和轨道断开。
class _RingThumbShape extends SliderComponentShape {
  final Color ring;
  const _RingThumbShape(this.ring);

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.fromRadius(_thumbRadius);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    context.canvas
      ..drawCircle(center, _thumbRadius + 4, Paint()..color = ring)
      ..drawCircle(
        center,
        _thumbRadius,
        Paint()..color = sliderTheme.thumbColor!,
      );
  }
}
