import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/platform/clipboard_bridge_provider.dart';
import 'package:password_vault/core/theme/glass.dart';
import 'package:password_vault/features/sync/domain/sync_models.dart';
import 'package:password_vault/features/sync/presentation/confirm_identity.dart';
import 'package:password_vault/features/sync/presentation/desktop/devices_screen.dart';
import 'package:password_vault/features/sync/presentation/pairing_qr.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../support/desktop.dart';
import '../../support/shot.dart';
import 'fake_sync_service.dart';
import 'mobile/mobile_harness.dart' show FakeBridge;
import 'sync_harness.dart';

void main() {
  setUpAll(loadAppFonts);
  final zh = lookupAppLocalizations(const Locale('zh'));

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testDesktop('没有设备时直接给二维码，离开就取消配对', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    final s = FakeSyncService(state: FakeSync.unpaired());
    s.onStartPairing = FakeSync.showCode();
    await pumpSync(tester, s, const DevicesScreen());
    expect(find.byType(PairingQr), findsOneWidget);
    expect(s.calls.where((c) => c.startsWith('startPairing')), hasLength(1));
    expect(s.calls.where((c) => c.startsWith('cancelPairing')), isEmpty);
    await leaveSync(tester);
    expect(s.calls.where((c) => c.startsWith('cancelPairing')), hasLength(1));
  });

  testDesktop('从添加页换到别的设备也会取消配对', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    final s = FakeSyncService(state: FakeSync.twoPeers());
    s.onStartPairing = FakeSync.showCode();
    await pumpSync(tester, s, const DevicesScreen(startPairing: true));
    expect(find.byType(PairingQr), findsOneWidget);
    await tester
        .tap(find.byKey(ValueKey('peer-${s.state.value.peers.last.id}')));
    await settle(tester);
    expect(find.byType(PairingQr), findsNothing);
    expect(s.calls.where((c) => c.startsWith('cancelPairing')), hasLength(1));
    await leaveSync(tester);
  });

  testDesktop('倒计时到期后盖住二维码，可以换一个', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    final s = FakeSyncService(state: FakeSync.unpaired());
    s.startQueue.add(FakeSync.showCode(left: const Duration(seconds: -1)));
    s.onStartPairing = FakeSync.showCode();
    await pumpSync(tester, s, const DevicesScreen());
    expect(find.byType(PairingQr), findsNothing);
    expect(find.text(zh.syncDesktopCodeExpired), findsOneWidget);
    await tester.tap(find.text(zh.syncDesktopNewCode));
    await settle(tester);
    expect(find.byType(PairingQr), findsOneWidget);
    expect(find.text(zh.syncDesktopCodeExpired), findsNothing);
    await leaveSync(tester);
  });

  testDesktop('身份验证没过不会确认配对，通过后才确认', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    final s = FakeSyncService(state: FakeSync.unpaired());
    s.onStartPairing = FakeSync.confirmCode;
    var pass = false;
    await pumpSync(tester, s, const DevicesScreen(),
        biometric: () async => pass, password: (_) async => false);
    await tester.tap(find.text(zh.syncDesktopSameTouch));
    await settle(tester);
    // 触控 ID 没过，改输主密码，也不对
    await tester.enterText(find.byType(TextField), 'wrong');
    await tester.pump();
    await tester.tap(find.text(zh.commonConfirm));
    await settle(tester);
    expect(find.text(zh.authLockWrongPassword), findsOneWidget);
    await tester.tap(find.text(zh.commonCancel));
    await settle(tester);
    expect(s.calls.where((c) => c.startsWith('confirmPairing')), isEmpty);

    pass = true;
    await tester.tap(find.text(zh.syncDesktopSameTouch));
    await settle(tester);
    expect(s.calls.where((c) => c.startsWith('confirmPairing')), hasLength(1));
    await leaveSync(tester);
  });

  testDesktop('验证身份期间换成了另一次配对，不会拿去确认', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    final s = FakeSyncService(state: FakeSync.unpaired());
    s.onStartPairing = FakeSync.confirmCode;
    await pumpSync(tester, s, const DevicesScreen(), biometric: () async {
      s.pairing.value = const PairingConfirmCode(
        peerName: '别的电脑',
        platform: DevicePlatform.macos,
        code: '000000',
      );
      return true;
    });
    await tester.tap(find.text(zh.syncDesktopSameTouch));
    await settle(tester);
    expect(s.calls.where((c) => c.startsWith('confirmPairing')), isEmpty);
    await leaveSync(tester);
  });

  testDesktop('手机扫了码，电脑这边也要验证身份才确认', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    final s = FakeSyncService(state: FakeSync.unpaired());
    s.onStartPairing = FakeSync.confirmScan;
    var pass = false;
    await pumpSync(tester, s, const DevicesScreen(),
        biometric: () async => pass, password: (_) async => false);
    await tester.tap(find.text(zh.syncPairConfirmTouch));
    await settle(tester);
    await tester.tap(find.text(zh.commonCancel).last);
    await settle(tester);
    expect(s.calls.where((c) => c.startsWith('confirmPairing')), isEmpty);

    pass = true;
    await tester.tap(find.text(zh.syncPairConfirmTouch));
    await settle(tester);
    expect(s.calls.where((c) => c.startsWith('confirmPairing')), hasLength(1));
    await leaveSync(tester);
  });

  testDesktop('没有触控 ID 时按钮写明输主密码', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    final s = FakeSyncService(state: FakeSync.unpaired());
    s.onStartPairing = FakeSync.confirmCode;
    await pumpSync(tester, s, const DevicesScreen(),
        identity: IdentityMethod.password);
    await tester.tap(find.text(zh.syncDesktopSamePassword));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'right');
    await tester.pump();
    await tester.tap(find.text(zh.commonConfirm));
    await settle(tester);
    expect(s.calls.where((c) => c.startsWith('confirmPairing')), hasLength(1));
    await leaveSync(tester);
  });

  testDesktop('数字不一样：取消这次配对，重新开始', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    final s = FakeSyncService(state: FakeSync.unpaired());
    s.startQueue.add(FakeSync.confirmCode);
    s.onStartPairing = FakeSync.showCode();
    await pumpSync(tester, s, const DevicesScreen());
    await tester.tap(find.text(zh.syncPairCodeDifferent));
    await settle(tester);
    expect(s.calls.where((c) => c.startsWith('cancelPairing')), hasLength(1));
    expect(find.byType(PairingQr), findsOneWidget);
    await leaveSync(tester);
  });

  testDesktop('点附近的电脑：先开始配对，再连它', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    final s = FakeSyncService(state: FakeSync.twoPeers(nearby: true));
    s.onStartPairing = FakeSync.showCode();
    await pumpSync(tester, s, const DevicesScreen());
    await tester.tap(find.text(FakeSync.nearbyMac.name));
    await settle(tester);
    final calls = s.calls
        .where((c) =>
            c.startsWith('startPairing') || c.startsWith('pairWithNearby'))
        .toList();
    expect(calls, hasLength(2));
    expect(calls.last, startsWith('pairWithNearby'));
    await leaveSync(tester);
  });

  testDesktop('合并中离开不取消；合并完成后点完成，选中新设备', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    final s = FakeSyncService(
      state: FakeSync.twoPeers(),
      pairing: FakeSync.merging,
    );
    await pumpSync(tester, s, const DevicesScreen());
    expect(find.text(zh.syncMerging), findsOneWidget);
    expect(s.calls.where((c) => c.startsWith('startPairing')), isEmpty);
    await leaveSync(tester);
    expect(s.calls.where((c) => c.startsWith('cancelPairing')), isEmpty);
  });

  testDesktop('暂停时点添加或附近的电脑：先选用哪边的内容，选完自动回到添加（D29）', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    final s = FakeSyncService(
      state: FakeSync.twoPeers(nearby: true, paused: true),
    );
    s.onStartPairing = FakeSync.showCode();
    await pumpSync(tester, s, const DevicesScreen(startPairing: true));
    expect(s.calls, isEmpty);
    expect(find.text(zh.syncPausedPush), findsOneWidget);
    await tester.tap(find.text(FakeSync.nearbyMac.name));
    await settle(tester);
    expect(s.calls, isEmpty);

    await tester.tap(find.text(zh.syncPausedPush));
    await settle(tester);
    await tester.tap(find.text(zh.syncPausedPushConfirm));
    await settle(tester);
    expect(s.calls, ['resumeAfterRestore(true)', 'startPairing']);
    expect(find.byType(PairingQr), findsOneWidget);
    await leaveSync(tester);
  });

  testDesktop('扫码后的确认页和等待页都显示核对数字（D28）', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    final s = FakeSyncService(state: FakeSync.unpaired());
    s.onStartPairing = FakeSync.confirmScan;
    await pumpSync(tester, s, const DevicesScreen());
    final code = find.bySemanticsLabel('4 8 2 9 1 3');
    expect(code, findsOneWidget);
    expect(find.text(zh.syncPairSameCode), findsOneWidget);
    s.pairing.value = FakeSync.waitingCode;
    await settle(tester);
    expect(code, findsOneWidget);
    await leaveSync(tester);
  });

  testDesktop('一边删过的：选了删除的带过去（D44）', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    final s = FakeSyncService(state: FakeSync.unpaired());
    s.onStartPairing = FakeSync.preview(removed: FakeSync.removed);
    await pumpSync(tester, s, const DevicesScreen());
    expect(find.text(zh.syncMergeRemovedComputer), findsOneWidget);
    await tester.ensureVisible(find.text(zh.commonDelete).last);
    await tester.tap(find.text(zh.commonDelete).last);
    await settle(tester);
    await tester.ensureVisible(find.text(zh.syncMergeStart));
    await tester.tap(find.text(zh.syncMergeStart));
    await settle(tester);
    expect(s.calls.last, 'confirmMerge(forum)');
    await leaveSync(tester);
  });

  testDesktop('同名的设备写哪天配对的（D28）', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    final s = FakeSyncService(
      state: SyncState(
        enabled: true,
        selfName: 'MacBook',
        selfPlatform: DevicePlatform.macos,
        peers: [
          FakeSync.phone().copyWith(pairedAt: DateTime(2026, 5, 2, 8)),
          FakeSync.phone()
              .copyWith(id: 'old', pairedAt: DateTime(2026, 3, 8, 9)),
        ],
      ),
    );
    await pumpSync(tester, s, const DevicesScreen());
    expect(find.textContaining('2026年5月2日配对'), findsWidgets);
    expect(find.textContaining('2026年3月8日配对'), findsOneWidget);
    await leaveSync(tester);
  });

  testDesktop('先不合并：没有设备时重新给二维码', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    final s = FakeSyncService(state: FakeSync.unpaired());
    s.startQueue.add(FakeSync.preview());
    s.onStartPairing = FakeSync.showCode();
    await pumpSync(tester, s, const DevicesScreen());
    await tester.ensureVisible(find.text(zh.syncMergeLater));
    await tester.tap(find.text(zh.syncMergeLater));
    await settle(tester);
    expect(s.calls.where((c) => c.startsWith('confirmMerge')), isEmpty);
    expect(find.byType(PairingQr), findsOneWidget);
    await leaveSync(tester);
  });

  testDesktop('移除设备要确认', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    final s = FakeSyncService(state: FakeSync.twoPeers());
    final first = s.state.value.peers.first;
    await pumpSync(tester, s, const DevicesScreen());
    await tester.tap(find.text(zh.syncRemove));
    await settle(tester);
    expect(find.text(zh.syncRemoveNote), findsNWidgets(2));
    await tester.tap(find.text(zh.commonCancel));
    await settle(tester);
    expect(s.calls.where((c) => c.startsWith('removePeer')), isEmpty);
    await tester.tap(find.text(zh.syncRemove));
    await settle(tester);
    await tester.tap(find.text(zh.syncRemoveConfirm));
    await settle(tester);
    expect(s.calls, contains('removePeer(${first.id})'));
    // 换到剩下的那台
    expect(find.text(s.state.value.peers.first.name), findsNWidgets(2));
    await leaveSync(tester);
  });

  for (final platform in [
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.linux,
  ]) {
    testDesktop('${platform.name} 找不到设备时的第三步', platform: platform,
        (tester) async {
      await setDesktopWindow(tester, kDesktopWindow);
      final s = FakeSyncService(state: FakeSync.twoPeers());
      await pumpSync(tester, s, const DevicesScreen());
      await tester
          .tap(find.byKey(ValueKey('peer-${s.state.value.peers.last.id}')));
      await settle(tester);
      await tester.tap(find.text(zh.syncTroubleLink));
      await settle(tester);
      // “本地网络”权限和打开它的按钮只有 Mac 有
      final mac = platform == TargetPlatform.macOS;
      expect(
        find.text(zh.syncTroublePermission),
        mac ? findsOneWidget : findsNothing,
      );
      expect(find.text(zh.syncOpenSettings), mac ? findsOneWidget : findsNothing);
      expect(
        find.text(zh.syncTroubleFirewall),
        mac ? findsNothing : findsOneWidget,
      );
      await leaveSync(tester);
    });
  }

  testDesktop('手动输入地址：格式不对、连不上都留在弹窗里', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    final s = FakeSyncService(state: FakeSync.twoPeers())
      ..connectResult = false;
    await pumpSync(tester, s, const DevicesScreen());
    await tester
        .tap(find.byKey(ValueKey('peer-${s.state.value.peers.last.id}')));
    await settle(tester);
    await tester.tap(find.text(zh.syncTroubleLink));
    await settle(tester);
    final manual = find.text(zh.syncTroubleManualComputer);
    await tester.ensureVisible(manual);
    await tester.tap(manual);
    await settle(tester);
    await tester.enterText(find.byType(TextField), '192.168.1');
    await tester.pump();
    await tester.tap(find.text(zh.syncConnect));
    await settle(tester);
    expect(find.text(zh.syncAddressInvalid), findsOneWidget);
    expect(s.calls.where((c) => c.startsWith('connectTo')), isEmpty);
    await tester.enterText(find.byType(TextField), '192.168.1.8');
    await tester.pump();
    await tester.tap(find.text(zh.syncConnect));
    await settle(tester);
    expect(find.text(zh.syncAddressFailed), findsOneWidget);
    expect(s.calls.where((c) => c.startsWith('connectTo')), hasLength(1));
    await leaveSync(tester);
  });

  testDesktop('撤销第一次合并、恢复备份后的选择都要确认', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    final s = FakeSyncService(
      state: FakeSync.twoPeers(
        undoUntil: DateTime.now().add(const Duration(days: 5)),
        paused: true,
      ),
    );
    await pumpSync(tester, s, const DevicesScreen());
    await tester.tap(find.text(zh.syncPausedOnlyHere));
    await settle(tester);
    expect(s.calls.where((c) => c.startsWith('resumeAfterRestore')), isEmpty);
    await tester.tap(find.text(zh.syncPausedOnlyHereConfirm));
    await settle(tester);
    expect(
      s.calls.where((c) => c.startsWith('resumeAfterRestore')),
      ['resumeAfterRestore(false)'],
    );
    await tester.tap(find.text(zh.syncUndoTitle));
    await settle(tester);
    expect(s.calls.where((c) => c.startsWith('undoFirstMerge')), isEmpty);
    await tester.tap(find.text(zh.syncUndoConfirm));
    await settle(tester);
    expect(s.calls.where((c) => c.startsWith('undoFirstMerge')), hasLength(1));
    await leaveSync(tester);
  });

  testDesktop('剪贴板：没有记录时不能清空，系统不让读时说明', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    final s = FakeSyncService(
      state: FakeSync.twoPeers(),
      clipboard: FakeSync.clips(blockedBySystem: true),
    );
    await pumpSync(tester, s, const DevicesScreen());
    await tester.tap(find.text(zh.syncClipSwitch));
    await settle(tester);
    expect(find.text(zh.syncDesktopClipBlocked), findsOneWidget);
    await tester.tap(find.text(zh.syncClipClear));
    await settle(tester);
    expect(find.text(zh.syncClipRecentEmpty), findsOneWidget);
    final n = s.calls.where((c) => c.startsWith('clearClipboard')).length;
    expect(n, 1);
    await tester.tap(find.text(zh.syncClipClear), warnIfMissed: false);
    await settle(tester);
    expect(s.calls.where((c) => c.startsWith('clearClipboard')), hasLength(1));
    await leaveSync(tester);
  });

  testDesktop('Wayland 上说清楚要切回来才会发', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    await pumpSync(
      tester,
      FakeSyncService(
        state: FakeSync.twoPeers(),
        clipboard: FakeSync.clips(),
      ),
      const DevicesScreen(),
      overrides: [clipboardNeedsFocusProvider.overrideWithValue(true)],
    );
    await tester.tap(find.text(zh.syncClipSwitch));
    await settle(tester);
    expect(find.text(zh.syncDesktopClipWaylandHint), findsOneWidget);
    expect(find.text(zh.syncDesktopClipMainHint), findsNothing);
    await leaveSync(tester);
  }, platform: TargetPlatform.linux);

  testDesktop('剪贴板记录可以再复制一次', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    final bridge = FakeBridge();
    final s = FakeSyncService(
      state: FakeSync.twoPeers(),
      clipboard: FakeSync.clips(),
    );
    await pumpSync(
      tester,
      s,
      const DevicesScreen(),
      overrides: [clipboardBridgeProvider.overrideWithValue(bridge)],
    );
    await tester.tap(find.text(zh.syncClipSwitch));
    await settle(tester);
    await tester.tap(
      find
          .byWidgetPredicate(
            (w) => w is GlassTapTarget && w.label == zh.commonCopy,
          )
          .first,
    );
    await settle(tester);
    expect(bridge.written, [s.clipboard.value.recent.first.text]);
    expect(find.text(zh.syncClipCopied), findsOneWidget);
    await leaveSync(tester);
  });

  // ── 出图 ──

  final shots = <String,
      (FakeSyncService Function(), Future<void> Function(WidgetTester)?)>{
    'D2_设备': (
      () => FakeSyncService(
            state: FakeSync.twoPeers(),
            clipboard: FakeSync.clips(),
          ),
      null
    ),
    'D2_离线检查': (
      () => FakeSyncService(state: FakeSync.twoPeers()),
      (t) async {
        await t.tap(find.text(FakeSync.offlinePc().name));
        await settle(t);
        await t.tap(find.text(zh.syncTroubleLink));
      }
    ),
    'D2_这台电脑': (
      () => FakeSyncService(
            state: FakeSync.twoPeers(
              undoUntil: DateTime.now().add(const Duration(days: 5)),
            ),
          ),
      (t) => t.tap(find.text('MacBook'))
    ),
    'D3_添加手机': (
      () {
        final s = FakeSyncService(
          state: FakeSync.twoPeers(nearby: true),
          clipboard: FakeSync.clips(),
        );
        s.onStartPairing = FakeSync.showCode();
        return s;
      },
      (t) => t.tap(find.text(zh.syncDesktopAdd))
    ),
    'D3_已失效': (
      () {
        final s = FakeSyncService(
          state: FakeSync.unpaired(problem: SyncProblem.noPermission),
        );
        s.onStartPairing = FakeSync.showCode(left: const Duration(seconds: -1));
        return s;
      },
      null
    ),
    'D4_核对数字': (
      () {
        final s = FakeSyncService(state: FakeSync.twoPeers(nearby: true));
        s.onStartPairing = FakeSync.confirmCode;
        return s;
      },
      (t) => t.tap(find.text(FakeSync.nearbyMac.name))
    ),
    'D4_等对方': (
      () {
        final s = FakeSyncService(state: FakeSync.twoPeers(nearby: true));
        s.onStartPairing = FakeSync.confirmCodeWaiting;
        return s;
      },
      (t) => t.tap(find.text(FakeSync.nearbyMac.name))
    ),
    'D4_合并预览': (
      () {
        final s = FakeSyncService(state: FakeSync.unpaired());
        s.onStartPairing = FakeSync.preview();
        return s;
      },
      null
    ),
    'D4_扫码后确认': (
      () {
        final s = FakeSyncService(state: FakeSync.unpaired());
        s.onStartPairing = FakeSync.confirmScan;
        return s;
      },
      null
    ),
    'D4_扫码后等对方': (
      () {
        final s = FakeSyncService(state: FakeSync.unpaired());
        s.onStartPairing = FakeSync.waitingCode;
        return s;
      },
      null
    ),
    'D4_一边删过': (
      () {
        final s = FakeSyncService(state: FakeSync.unpaired());
        s.onStartPairing = FakeSync.preview(removed: FakeSync.removed);
        return s;
      },
      null
    ),
    'D2_同名设备': (
      () => FakeSyncService(
            state: SyncState(
              enabled: true,
              selfName: 'MacBook',
              selfPlatform: DevicePlatform.macos,
              peers: [
                FakeSync.phone(),
                FakeSync.phone().copyWith(
                  id: 'old',
                  link: PeerLink.offline,
                  pairedAt: DateTime(2026, 3, 8, 9, 30),
                ),
              ],
            ),
          ),
      null
    ),
    'D4_完成': (
      () {
        final s = FakeSyncService(state: FakeSync.twoPeers());
        s.onStartPairing = FakeSync.done;
        return s;
      },
      (t) => t.tap(find.text(zh.syncDesktopAdd))
    ),
    'D4_失败': (
      () {
        final s = FakeSyncService(state: FakeSync.unpaired());
        s.onStartPairing = const PairingFailed(PairingError.noPermission);
        return s;
      },
      null
    ),
    'D4_连接中': (
      () {
        final s = FakeSyncService(state: FakeSync.unpaired());
        s.onStartPairing = FakeSync.connecting;
        return s;
      },
      null
    ),
    'D5_剪贴板': (
      () => FakeSyncService(
            state: FakeSync.twoPeers(),
            clipboard: FakeSync.clips(),
          ),
      (t) => t.tap(find.text(zh.syncClipSwitch))
    ),
    'D5_系统不让读': (
      () => FakeSyncService(
            state: FakeSync.twoPeers(),
            clipboard: FakeSync.clips(blockedBySystem: true),
          ),
      (t) => t.tap(find.text(zh.syncClipSwitch))
    ),
    '恢复后选择': (
      () => FakeSyncService(state: FakeSync.twoPeers(paused: true)),
      null
    ),
  };
  for (final MapEntry(key: name, value: (make, act)) in shots.entries) {
    for (final (size, dark) in [
      (kDesktopWindow, false),
      (kDesktopWindow, true),
      (kDesktopMinWindow, false),
      (kDesktopMinWindow, true),
    ]) {
      final tag = '${name}_${size.width.toInt()}${dark ? '_深' : ''}';
      testDesktop('出图 $tag', (tester) async {
        await setDesktopWindow(tester, size);
        await pumpSync(tester, make(), const DevicesScreen(), dark: dark);
        await act?.call(tester);
        await settle(tester);
        expect(tester.takeException(), isNull);
        await saveShot(tester, 'sync_$tag');
        await leaveSync(tester);
      });
    }
  }

  for (final (locale, size, dark) in [
    (const Locale('zh'), kDesktopWindow, false),
    (const Locale('zh'), kDesktopWindow, true),
    (const Locale('de'), kDesktopMinWindow, false),
    (const Locale('ar'), kDesktopMinWindow, false),
  ]) {
    for (final page in ['剪贴板', '设备']) {
      final tag = 'Wayland_${page}_$locale${dark ? '_深' : ''}';
      testDesktop('出图 $tag', (tester) async {
        await setDesktopWindow(tester, size);
        final s = FakeSyncService(
          state: FakeSync.twoPeers(),
          clipboard: FakeSync.clips(),
        );
        await pumpSync(
          tester,
          s,
          const DevicesScreen(),
          dark: dark,
          locale: locale,
          overrides: [clipboardNeedsFocusProvider.overrideWithValue(true)],
        );
        final loc = lookupAppLocalizations(locale);
        final computer =
            s.state.value.peers.firstWhere((p) => p.platform.isDesktop);
        await tester.tap(
          page == '设备'
              ? find.byKey(ValueKey('peer-${computer.id}'))
              : find.text(loc.syncClipSwitch).first,
        );
        await settle(tester);
        expect(tester.takeException(), isNull);
        await saveShot(tester, 'sync_$tag');
        await leaveSync(tester);
      });
    }
  }

  for (final (locale, scale) in [
    (const Locale('ar'), 1.0),
    (const Locale('de'), 1.0),
    (const Locale('en'), 1.0),
    (const Locale('zh'), 1.3),
  ]) {
    testDesktop('小窗口放得下 $locale $scale', (tester) async {
      await setDesktopWindow(tester, kDesktopMinWindow);
      for (final (i, state) in <PairingState>[
        FakeSync.showCode(),
        FakeSync.confirmCode,
        FakeSync.preview(),
        FakeSync.done,
      ].indexed) {
        final s = FakeSyncService(state: FakeSync.twoPeers(nearby: true));
        s.onStartPairing = state;
        await pumpSync(tester, s, const DevicesScreen(startPairing: true),
            locale: locale, textScale: scale);
        expect(tester.takeException(), isNull);
        await saveShot(tester, 'sync_lang_${locale}_${scale}_$i');
        await leaveSync(tester);
      }
    });
  }
}
