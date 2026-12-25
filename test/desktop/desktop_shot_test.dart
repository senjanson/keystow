import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/security/session_manager.dart';

import '../features/sync/fake_sync_service.dart';
import '../support/desktop.dart';
import '../support/desktop_app.dart';
import '../support/shot.dart';

/// 电脑版每一页的样子，对照界面稿 D1、D8–D14。
void main() {
  setUpAll(loadAppFonts);

  for (final (size, tag) in [
    (kDesktopWindow, '1024'),
    (kDesktopMinWindow, '800'),
  ]) {
    for (final dark in [false, true]) {
      final name = '${tag}_${dark ? 'd' : 'l'}';

      testDesktop('主窗口 $name', (tester) async {
        final app = await pumpDesktopApp(
          tester,
          window: size,
          dark: dark,
          sync: FakeSyncService(state: FakeSync.twoPeers(conflicts: 1)),
        );
        await saveShot(tester, 'd1_$name');
        await app.press(LogicalKeyboardKey.keyN, meta: true);
        await saveShot(tester, 'd10_new_$name');
        await app.press(LogicalKeyboardKey.escape);
        await tester.tap(find.text('编辑'));
        await app.settle();
        await saveShot(tester, 'd10_$name');
        await app.press(LogicalKeyboardKey.escape);
        await tester.tap(find.byIcon(Icons.search_rounded));
        await app.settle();
        await saveShot(tester, 'd1_search_$name');
        await app.close();
      });

      testDesktop('生成器、设置 $name', (tester) async {
        final app = await pumpDesktopApp(tester, window: size, dark: dark);
        await app.go('/generator');
        await saveShot(tester, 'd11_$name');
        await app.go('/settings');
        await saveShot(tester, 'd12_$name');
        await tester.tap(find.text('打开小窗的快捷键'));
        await app.settle();
        await saveShot(tester, 'd12_hotkey_$name');
        await app.press(LogicalKeyboardKey.escape);
        await tester.tap(find.text('安全'));
        await app.settle();
        await saveShot(tester, 'd13_$name');
        await tester.tap(find.text('备份').first);
        await app.settle();
        await saveShot(tester, 'd14_$name');
        await tester.tap(find.text('数据').first);
        await app.settle();
        await tester.tap(find.text('导入与导出').last);
        await app.settle();
        await saveShot(tester, 'data_$name');
        for (final page in ['health', 'trash', 'categories', 'restore']) {
          await app.go('/$page');
          await saveShot(tester, '${page}_$name');
        }
        await app.close();
      });

      testDesktop('第一次打开、锁屏 $name', (tester) async {
        var app = await pumpDesktopApp(
          tester,
          window: size,
          dark: dark,
          status: VaultStatus.uninitialized,
        );
        await saveShot(tester, 'd8_$name');
        await tester.tap(find.text('从其他设备同步'));
        await app.settle();
        await saveShot(tester, 'd8_setup_$name');
        await app.close();
        app = await pumpDesktopApp(
          tester,
          window: size,
          dark: dark,
          status: VaultStatus.locked,
        );
        await saveShot(tester, 'd9_$name');
        await app.close();
      });
    }
  }
}
