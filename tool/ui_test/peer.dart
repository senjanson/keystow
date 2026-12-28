// 界面测试里的“另一台电脑”：同一个程序再开一份，带 KEYSTOW_UI_PEER 环境变量，没有窗口。
// 密码库和密钥只在内存里，发现、连接、配对、同步都是真的，走系统的局域网发现。
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/settings/data/vault_id.dart';
import 'package:password_vault/features/sync/domain/clipboard_bridge.dart';
import 'package:password_vault/features/sync/domain/sync_models.dart';
import 'package:password_vault/features/sync/service/icon_files.dart';
import 'package:password_vault/features/sync/service/lan_peer_discovery.dart';
import 'package:password_vault/features/sync/service/lan_sync_service.dart';
import 'package:password_vault/features/sync/service/sync_profile.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

Future<void> runPeer(String name, int port) async {
  WidgetsFlutterBinding.ensureInitialized();
  await useSqlCipher();
  final vault = _Vault(AppDatabase(NativeDatabase.memory()));
  await vault.db.setSetting(vaultIdSettingKey, 'ui-test-peer');
  final items = VaultRepository(db: vault.db, fieldKey: vault.fieldKey);
  final sync = LanSyncService(
    session: vault,
    discovery: LanPeerDiscovery(),
    clipboardBridge: _NoClipboard(),
    secrets: _Secrets(),
    icons: _Icons(),
    platform: DevicePlatform.parse(Platform.operatingSystem),
    defaultName: name,
    // 默认端口被正在测的应用占着
    port: 0,
  );
  await sync.start();

  Future<void> add(String title) => items.create(
        VaultItemModel(
          id: '',
          title: title,
          type: VaultItemType.login,
          isFavorite: false,
          useCount: 0,
          createdAt: 0,
          updatedAt: 0,
        ),
        jsonEncode(const LoginData(username: 'peer', password: 'p').toJson()),
      );

  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  await for (final request in server) {
    Object? out;
    try {
      final arg = await utf8.decodeStream(request);
      switch (request.uri.path) {
        case '/add':
          await add(arg);
        case '/show':
          await sync.startPairing();
        case '/hide':
          await sync.cancelPairing();
        case '/confirm':
          await sync.confirmPairing();
        case '/merge':
          await sync.confirmMerge();
      }
      final state = sync.state.value;
      final pairing = sync.pairing.value;
      out = {
        'problem': state.problem?.name,
        'nearby': [for (final d in state.nearby) d.name],
        'peers': [for (final p in state.peers) '${p.name} ${p.link.name}'],
        'pairing': '${pairing.runtimeType}',
        if (pairing is PairingConfirmCode) 'code': pairing.code,
        'titles': [for (final i in await items.getAll()) i.title],
      };
    } catch (e, st) {
      out = {'error': '$e\n$st'};
    }
    request.response.write(jsonEncode(out));
    await request.response.close();
  }
}

class _Vault extends ChangeNotifier implements VaultSession {
  _Vault(this.db);
  final AppDatabase db;
  @override
  final Uint8List fieldKey = Uint8List.fromList(List.generate(32, (i) => i));
  @override
  VaultStatus get status => VaultStatus.unlocked;
  @override
  bool get changingKey => false;
  @override
  AppDatabase get database => db;
  @override
  Listenable get changes => this;
  @override
  set beforeKeyChange(Future<void> Function()? callback) {}
}

class _Secrets implements SecretStore {
  final _values = <String, String>{};
  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> write(String key, String value) async => _values[key] = value;
  @override
  Future<void> delete(String key) async => _values.remove(key);
}

class _Icons implements IconFiles {
  final _files = <String, Uint8List>{};
  @override
  Future<bool> exists(String name) async => _files.containsKey(name);
  @override
  Future<Uint8List?> read(String name) async => _files[name];
  @override
  Future<void> save(String name, Uint8List png) async => _files[name] = png;
  @override
  Future<void> delete(String name) async => _files.remove(name);
}

class _NoClipboard implements ClipboardBridge {
  @override
  Stream<CopiedText> get copied => const Stream.empty();
  @override
  Future<void> startWatching() async {}
  @override
  Future<void> stopWatching() async {}
  @override
  Future<String?> read() async => null;
  @override
  Future<void> write(
    String text, {
    bool sensitive = false,
    Duration clearAfter = const Duration(seconds: 30),
  }) async {}
  @override
  final ValueNotifier<bool> blockedBySystem = ValueNotifier(false);
}
