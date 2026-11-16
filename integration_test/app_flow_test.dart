// 在真机或模拟器上跑的界面流程测试：设置主密码、新增条目、查看、锁定解锁、切换各页。
//
// 会清空设备上的密码库，只能在测试用的安装上跑。已有密码库时默认拒绝运行，
// 确认可以清空再加 --dart-define=RESET_VAULT=true：
//
//   flutter test integration_test/app_flow_test.dart -d <设备>
//
// 没走 main()：屏幕适配用的自定义 binding 和集成测试的 binding 不能同时存在，
// 所以这里的界面没有按 375 宽缩放。系统弹窗（Face ID、相机、文件选择）点不到，
// 相关流程不在这里测。
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/app.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/core/theme/screen_adapter.dart';
import 'package:password_vault/features/auth/presentation/lock_screen.dart';
import 'package:password_vault/features/auth/presentation/setup_master_password_screen.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/generator/presentation/generator_screen.dart';
import 'package:password_vault/features/settings/presentation/settings_screen.dart';
import 'package:password_vault/features/vault/presentation/health_report_screen.dart';
import 'package:password_vault/features/vault/presentation/trash_screen.dart';
import 'package:password_vault/features/vault/presentation/vault_item_detail_screen.dart';
import 'package:password_vault/features/vault/presentation/vault_item_edit_screen.dart';
import 'package:password_vault/features/vault/presentation/vault_list_screen.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

const _resetVault = bool.fromEnvironment('RESET_VAULT');
const _password = 'Integration-Test-1!';
const _username = 'octocat@example.com';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late SessionManager manager;

  setUpAll(() async {
    // 没有自定义 binding 时渲染不缩放，MediaQuery 也不能缩，否则两边对不上，
    // 屏幕底部的按钮点不到
    ScreenAdapter.minScale = 1;
    ScreenAdapter.maxScale = 1;
    await useSqlCipher();
    manager = SessionManager();
    if (await manager.isInitialized()) {
      if (!_resetVault) {
        fail('设备上已有密码库。确认可以清空后加 --dart-define=RESET_VAULT=true');
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      await deleteEncryptedDatabaseFile();
      await const FlutterSecureStorage().deleteAll();
    }
    await manager.initialize();
  });

  // 页面上有一直在转的动画（加载圈、TOTP 倒计时），pumpAndSettle 等不到头
  Future<void> waitFor(
    WidgetTester tester,
    Finder finder, {
    bool gone = false,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (finder.evaluate().isEmpty != gone) {
      if (DateTime.now().isAfter(deadline)) {
        fail('等了 ${timeout.inSeconds} 秒，$finder ${gone ? '还在' : '没出现'}');
      }
      await tester.pump(const Duration(milliseconds: 100));
    }
    // 让转场动画走完
    await tester.pump(const Duration(milliseconds: 700));
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    // 懒加载的列表里，屏幕外较远的控件还没建出来
    if (finder.evaluate().isEmpty) {
      debugPrint(
        '[itest] $finder 不在树里，先滚动。屏幕 ${tester.view.physicalSize / tester.view.devicePixelRatio}，'
        '键盘占用 ${tester.view.viewInsets.bottom / tester.view.devicePixelRatio}',
      );
      await tester.scrollUntilVisible(
        finder,
        120,
        scrollable: find.byType(Scrollable).first,
        maxScrolls: 30,
      );
    }
    await tester.ensureVisible(finder);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(finder);
    await tester.pump(const Duration(milliseconds: 300));
  }

  Finder fieldWithHint(String hint) =>
      find.ancestor(of: find.text(hint), matching: find.byType(TextField));

  testWidgets('从设置主密码到新增、查看、锁定解锁、切换各页', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionManagerProvider.overrideWithValue(manager)],
        child: const App(),
      ),
    );

    // ── 设置主密码 ──
    await waitFor(tester, find.byType(SetupMasterPasswordScreen));
    final loc = AppLocalizations.of(
      tester.element(find.byType(SetupMasterPasswordScreen)),
    );
    await tester.enterText(find.byType(TextFormField).at(0), _password);
    await tester.enterText(find.byType(TextFormField).at(1), _password);
    await tester.pump(const Duration(milliseconds: 200));
    await tap(tester, find.text(loc.authSetupCreateButton));
    await waitFor(tester, find.byType(VaultListScreen));
    expect(manager.status, VaultStatus.unlocked);

    // iOS 首次进入会弹备份目录引导，选“以后再说”
    if (Platform.isIOS) {
      await waitFor(tester, find.text(loc.vaultListIosBackupLater));
      await tap(tester, find.text(loc.vaultListIosBackupLater));
      await waitFor(tester, find.text(loc.vaultListIosBackupLater), gone: true);
    }

    // ── 新增登录条目 ──
    await tap(tester, find.byIcon(Icons.add_rounded).last);
    await waitFor(tester, find.byType(VaultItemEditScreen));
    await tester.enterText(
      fieldWithHint(loc.vaultEditFieldTitleHint),
      'GitHub',
    );
    await tester.enterText(fieldWithHint('user@example.com'), _username);
    await tester.enterText(
      fieldWithHint(loc.vaultEditPasswordHintAutoGenerate),
      's3cret-ui',
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tap(tester, find.text(loc.vaultEditNavSave));
    await waitFor(tester, find.byType(VaultItemEditScreen), gone: true);
    await waitFor(tester, find.text('GitHub'));

    // ── 详情页 ──
    await tap(tester, find.text('GitHub').first);
    await waitFor(tester, find.byType(VaultItemDetailScreen));
    await waitFor(tester, find.text(_username));
    // 密码默认不显示明文
    expect(find.text('s3cret-ui'), findsNothing);
    await tap(tester, find.byIcon(Icons.arrow_back_rounded).first);
    await waitFor(tester, find.byType(VaultItemDetailScreen), gone: true);

    // ── 锁定，错误密码，正确密码 ──
    await tap(tester, find.byIcon(Icons.lock_outline_rounded).first);
    await waitFor(tester, find.byType(LockScreen));
    expect(manager.status, VaultStatus.locked);
    expect(find.text('GitHub'), findsNothing);

    await tester.enterText(find.byType(TextField), 'wrong-password');
    await tap(tester, find.text(loc.authLockUnlockButton));
    await waitFor(tester, find.text(loc.authLockWrongPassword));
    expect(manager.status, VaultStatus.locked);

    await tester.enterText(find.byType(TextField), _password);
    await tap(tester, find.text(loc.authLockUnlockButton));
    await waitFor(tester, find.byType(VaultListScreen));
    await waitFor(tester, find.text('GitHub'));

    // ── 其它页签能打开 ──
    // 没选中的页签只有图标
    await tap(tester, find.byIcon(Icons.auto_awesome_outlined));
    await waitFor(tester, find.byType(GeneratorScreen));
    await tap(tester, find.byIcon(Icons.shield_outlined).last);
    await waitFor(tester, find.byType(HealthReportScreen));
    await tap(tester, find.byIcon(Icons.settings_outlined).last);
    await waitFor(tester, find.byType(SettingsScreen));
    await tap(tester, find.byIcon(Icons.lock_outline).last);
    await waitFor(tester, find.byType(VaultListScreen));

    // ── 左滑删除进废纸篓 ──
    await tester.drag(find.text('GitHub').first, const Offset(-300, 0));
    await tester.pump(const Duration(milliseconds: 500));
    await waitFor(tester, find.text(loc.vaultListTrashConfirm));
    // 标题和确认按钮可能是同一个词，按钮在后
    await tap(tester, find.text(loc.vaultListTrashConfirm).last);
    await waitFor(tester, find.text('GitHub'), gone: true);

    await tap(tester, find.byIcon(Icons.more_horiz_rounded).first);
    await waitFor(tester, find.text(loc.vaultListOverflowTrash));
    await tap(tester, find.text(loc.vaultListOverflowTrash));
    await waitFor(tester, find.byType(TrashScreen));
    await waitFor(tester, find.text('GitHub'));
  });
}
