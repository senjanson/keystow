import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/generator/providers/generator_providers.dart';

class _UnlockedManager extends SessionManager {
  final AppDatabase db;
  _UnlockedManager(this.db);

  @override
  AppDatabase? get database => db;
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.setSetting('generatorHistory', jsonEncode(['old-1', 'old-2']));
  });

  tearDown(() => db.close());

  test('provider 刚建好就添加时不会覆盖已保存的历史', () async {
    // 生成器弹窗的“使用密码”就是这个时序：第一次 read 建出 provider，紧接着 add
    final notifier = GeneratorHistoryNotifier(_UnlockedManager(db));
    addTearDown(notifier.dispose);

    await notifier.add('new');

    expect(notifier.state, ['new', 'old-1', 'old-2']);
    expect(
      jsonDecode((await db.getSetting('generatorHistory'))!),
      ['new', 'old-1', 'old-2'],
    );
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

    expect(
      jsonDecode((await db.getSetting('generatorHistory'))!),
      ['old-1', 'old-2'],
    );
  });
}
