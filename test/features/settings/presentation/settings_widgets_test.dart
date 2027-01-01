import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/features/settings/presentation/settings_widgets.dart';

void main() {
  // Google Drive 备份要重新登录时，整行和开关都能点
  testWidgets('整行也能点时，开关读成一项：有名字、能用、能点，没有多余的焦点', (tester) async {
    final handle = tester.ensureSemantics();
    var switched = 0;
    Future<void> pump({required bool canSwitch}) => tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SettingsRow(
                icon: Icons.cloud_outlined,
                label: 'Google Drive 备份',
                onTap: () {},
                switchValue: true,
                onSwitch: canSwitch ? (_) => switched++ : null,
              ),
            ),
          ),
        );
    List<SemanticsNode> nodes() {
      final found = <SemanticsNode>[];
      bool visit(SemanticsNode node) {
        final data = node.getSemanticsData();
        if (data.label.isNotEmpty || data.hasAction(SemanticsAction.tap)) {
          found.add(node);
        }
        node.visitChildren(visit);
        return true;
      }

      visit(tester.getSemantics(find.byType(Scaffold)));
      return found;
    }

    await pump(canSwitch: true);
    expect(
      nodes().where((n) => n.getSemanticsData().label.isEmpty),
      isEmpty,
      reason: '没名字却能点的焦点',
    );
    final toggle = find.semantics.byPredicate(
      (n) => n.getSemanticsData().flagsCollection.isToggled != Tristate.none,
    );
    expect(
      toggle.evaluate().single,
      isSemantics(
        label: 'Google Drive 备份',
        isToggled: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    tester.semantics.performAction(toggle, SemanticsAction.tap);
    expect(switched, 1);

    await pump(canSwitch: false);
    expect(
      toggle.evaluate().single,
      isSemantics(
        label: 'Google Drive 备份',
        hasEnabledState: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
    handle.dispose();
  });
}
