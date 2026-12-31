import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/features/categories/domain/category_model.dart';
import 'package:password_vault/features/sync/domain/sync_models.dart';
import 'package:password_vault/features/sync/service/icon_files.dart';
import 'package:password_vault/features/sync/service/sync_conflict_service.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

import 'sync_store_test.dart' show Device, sync;

class _NoIcons implements IconFiles {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future.value(false);
}

/// 编辑页开着时另一台设备改了同一条，保存后两台设备都不能丢内容。
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Device mac, phone;
  late String id;

  /// Mac 上打开编辑页时的内容
  late VaultItemDetail opened;

  setUp(() async {
    mac = Device('mac', 1);
    phone = Device('phone', 2);
    id = await mac.add('A', password: 'old');
    await sync(mac, phone);
    opened = (await mac.items.getDetail(id))!;
  });
  tearDown(() async {
    await mac.db.close();
    await phone.db.close();
  });

  LoginData login({String password = 'old', String? notes}) =>
      LoginData(username: 'u', password: password, notes: notes);

  Future<void> save(Device d, LoginData data, {VaultItemDetail? base}) async {
    final from = base ?? (await d.items.getDetail(id))!;
    await d.items.update(
      from.item,
      VaultItemDetail(item: from.item, loginData: data).toEncryptedJson(),
      base: from,
    );
  }

  Future<LoginData> read(Device d) async =>
      (await d.items.getDetail(id))!.loginData!;

  test('手机改了密码，Mac 只改备注：两边都是新密码加新备注', () async {
    await save(phone, login(password: 'NEW'));
    await sync(mac, phone);

    await save(mac, login(notes: 'x'), base: opened);
    await sync(mac, phone);

    for (final d in [mac, phone]) {
      final data = await read(d);
      expect((data.password, data.notes), ('NEW', 'x'));
      expect(data.passwordHistory.map((h) => h.password), ['old']);
      expect(await d.conflicts(), isEmpty);
    }
    expect(await mac.dump(), await phone.dump());
  });

  test('两边都改了密码：用这次输入的，手机改的进历史', () async {
    await save(phone, login(password: 'theirs'));
    await sync(mac, phone);

    await save(mac, login(password: 'mine'), base: opened);
    await sync(mac, phone);

    for (final d in [mac, phone]) {
      final data = await read(d);
      expect(data.password, 'mine');
      expect(data.passwordHistory.map((h) => h.password), ['theirs', 'old']);
      expect(await d.conflicts(), isEmpty);
    }
  });

  test('两边都改了备注：两台设备都出现在“两边都改过”，选了另一份就换过去', () async {
    await save(phone, login(password: 'NEW', notes: 'theirs'));
    await sync(mac, phone);

    await save(mac, login(notes: 'mine'), base: opened);
    await sync(mac, phone);

    SyncConflictService service(Device d) => SyncConflictService(
          db: d.db,
          fieldKey: d.key,
          icons: _NoIcons(),
        );
    Future<ItemConflict> conflictOn(Device d) async => (await service(d).list(
          (editor) => (name: editor, isSelf: editor == d.name, platform: null),
        ))
            .single;
    for (final d in [mac, phone]) {
      expect((await read(d)).notes, 'mine');
      final conflict = await conflictOn(d);
      expect([for (final f in conflict.other.fields) (f.key, f.value)],
          [('notes', 'theirs')]);
      expect(conflict.other.deviceName, 'phone');
      expect(conflict.current.deviceName, 'mac');
    }

    final conflict = await conflictOn(mac);
    final resolved = await service(mac).resolve(
      conflict.id,
      conflict.revision,
      ConflictChoice.useOther,
      DateTime.now(),
    );
    expect(resolved, isTrue);
    await sync(mac, phone);
    for (final d in [mac, phone]) {
      final data = await read(d);
      expect((data.password, data.notes), ('NEW', 'theirs'));
      expect(await d.conflicts(), isEmpty);
    }
  });

  test('编辑期间被移进废纸篓：保存后回到列表，两边一致', () async {
    await phone.items.delete(id);
    await sync(mac, phone);

    await save(mac, login(notes: 'x'), base: opened);
    await sync(mac, phone);

    for (final d in [mac, phone]) {
      expect((await d.row(id))!.deletedAt, isNull);
      expect((await read(d)).notes, 'x');
    }
  });

  test('编辑期间被彻底删除、分类也没了：保存后重新出现，两边一致', () async {
    await phone.categories
        .create(const CategoryModel(id: 'c', name: 'C', sortOrder: 0));
    await phone.items.update(
      opened.item.copyWith(
        categoryId: 'c',
        iconType: VaultIconType.preset,
        iconValue: 'github',
      ),
      opened.toEncryptedJson(),
    );
    await sync(mac, phone);
    opened = (await mac.items.getDetail(id))!;
    expect(opened.item.categoryId, 'c');
    await phone.items.delete(id);
    await phone.items.deletePermanently(id);
    await phone.categories.delete('c');
    await sync(mac, phone);
    expect(await mac.row(id), isNull);

    await save(mac, login(password: 'new'), base: opened);
    await sync(mac, phone);

    for (final d in [mac, phone]) {
      final row = (await d.row(id))!;
      expect((row.categoryId, row.iconValue), (null, 'github'));
      final data = await read(d);
      expect(data.password, 'new');
      expect(data.passwordHistory.single.password, 'old');
    }
    expect(await mac.dump(), await phone.dump());
  });

  test('对方的时钟快很多，保存后更新时间仍然往后走', () async {
    await phone.edit(id, 'NEW', at: 9000000000000);
    await sync(mac, phone);

    await save(mac, login(notes: 'x'), base: opened);

    expect((await mac.row(id))!.updatedAt, greaterThan(9000000000000));
    await sync(mac, phone);
    expect((await read(phone)).notes, 'x');
  });
}
