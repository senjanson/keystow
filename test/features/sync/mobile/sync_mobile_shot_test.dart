import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/features/sync/domain/sync_models.dart';
import 'package:password_vault/features/sync/presentation/mobile/clipboard_screen.dart';
import 'package:password_vault/features/sync/presentation/mobile/device_detail_screen.dart';
import 'package:password_vault/features/sync/presentation/mobile/pair_scan_screen.dart';
import 'package:password_vault/features/sync/presentation/mobile/pairing_flow_screen.dart';
import 'package:password_vault/features/sync/presentation/mobile/send_sheet.dart';
import 'package:password_vault/features/sync/presentation/mobile/sync_screen.dart';
import 'package:password_vault/features/sync/presentation/mobile/sync_trouble_screen.dart';
import 'package:password_vault/features/sync/presentation/mobile/sync_widgets.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

import '../../../support/camera.dart';
import '../../../support/desktop.dart';
import '../../../support/duo.dart';
import '../../../support/shot.dart';
import '../fake_sync_service.dart';
import 'mobile_harness.dart';

final loginDetail = VaultItemDetail(
  item: vaultItem('gh', 'GitHub'),
  loginData: const LoginData(
    username: 'asen',
    password: 'test-password',
    totp: 'JBSWY3DPEHPK3PXP',
  ),
);

class SendButton extends ConsumerWidget {
  const SendButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => showSendSheet(context, ref, item: loginDetail),
            child: const Text('打开'),
          ),
        ),
      );
}

typedef _Shot = ({
  FakeSyncService sync,
  Widget page,
  Future<void> Function(WidgetTester)? then
});

_Shot _shot(
  FakeSyncService sync,
  Widget page, [
  Future<void> Function(WidgetTester)? then,
]) =>
    (sync: sync, page: page, then: then);

_Shot _pairing(PairingState state) =>
    _shot(phoneSync(pairing: state), const PairingFlowScreen());

SyncState _state({
  required List<PeerDevice> peers,
  int conflicts = 0,
  SyncProblem? problem,
  DateTime? undoUntil,
  bool paused = false,
}) =>
    SyncState(
      enabled: true,
      selfName: 'iPhone',
      selfPlatform: DevicePlatform.ios,
      peers: peers,
      conflicts: conflicts,
      problem: problem,
      undoUntil: undoUntil,
      paused: paused,
    );

/// 两部同名的手机，一部今天配的，一部早就配了
SyncState _sameNames({DevicePlatform self = DevicePlatform.ios}) => SyncState(
      enabled: true,
      selfName: 'iPhone',
      selfPlatform: self,
      peers: [
        FakeSync.phone(),
        FakeSync.phone().copyWith(
          id: 'old-phone',
          link: PeerLink.offline,
          pairedAt: DateTime(2026, 3, 8, 9, 30),
        ),
      ],
    );

final Map<String, _Shot Function()> _shots = {
  'p2_sync': () => _shot(phoneSync(), const SyncScreen()),
  'p2_empty': () => _shot(
        phoneSync(state: FakeSync.unpaired(self: DevicePlatform.ios)),
        const SyncScreen(),
      ),
  'p2_notices': () => _shot(
        phoneSync(
          state: _state(
            peers: [FakeSync.macbook()],
            conflicts: 2,
            problem: SyncProblem.noPermission,
            undoUntil: DateTime.now().add(const Duration(days: 5)),
          ),
        ),
        const SyncScreen(),
      ),
  'p2_undo_unpaired': () => _shot(
        phoneSync(
          state: _state(
            peers: const [],
            undoUntil: DateTime.now().add(const Duration(days: 5)),
          ),
        ),
        const SyncScreen(),
        (tester) async {
          await tester.scrollUntilVisible(
            find.byIcon(Icons.history_rounded),
            200,
            scrollable: find.byType(Scrollable).last,
          );
          await settle(tester);
        },
      ),
  'p2_paused': () => _shot(
        phoneSync(state: _state(peers: [FakeSync.macbook()], paused: true)),
        const SyncScreen(),
      ),
  'p2_many_long': () => _shot(
        phoneSync(
          state: _state(
            peers: [
              FakeSync.macbook().copyWith(name: longName),
              FakeSync.macbook(syncing: true).copyWith(name: 'Mac mini'),
              FakeSync.offlinePc().copyWith(name: longName),
            ],
          ),
        ),
        const SyncScreen(),
      ),
  'device_online': () =>
      _shot(phoneSync(), const DeviceDetailScreen(peerId: 'mac')),
  'device_offline': () =>
      _shot(phoneSync(), const DeviceDetailScreen(peerId: 'pc')),
  'scan': () => _shot(phoneSync(), const PairScanScreen()),
  'pair_connecting': () => _pairing(FakeSync.connecting),
  'p3_confirm': () => _pairing(FakeSync.confirmScan),
  'p3_confirm_long': () => _pairing(
        const PairingConfirmScan(
          peerName: longName,
          platform: DevicePlatform.macos,
          code: '482913',
        ),
      ),
  'pair_code': () => _pairing(FakeSync.confirmCode),
  'pair_waiting': () => _pairing(FakeSync.waiting),
  'pair_waiting_code': () => _pairing(FakeSync.waitingCode),
  'pair_paused': () => _pairing(const PairingFailed(PairingError.paused)),
  'pair_not_merged': () => _pairing(
        const PairingFailed(PairingError.notMerged, peerName: 'MacBook'),
      ),
  'p4_removed': () => _shot(
        phoneSync(pairing: FakeSync.confirmScan),
        const PairingFlowScreen(),
      ),
  'p2_paused_scan': () => _shot(
        phoneSync(state: _state(peers: [FakeSync.macbook()], paused: true)),
        const SyncScreen(),
        (tester) async {
          final scan = find.byIcon(Icons.qr_code_scanner_rounded);
          await tester.scrollUntilVisible(
            scan,
            200,
            scrollable: find.byType(Scrollable).last,
          );
          await settle(tester);
          await tester.tap(scan);
          await settle(tester);
        },
      ),
  'p4_preview': () => _shot(
        phoneSync(pairing: FakeSync.confirmScan),
        const PairingFlowScreen(),
        null,
      ),
  'pair_merging': () => _pairing(FakeSync.merging),
  'pair_done': () => _pairing(FakeSync.done),
  'pair_show_code': () => _pairing(FakeSync.showCode()),
  'pair_failed': () => _pairing(
        const PairingFailed(PairingError.unreachable, peerName: 'MacBook'),
      ),
  'p5_clipboard': () => _shot(phoneSync(), const ClipboardScreen()),
  'p5_off': () => _shot(
        phoneSync(clipboard: const ClipboardSyncState()),
        const ClipboardScreen(),
      ),
  'p5_choose': () => _shot(
        phoneSync(
          state: _state(
            peers: [FakeSync.macbook().copyWith(syncClipboard: false)],
          ),
          clipboard: const ClipboardSyncState(enabled: true),
        ),
        const ClipboardScreen(),
      ),
  'p6_send': () => _shot(phoneSync(), const SendButton(), (tester) async {
        await tester.tap(find.text('打开'));
        await settle(tester);
      }),
  'p6_send_off': () => _shot(
        phoneSync()..sendResult = SendResult.clipboardOffThere,
        const SendButton(),
        (tester) async {
          await tester.tap(find.text('打开'));
          await settle(tester);
          await tester.tap(find.byType(SyncSmallButton).last);
          await settle(tester);
        },
      ),
  'p2_same_name': () =>
      _shot(phoneSync(state: _sameNames()), const SyncScreen()),
  'p6_same_name': () => _shot(
        phoneSync(state: _sameNames()),
        const SendButton(),
        (tester) async {
          await tester.tap(find.text('打开'));
          await settle(tester);
        },
      ),
  'p7_android': () => _shot(
        phoneSync(state: FakeSync.twoPeers(self: DevicePlatform.android)),
        const SyncTroubleScreen(peerId: 'pc'),
      ),
  'p7_trouble': () => _shot(phoneSync(), const SyncTroubleScreen(peerId: 'pc')),
};

/// 截图的几种环境：名字后缀、深色、语言、字号、宽度、方向。
const _variants = [
  ('light', false, Locale('zh'), 1.0, 402.0, TextDirection.ltr),
  ('dark', true, Locale('zh'), 1.0, 402.0, TextDirection.ltr),
  ('en_large', false, Locale('en'), 1.3, 375.0, TextDirection.ltr),
  ('rtl', false, Locale('zh'), 1.0, 402.0, TextDirection.rtl),
];

Future<void> _show(
  WidgetTester tester,
  String id,
  _Shot shot,
  Widget app,
) async {
  await tester.pumpWidget(app);
  await settle(tester);
  // 对方是什么设备要从确认那一步带过来
  if (id == 'p4_preview') {
    shot.sync.pairing.value = FakeSync.preview(peerName: 'MacBook');
    await settle(tester);
  }
  if (id == 'p4_removed') {
    shot.sync.pairing.value =
        FakeSync.preview(peerName: 'MacBook', removed: FakeSync.removed);
    await settle(tester);
  }
  await shot.then?.call(tester);
}

/// 手机上设备与同步的截图；不设 SHOT_DIR 时只检查不溢出、文案不截断。
void main() {
  setUpAll(loadAppFonts);
  setUp(mockCamera);

  for (final (name, dark, locale, scale, width, direction) in _variants) {
    for (final MapEntry(key: id, value: make) in _shots.entries) {
      testWidgets('$id $name', (tester) async {
        useDesignScreen(tester, size: Size(width, 874));
        final shot = make();
        await _show(
          tester,
          id,
          shot,
          syncApp(
            shot.sync,
            shot.page,
            dark: dark,
            locale: locale,
            scale: scale,
            direction: direction,
          ),
        );
        await saveShot(tester, '${id}_$name');
      });
    }
  }

  for (final pose in DuoPose.values) {
    for (final MapEntry(key: id, value: make) in _shots.entries) {
      testDuo('$id Duo ${pose.name}', (tester) async {
        final shot = make();
        await setDuoPose(tester, pose);
        await _show(tester, id, shot, syncApp(shot.sync, shot.page));
        await saveShot(tester, 'duo_${pose.name}_$id');
      });
    }
  }

  // 电脑上从条目详情也用这个弹层
  for (final dark in [false, true]) {
    for (final id in ['p6_send', 'p6_send_off']) {
      testDesktop('$id 电脑 ${dark ? '深色' : '浅色'}', (tester) async {
        final shot = _shots[id]!();
        await setDesktopWindow(tester, kDesktopMinWindow);
        await _show(
          tester,
          id,
          shot,
          syncApp(shot.sync, shot.page, dark: dark),
        );
        await saveShot(tester, 'desktop_${id}_${dark ? 'dark' : 'light'}');
      });
    }
  }
}
