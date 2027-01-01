import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lan_discovery/lan_discovery.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/domain/category_model.dart';
import 'package:password_vault/features/settings/data/vault_id.dart';
import 'package:password_vault/features/sync/data/sync_merge.dart';
import 'package:password_vault/features/sync/domain/clipboard_bridge.dart';
import 'package:password_vault/features/sync/domain/sync_models.dart';
import 'package:password_vault/features/sync/service/icon_files.dart';
import 'package:password_vault/features/sync/service/lan_peer_discovery.dart';
import 'package:password_vault/features/sync/service/lan_sync_service.dart';
import 'package:password_vault/features/sync/service/message_link.dart';
import 'package:password_vault/features/sync/service/sync_profile.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

const fastTiming = SyncTiming(
  push: Duration(milliseconds: 50),
  ping: Duration(milliseconds: 500),
  dead: Duration(seconds: 4),
  probe: Duration(milliseconds: 300),
  connect: Duration(seconds: 1),
  reply: Duration(seconds: 3),
  transfer: Duration(seconds: 5),
  yieldTo: Duration(milliseconds: 200),
  retry: [
    Duration(milliseconds: 50),
    Duration(milliseconds: 100),
    Duration(milliseconds: 200),
  ],
  find: Duration(milliseconds: 500),
  pairDial: Duration(milliseconds: 700),
  background: Duration(milliseconds: 200),
  echo: Duration(seconds: 1),
);

/// 等到条件成立，不靠固定的等待时间
Future<void> until(
  FutureOr<bool> Function() condition,
  String what, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  final spent = Stopwatch()..start();
  while (!await condition()) {
    if (spent.elapsed > timeout) fail('没等到：$what');
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

/// 所有主动连接都从这里转一道，可以掐断、冻住（两头都不知道断了），也记下经过的数据
final class TestNetwork extends IOOverrides {
  final _pairs = <(Socket, Socket)>[];
  final _relays = <ServerSocket>[];
  final seen = BytesBuilder();
  int connections = 0;
  bool frozen = false;

  @override
  Future<Socket> socketConnect(
    dynamic host,
    int port, {
    dynamic sourceAddress,
    int sourcePort = 0,
    Duration? timeout,
  }) async {
    final target = await super.socketConnect(host, port, timeout: timeout);
    final relay = await super.serverSocketBind(InternetAddress.loopbackIPv4, 0);
    _relays.add(relay);
    final accepted = relay.first;
    final near =
        await super.socketConnect(InternetAddress.loopbackIPv4, relay.port);
    final far = await accepted;
    connections++;
    _pairs.add((far, target));
    _pipe(far, target);
    _pipe(target, far);
    return near;
  }

  void _pipe(Socket from, Socket to) {
    from.done.ignore();
    var stuck = false;
    from.listen(
      (data) {
        stuck |= frozen;
        if (stuck) return;
        seen.add(data);
        to.add(data);
      },
      onError: (_) => to.destroy(),
      onDone: () {
        if (!stuck) to.destroy();
      },
    );
  }

  void cut() {
    for (final (a, b) in _pairs) {
      a.destroy();
      b.destroy();
    }
    _pairs.clear();
  }

  void close() => cut();
}

/// 同一进程里的“局域网发现”
class TestLan {
  final _nodes = <TestDiscovery>[];

  /// 关掉就像路由器拦了组播
  bool working = true;

  TestDiscovery join() {
    final node = TestDiscovery(this);
    _nodes.add(node);
    return node;
  }

  void _tell(LanEvent event) {
    if (!working) return;
    for (final n in _nodes) {
      if (n.browsing) n.emit(event);
    }
  }
}

class TestDiscovery implements PeerDiscovery {
  TestDiscovery(this._lan);
  final TestLan _lan;
  final _events = StreamController<LanEvent>.broadcast();
  LanService? advertised;
  bool browsing = false;
  int calls = 0;

  /// 没给“本地网络”权限
  bool denied = false;

  /// 用户在系统设置里关掉了权限
  void deny() {
    denied = true;
    browsing = false;
    emit(const LanFailed(-65570, browsing: true));
  }

  void emit(LanEvent e) => _events.add(e);

  @override
  Stream<LanEvent> get events => _events.stream;

  @override
  Future<void> advertise({
    required String name,
    required int port,
    required Map<String, String> txt,
  }) async {
    calls++;
    advertised = LanService(
      name: name,
      addresses: const ['127.0.0.1'],
      port: port,
      txt: txt,
    );
    _lan._tell(LanFound(advertised!));
  }

  @override
  Future<void> stopAdvertising() async {
    final old = advertised;
    advertised = null;
    if (old != null) _lan._tell(LanLost(old.name));
  }

  @override
  Future<void> browse() async {
    calls++;
    if (denied) return deny();
    browsing = true;
    if (!_lan.working) return;
    for (final n in _lan._nodes) {
      if (n.advertised != null) emit(LanFound(n.advertised!));
    }
  }

  @override
  Future<void> stopBrowsing() async => browsing = false;
}

class MemorySecrets extends SecretStore {
  final values = <String, String>{};
  bool broken = false;

  void _check() {
    if (broken) throw Exception('keychain');
  }

  @override
  Future<String?> read(String key) async {
    _check();
    return values[key];
  }

  @override
  Future<void> write(String key, String value) async {
    _check();
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _check();
    values.remove(key);
  }
}

class MemoryIcons implements IconFiles {
  final files = <String, Uint8List>{};
  @override
  Future<bool> exists(String name) async => files.containsKey(name);
  @override
  Future<Uint8List?> read(String name) async => files[name];
  @override
  Future<void> save(String name, Uint8List png) async => files[name] = png;
  @override
  Future<void> delete(String name) async => files.remove(name);
}

class TestClipboard implements ClipboardBridge {
  final _copied = StreamController<CopiedText>.broadcast();
  final written = <(String, bool)>[];
  bool watching = false;

  /// 系统剪贴板写不进去
  bool broken = false;

  void copy(String text, {bool concealed = false, bool remote = false}) =>
      _copied.add(CopiedText(text, concealed: concealed, remote: remote));

  @override
  Stream<CopiedText> get copied => _copied.stream;
  @override
  Future<void> startWatching() async => watching = true;
  @override
  Future<void> stopWatching() async => watching = false;
  @override
  Future<String?> read() async => null;
  @override
  Future<void> write(
    String text, {
    bool sensitive = false,
    Duration clearAfter = const Duration(seconds: 30),
  }) async {
    if (broken) throw Exception('clipboard');
    written.add((text, sensitive));
  }

  @override
  final ValueNotifier<bool> blockedBySystem = ValueNotifier(false);
}

class _Changes extends ChangeNotifier {
  void fire() => notifyListeners();
}

/// 能锁定、解锁、换密钥的密码库
class TestVault implements VaultSession {
  TestVault(this.db, this._key);
  final AppDatabase db;
  Uint8List _key;
  Uint8List? _open;
  final _changes = _Changes();
  Future<void> Function()? _before;

  @override
  VaultStatus status = VaultStatus.locked;
  @override
  bool changingKey = false;
  @override
  AppDatabase? get database => _open == null ? null : db;
  @override
  Uint8List? get fieldKey => _open;
  @override
  Listenable get changes => _changes;
  @override
  set beforeKeyChange(Future<void> Function()? callback) => _before = callback;

  void unlock() {
    _open = Uint8List.fromList(_key);
    status = VaultStatus.unlocked;
    _changes.fire();
  }

  void lock() {
    _open?.fillRange(0, 32, 0);
    _open = null;
    status = VaultStatus.locked;
    _changes.fire();
  }

  /// 和 SessionManager 一样的顺序：通知、等写完、换、再通知
  Future<void> changeKey(
    Uint8List next,
    Future<void> Function(Uint8List old, Uint8List next) rewrite,
  ) async {
    changingKey = true;
    _changes.fire();
    await _before?.call();
    await rewrite(_key, next);
    _key = next;
    _open = Uint8List.fromList(next);
    changingKey = false;
    _changes.fire();
  }
}

/// 一台设备
class Machine {
  Machine._(this.name, this.platform, this.world, int seed)
      : db = AppDatabase(NativeDatabase.memory()) {
    vault = TestVault(
      db,
      Uint8List.fromList(List.generate(32, (i) => i * 7 + seed)),
    );
  }

  static int _seed = 0;

  final String name;
  final DevicePlatform platform;
  final World world;
  final AppDatabase db;
  late final TestVault vault;
  final secrets = MemorySecrets();

  /// 换成别的安全存储；下次 [boot] 生效
  SecretStore? secretStore;
  final icons = MemoryIcons();
  final clipboard = TestClipboard();
  late TestDiscovery discovery;
  late LanSyncService service;
  int vaultChanges = 0;

  /// 0 是随便挑一个空的
  int port = 0;

  /// 只加不减，测试里用来模拟时间过去
  Duration skew = Duration.zero;
  DateTime now() => DateTime.now().add(skew);

  Future<void> boot({SyncTiming? timing}) async {
    discovery = world.lan.join();
    service = LanSyncService(
      session: vault,
      discovery: discovery,
      clipboardBridge: clipboard,
      secrets: secretStore ?? secrets,
      icons: icons,
      platform: platform,
      defaultName: name,
      now: now,
      timing: timing ?? world.timing,
      port: port,
      bindAddress: InternetAddress.loopbackIPv4,
      localAddresses: () async => [InternetAddress.loopbackIPv4],
      onVaultChanged: () => vaultChanges++,
    );
    await service.start();
  }

  Future<void> shutDown() async {
    await service.dispose();
    world.lan._nodes.remove(discovery);
  }

  Future<void> reboot() async {
    await shutDown();
    await boot();
  }

  VaultRepository get items =>
      VaultRepository(db: db, fieldKey: vault.fieldKey!);
  CategoryRepository get categories => CategoryRepository(db: db);

  Future<String> add(
    String title, {
    String username = 'u',
    String password = 'p',
    String url = 'https://example.com',
    String? notes,
    String? category,
    Map<String, Object?> extra = const {},
  }) async =>
      (await items.create(
        VaultItemModel(
          id: '',
          title: title,
          type: VaultItemType.login,
          categoryId: category,
          isFavorite: false,
          useCount: 0,
          createdAt: 0,
          updatedAt: 0,
        ),
        jsonEncode({
          'type': 'login',
          'username': username,
          'password': password,
          'urls': [url],
          if (notes != null) 'notes': notes,
          ...extra,
        }),
      ))
          .id;

  Future<Map<String, Object?>> plain(String id) async =>
      jsonDecode((await items.getDetail(id))!.toEncryptedJson())
          as Map<String, Object?>;

  Future<void> edit(
    String id, {
    String? title,
    Map<String, Object?> change = const {},
  }) async {
    final d = (await items.getDetail(id))!;
    await items.update(
      title == null ? d.item : d.item.copyWith(title: title),
      jsonEncode({...await plain(id), ...change}),
    );
  }

  Future<String> addCategory(String name) async =>
      (await categories.create(CategoryModel(
        id: '',
        name: name,
        sortOrder: 0,
      )))
          .id;

  Future<VaultItem?> row(String id) =>
      (db.select(db.vaultItems)..where((t) => t.id.equals(id)))
          .getSingleOrNull();

  Future<void> patch(String id, VaultItemsCompanion c) =>
      db.patchVaultItem(id, c);

  Future<List<String>> titles() async => [
        for (final i in await db.select(db.vaultItems).get())
          if (i.deletedAt == null) i.title,
      ]..sort();

  /// 看得到的全部内容，用来比两台设备是不是一样
  Future<String> dump() async {
    final details = await items.getAllDetails(includeTrash: true)
      ..sort((a, b) => a.item.id.compareTo(b.item.id));
    final categories = await db.getAllCategories()
      ..sort((a, b) => a.id.compareTo(b.id));
    return canonicalJson([
      for (final d in details)
        [
          d.item.id,
          d.item.title,
          d.item.categoryId,
          d.item.isFavorite,
          d.item.iconType.name,
          d.item.iconValue,
          (await row(d.item.id))!.deletedAt,
          jsonDecode(d.toEncryptedJson()),
        ],
      for (final c in categories) [c.id, c.name, c.parentId],
    ]);
  }

  PeerDevice peer(Machine other) =>
      service.state.value.peers.firstWhere((p) => p.id == other.id);
  bool knows(Machine other) =>
      service.state.value.peers.any((p) => p.id == other.id);
  bool sees(Machine other, [PeerLink link = PeerLink.connected]) =>
      knows(other) && peer(other).link == link;

  /// 设备 ID，配对过才有
  String id = '';

  PairingState get pairing => service.pairing.value;

  Future<T> reaches<T extends PairingState>() async {
    await until(
      () => pairing is T,
      '$name 的配对状态变成 $T（现在 ${pairing.runtimeType}'
      '${pairing is PairingFailed ? (pairing as PairingFailed).error : ''}）',
    );
    return pairing as T;
  }
}

class World {
  World({this.timing = fastTiming});
  final SyncTiming timing;
  final net = TestNetwork();
  final lan = TestLan();
  final machines = <Machine>[];

  Future<Machine> machine(
    String name, {
    DevicePlatform platform = DevicePlatform.macos,
    SyncTiming? timing,
  }) async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final m = Machine._(name, platform, this, ++Machine._seed);
    await m.db.setSetting(vaultIdSettingKey, 'vault-$name-${Machine._seed}');
    m.vault.unlock();
    machines.add(m);
    await m.boot(timing: timing);
    return m;
  }

  Future<void> close() async {
    for (final m in machines) {
      await m.service.dispose();
      await m.db.close();
    }
    net.close();
  }

  /// 手机扫电脑的码，一直做到合并完
  Future<void> pairByScan(Machine phone, Machine computer) async {
    await phone.service.pairWithCode(await showCode(computer));
    await confirmScan(phone, computer);
    await phone.reaches<PairingPreview>();
    await phone.service.confirmMerge();
    await finish(phone, computer);
  }

  /// 扫的一方和显示二维码的一方都确认
  Future<void> confirmScan(Machine phone, Machine computer) async {
    await phone.reaches<PairingConfirmScan>();
    await computer.reaches<PairingConfirmScan>();
    await phone.service.confirmPairing();
    await computer.service.confirmPairing();
  }

  Future<String> showCode(Machine computer) async {
    await computer.service.startPairing();
    return (await computer.reaches<PairingShowCode>()).payload;
  }

  Future<void> finish(Machine a, Machine b) async {
    final da = await a.reaches<PairingDone>();
    final db = await b.reaches<PairingDone>();
    b.id = da.peerId;
    a.id = db.peerId;
    await a.service.cancelPairing();
    await b.service.cancelPairing();
    await settled(a, b);
  }

  /// 断开期间两台都改了 [id]，重新连上后各有一条冲突。[b] 改得较晚，它的留着用
  Future<void> clash(
    Machine a,
    Machine b,
    String id, {
    required Map<String, Object?> onA,
    required Map<String, Object?> onB,
  }) async {
    await b.shutDown();
    await a.edit(id, change: onA);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await b.edit(id, change: onB);
    await b.boot();
    await settled(a, b);
    await until(
      () =>
          a.service.state.value.conflicts == 1 &&
          b.service.state.value.conflicts == 1,
      '两边都有冲突',
    );
  }

  /// 两台都空闲、内容一样
  Future<void> settled(Machine a, Machine b) => until(
        () async =>
            a.sees(b) &&
            b.sees(a) &&
            !a.peer(b).syncing &&
            !b.peer(a).syncing &&
            await a.dump() == await b.dump(),
        '${a.name} 和 ${b.name} 内容一致',
      );
}

/// 每个测试一个新的网络
void lanTest(
  String name,
  Future<void> Function(World w) body, {
  SyncTiming timing = fastTiming,
}) =>
    test(name, () async {
      final w = World(timing: timing);
      await IOOverrides.runWithIOOverrides(() async {
        try {
          await body(w);
        } finally {
          await w.close();
        }
      }, w.net);
    });

/// 1×1 的 PNG
final tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);
