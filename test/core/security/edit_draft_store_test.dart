import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/security/edit_draft_store.dart';

void main() {
  final key = Uint8List.fromList(List<int>.filled(32, 3));
  final otherKey = Uint8List.fromList(List<int>.filled(32, 9));

  late List<String> deleted;
  late EditDraftStore store;

  setUp(() {
    deleted = [];
    store = EditDraftStore(deleteIcon: deleted.add);
  });

  EditDraftSnapshot? snapshot() => (
        itemId: 'item-1',
        form: {'title': 'GitHub', 'password': 's3cret'},
        unsavedIcon: 'icon.png',
      );

  test('锁定前拍下快照，解锁后同一把密钥能取回，只取一次', () async {
    store.register(snapshot);
    store.captureBeforeLock(key);
    store.unregister(snapshot);

    expect(await store.takeRouteToRestore(), '/vault/item-1/edit');
    expect(await store.takeRouteToRestore(), isNull);

    final draft = await store.take('item-1', key);
    expect(draft?.form, {'title': 'GitHub', 'password': 's3cret'});
    expect(draft?.unsavedIcon, 'icon.png');
    expect(await store.take('item-1', key), isNull);
    expect(deleted, isEmpty);
  });

  test('会话锁定时清零自己的密钥，不影响已拍下的草稿', () async {
    final sessionKey = Uint8List.fromList(key);
    store.register(snapshot);
    store.captureBeforeLock(sessionKey);
    // 会话锁定时会清零自己的密钥，草稿用的是副本
    sessionKey.fillRange(0, sessionKey.length, 0);

    final draft = await store.take('item-1', key);
    expect(draft?.form['password'], 's3cret');
  });

  test('上层编辑页关掉后，下层编辑页的改动仍会暂存', () async {
    EditDraftSnapshot? newItem() =>
        (itemId: null, form: {'title': 'New'}, unsavedIcon: null);
    EditDraftSnapshot? untouched() => null;

    store.register(snapshot);
    store.register(newItem);
    store.unregister(newItem);
    store.captureBeforeLock(key);
    expect(await store.takeRouteToRestore(), '/vault/item-1/edit');

    // 上层没有改动时，暂存下层有改动的那个
    store.register(untouched);
    store.captureBeforeLock(key);
    expect(await store.takeRouteToRestore(), '/vault/item-1/edit');
  });

  test('编辑页还在加载、没取走草稿就又锁定了，下次解锁还会重新打开', () async {
    store.register(snapshot);
    store.captureBeforeLock(key);
    store.unregister(snapshot);

    expect(await store.takeRouteToRestore(), '/vault/item-1/edit');
    // 编辑页在加载条目，还没登记也没取草稿，这时又锁定
    store.captureBeforeLock(key);
    expect(await store.takeRouteToRestore(), '/vault/item-1/edit');
    expect((await store.take('item-1', key))?.form['title'], 'GitHub');
    expect(deleted, isEmpty);
  });

  test('取草稿解密途中又锁定，草稿和图标都留到下次解锁', () async {
    store.register(snapshot);
    store.captureBeforeLock(key);
    store.unregister(snapshot);
    expect(await store.takeRouteToRestore(), '/vault/item-1/edit');

    // 编辑页开始取草稿，还没解密完就又锁定了（编辑页还没改动，不拍新快照）
    final sessionKey = Uint8List.fromList(key);
    final taking = store.take('item-1', sessionKey);
    store.captureBeforeLock(sessionKey);
    sessionKey.fillRange(0, sessionKey.length, 0);
    expect(await taking, isNull);
    expect(deleted, isEmpty);

    expect(await store.takeRouteToRestore(), '/vault/item-1/edit');
    final draft = await store.take('item-1', key);
    expect(draft?.form['title'], 'GitHub');
    expect(draft?.unsavedIcon, 'icon.png');
  });

  test('别的条目打开编辑页时不取走草稿', () async {
    store.register(snapshot);
    store.captureBeforeLock(key);

    expect(await store.take('item-2', key), isNull);
    expect(await store.take(null, key), isNull);
    expect((await store.take('item-1', key))?.form['title'], 'GitHub');
  });

  test('密钥对不上就作废，草稿名下的图标一起删掉', () async {
    store.register(snapshot);
    store.captureBeforeLock(key);

    expect(await store.take('item-1', otherKey), isNull);
    expect(deleted, ['icon.png']);
    expect(await store.take('item-1', key), isNull);
  });

  test('没改过（快照为 null）或编辑页已关闭时不留草稿', () async {
    store.register(() => null);
    store.captureBeforeLock(key);
    expect(await store.takeRouteToRestore(), isNull);

    store.register(snapshot);
    store.unregister(snapshot);
    store.captureBeforeLock(key);
    expect(await store.takeRouteToRestore(), isNull);
  });

  test('连续两次锁定，留下的是后一次的草稿，前一次的图标被删', () async {
    var title = 'first';
    var icon = 'a.png';
    EditDraftSnapshot? source() =>
        (itemId: null, form: {'title': title}, unsavedIcon: icon);
    store.register(source);

    store.captureBeforeLock(key);
    title = 'second';
    icon = 'b.png';
    store.captureBeforeLock(key);

    expect(await store.takeRouteToRestore(), '/vault/edit');
    final draft = await store.take(null, key);
    expect(draft?.form['title'], 'second');
    expect(deleted, ['a.png']);
  });
}
