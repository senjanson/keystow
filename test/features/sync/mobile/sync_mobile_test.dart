import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/crypto/totp.dart';
import 'package:password_vault/core/theme/glass.dart';
import 'package:password_vault/features/settings/presentation/settings_widgets.dart';
import 'package:password_vault/features/sync/domain/sync_models.dart';
import 'package:password_vault/features/sync/presentation/confirm_identity.dart';
import 'package:password_vault/features/sync/presentation/mobile/clipboard_screen.dart';
import 'package:password_vault/features/sync/presentation/mobile/device_detail_screen.dart';
import 'package:password_vault/features/sync/presentation/mobile/pair_scan_screen.dart';
import 'package:password_vault/features/sync/presentation/mobile/pairing_flow_screen.dart';
import 'package:password_vault/features/sync/presentation/mobile/sync_screen.dart';
import 'package:password_vault/features/sync/presentation/mobile/sync_trouble_screen.dart';
import 'package:password_vault/features/sync/presentation/mobile/sync_widgets.dart';
import 'package:password_vault/features/sync/presentation/sync_strings.dart';

import '../../../support/shot.dart';
import '../fake_sync_service.dart';
import 'mobile_harness.dart';
import 'sync_mobile_shot_test.dart' show SendButton;

void main() {
  setUpAll(loadAppFonts);

  Future<void> open(WidgetTester tester, Widget app) async {
    useDesignScreen(tester);
    await tester.pumpWidget(app);
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  /// 确认弹窗里的按钮和页面上的可能同名，弹窗在最上层
  Future<void> tapText(WidgetTester tester, String text) =>
      tap(tester, find.text(text).last);

  Finder switchOf(String label) => find.descendant(
        of: find.widgetWithText(SettingsRow, label),
        matching: find.byType(GlassSwitch),
      );

  group('设备与同步', () {
    testWidgets('没配对过：说明是什么、三步和两个入口', (tester) async {
      final sync =
          phoneSync(state: FakeSync.unpaired(self: DevicePlatform.ios));
      await open(tester, syncApp(sync, const SyncScreen()));
      for (final t in [
        zh.syncEmptyTitle,
        zh.syncEmptyStep1,
        zh.syncEmptyStep2,
        zh.syncEmptyStep3,
        zh.syncScanToPair,
        zh.syncShowMyCode,
      ]) {
        expect(find.text(t), findsOneWidget);
      }
      expect(find.text(zh.syncHowTitle), findsNothing);
    });

    testWidgets('立即同步：成功有提示，找不到时进排查页', (tester) async {
      final sync = phoneSync();
      await open(tester, syncApp(sync, const SyncScreen()));
      await tapText(tester, zh.syncNow);
      expect(sync.calls, ['syncNow(mac)']);
      expect(find.text(zh.syncNowDone), findsOneWidget);

      sync
        ..syncResult = false
        ..state.value = FakeSync.twoPeers(self: DevicePlatform.ios);
      await tapText(tester, zh.syncNow);
      expect(find.text(zh.syncNowFailed), findsOneWidget);
      expect(find.byType(SyncTroubleScreen), findsNothing);
    });

    testWidgets('离线设备点“连接”失败，进排查页', (tester) async {
      final sync = phoneSync()..syncResult = false;
      await open(tester, syncApp(sync, const SyncScreen()));
      await tapText(tester, 'ThinkPad');
      await tapText(tester, zh.syncConnect);
      expect(sync.calls, ['syncNow(pc)']);
      expect(find.text(zh.syncTroubleNotFound('ThinkPad')), findsOneWidget);
    });

    testWidgets('对方锁着时只说明原因，没有同步按钮', (tester) async {
      final locked = FakeSync.macbook(link: PeerLink.peerLocked);
      final sync = phoneSync(
        state: SyncState(
          enabled: true,
          selfName: 'iPhone',
          selfPlatform: DevicePlatform.ios,
          peers: [locked],
        ),
      );
      await open(tester, syncApp(sync, const SyncScreen()));
      expect(find.text(peerHintText(zh, locked)!), findsOneWidget);
      expect(find.byType(SyncSmallButton), findsNothing);
    });

    testWidgets('有冲突出黄条，进冲突页', (tester) async {
      final sync = phoneSync(
        state: FakeSync.twoPeers(self: DevicePlatform.ios, conflicts: 2),
      );
      await open(tester, syncApp(sync, const SyncScreen()));
      await tapText(tester, zh.syncConflictsBanner(2));
      expect(find.text('冲突页'), findsOneWidget);
    });

    testWidgets('撤销第一次合并要确认，取消就不撤销', (tester) async {
      final sync = phoneSync(
        state: FakeSync.twoPeers(
          self: DevicePlatform.ios,
          undoUntil: DateTime.now().add(const Duration(days: 3)),
        ),
      );
      await open(tester, syncApp(sync, const SyncScreen()));
      await tapText(tester, zh.syncUndoTitle);
      expect(find.text(zh.syncUndoConfirmBody), findsOneWidget);
      await tapText(tester, zh.commonCancel);
      expect(sync.calls, isEmpty);

      await tapText(tester, zh.syncUndoTitle);
      await tapText(tester, zh.syncUndoConfirm);
      expect(sync.calls, ['undoFirstMerge']);
    });

    testWidgets('移除了最后一台设备，还没过期就还能撤销', (tester) async {
      final sync = phoneSync(
        state: SyncState(
          selfName: 'iPhone',
          selfPlatform: DevicePlatform.ios,
          undoUntil: DateTime.now().add(const Duration(days: 3)),
        ),
      );
      await open(tester, syncApp(sync, const SyncScreen()));
      expect(find.text(zh.syncEmptyTitle), findsOneWidget);
      await tapText(tester, zh.syncUndoTitle);
      await tapText(tester, zh.syncUndoConfirm);
      expect(sync.calls, ['undoFirstMerge']);
    });

    testWidgets('过了撤销期限不显示撤销', (tester) async {
      final sync = phoneSync(
        state: FakeSync.twoPeers(
          self: DevicePlatform.ios,
          undoUntil: DateTime.now().subtract(const Duration(minutes: 1)),
        ),
      );
      await open(tester, syncApp(sync, const SyncScreen()));
      expect(find.text(zh.syncUndoTitle), findsNothing);
    });

    for (final (push, button, confirm) in [
      (true, zh.syncPausedPush, zh.syncPausedPushConfirm),
      (false, zh.syncPausedOnlyHere, zh.syncPausedOnlyHereConfirm),
    ]) {
      testWidgets('恢复后暂停：选“$button”，确认后才执行', (tester) async {
        final sync = phoneSync(
          state: FakeSync.twoPeers(self: DevicePlatform.ios, paused: true),
        );
        await open(tester, syncApp(sync, const SyncScreen()));
        expect(find.text(zh.syncNow), findsNothing);
        await tapText(tester, button);
        expect(sync.calls, isEmpty);
        await tapText(tester, confirm);
        expect(sync.calls, ['resumeAfterRestore($push)']);
      });
    }

    testWidgets('暂停时点扫码配对：先选用哪边的内容，选完才去扫码（D29）', (tester) async {
      final sync = phoneSync(
        state: FakeSync.twoPeers(self: DevicePlatform.ios, paused: true),
      );
      await open(tester, syncApp(sync, const SyncScreen()));
      await tapText(tester, zh.syncScanToPair);
      expect(find.byType(PairScanScreen), findsNothing);
      expect(find.text(zh.syncPausedTitle), findsNWidgets(2));
      // 取消就什么都不做
      await tapText(tester, zh.commonCancel);
      expect(find.byType(PairScanScreen), findsNothing);
      expect(sync.calls, isEmpty);

      await tapText(tester, zh.syncScanToPair);
      await tapText(tester, zh.syncPausedPush);
      await tapText(tester, zh.syncPausedPushConfirm);
      expect(sync.calls, ['resumeAfterRestore(true)']);
      expect(find.byType(PairScanScreen), findsOneWidget);
    });

    testWidgets('正在处理时不能再选另一个，也不会误关别的页（D29）', (tester) async {
      final gate = Completer<void>();
      final sync = phoneSync(
        state: FakeSync.twoPeers(self: DevicePlatform.ios, paused: true),
      )..resumeGate = gate;
      await open(tester, syncApp(sync, const SyncScreen()));
      await tapText(tester, zh.syncScanToPair);
      await tapText(tester, zh.syncPausedPush);
      await tapText(tester, zh.syncPausedPushConfirm);
      await tester.tap(
        find.text(zh.syncPausedOnlyHere).last,
        warnIfMissed: false,
      );
      await settle(tester);
      expect(find.text(zh.syncPausedOnlyHereConfirm), findsNothing);
      // 等的时候关掉弹层，做完也不去扫码
      await tapText(tester, zh.commonCancel);
      gate.complete();
      await settle(tester);
      expect(sync.calls, ['resumeAfterRestore(true)']);
      expect(find.byType(SyncScreen), findsOneWidget);
      expect(find.byType(PairScanScreen), findsNothing);
    });

    testWidgets('两台设备同名：各写哪天配对的，不同名的不写（D28）', (tester) async {
      final day = DateTime(2026, 3, 8, 9, 30);
      final sync = phoneSync(
        state: SyncState(
          enabled: true,
          selfName: 'Pixel',
          selfPlatform: DevicePlatform.ios,
          peers: [
            FakeSync.phone().copyWith(pairedAt: DateTime(2026, 5, 2, 8)),
            FakeSync.phone().copyWith(id: 'b', name: ' iphone', pairedAt: day),
            FakeSync.macbook(),
          ],
        ),
      );
      await open(tester, syncApp(sync, const SyncScreen()));
      expect(find.textContaining('2026年5月2日配对'), findsWidgets);
      expect(find.textContaining('2026年3月8日配对'), findsWidgets);
      final context = tester.element(find.byType(SyncScreen));
      final all = sync.state.value.peers;
      expect(peerLabel(context, all.last, all), 'MacBook');
      expect(peerNote(context, all.last, all, '已连接'), '已连接');
      // 同一天配的再加时间
      final same = [
        all[1],
        FakeSync.phone().copyWith(
          id: 'c',
          name: 'iPhone',
          pairedAt: DateTime(2026, 3, 8, 21, 5),
        ),
      ];
      expect(peerLabel(context, same.first, same), contains('09:30'));
      expect(peerLabel(context, same.last, same), contains('21:05'));
      // 同一分钟配的写到秒
      final close = [
        same.first,
        same.last.copyWith(pairedAt: DateTime(2026, 3, 8, 9, 30, 48)),
      ];
      expect(peerLabel(context, close.first, close), contains('09:30:00'));
      expect(peerLabel(context, close.last, close), contains('09:30:48'));
    });

    testWidgets('没有本地网络权限时说明用途，带“去打开”', (tester) async {
      final sync = phoneSync(
        state: FakeSync.twoPeers(
          self: DevicePlatform.ios,
          problem: SyncProblem.noPermission,
        ),
      );
      await open(tester, syncApp(sync, const SyncScreen()));
      expect(find.text(zh.syncErrNoPermissionBody), findsOneWidget);
      expect(find.text(zh.syncOpenSettings), findsOneWidget);
    });
  });

  group('设备详情', () {
    testWidgets('两个开关各自调用对应的方法', (tester) async {
      final sync = phoneSync();
      await open(
        tester,
        syncApp(sync, const DeviceDetailScreen(peerId: 'mac')),
      );
      await tap(tester, switchOf(zh.syncVaultSwitch));
      await tap(tester, switchOf(zh.syncClipboardSwitch));
      expect(sync.calls, [
        'setSyncVault(mac, false)',
        'setSyncClipboard(mac, false)',
      ]);
    });

    testWidgets('剪贴板总开关关着时，打开这台会一起打开', (tester) async {
      final sync = phoneSync(clipboard: const ClipboardSyncState());
      await open(
        tester,
        syncApp(sync, const DeviceDetailScreen(peerId: 'pc')),
      );
      await tap(tester, switchOf(zh.syncClipboardSwitch));
      expect(
        sync.calls,
        ['setClipboardEnabled(true)', 'setSyncClipboard(pc, true)'],
      );
    });

    testWidgets('改名', (tester) async {
      final sync = phoneSync();
      await open(
        tester,
        syncApp(sync, const DeviceDetailScreen(peerId: 'mac')),
      );
      await tapText(tester, zh.syncRename);
      await tester.enterText(find.byType(TextField), '书房');
      await settle(tester);
      await tapText(tester, zh.commonConfirm);
      expect(sync.calls, ['renamePeer(mac, 书房)']);
      expect(find.text('书房'), findsWidgets);
    });

    testWidgets('移除要确认，写明数据不会被删，移除后回上一页', (tester) async {
      final sync = phoneSync();
      await open(tester, syncApp(sync, const SyncScreen()));
      await tapText(tester, 'ThinkPad');
      await tapText(tester, zh.syncRemove);
      expect(find.text(zh.syncRemoveNote), findsNWidgets(2));
      expect(zh.syncRemoveNote, contains('已经同步到那台设备的数据不会被删除'));
      expect(sync.calls, isEmpty);
      await tapText(tester, zh.syncRemoveConfirm);
      expect(sync.calls, ['removePeer(pc)']);
      expect(find.byType(DeviceDetailScreen), findsNothing);
      expect(find.byType(SyncScreen), findsOneWidget);
    });
  });

  group('扫码', () {
    PairScanScreenState scanner(WidgetTester tester) =>
        tester.state(find.byType(PairScanScreen));

    testWidgets('不是 Keystow 的码：提示并留在扫码页，同一个码不重复提交', (tester) async {
      final sync = phoneSync();
      await open(tester, syncApp(sync, const PairScanScreen()));
      unawaited(scanner(tester).submit('https://example.com'));
      sync.pairing.value = const PairingFailed(PairingError.badCode);
      await settle(tester);
      expect(find.byType(PairScanScreen), findsOneWidget);
      expect(find.textContaining(zh.syncErrBadCodeTitle), findsOneWidget);
      expect(
        sync.calls,
        ['pairWithCode(https://example.com)', 'cancelPairing'],
      );

      unawaited(scanner(tester).submit('https://example.com'));
      await settle(tester);
      expect(sync.calls, hasLength(2));

      // 换一个对的码还能接着扫
      unawaited(scanner(tester).submit(FakeSync.payload));
      sync.pairing.value = FakeSync.connecting;
      await settle(tester);
      expect(find.byType(PairScanScreen), findsNothing);
      expect(
        find.text(zh.syncPairConnectingTo('Mac mini')),
        findsOneWidget,
      );
    });

    testWidgets('换到配对页时不会把配对取消掉', (tester) async {
      final sync = phoneSync();
      await open(tester, syncApp(sync, const PairScanScreen()));
      unawaited(scanner(tester).submit(FakeSync.payload));
      sync.pairing.value = FakeSync.confirmScan;
      await settle(tester);
      expect(find.byType(PairingFlowScreen), findsOneWidget);
      expect(sync.calls, ['pairWithCode(${FakeSync.payload})']);
    });

    testWidgets('可以改成显示这部手机的二维码', (tester) async {
      final sync = phoneSync()..onStartPairing = FakeSync.showCode();
      await open(tester, syncApp(sync, const PairScanScreen()));
      await tapText(tester, zh.syncShowMyCode);
      expect(sync.calls, ['startPairing']);
      expect(find.text(zh.syncShowCodeTitle), findsOneWidget);
    });
  });

  group('配对', () {
    final states = <PairingState, String>{
      const PairingConnecting(): zh.syncPairConnecting,
      FakeSync.connecting: zh.syncPairConnectingTo('Mac mini'),
      FakeSync.confirmScan: zh.syncPairAfter,
      FakeSync.confirmCode: zh.syncPairCodeTitle,
      FakeSync.confirmCodeWaiting: zh.syncPairWaiting('Mac mini'),
      FakeSync.waiting: zh.syncPairWaiting('iPhone'),
      FakeSync.preview(): zh.syncMergeTitle,
      FakeSync.merging: zh.syncMerging,
      FakeSync.done: zh.syncDoneTitle('iPhone'),
      FakeSync.showCode(): zh.syncShowCodeTitle,
      for (final e in PairingError.values)
        PairingFailed(e, peerName: 'MacBook'): pairingErrorText(
          zh,
          PairingFailed(e, peerName: 'MacBook'),
        ).title,
    };
    testWidgets('每个状态都有对应的画面', (tester) async {
      final sync = phoneSync(pairing: const PairingConnecting());
      await open(tester, syncApp(sync, const PairingFlowScreen()));
      for (final MapEntry(key: state, value: text) in states.entries) {
        sync.pairing.value = state;
        await settle(tester);
        expect(find.text(text), findsWidgets, reason: '$state');
      }
      expect(sync.calls, isEmpty);
    });

    testWidgets('面容 ID 通过后才确认配对', (tester) async {
      final sync = phoneSync(pairing: FakeSync.confirmScan);
      final result = Completer<bool>();
      await open(
        tester,
        syncApp(
          sync,
          const PairingFlowScreen(),
          biometric: () => result.future,
        ),
      );
      await tapText(tester, zh.syncPairConfirmFace);
      expect(sync.calls, isEmpty);
      result.complete(true);
      await settle(tester);
      expect(sync.calls, ['confirmPairing']);
    });

    testWidgets('面容 ID 没过、主密码也取消了，不确认配对', (tester) async {
      final sync = phoneSync(pairing: FakeSync.confirmScan);
      await open(
        tester,
        syncApp(
          sync,
          const PairingFlowScreen(),
          biometric: () async => false,
        ),
      );
      await tapText(tester, zh.syncPairConfirmFace);
      await tapText(tester, zh.commonCancel);
      expect(sync.calls, isEmpty);
      expect(find.text(zh.syncPairNotVerified), findsOneWidget);
      expect(find.byType(PairingFlowScreen), findsOneWidget);
    });

    testWidgets('没有生物识别时输主密码，输错不确认，输对才确认', (tester) async {
      final sync = phoneSync(pairing: FakeSync.confirmScan);
      await open(
        tester,
        syncApp(
          sync,
          const PairingFlowScreen(),
          method: IdentityMethod.password,
          password: (p) async => p == 'right',
        ),
      );
      await tapText(tester, zh.syncPairConfirmPassword);
      await tester.enterText(find.byType(TextField), 'wrong');
      await settle(tester);
      await tapText(tester, zh.commonConfirm);
      expect(sync.calls, isEmpty);
      await tester.enterText(find.byType(TextField), 'right');
      await settle(tester);
      await tapText(tester, zh.commonConfirm);
      expect(sync.calls, ['confirmPairing']);
    });

    testWidgets('6 位数字也要验证身份才确认', (tester) async {
      final sync = phoneSync(pairing: FakeSync.confirmCode);
      var asked = 0;
      await open(
        tester,
        syncApp(
          sync,
          const PairingFlowScreen(),
          biometric: () async {
            asked++;
            return true;
          },
        ),
      );
      expect(find.text('482 913'), findsOneWidget);
      await tapText(tester, zh.syncPairCodeSame);
      expect(asked, 1);
      expect(sync.calls, ['confirmPairing']);
    });

    testWidgets('验证身份时对方已经取消，不再确认', (tester) async {
      final sync = phoneSync(pairing: FakeSync.confirmScan);
      final result = Completer<bool>();
      await open(
        tester,
        syncApp(
          sync,
          const PairingFlowScreen(),
          biometric: () => result.future,
        ),
      );
      await tapText(tester, zh.syncPairConfirmFace);
      sync.pairing.value = const PairingFailed(PairingError.rejected);
      result.complete(true);
      await settle(tester);
      expect(sync.calls, isEmpty);
    });

    for (final (name, state) in [
      ('连接中', FakeSync.connecting as PairingState),
      ('确认', FakeSync.confirmScan),
      ('合并预览', FakeSync.preview()),
      ('完成', FakeSync.done),
      ('失败', const PairingFailed(PairingError.expired)),
    ]) {
      testWidgets('$name时按系统返回，取消配对并回上一页', (tester) async {
        final sync = phoneSync(pairing: state);
        await open(tester, syncApp(sync, const PairingFlowScreen()));
        await tester.binding.handlePopRoute();
        await settle(tester);
        expect(sync.calls, ['cancelPairing']);
        expect(find.byType(PairingFlowScreen), findsNothing);
      });
    }

    testWidgets('正在合并时不能返回，也不取消', (tester) async {
      final sync = phoneSync(pairing: FakeSync.merging);
      await open(tester, syncApp(sync, const PairingFlowScreen()));
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(sync.calls, isEmpty);
      expect(find.byType(PairingFlowScreen), findsOneWidget);
    });

    testWidgets('整页被移除（自动锁定）时也取消配对', (tester) async {
      final sync = phoneSync(pairing: FakeSync.confirmScan);
      await open(tester, syncApp(sync, const PairingFlowScreen()));
      await tester.pumpWidget(const SizedBox());
      expect(sync.calls, ['cancelPairing']);
    });

    testWidgets('合并预览：数字对得上，开始合并', (tester) async {
      final sync = phoneSync(pairing: FakeSync.confirmScan);
      await open(tester, syncApp(sync, const PairingFlowScreen()));
      sync.pairing.value = FakeSync.preview(peerName: 'MacBook');
      await settle(tester);
      // 手机新增的是只有电脑上有的 40 个，电脑新增的是只有手机上有的 14 个
      for (final (n, label) in [
        ('40', zh.syncMergeGainPhone),
        ('14', zh.syncMergeGainComputer),
        ('72', zh.syncMergeSame),
      ]) {
        final box = find
            .ancestor(of: find.text(label), matching: find.byType(Container))
            .first;
        expect(
          find.descendant(of: box, matching: find.text(n)),
          findsOneWidget,
        );
      }
      await tapText(tester, zh.syncMergeStart);
      expect(sync.calls, ['confirmMerge']);
    });

    testWidgets('一边删过的：默认保留，选了删除的数字跟着变并带过去（D44）', (tester) async {
      final sync = phoneSync(pairing: FakeSync.confirmScan);
      await open(tester, syncApp(sync, const PairingFlowScreen()));
      sync.pairing.value =
          FakeSync.preview(peerName: 'MacBook', removed: FakeSync.removed);
      await settle(tester);
      void gains(String phone, String computer) {
        for (final (n, label) in [
          (phone, zh.syncMergeGainPhone),
          (computer, zh.syncMergeGainComputer),
        ]) {
          final box = find
              .ancestor(of: find.text(label), matching: find.byType(Container))
              .first;
          expect(
            find.descendant(of: box, matching: find.text(n)),
            findsOneWidget,
          );
        }
      }

      expect(find.text(zh.syncMergeRemoved), findsOneWidget);
      expect(find.text(zh.syncMergeRemovedPeer('MacBook')), findsOneWidget);
      expect(find.text(zh.syncMergeRemovedPhone), findsOneWidget);
      // 都保留：手机拿回自己删的那条，电脑拿回它删的那条
      gains('41', '15');
      await tap(tester, find.text(zh.commonDelete).first);
      gains('41', '14');
      await tap(tester, find.text(zh.commonDelete).last);
      gains('40', '14');
      await tap(tester, find.text(zh.syncMergeKeep).last);
      gains('41', '14');
      await tapText(tester, zh.syncMergeStart);
      expect(sync.calls, ['confirmMerge(bank)']);
    });

    testWidgets('换成另一次配对，上次选的删除不带过去（D44）', (tester) async {
      final sync = phoneSync(
        pairing: FakeSync.preview(removed: FakeSync.removed),
      );
      await open(tester, syncApp(sync, const PairingFlowScreen()));
      await tap(tester, find.text(zh.commonDelete).first);
      sync.pairing.value = FakeSync.showCode();
      await settle(tester);
      sync.pairing.value = FakeSync.preview(removed: FakeSync.removed);
      await settle(tester);
      await tapText(tester, zh.syncMergeStart);
      expect(sync.calls, ['confirmMerge']);
    });

    testWidgets('扫码后的确认页和等待页都显示核对数字（D28）', (tester) async {
      final sync = phoneSync(pairing: FakeSync.confirmScan);
      await open(tester, syncApp(sync, const PairingFlowScreen()));
      expect(find.text('482 913'), findsOneWidget);
      expect(find.text(zh.syncPairSameCode), findsOneWidget);
      sync.pairing.value = FakeSync.waitingCode;
      await settle(tester);
      expect(find.text('482 913'), findsOneWidget);
      expect(find.text(zh.syncPairSameCode), findsOneWidget);
    });

    testWidgets('看过预览才取消的，写没有合并，不说没传数据（B15）', (tester) async {
      final sync = phoneSync(
        pairing: const PairingFailed(
          PairingError.notMerged,
          peerName: 'MacBook',
        ),
      );
      await open(tester, syncApp(sync, const PairingFlowScreen()));
      expect(find.text(zh.syncErrNotMergedTitle), findsOneWidget);
      expect(find.text(zh.syncErrNotMergedBody('MacBook')), findsOneWidget);
      expect(find.text(zh.syncPairRescan), findsOneWidget);
    });

    testWidgets('暂停时配对失败：给两个选择，选完重新扫码（D29）', (tester) async {
      final sync = phoneSync(
        state: FakeSync.twoPeers(self: DevicePlatform.ios, paused: true),
        pairing: const PairingFailed(PairingError.paused),
      );
      await open(tester, syncApp(sync, const PairingFlowScreen()));
      expect(find.text(zh.syncPairRescan), findsNothing);
      await tapText(tester, zh.syncPausedOnlyHere);
      await tapText(tester, zh.syncPausedOnlyHereConfirm);
      expect(sync.calls.first, 'resumeAfterRestore(false)');
      expect(find.byType(PairScanScreen), findsOneWidget);
    });

    testWidgets('先不合并：取消配对并离开', (tester) async {
      final sync = phoneSync(pairing: FakeSync.preview());
      await open(tester, syncApp(sync, const PairingFlowScreen()));
      await tapText(tester, zh.syncMergeLater);
      expect(sync.calls, ['cancelPairing']);
      expect(find.byType(PairingFlowScreen), findsNothing);
    });

    testWidgets('二维码过期后可以换一个', (tester) async {
      final sync = phoneSync(
        pairing: FakeSync.showCode(left: const Duration(seconds: -1)),
      );
      await open(tester, syncApp(sync, const PairingFlowScreen()));
      expect(find.text(zh.syncErrExpiredTitle), findsOneWidget);
      sync.onStartPairing = FakeSync.showCode();
      await tapText(tester, zh.syncPairNewCode);
      expect(sync.calls, ['startPairing']);
      expect(find.text(zh.syncShowCodeTitle), findsOneWidget);
    });

    testWidgets('失败后重新扫码', (tester) async {
      final sync = phoneSync(
        pairing: const PairingFailed(PairingError.expired),
      );
      await open(tester, syncApp(sync, const PairingFlowScreen()));
      await tapText(tester, zh.syncPairRescan);
      expect(find.byType(PairScanScreen), findsOneWidget);
      expect(sync.calls, ['cancelPairing']);
    });
  });

  group('剪贴板', () {
    testWidgets('没开启：说明和开关，打开后可以发送', (tester) async {
      final sync = phoneSync(clipboard: const ClipboardSyncState());
      await open(tester, syncApp(sync, const ClipboardScreen()));
      expect(find.text(zh.syncClipOffBody), findsOneWidget);
      expect(find.text(zh.syncClipPasteSend), findsNothing);
      await tap(tester, switchOf(zh.syncClipSwitch));
      expect(sync.calls, ['setClipboardEnabled(true)']);
      expect(find.text(zh.syncClipPasteSend), findsOneWidget);
    });

    testWidgets('粘贴并发送', (tester) async {
      final sync = phoneSync();
      final bridge = FakeBridge()..text = '你好';
      await open(
        tester,
        syncApp(sync, const ClipboardScreen(), bridge: bridge),
      );
      await tapText(tester, zh.syncClipPasteSend);
      expect(sync.calls, ['sendText(你好, mac, true)']);
      expect(find.text(zh.syncSendDone('MacBook')), findsOneWidget);
    });

    testWidgets('剪贴板是空的不发送；太长、离线有提示', (tester) async {
      final sync = phoneSync();
      final bridge = FakeBridge();
      await open(
        tester,
        syncApp(sync, const ClipboardScreen(), bridge: bridge),
      );
      await tapText(tester, zh.syncClipPasteSend);
      expect(sync.calls, isEmpty);
      expect(find.text(zh.syncSendEmpty), findsOneWidget);

      bridge.text = '文字';
      for (final (result, text) in [
        (SendResult.tooLong, zh.syncSendTooLong),
        (SendResult.offline, zh.syncSendOffline),
      ]) {
        ScaffoldMessenger.of(tester.element(find.byType(ClipboardScreen)))
            .clearSnackBars();
        await settle(tester);
        sync.sendResult = result;
        await tapText(tester, zh.syncClipPasteSend);
        expect(find.text(text), findsOneWidget);
      }
    });

    testWidgets('选中的设备离线时不能发送', (tester) async {
      final sync = phoneSync(
        state: SyncState(
          enabled: true,
          selfName: 'iPhone',
          selfPlatform: DevicePlatform.ios,
          peers: [FakeSync.macbook(link: PeerLink.offline)],
        ),
      );
      await open(
        tester,
        syncApp(
          sync,
          const ClipboardScreen(),
          bridge: FakeBridge()..text = '你好',
        ),
      );
      await tapText(tester, zh.syncClipPasteSend);
      expect(sync.calls, isEmpty);
    });

    testWidgets('两台在线时可以选另一台，或者都发', (tester) async {
      final sync = phoneSync(
        state: SyncState(
          enabled: true,
          selfName: 'iPhone',
          selfPlatform: DevicePlatform.ios,
          peers: [
            FakeSync.macbook(),
            FakeSync.offlinePc().copyWith(
              link: PeerLink.connected,
              syncClipboard: true,
            ),
          ],
        ),
      );
      await open(
        tester,
        syncApp(
          sync,
          const ClipboardScreen(),
          bridge: FakeBridge()..text = '你好',
        ),
      );
      await tapText(tester, 'MacBook');
      await tapText(tester, 'ThinkPad');
      await tapText(tester, zh.syncClipPasteSend);
      await tapText(tester, 'ThinkPad');
      await tapText(tester, zh.syncClipAllDevices);
      await tapText(tester, zh.syncClipPasteSend);
      expect(
        sync.calls,
        [
          'sendText(你好, pc, true)',
          'sendText(你好, mac, true)',
          'sendText(你好, pc, true)',
        ],
      );
      expect(find.text(zh.syncSendDone('MacBook、ThinkPad')), findsOneWidget);

      // 只到了一台，不能说都发到了
      sync.sendResults['pc'] = SendResult.clipboardOffThere;
      await tapText(tester, zh.syncClipPasteSend);
      expect(
        find.text(zh.syncSendPartly('ThinkPad', zh.syncClipboardSwitch)),
        findsOneWidget,
      );
      // 太长和设备无关
      sync.sendResult = SendResult.tooLong;
      sync.sendResults.clear();
      await tapText(tester, zh.syncClipPasteSend);
      expect(find.text(zh.syncSendTooLong), findsOneWidget);
    });

    testWidgets('写明发送后要在 30 秒内粘贴（B9、C61）', (tester) async {
      await open(tester, syncApp(phoneSync(), const ClipboardScreen()));
      expect(find.text(zh.syncClipToComputerHint), findsOneWidget);
      expect(zh.syncClipToComputerHint, contains('30 秒'));
      expect(zh.syncClipToHint, contains('30 秒'));
    });

    testWidgets('点最近的一条就复制；垃圾桶清空', (tester) async {
      final sync = phoneSync();
      final bridge = FakeBridge();
      await open(
        tester,
        syncApp(sync, const ClipboardScreen(), bridge: bridge),
      );
      await tapText(tester, 'SF1390284756120');
      expect(bridge.written, ['SF1390284756120']);
      expect(find.text(zh.syncClipCopied), findsOneWidget);
      await tap(tester, find.byIcon(Icons.delete_outline_rounded));
      expect(sync.calls, ['clearClipboardHistory']);
      expect(find.text(zh.syncClipRecentEmpty), findsOneWidget);
    });
  });

  group('发到其他设备', () {
    testWidgets('发密码、用户名；离线设备没有发送按钮', (tester) async {
      final sync = phoneSync();
      await open(tester, syncApp(sync, const SendButton()));
      await tapText(tester, '打开');
      expect(find.text('ThinkPad'), findsOneWidget);
      expect(find.text(zh.syncSend), findsOneWidget);
      await tapText(tester, zh.syncSend);
      expect(sync.calls, ['sendText(test-password, mac, true)']);
      expect(find.text(zh.syncSendDone('MacBook')), findsOneWidget);

      await tapText(tester, '打开');
      await tapText(tester, zh.syncSendUsername);
      await tapText(tester, zh.syncSend);
      expect(sync.calls.last, 'sendText(asen, mac, true)');
    });

    testWidgets('验证码在点发送时才算', (tester) async {
      final sync = phoneSync();
      await open(tester, syncApp(sync, const SendButton()));
      await tapText(tester, '打开');
      await tapText(tester, zh.syncSendCode);
      final totp = TotpConfig.tryParse('JBSWY3DPEHPK3PXP')!;
      String now() => totp.generate(DateTime.now().millisecondsSinceEpoch);
      final before = now();
      await tapText(tester, zh.syncSend);
      expect(
        sync.calls.single,
        anyOf(
          'sendText($before, mac, true)',
          'sendText(${now()}, mac, true)',
        ),
      );
    });

    testWidgets('发送失败时弹层留着并说明', (tester) async {
      final sync = phoneSync()..sendResult = SendResult.offline;
      await open(tester, syncApp(sync, const SendButton()));
      await tapText(tester, '打开');
      await tapText(tester, zh.syncSend);
      expect(find.text(zh.syncSendOffline), findsOneWidget);
      expect(find.text(zh.syncSendTitle), findsOneWidget);
      for (final (result, text) in [
        (
          SendResult.clipboardOffHere,
          zh.syncSendOffHere('MacBook', zh.syncClipboardSwitch),
        ),
        (
          SendResult.clipboardOffThere,
          zh.syncSendOffThere('MacBook', zh.syncClipboardSwitch),
        ),
        (SendResult.peerLocked, zh.syncSendPeerLocked('MacBook')),
      ]) {
        sync.sendResult = result;
        await tapText(tester, zh.syncSend);
        expect(find.text(text), findsOneWidget);
      }
    });
  });

  group('连不上', () {
    for (final (self, shown) in [
      (DevicePlatform.ios, findsOneWidget),
      (DevicePlatform.android, findsNothing),
    ]) {
      testWidgets('${self.name} 上的本地网络权限步骤（D40）', (tester) async {
        final sync = phoneSync(state: FakeSync.twoPeers(self: self));
        await open(
          tester,
          syncApp(sync, const SyncTroubleScreen(peerId: 'pc')),
        );
        expect(find.text(zh.syncTroublePermission), shown);
        expect(find.text(zh.syncOpenSettings), shown);
      });
    }

    testWidgets('再找一次：没找到留在这里，找到了回上一页', (tester) async {
      final sync = phoneSync()..syncResult = false;
      await open(
        tester,
        syncApp(sync, const SyncTroubleScreen(peerId: 'pc')),
      );
      await tapText(tester, zh.syncTroubleRetry);
      expect(find.text(zh.syncTroubleStillNot('ThinkPad')), findsOneWidget);
      sync.syncResult = true;
      await tapText(tester, zh.syncTroubleRetry);
      expect(sync.calls, ['syncNow(pc)', 'syncNow(pc)']);
      expect(find.byType(SyncTroubleScreen), findsNothing);
    });

    testWidgets('手动输入地址：格式不对不连接', (tester) async {
      final sync = phoneSync()..connectResult = false;
      await open(
        tester,
        syncApp(sync, const SyncTroubleScreen(peerId: 'pc')),
      );
      await tapText(tester, zh.syncTroubleManualComputer);
      await tester.enterText(find.byType(TextField), '192.168.1');
      await settle(tester);
      await tapText(tester, zh.syncConnect);
      expect(sync.calls, isEmpty);
      expect(find.text(zh.syncAddressInvalid), findsOneWidget);

      await tester.enterText(find.byType(TextField), '192.168.1.8');
      await settle(tester);
      await tapText(tester, zh.syncConnect);
      expect(sync.calls, ['connectTo(pc, 192.168.1.8)']);
      expect(find.text(zh.syncAddressFailed), findsOneWidget);

      sync.connectResult = true;
      await tapText(tester, zh.syncConnect);
      expect(find.byType(SyncTroubleScreen), findsNothing);
    });
  });

  test('地址格式', () {
    expect(parseSyncAddress(' 192.168.1.8 '), '192.168.1.8');
    expect(parseSyncAddress('192。168。1。8：51234'), '192.168.1.8:51234');
    for (final bad in [
      '',
      '192.168.1',
      '192.168.1.256',
      '0.0.0.0',
      '192.168.1.8:0',
      '192.168.1.8:70000',
      'example.com',
    ]) {
      expect(parseSyncAddress(bad), isNull, reason: bad);
    }
  });
}
