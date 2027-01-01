import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/theme/glass.dart';

void main() {
  testWidgets('图标按钮告诉读屏自己能点，读屏激活等于点一下', (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    Future<SemanticsNode> pump(VoidCallback? onTap) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: GlassTapTarget(
              label: '显示密码',
              onTap: onTap,
              child: const SizedBox(width: 50, height: 50),
            ),
          ),
        ),
      );
      return tester.getSemantics(find.bySemanticsLabel('显示密码'));
    }

    final node = await pump(() => taps++);
    expect(
      node,
      matchesSemantics(
        label: '显示密码',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    tester.semantics.performAction(
      find.semantics.byLabel('显示密码'),
      SemanticsAction.tap,
    );
    expect(taps, 1);

    expect(
      await pump(null),
      matchesSemantics(
        label: '显示密码',
        isButton: true,
        hasEnabledState: true,
      ),
    );
    handle.dispose();
  });

  // iOS 上没写明能用的开关，读屏会念成不可用
  testWidgets('开关告诉读屏自己能用，和所在的一行合并后也是', (tester) async {
    final handle = tester.ensureSemantics();
    Future<SemanticsNode> pump(ValueChanged<bool>? onChanged) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MergeSemantics(
              child: Semantics(
                toggled: true,
                child: Row(
                  children: [
                    const Text('收藏'),
                    GlassSwitch(value: true, onChanged: onChanged),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      return tester.getSemantics(find.text('收藏'));
    }

    expect(
      await pump((_) {}),
      isSemantics(
        label: '收藏',
        hasToggledState: true,
        isToggled: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    // 开关自己没有回调时，能不能用由外面那一行说
    expect(await pump(null), isSemantics(hasEnabledState: false));
    handle.dispose();
  });
}
