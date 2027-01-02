import 'dart:async';
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/desktop/desktop_presence.dart';
import 'package:password_vault/core/desktop/mac_desktop_host.dart';
import 'package:password_vault/core/desktop/mac_desktop_shell.dart';
import 'package:password_vault/core/router/app_router.dart';
import 'package:password_vault/core/security/clipboard_service.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/sync/domain/sync_models.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/providers/vault_editor_provider.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';

import '../../features/sync/fake_sync_service.dart';

final _key = Uint8List.fromList(List.filled(32, 7));

class _FakeSessionManager extends SessionManager {
  _FakeSessionManager(this.db);

  final AppDatabase db;
  bool locked = false;

  @override
  VaultStatus get status => locked ? VaultStatus.locked : VaultStatus.unlocked;
  @override
  AppDatabase? get database => locked ? null : db;
  @override
  Uint8List? get fieldKey => locked ? null : _key;
  @override
  Future<void> initialize() async {}
  Duration? wait;
  @override
  Future<Duration?> unlockWaitRemaining() async => wait;
  @override
  Future<bool> hasBiometricKey() async => false;

  /// 解锁要等它完成：算密钥要一会儿
  Completer<void>? unlocking;
  @override
  Future<bool> unlockWithPassword(String password) async {
    await unlocking?.future;
    if (password != 'right') return false;
    locked = false;
    return true;
  }

  @override
  Future<void> lock() async => locked = true;
}

/// 小窗要的内容、小窗按键之后做什么。原生端用假的通道代替。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const secrets = ['github-secret', 'JBSWY3DPEHPK3PXP', '4242424242424242'];

  late AppDatabase db;
  late _FakeSessionManager session;
  late ProviderContainer container;
  late MacDesktopShell shell;
  late FakeSyncService sync;
  late List<MethodCall> calls;
  late String? clipboard;
  late bool clipboardBusy;

  /// 小窗现在的样子：各次推送合在一起
  late Map<String, Object?> panel;

  Future<Object?> native(String method, [Object? args]) async {
    Object? out;
    await messenger.handlePlatformMessage(
      MacDesktopShell.channel.name,
      MacDesktopShell.channel.codec.encodeMethodCall(MethodCall(method, args)),
      (data) =>
          out = MacDesktopShell.channel.codec.decodeEnvelope(data!),
    );
    // 推送是不等结果发出去的，等它们都到
    await Future<void>.delayed(const Duration(milliseconds: 30));
    return out;
  }

  List<Map<Object?, Object?>> items() =>
      (panel['items'] as List? ?? const []).cast<Map<Object?, Object?>>();
  List<Object?> titles() => [for (final i in items()) i['title']];
  Object? idOf(String title) =>
      items().firstWhere((i) => i['title'] == title)['id'];

  setUp(() async {
    SharedPreferences.setMockInitialValues({'app_locale': 'zh'});
    calls = [];
    panel = {};
    clipboard = null;
    clipboardBusy = false;
    messenger.setMockMethodCallHandler(MacDesktopShell.channel, (call) async {
      calls.add(call);
      if (call.method == 'panel') {
        panel.addAll((call.arguments as Map).cast<String, Object?>());
      }
      return call.method == 'start' ? <String, Object?>{} : null;
    });
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        if (clipboardBusy) throw PlatformException(code: 'busy');
        clipboard = (call.arguments as Map)['text'] as String;
      }
      return call.method == 'Clipboard.getData' ? {'text': clipboard} : null;
    });

    db = AppDatabase(NativeDatabase.memory());
    shell = MacDesktopShell(await SharedPreferences.getInstance());
    sync = FakeSyncService(
      state: FakeSync.twoPeers(),
      clipboard: ClipboardSyncState(
        enabled: true,
        recent: [
          for (var i = 0; i < 3; i++)
            ClipEntry(
              text: '第 $i 条',
              deviceName: 'iPhone',
              isSelf: false,
              platform: DevicePlatform.ios,
              at: DateTime.now(),
            ),
        ],
      ),
    );
    session = _FakeSessionManager(db);
    container = ProviderContainer(
      overrides: [
        sessionManagerProvider.overrideWithValue(session),
        routerProvider.overrideWithValue(
          GoRouter(
            routes: [
              GoRoute(path: '/', builder: (_, __) => const SizedBox.shrink()),
              GoRoute(
                path: '/vault',
                builder: (_, __) => const SizedBox.shrink(),
              ),
            ],
          ),
        ),
        ...sync.overrides,
      ],
    );
    final repo = container.read(vaultRepositoryProvider)!;
    Future<void> add(VaultItemType type, String title, Object data) =>
        repo.create(
          VaultItemModel(
            id: '',
            type: type,
            title: title,
            isFavorite: false,
            useCount: 0,
            createdAt: 0,
            updatedAt: 0,
          ),
          jsonEncode(data),
        );
    await add(
      VaultItemType.login,
      'GitHub',
      LoginData(password: secrets[0], totp: secrets[1]).toJson(),
    );
    await add(VaultItemType.card, 'My github card', {'number': secrets[2]});
    await add(VaultItemType.secureNote, '备注', {'content': 'x'});
    await add(VaultItemType.login, '空条目', const LoginData().toJson());

    await MacDesktopHost(container, shell).start();
    await container.read(vaultListProvider.future);
    await native('panelOpened');
  });

  tearDown(() async {
    await ClipboardService.clear();
    DesktopPresence.panelOpen.value = false;
    container.dispose();
    await db.close();
    messenger
      ..setMockMethodCallHandler(MacDesktopShell.channel, null)
      ..setMockMethodCallHandler(SystemChannels.platform, null);
  });

  test('打开时给最近 3 条、2 条剪贴板和同步状态', () {
    expect(items(), hasLength(3));
    expect(panel['clips'], hasLength(2));
    expect(panel['syncText'], isNotEmpty);
    expect(panel['status'], 'unlocked');
    expect(DesktopPresence.panelOpen.value, isTrue);
  });

  test('标题以搜索词开头的排在前面，没有结果时给提示', () async {
    await native('query', 'github');
    expect(titles(), ['GitHub', 'My github card']);

    await native('query', '没有这个');
    expect(titles(), isEmpty);
    expect((panel['strings'] as Map)['empty'], isNotEmpty);
  });

  test('回车复制密码，⌘回车复制验证码，复制后关闭小窗', () async {
    await native('query', 'github');
    await native('activate', {'id': idOf('GitHub'), 'secondary': false});
    expect(clipboard, secrets[0]);
    expect(calls.map((c) => c.method), contains('closePanel'));

    await native('activate', {'id': idOf('GitHub'), 'secondary': true});
    expect(clipboard, matches(RegExp(r'^\d{6}$')));
  });

  test('关掉“复制后关闭”时留着小窗并提示', () async {
    await shell.setCloseAfterCopy(false);
    await native('query', 'github');
    calls.clear();
    await native('activate', {'id': idOf('My github card'), 'secondary': false});
    expect(clipboard, secrets[2]);
    expect(calls.map((c) => c.method), isNot(contains('closePanel')));
    expect(panel['message'], contains('30'));
  });

  test('没有密码的条目不动剪贴板', () async {
    await native('query', '空条目');
    await native('activate', {'id': idOf('空条目'), 'secondary': false});
    expect(clipboard, isNull);
    expect(panel['error'], isTrue);
  });

  test('复制最近的剪贴板：写不进去时留着小窗报错，不当作复制好了', () async {
    clipboardBusy = true;
    await native('copyClip', 0);
    expect(panel['error'], isTrue);
    expect(calls.map((c) => c.method), isNot(contains('closePanel')));

    clipboardBusy = false;
    await native('copyClip', 0);
    expect(clipboard, '第 0 条');
    expect(calls.map((c) => c.method), contains('closePanel'));
  });

  test('备注在主窗口打开', () async {
    await native('query', '备注');
    await native('activate', {'id': idOf('备注'), 'secondary': false});
    expect(calls.map((c) => c.method), contains('showMainWindow'));
    expect(clipboard, isNull);
  });

  test('密码、验证码密钥、卡号从不发给原生小窗', () async {
    await native('query', 'github');
    for (final item in items()) {
      await native('activate', {'id': item['id'], 'secondary': false});
    }
    final sent = calls.map((c) => '${c.arguments}').join();
    for (final secret in secrets) {
      expect(sent, isNot(contains(secret)));
    }
  });

  test('锁定后清掉条目；输错提示，输对解锁', () async {
    await native('lock');
    expect(container.read(vaultStatusProvider), VaultStatus.locked);
    expect(items(), isEmpty);

    await native('unlock', 'wrong');
    expect(panel['error'], isTrue);
    expect(container.read(vaultStatusProvider), VaultStatus.locked);

    calls.clear();
    await native('unlock', 'right');
    expect(container.read(vaultStatusProvider), VaultStatus.unlocked);
    expect(items(), hasLength(3));
    expect(
      [
        for (final c in calls)
          if (c.arguments case {'items': final List<Object?> list}) list.length,
      ],
      everyElement(3),
      reason: '还在读的时候不推送空的',
    );
  });

  test('正在解锁时系统锁了屏：解开后马上又锁上，屏幕解锁后才能用', () async {
    await native('lock');
    session.unlocking = Completer();
    final unlock = native('unlock', 'right');
    await native('systemLocked');
    session.unlocking!.complete();
    await unlock;
    expect(container.read(vaultStatusProvider), VaultStatus.locked);

    await native('systemUnlocked');
    await native('unlock', 'right');
    expect(container.read(vaultStatusProvider), VaultStatus.unlocked);
  });

  test('条目带着搜索词，小窗靠它知道列表跟上了没有', () async {
    expect(panel['query'], '');
    await native('query', 'github ');
    expect(panel['query'], 'github ');
    await native('lock');
    await native('unlock', 'right');
    expect(panel['query'], '', reason: '锁定时搜索词清掉了');
  });

  test('只在刚输错时清密码框，等待的倒计时不清', () async {
    await native('lock');
    session.wait = const Duration(seconds: 20);
    // 停掉倒计时，不然后面的测试还会收到
    addTearDown(() => native('panelClosed'));
    calls.clear();
    await native('unlock', 'wrong');
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    final errors = [
      for (final c in calls)
        if (c.arguments case {'error': true}) c.arguments as Map,
    ];
    expect(errors.length, greaterThanOrEqualTo(3), reason: '输错一次、倒计时至少两次');
    expect(errors.first['clearPassword'], isTrue);
    expect(errors.skip(1).any((m) => m.containsKey('clearPassword')), isFalse);
  });

  test('有一边关了密码库同步时写“已连接”，不写“已同步”', () async {
    final two = FakeSync.twoPeers();
    final online = two.peers.firstWhere((p) => p.link == PeerLink.connected);
    Future<Object?> text(PeerDevice peer) async {
      sync.state.value = two.copyWith(peers: [peer]);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      return panel['syncText'];
    }

    expect(await text(online), contains('已同步'));
    for (final peer in [
      online.copyWith(syncVault: false),
      online.copyWith(peerSyncVault: false),
    ]) {
      expect(await text(peer), allOf(contains('已连接'), isNot(contains('已同步'))));
    }
  });

  test('系统锁屏、睡眠时锁定，不受自动锁定设置影响', () async {
    await db.setSetting('lockTimeout', '0');
    await native('systemLocked');
    expect(container.read(vaultStatusProvider), VaultStatus.locked);
  });

  test('有没保存的内容时，关窗口前先显示主窗口再问', () async {
    expect(await native('confirmLeave'), isTrue);

    final asked = <String>[];
    container.read(unsavedEditsProvider).mark(asked, () async {
      asked.add(calls.last.method);
      return false;
    });
    expect(await native('confirmLeave'), isFalse);
    expect(asked, ['showMainWindow']);
  });

  test('关窗口时选了放弃，编辑页跟着关掉', () async {
    container.read(vaultEditingProvider.notifier).open(const VaultEditing());
    container.read(unsavedEditsProvider).mark(Object(), () async => true);
    expect(await native('confirmLeave'), isTrue);
    expect(container.read(vaultEditingProvider), isNull);
  });
}
