import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/features/vault/presentation/vault_item_detail_screen.dart';
import 'package:password_vault/features/vault/providers/vault_book_provider.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../support/desktop.dart';
import '../support/desktop_app.dart';
import '../support/shot.dart';

/// 新建保存后右页要接着显示这一条。列表比保存晚一点才更新，那时跳到第一条的话，
/// Ctrl+C 复制的就是别的条目的密码。
void main() {
  setUpAll(loadAppFonts);

  Future<DesktopApp> pump(WidgetTester tester, {required int delay}) async {
    final app = await pumpDesktopApp(tester, overrides: [
      vaultListProvider.overrideWith(
        (ref) => ref.watch(vaultRepositoryProvider)!.watchAll().asyncMap(
              (v) => Future.delayed(Duration(milliseconds: delay), () => v),
            ),
      ),
    ]);
    await app.settle();
    return app;
  }

  Future<void> ctrl(DesktopApp app, LogicalKeyboardKey key) async {
    await app.tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await app.tester.sendKeyEvent(key);
    await app.tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  }

  String shown(WidgetTester tester) =>
      tester.widget<VaultItemPane>(find.byType(VaultItemPane)).item.title;

  Future<void> save(DesktopApp app, String title) async {
    await ctrl(app, LogicalKeyboardKey.keyN);
    await app.settle();
    app.tester.testTextInput.enterText(title);
    await app.tester.pump();
    await ctrl(app, LogicalKeyboardKey.keyS);
  }

  for (final platform in [TargetPlatform.windows, TargetPlatform.linux]) {
    for (final delay in [0, 100, 300]) {
      testDesktop('${platform.name}：列表晚 $delay 毫秒更新，右页一直是新条目',
          platform: platform, (tester) async {
        final app = await pump(tester, delay: delay);
        await save(app, 'Linear');

        var frames = 0;
        for (var i = 0; i < 40; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pump(const Duration(milliseconds: 20));
          if (find.byType(VaultItemPane).evaluate().isEmpty) continue;
          frames++;
          expect(shown(tester), 'Linear', reason: '第 $i 次');
        }
        expect(frames, greaterThan(15));

        desktopClipboard = null;
        await ctrl(app, LogicalKeyboardKey.keyC);
        await app.settle();
        expect(desktopClipboard, isNot(desktopDemoPassword));
        expect(app.container.read(openedVaultItemProvider), isNotNull);
        await app.close();
      });
    }
  }

  testDesktop('刚保存就被删掉：不一直显示它', platform: TargetPlatform.windows,
      (tester) async {
    final app = await pump(tester, delay: 300);
    await save(app, 'Linear');
    for (var i = 0; find.text('Linear').evaluate().isEmpty; i++) {
      if (i > 20) fail('没有显示新条目');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 10));
    }
    final id = app.container.read(openedVaultItemProvider);
    if (id != null) await tester.runAsync(() => app.repo.delete(id));
    await app.settle();
    await tester.pump(const Duration(seconds: 11));
    await app.settle();
    expect(shown(tester), isNot('Linear'));
    expect(app.container.read(openedVaultItemProvider), isNull);
    await app.close();
  });

  testDesktop('空笔记没存成的提示，存成以后马上消失', platform: TargetPlatform.windows,
      (tester) async {
    final app = await pump(tester, delay: 0);
    final loc = lookupAppLocalizations(const Locale('zh'));
    await ctrl(app, LogicalKeyboardKey.keyN);
    await app.settle();
    await tester.tap(find.text(loc.vaultEditTypeNote).first);
    await app.settle();
    await tester.enterText(find.byType(EditableText).first, 'Linear');
    await tester.pump();
    await ctrl(app, LogicalKeyboardKey.keyS);
    await tester.pump(const Duration(milliseconds: 400));
    final notice = find.widgetWithText(SnackBar, loc.vaultEditNoteRequired);
    expect(notice, findsOneWidget);
    await tester.enterText(find.byType(EditableText).last, 'Router');
    await tester.pump();
    await ctrl(app, LogicalKeyboardKey.keyS);
    await app.settle();
    expect(shown(tester), 'Linear');
    expect(notice, findsNothing);
    await app.close();
  });
}
