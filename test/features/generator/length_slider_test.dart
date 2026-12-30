import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/theme/app_theme.dart';
import 'package:password_vault/core/theme/keywall_skin.dart';
import 'package:password_vault/features/generator/presentation/widgets/length_slider.dart';

/// 不断申请内存逼 Dart 回收，看 [ref] 还在不在
Future<bool> _collected(WeakReference<Object> ref) async {
  final junk = <List<int>>[];
  for (var i = 0; i < 400 && ref.target != null; i++) {
    junk.add(List.filled(200000, i));
    if (junk.length > 40) junk.clear();
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  return ref.target == null;
}

final _slider = find.semantics
    .byPredicate((n) => n.getSemanticsData().flagsCollection.isSlider);

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.fromSkin(keywallLight),
          home: Scaffold(body: Center(child: child)),
        ),
      );

  WeakReference<Object> stateOf(WidgetTester tester, Type type) =>
      WeakReference(tester.state(find.byType(type)));

  testWidgets('滑块离开后不留在内存里', (tester) async {
    await pump(
      tester,
      GeneratorLengthSlider(
        label: 'Length',
        value: 16,
        min: 4,
        max: 64,
        onChanged: (_) {},
      ),
    );
    final slider = stateOf(tester, Slider);
    await pump(tester, const SizedBox());
    await tester.pump();
    expect(await tester.runAsync(() => _collected(slider)), isTrue);
  });

  testWidgets('读屏读到的和 Slider 一样，能用读屏和键盘调', (tester) async {
    var value = 16;
    Future<void> show() => pump(
          tester,
          StatefulBuilder(
            builder: (context, setState) => GeneratorLengthSlider(
              label: 'Length',
              value: value,
              min: 4,
              max: 64,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        );

    await pump(
      tester,
      Slider(
        value: 16,
        min: 4,
        max: 64,
        divisions: 60,
        semanticFormatterCallback: (v) => '${v.round()}',
        onChanged: (_) {},
      ),
    );
    final plain = _slider.evaluate().single.getSemanticsData();
    await show();
    final ours = _slider.evaluate().single.getSemanticsData();
    expect(
      [ours.value, ours.increasedValue, ours.decreasedValue, ours.label],
      [plain.value, plain.increasedValue, plain.decreasedValue, plain.label],
    );
    expect(ours.actions, plain.actions);
    expect(ours.flagsCollection, plain.flagsCollection);

    tester.semantics.increase(_slider);
    await tester.pump();
    expect(value, 17);
    tester.semantics.decrease(_slider);
    tester.semantics.decrease(_slider);
    await tester.pump();
    expect(value, 16, reason: '同一帧里两次都从 17 减');

    await tester.tap(find.byType(Slider));
    await tester.pump();
    expect(value, 34);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(value, 34, reason: '点按不拿焦点');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(value, 35);
    expect(
      _slider.evaluate().single.getSemanticsData().flagsCollection.isFocused,
      Tristate.isTrue,
    );
  });
}
