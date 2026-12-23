import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/shot.dart';

/// 确认 [brokenBorderCorners] 真的查得出缺角，截图测试靠它把关。
void main() {
  Widget field({double? outerClip}) {
    final box = Container(
      width: 300,
      height: 60,
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber, width: 2),
      ),
      color: Colors.black,
    );
    return ColoredBox(
      color: Colors.white,
      child: Center(
        child: outerClip == null
            ? box
            : ClipRRect(
                borderRadius: BorderRadius.circular(outerClip),
                child: box,
              ),
      ),
    );
  }

  testWidgets('完整的圆角边框不报', (tester) async {
    await tester.pumpWidget(field());
    expect(await brokenBorderCorners(tester), isEmpty);
  });

  testWidgets('外层圆角更大、把边框的角裁掉时报四个角', (tester) async {
    await tester.pumpWidget(field(outerClip: 24));
    expect(await brokenBorderCorners(tester), hasLength(4));
  });
}
