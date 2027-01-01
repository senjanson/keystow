import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/desktop/desktop_shell.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/core/theme/glass.dart';
import 'package:password_vault/core/theme/glass_dialog.dart';
import 'package:password_vault/features/settings/data/export_file.dart';
import 'package:password_vault/features/settings/presentation/hotkey_dialog.dart';
import 'package:password_vault/features/settings/presentation/restore_screen.dart';
import 'package:password_vault/features/sync/domain/sync_models.dart';
import 'package:password_vault/features/sync/presentation/conflict/conflicts_screen.dart';
import 'package:password_vault/features/sync/presentation/desktop/devices_screen.dart';
import 'package:password_vault/features/sync/presentation/mobile/clipboard_screen.dart';
import 'package:password_vault/features/sync/presentation/mobile/sync_screen.dart';
import 'package:password_vault/features/vault/presentation/icon_crop_dialog.dart';
import 'package:password_vault/features/vault/presentation/vault_item_edit_screen.dart';
import 'package:password_vault/features/vault/providers/vault_editor_provider.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../features/sync/fake_sync_service.dart';
import '../support/desktop.dart';
import '../support/desktop_app.dart';
import '../support/duo.dart';
import '../support/shot.dart';

/// 保存窗口：记下建议的文件名，返回 [path]，null 是用户点了取消
class _SavePicker extends FilePicker {
  _SavePicker(this.path);

  final String? path;
  String? suggested;

  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async {
    suggested = fileName;
    return path;
  }
}

void main() {
  setUpAll(loadAppFonts);

  /// 右页大标题正在显示哪一条
  bool showing(String title) =>
      find.text(title).evaluate().length >= 2; // 列表里一处，右页一处

  final editor = find.byType(VaultItemEditScreen);
  final asking = find.byType(GlassDialog);

  Finder field(String text) => find.widgetWithText(TextFormField, text);

  group('导航', () {
    testDesktop('⌘1 到 ⌘4 切换，⌘L 锁定', (tester) async {
      final app = await pumpDesktopApp(tester);
      for (final (key, path) in [
        (LogicalKeyboardKey.digit2, '/generator'),
        (LogicalKeyboardKey.digit3, '/devices'),
        (LogicalKeyboardKey.digit4, '/settings'),
        (LogicalKeyboardKey.digit1, '/vault'),
      ]) {
        await app.press(key, meta: true);
        expect(app.path, path);
      }
      await app.press(LogicalKeyboardKey.keyL, meta: true);
      expect(app.path, '/lock');
      await app.close();
    });

    testDesktop('设置里打开的二级页还留着导航，点“设置”退回来', (tester) async {
      final app = await pumpDesktopApp(tester);
      await app.go('/settings');
      await tester.tap(find.text('数据').first);
      await app.settle();
      await tester.tap(find.text('导入与导出').last);
      await app.settle();
      expect(find.text('导出加密备份'), findsOneWidget);
      await tester.tap(find.text('设置'));
      await app.settle();
      expect(find.text('导出加密备份'), findsNothing);
      await app.close();
    });

    testDesktop('从设置打开废纸篓、分类，导航还亮着“设置”', (tester) async {
      final app = await pumpDesktopApp(tester);
      String? lit() => tester
          .widgetList<GlassTapTarget>(find.byType(GlassTapTarget))
          .where((t) => t.selected == true && {'密码库', '设置'}.contains(t.label))
          .map((t) => t.label)
          .singleOrNull;
      for (final (from, label) in [('/settings', '设置'), ('/vault', '密码库')]) {
        for (final page in ['/trash', '/categories']) {
          await app.go(from);
          app.router.push(page).ignore();
          await app.settle();
          expect(app.path, page);
          expect(lit(), label, reason: '$from → $page');
        }
      }
      await app.close();
    });

    testDesktop('有冲突时出现黄条，点了进冲突页', (tester) async {
      final app = await pumpDesktopApp(
        tester,
        sync: FakeSyncService(state: FakeSync.twoPeers(conflicts: 1)),
      );
      await tester.tap(find.text('1 个条目两边都改过'));
      await app.settle();
      expect(find.byType(ConflictsScreen), findsOneWidget);
      expect(find.text('生成器'), findsOneWidget);
      await app.close();
    });

    testDesktop('没有配对时不显示同步状态和“发到设备”', (tester) async {
      final app = await pumpDesktopApp(tester);
      for (final text in ['已同步', '同步中', '待处理', '未连接', '发到设备']) {
        expect(find.text(text), findsNothing, reason: text);
      }
      app.sync.state.value = FakeSync.twoPeers();
      await app.settle();
      expect(find.text('已同步'), findsOneWidget);
      expect(find.text('发到设备'), findsOneWidget);
      await app.close();
    });

    testDesktop('有一边关了密码库同步时写“已连接”，不写“已同步”', (tester) async {
      final app = await pumpDesktopApp(tester);
      final two = FakeSync.twoPeers();
      final online = two.peers.firstWhere((p) => p.online);
      for (final peer in [
        online.copyWith(syncVault: false),
        online.copyWith(peerSyncVault: false),
      ]) {
        app.sync.state.value = two.copyWith(peers: [peer]);
        await app.settle();
        expect(find.text('已连接'), findsOneWidget);
        expect(find.text('已同步'), findsNothing);
      }
      await app.close();
    });
  });

  group('列表', () {
    testDesktop('点一条，右页换成它，不离开列表', (tester) async {
      final app = await pumpDesktopApp(tester);
      expect(showing('GitHub'), isTrue);
      await tester.tap(find.text('Notion'));
      await app.settle();
      expect(showing('Notion'), isTrue);
      expect(app.path, '/vault');
      await app.close();
    });

    testDesktop('上下键换条目；搜索时也能换，光标留在搜索框', (tester) async {
      final app = await pumpDesktopApp(tester);
      await app.press(LogicalKeyboardKey.arrowDown);
      expect(showing('Notion'), isTrue);
      await app.press(LogicalKeyboardKey.arrowUp);
      expect(showing('GitHub'), isTrue);

      await app.press(LogicalKeyboardKey.keyF, meta: true);
      await tester.enterText(find.byType(EditableText), 'linyi_88');
      await tester.pump(const Duration(milliseconds: 500));
      await app.settle();
      await app.press(LogicalKeyboardKey.arrowDown);
      await app.press(LogicalKeyboardKey.arrowDown);
      expect(showing('微信') || showing('哔哩哔哩'), isTrue);
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );
      await app.press(LogicalKeyboardKey.escape);
      expect(find.byType(EditableText), findsNothing);
      await app.close();
    });

    testDesktop('只看默认显示的那条不算使用，从右页复制了才算', (tester) async {
      final app = await pumpDesktopApp(tester);
      final before = (await app.detail('github')).item.useCount;
      await tester.tap(find.text('复制密码').last);
      await app.settle();
      expect(desktopClipboard, desktopDemoPassword);
      expect((await app.detail('github')).item.useCount, before + 1);
      await app.close();
    });

    testDesktop('⌘C 复制当前条目的密码', (tester) async {
      final app = await pumpDesktopApp(tester);
      await app.press(LogicalKeyboardKey.keyC, meta: true);
      expect(desktopClipboard, desktopDemoPassword);
      await app.close();
    });

    testDesktop('焦点在输入框里时 ⌘C 不复制密码', (tester) async {
      final app = await pumpDesktopApp(tester);
      await app.press(LogicalKeyboardKey.keyF, meta: true);
      await app.press(LogicalKeyboardKey.keyC, meta: true);
      expect(desktopClipboard, isNot(desktopDemoPassword));
      await app.close();
    });

    testDesktop('右键菜单：复制用户名、移入废纸篓', (tester) async {
      final app = await pumpDesktopApp(tester);
      await tester.tap(find.text('Notion'), buttons: kSecondaryButton);
      await app.settle();
      await tester.tap(find.text('复制用户名'));
      await app.settle();
      expect(desktopClipboard, 'linyi@example.com');

      await tester.tap(find.text('Notion'), buttons: kSecondaryButton);
      await app.settle();
      await tester.tap(find.text('删除'));
      await app.settle();
      await tester.tap(find.text('移入废纸篓').last);
      await app.settle();
      expect(find.text('Notion'), findsNothing);
      await app.close();
    });

    testDesktop('没有滑动删除', (tester) async {
      final app = await pumpDesktopApp(tester);
      expect(find.byType(Dismissible), findsNothing);
      await app.close();
    });
  });

  group('编辑', () {
    Future<void> edit(DesktopApp app) async {
      await app.tester.tap(find.text('编辑'));
      await app.settle();
      expect(editor, findsOneWidget);
    }

    testDesktop('在右页里改，⌘S 保存，列表一直在', (tester) async {
      final app = await pumpDesktopApp(tester);
      await edit(app);
      expect(app.path, '/vault');
      expect(find.text('Notion'), findsOneWidget);
      await tester.enterText(field('linyi@example.com'), 'new@example.com');
      await app.press(LogicalKeyboardKey.keyS, meta: true);
      expect(editor, findsNothing);
      expect(
        (await app.detail('github')).loginData?.username,
        'new@example.com',
      );
      expect(app.container.read(unsavedEditsProvider).hasUnsaved, isFalse);
      await app.close();
    });

    testDesktop('在右页里改的时候另一台设备换了密码，保存不会盖掉', (tester) async {
      final app = await pumpDesktopApp(tester);
      await edit(app);
      await tester.runAsync(() async {
        final now = (await app.repo.getDetail('github'))!;
        await app.repo.update(
          now.item,
          jsonEncode({...now.loginData!.toJson(), 'password': 'NEW'}),
        );
      });
      await tester.enterText(field('linyi@example.com'), 'new@example.com');
      await app.press(LogicalKeyboardKey.keyS, meta: true);
      expect(editor, findsNothing);
      final login = (await app.detail('github')).loginData!;
      expect((login.username, login.password), ('new@example.com', 'NEW'));
      await app.close();
    });

    testDesktop('没改过时，换条目、换导航、Esc 都直接走', (tester) async {
      final app = await pumpDesktopApp(tester);
      await edit(app);
      await tester.tap(find.text('Notion'));
      await app.settle();
      expect(asking, findsNothing);
      expect(editor, findsNothing);
      expect(showing('Notion'), isTrue);
      await edit(app);
      await app.press(LogicalKeyboardKey.escape);
      expect(editor, findsNothing);
      await edit(app);
      await app.press(LogicalKeyboardKey.digit2, meta: true);
      expect(app.path, '/generator');
      await app.press(LogicalKeyboardKey.digit1, meta: true);
      expect(editor, findsNothing);
      await app.close();
    });

    testDesktop('Mac 上动态码能扫码、识别图片', (tester) async {
      final app = await pumpDesktopApp(tester);
      await edit(app);
      expect(find.byIcon(Icons.qr_code_scanner_rounded), findsOneWidget);
      expect(find.byIcon(Icons.image_outlined), findsOneWidget);
      await app.close();
    });

    for (final platform in [TargetPlatform.windows, TargetPlatform.linux]) {
      testDesktop('${platform.name} 上动态码只能手动输入，Ctrl+S 保存', platform: platform,
          (tester) async {
        final app = await pumpDesktopApp(tester);
        await edit(app);
        expect(find.byIcon(Icons.qr_code_scanner_rounded), findsNothing);
        expect(find.byIcon(Icons.image_outlined), findsNothing);
        expect(find.byIcon(Icons.content_paste_rounded), findsNothing);
        await tester.enterText(field('linyi@example.com'), 'new@example.com');
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await app.press(LogicalKeyboardKey.keyS);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        expect(editor, findsNothing);
        await app.close();
      });
    }

    testDesktop('改过之后，换条目、换导航、新建都先问', (tester) async {
      final app = await pumpDesktopApp(tester);
      await edit(app);
      await tester.enterText(field('linyi@example.com'), 'new@example.com');
      await app.settle();
      expect(app.container.read(unsavedEditsProvider).hasUnsaved, isTrue);

      Future<void> keepEditing() async {
        await app.settle();
        expect(asking, findsOneWidget);
        await tester.tap(
          find
              .descendant(of: asking, matching: find.byType(GlassDialogAction))
              .first,
        );
        await app.settle();
        expect(asking, findsNothing);
        expect(editor, findsOneWidget);
        expect(field('new@example.com'), findsOneWidget);
      }

      await tester.tap(find.text('Notion'));
      await keepEditing();
      await tester.tap(find.text('生成器'));
      await keepEditing();
      expect(app.path, '/vault');
      await app.press(LogicalKeyboardKey.keyN, meta: true);
      await keepEditing();

      await tester.tap(find.text('Notion'));
      await app.settle();
      await tester.tap(
        find
            .descendant(of: asking, matching: find.byType(GlassDialogAction))
            .last,
      );
      await app.settle();
      expect(editor, findsNothing);
      expect(showing('Notion'), isTrue);
      expect(app.container.read(unsavedEditsProvider).hasUnsaved, isFalse);
      expect(
        (await app.detail('github')).loginData?.username,
        'linyi@example.com',
      );
      await app.close();
    });

    testDesktop('⌘N 新建，保存后右页显示它', (tester) async {
      final app = await pumpDesktopApp(tester);
      await app.press(LogicalKeyboardKey.keyN, meta: true);
      expect(editor, findsOneWidget);
      // 光标已经在标题里，直接打字
      tester.testTextInput.enterText('Linear');
      await app.settle();
      await app.press(LogicalKeyboardKey.keyS, meta: true);
      expect(editor, findsNothing);
      // 它在列表里排得靠后，还没滚到，所以只有右页这一处
      expect(find.text('Linear'), findsOneWidget);
      await app.close();
    });

    testDesktop('新建时只换了类型，取消不用问', (tester) async {
      final app = await pumpDesktopApp(tester);
      await app.press(LogicalKeyboardKey.keyN, meta: true);
      await tester.tap(find.text('卡').last);
      await app.settle();
      await app.press(LogicalKeyboardKey.escape);
      expect(asking, findsNothing);
      expect(editor, findsNothing);
      await app.close();
    });

    testDesktop('光标在搜索框里时按 ⌘N，光标移到标题', (tester) async {
      final app = await pumpDesktopApp(tester);
      await app.press(LogicalKeyboardKey.keyF, meta: true);
      await app.press(LogicalKeyboardKey.keyN, meta: true);
      tester.testTextInput.enterText('Linear');
      await app.settle();
      expect(
        find.descendant(of: editor, matching: find.text('Linear')),
        findsOneWidget,
      );
      await app.close();
    });

    testDesktop('锁定后不再算有未保存的内容', (tester) async {
      final app = await pumpDesktopApp(tester);
      await edit(app);
      await tester.enterText(field('linyi@example.com'), 'new@example.com');
      await app.press(LogicalKeyboardKey.keyL, meta: true);
      expect(app.path, '/lock');
      expect(app.container.read(unsavedEditsProvider).hasUnsaved, isFalse);
      expect(app.container.read(vaultEditingProvider), isNull);
      await app.close();
    });
  });

  group('生成器', () {
    testDesktop('⌘R 换一个，⌘C 复制，用它新建条目', (tester) async {
      final app = await pumpDesktopApp(tester);
      await app.go('/generator');
      await app.press(LogicalKeyboardKey.keyC, meta: true);
      final first = desktopClipboard!;
      expect(first, hasLength(16));
      await app.press(LogicalKeyboardKey.keyR, meta: true);
      await app.press(LogicalKeyboardKey.keyC, meta: true);
      final second = desktopClipboard!;
      expect(second, isNot(first));
      await tester.tap(find.text('用它新建条目'));
      await app.settle();
      expect(app.path, '/vault');
      expect(field(second), findsOneWidget);
      // 密码还没存到别处，离开前要问
      expect(app.container.read(unsavedEditsProvider).hasUnsaved, isTrue);
      await app.close();
    });
  });

  group('进密码库之前', () {
    testDesktop('从其他设备同步：先建主密码，再直接去配对', (tester) async {
      final app = await pumpDesktopApp(
        tester,
        status: VaultStatus.uninitialized,
      );
      await tester.tap(find.text('从其他设备同步'));
      await app.settle();
      for (final f in [0, 1]) {
        await tester.enterText(
          find.byType(TextFormField).at(f),
          'correct horse battery 9!',
        );
      }
      await tester.tap(find.text('创建密码库'));
      await app.settle();
      expect(app.path, '/devices?pair=1');
      expect(
        tester.widget<DevicesScreen>(find.byType(DevicesScreen)).startPairing,
        isTrue,
      );
      await app.close();
    });

    testDesktop('从备份恢复：先建主密码，再直接回到恢复页', (tester) async {
      final app = await pumpDesktopApp(
        tester,
        status: VaultStatus.uninitialized,
      );
      await tester.tap(find.text('从备份恢复'));
      await app.settle();
      await tester.tap(find.text('去设置主密码'));
      await app.settle();
      expect(find.byType(RestoreScreen), findsNothing);
      expect(find.byType(TextFormField), findsNWidgets(2));
      await tester.enterText(find.byType(TextFormField).first, 'Fake-Pass-91x');
      await tester.enterText(find.byType(TextFormField).last, 'Fake-Pass-91x');
      await tester.pump();
      await tester.tap(find.text('创建密码库'));
      await app.settle();
      expect(app.path, '/restore');
      expect(find.byType(RestoreScreen), findsOneWidget);
      await app.close();
    });

    testDesktop('新建密码库可以退回三选一，建好后进密码库', (tester) async {
      final app = await pumpDesktopApp(
        tester,
        status: VaultStatus.uninitialized,
      );
      await tester.tap(find.text('新建密码库'));
      await app.settle();
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await app.settle();
      expect(find.text('从备份恢复'), findsOneWidget);
      await tester.tap(find.text('新建密码库'));
      await app.settle();
      for (final f in [0, 1]) {
        await tester.enterText(
          find.byType(TextFormField).at(f),
          'correct horse battery 9!',
        );
      }
      await tester.tap(find.text('创建密码库'));
      await app.settle();
      expect(app.path, '/vault');
      await app.close();
    });
  });

  group('设置', () {
    // Linux 没有系统分享，交给分享会直接报错
    for (final platform in [TargetPlatform.windows, TargetPlatform.linux]) {
      for (final (item, confirm, name) in const [
        ('导出加密备份', '导出', 'keystow_backup.pvbak'),
        ('导出明文 CSV', '继续导出', 'keystow_export.csv'),
        ('导出明文 JSON', '继续导出', 'keystow_export.json'),
      ]) {
        testDesktop('${platform.name} 上$item存到选的位置，取消就不写', (tester) async {
          final dir = Directory.systemTemp.createTempSync('export');
          addTearDown(() => dir.deleteSync(recursive: true));
          final app = await pumpDesktopApp(tester);
          await app.go('/settings');
          await tester.tap(find.text('数据').first);
          await app.settle();
          await tester.tap(find.text('导入与导出').last);
          await app.settle();
          Future<_SavePicker> export(String? path) async {
            final picker = _SavePicker(path);
            FilePicker.platform = picker;
            tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
              exportFilesChannel,
              (call) => picker.saveFile(
                fileName: (call.arguments as Map)['name'] as String,
              ),
            );
            await tester.tap(find.text(item));
            await app.settle();
            await tester.tap(find.descendant(
              of: find.byType(GlassDialogAction),
              matching: find.text(confirm),
            ));
            for (var i = 0; i < 40 && picker.suggested == null; i++) {
              await app.settle();
            }
            await app.settle();
            // 先写临时文件再改名，出现了就是写完了
            for (var i = 0;
                i < 100 && path != null && !File(path).existsSync();
                i++) {
              await app.settle();
            }
            return picker;
          }

          expect((await export(null)).suggested, name);
          expect(dir.listSync(), isEmpty);

          final file = File('${dir.path}/$name');
          await export(file.path);
          expect(file.lengthSync(), greaterThan(0));
          if (!name.endsWith('pvbak')) {
            expect(file.readAsStringSync(), contains('GitHub'));
          }
          await app.close();
        }, platform: platform);
      }
    }

    testDesktop('电脑独有的开关写进电脑外壳', (tester) async {
      final app = await pumpDesktopApp(tester);
      await app.go('/settings');
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byType(GlassSwitch).at(i));
        await app.settle();
      }
      await tester.tap(find.text('安全'));
      await app.settle();
      await tester.tap(find.byType(GlassSwitch).last);
      await app.settle();
      expect(app.shell.calls, [
        'openAtLogin true',
        'showInMenuBar false',
        'closeAfterCopy false',
        'allowScreenCapture true',
      ]);
      // 电脑上没有自动填充
      expect(find.text('自动填充'), findsNothing);
      await app.close();
    });

    testDesktop('换快捷键：被占用时留在弹窗里说明，能用就保存', (tester) async {
      final app = await pumpDesktopApp(tester);
      await app.go('/settings');
      await tester.tap(find.text('打开小窗的快捷键'));
      await app.settle();
      Future<void> altMeta(LogicalKeyboardKey key) async {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
        await app.press(key, meta: true);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      }

      await altMeta(LogicalKeyboardKey.keyT);
      expect(find.text('这个快捷键被别的 App 占用了，请换一个'), findsOneWidget);
      await altMeta(LogicalKeyboardKey.keyJ);
      expect(asking, findsNothing);
      expect(app.container.read(desktopSettingsProvider).hotkey, 'alt+meta+j');
      await app.close();
    });

    test('快捷键必须带 ⌘、⌥ 或 ⌃', () {
      const k = LogicalKeyboardKey.keyK;
      expect(hotkeyFrom(k, {k}), isNull);
      expect(hotkeyFrom(k, {k, LogicalKeyboardKey.shiftLeft}), isNull);
      expect(
        hotkeyFrom(k, {
          k,
          LogicalKeyboardKey.shiftLeft,
          LogicalKeyboardKey.metaRight,
        }),
        'meta+shift+k',
      );
      expect(
        hotkeyFrom(LogicalKeyboardKey.metaLeft, {LogicalKeyboardKey.metaLeft}),
        isNull,
      );
    });
  });

  testDesktop('裁图标：拖动、滚轮缩放后得到方形图片', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    // 左半红、右半蓝，宽是高的两倍
    final bytes = await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      Canvas(recorder)
        ..drawRect(
          const Rect.fromLTWH(0, 0, 200, 200),
          Paint()..color = const Color(0xFFFF0000),
        )
        ..drawRect(
          const Rect.fromLTWH(200, 0, 200, 200),
          Paint()..color = const Color(0xFF0000FF),
        );
      final image = await recorder.endRecording().toImage(400, 200);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    });
    Uint8List? result;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: shotTheme(dark: false),
          locale: const Locale('zh'),
          localizationsDelegates: shotLocalizations,
          supportedLocales: AppLocalizations.supportedLocales,
          debugShowCheckedModeBanner: false,
          builder: duoBuilder,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  result = await showIconCropDialog(context, bytes!),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settleApp(tester);
    final area = find.descendant(
      of: find.byType(AspectRatio),
      matching: find.byType(CustomPaint),
    );
    await saveShot(tester, 'crop');
    // 往右拖到头：只剩左边的红色
    await tester.drag(area, const Offset(900, 0));
    await tester.sendEventToBinding(
      PointerScrollEvent(
        position: tester.getCenter(area),
        scrollDelta: const Offset(0, -200),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('完成'));
    await settleApp(tester);
    final pixels = await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(result!);
      final image = (await codec.getNextFrame()).image;
      expect((image.width, image.height), (512, 512));
      final data = await image.toByteData();
      return data!.buffer.asUint8List();
    });
    for (final at in [0, 511 * 4, 512 * 511 * 4]) {
      expect(pixels!.sublist(at, at + 3), [255, 0, 0]);
    }
    await tester.pump(const Duration(seconds: 2));
  });

  group('手机上的入口', () {
    testWidgets('剪贴板同步开着才有按钮，点了进剪贴板', (tester) async {
      final sync = FakeSyncService(
        state: FakeSync.twoPeers(self: DevicePlatform.ios),
      );
      final app = await pumpDesktopApp(tester, phone: true, sync: sync);
      final button = find.bySemanticsLabel('剪贴板，已连接 MacBook Pro');
      expect(button, findsNothing);
      sync.clipboard.value = const ClipboardSyncState(enabled: true);
      await app.settle();
      await saveShot(tester, 'p1_l');
      await tester.tap(find.byIcon(Icons.content_copy_rounded).first);
      await app.settle();
      expect(find.byType(ClipboardScreen), findsOneWidget);
      await app.close();
    });

    testWidgets('设置里有“设备与同步”，备份组不再叫“备份与同步”', (tester) async {
      final app = await pumpDesktopApp(tester, phone: true);
      await app.go('/settings');
      expect(find.text('备份与同步'), findsNothing);
      await tester.tap(find.text('设备与同步'));
      await app.settle();
      expect(find.byType(SyncScreen), findsOneWidget);
      await app.close();
    });

    testWidgets('条目详情的“更多”里能发到其他设备', (tester) async {
      final app = await pumpDesktopApp(
        tester,
        phone: true,
        sync: FakeSyncService(
          state: FakeSync.twoPeers(self: DevicePlatform.ios),
        ),
      );
      await tester.tap(find.text('GitHub').last);
      await app.settle();
      await tester.tap(find.byIcon(Icons.more_horiz_rounded).last);
      await app.settle();
      await tester.tap(find.text('发到其他设备'));
      await app.settle();
      expect(find.text('对方可以直接粘贴，30 秒后自动清除。'), findsOneWidget);
      await tester.tapAt(const Offset(200, 80));
      await app.settle();
      await app.close();
    });
  });
}
