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
            child: Slider(
              value: value.clamp(min, max).toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: max - min,
              // 默认读百分比，听不出是几位
              semanticFormatterCallback: (v) => '${v.round()}',
              onChanged: (v) {
                final rounded = v.round();
                if (rounded != value) onChanged(rounded);
              },
            ),
          ),
        ),
      ],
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
