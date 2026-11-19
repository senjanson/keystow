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

  const GeneratorLengthSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: skin.textTertiary,
                letterSpacing: 0.6,
              ),
            ),
            const Spacer(),
            Text(
              '$value',
              style: TextStyle(
                fontSize: 15,
                color: skin.textPrimary,
                fontFamily: kMonoFamily,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: skin.accent,
            inactiveTrackColor: skin.fillStrong,
            // 白色滑块：浅色皮肤 onAccent 是白，深色皮肤用近白的 textPrimary
            thumbColor: skin.isDark ? skin.textPrimary : skin.onAccent,
            overlayShape: SliderComponentShape.noOverlay,
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(
              enabledThumbRadius: 9,
              elevation: 1.5,
            ),
          ),
          child: Slider(
            value: value.clamp(min, max).toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            onChanged: (v) {
              final rounded = v.round();
              if (rounded != value) onChanged(rounded);
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$min',
              style: TextStyle(
                fontSize: 10,
                color: skin.textTertiary,
                fontFamily: kMonoFamily,
              ),
            ),
            Text(
              '$max',
              style: TextStyle(
                fontSize: 10,
                color: skin.textTertiary,
                fontFamily: kMonoFamily,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
