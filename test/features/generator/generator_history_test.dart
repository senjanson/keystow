import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/crypto/field_encryptor.dart';
import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/generator/providers/generator_providers.dart';

final _key = Uint8List.fromList(List<int>.filled(32, 8));

class _UnlockedManager extends SessionManager {
  final AppDatabase db;
  _UnlockedManager(this.db);

  @override
  AppDatabase? get database => db;

  @override
  Uint8List? get fieldKey => _key;
}

class _LockableManager extends _UnlockedManager {
  _LockableManager(super.db);
  bool locked = false;

  @override
  Future<void> initialize() async {}

  @override
  VaultStatus get status => locked ? VaultStatus.locked : VaultStatus.unlocked;

  @override
  AppDatabase? get database => locked ? null : super.database;

  @override
  Uint8List? get fieldKey => locked ? null : super.fieldKey;

  @override
  Future<void> lock() async => locked = true;
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    // 旧版本存的是明文
    await db.setSetting('generatorHistory', jsonEncode(['old-1', 'old-2']));
  });

  tearDown(() => db.close());

  /// 读出保存的历史。明文（旧格式）和密文都认。
  Future<List<dynamic>> stored() async {
    final raw = (await db.getSetting('generatorHistory'))!;
    return jsonDecode(
      raw.startsWith('[') ? raw : await FieldEncryptor.decrypt(raw, _key),
    ) as List<dynamic>;
  }

  test('provider 刚建好就添加时不会覆盖已保存的历史', () async {
    // 生成器弹窗的“使用密码”就是这个时序：第一次 read 建出 provider，紧接着 add
    final notifier = GeneratorHistoryNotifier(_UnlockedManager(db));
    addTearDown(notifier.dispose);

    await notifier.add('new');

    expect(notifier.state, ['new', 'old-1', 'old-2']);
    expect(await stored(), ['new', 'old-1', 'old-2']);
  });

  test('历史加密后保存，库里看不到明文密码', () async {
    final notifier = GeneratorHistoryNotifier(_UnlockedManager(db));
    addTearDown(notifier.dispose);

    await notifier.add('S3cret-Passw0rd');

    final raw = (await db.getSetting('generatorHistory'))!;
    expect(raw, isNot(contains('S3cret-Passw0rd')));
    expect(raw, isNot(contains('old-1')));
    expect(await stored(), ['S3cret-Passw0rd', 'old-1', 'old-2']);
  });

  test('旧版本的明文历史加载后改存为密文，内容不变', () async {
    final notifier = GeneratorHistoryNotifier(_UnlockedManager(db));
    addTearDown(notifier.dispose);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(notifier.state, ['old-1', 'old-2']);
    final raw = (await db.getSetting('generatorHistory'))!;
    expect(raw, isNot(contains('old-1')));

    // 再建一个，读的是密文
    final again = GeneratorHistoryNotifier(_UnlockedManager(db));
    addTearDown(again.dispose);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(again.state, ['old-1', 'old-2']);
  });

  test('历史解不开时按空处理，之后还能正常添加', () async {
    await db.setSetting(
      'generatorHistory',
      await FieldEncryptor.encrypt(
        jsonEncode(['other']),
        Uint8List.fromList(List<int>.filled(32, 9)),
      ),
    );
    final notifier = GeneratorHistoryNotifier(_UnlockedManager(db));
    addTearDown(notifier.dispose);

    await notifier.add('new');

    expect(notifier.state, ['new']);
    expect(await stored(), ['new']);
  });

  test('provider 刚建好就清空时，加载结果不会把历史带回来', () async {
    final notifier = GeneratorHistoryNotifier(_UnlockedManager(db));
    addTearDown(notifier.dispose);

    await notifier.clear();
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(notifier.state, isEmpty);
    expect(await db.getSetting('generatorHistory'), '[]');
  });

  test('等待加载期间 provider 被释放时不报错，也不写入', () async {
    final notifier = GeneratorHistoryNotifier(_UnlockedManager(db));

    final adding = notifier.add('new');
    notifier.dispose();
    await adding;

    expect(await stored(), ['old-1', 'old-2']);
  });
  test('添加还在加密时清空，清空的结果不会被添加盖掉', () async {
    final notifier = GeneratorHistoryNotifier(_UnlockedManager(db));
    addTearDown(notifier.dispose);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    await Future.wait([notifier.add('new'), notifier.clear()]);

    expect(notifier.state, isEmpty);
    expect(await stored(), isEmpty);
  });

  test('锁定后不留明文，没有页面在看也一样；解锁后读得回来', () async {
    final session = _LockableManager(db);
    final c = ProviderContainer(
      overrides: [sessionManagerProvider.overrideWithValue(session)],
    );
    addTearDown(c.dispose);
    await c.read(generatorHistoryProvider.notifier).add('S3cret-1');
    await c.read(vaultStatusProvider.notifier).lock();

    // 不能用 read 查：一读就重新建了，看不出锁定后留着什么
    final element = c
        .getAllProviderElements()
        .firstWhere((e) => e.origin == generatorHistoryProvider);
    // ignore: invalid_use_of_internal_member
    expect(element.getState()!.requireState, isEmpty);

    session.locked = false;
    c.invalidate(generatorHistoryProvider);
    c.read(generatorHistoryProvider);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(c.read(generatorHistoryProvider), ['S3cret-1', 'old-1', 'old-2']);
  });
}
