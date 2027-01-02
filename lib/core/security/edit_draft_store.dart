import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../crypto/field_encryptor.dart';

/// 编辑页交出来的表单快照。
///
/// [itemId] 为 null 表示新建条目。[form] 是编辑页自己定义的原始表单内容。
/// [unsavedIcon] 是这次编辑里选了、还没写进条目的自定义图标文件，归草稿所有：
/// 编辑页随锁定销毁时不能删它，草稿作废时再删。
typedef EditDraftSnapshot = ({
  String? itemId,
  Map<String, dynamic> form,
  String? unsavedIcon,
});

class _PendingDraft {
  final String? itemId;
  final String ciphertext;
  final String? unsavedIcon;

  /// 列表页已经把编辑页打开过了，不再重复打开
  bool routeOpened = false;

  _PendingDraft(this.itemId, this.ciphertext, this.unsavedIcon);
}

/// 自动锁定时暂存正在编辑的表单，解锁后恢复。
///
/// 锁定会把页面全部换成锁屏，编辑页随之销毁，没保存的内容就丢了。锁定前先向编辑页
/// 要一份快照，用会话的字段密钥加密后只留密文在内存里（不落盘，进程被杀就没了）。
/// 同一个主密码推出的字段密钥不变，解锁后编辑页用新会话的密钥解开、填回表单。
class EditDraftStore {
  /// 删除草稿名下的图标文件。由调用方注入，这里不依赖图标存储。
  final void Function(String filename) deleteIcon;

  EditDraftStore({required this.deleteIcon});

  /// 登记过的编辑页，最后一个是最上层的。macOS 菜单能在编辑页上面再开一个编辑页，
  /// 上层关掉后要回到下层。
  final _sources = <EditDraftSnapshot? Function()>[];
  _PendingDraft? _pending;
  Future<void>? _encrypting;

  /// 锁定次数。取草稿途中又锁定过，编辑页随之销毁，草稿要留到下次解锁。
  int _locks = 0;

  /// 编辑页打开时登记。返回 null 表示没有要保留的改动。
  void register(EditDraftSnapshot? Function() source) => _sources.add(source);

  void unregister(EditDraftSnapshot? Function() source) {
    // 方法 tear-off 每次取出来不一定 identical，但相等
    final i = _sources.lastIndexOf(source);
    if (i >= 0) _sources.removeAt(i);
  }

  /// 锁定前调用，必须在会话密钥清掉之前同步调用：快照和密钥副本都在这里同步拿到，
  /// 加密在后台完成，之后清零密钥副本。
  ///
  /// 解锁后只能重新打开一个编辑页，所以只暂存从上往下第一个有改动的编辑页。
  void captureBeforeLock(Uint8List? fieldKey) {
    // 上次解锁后编辑页可能还在加载、没来得及取走草稿就又锁了：这次锁定会关掉所有
    // 页面，下次解锁还得重新打开
    _locks++;
    _pending?.routeOpened = false;
    if (fieldKey == null) return;
    EditDraftSnapshot? snapshot;
    for (final source in _sources.reversed.toList()) {
      try {
        snapshot = source();
      } catch (e) {
        debugPrint('Edit draft snapshot failed: ${e.runtimeType}');
      }
      if (snapshot != null) break;
    }
    if (snapshot == null) return;

    final key = Uint8List.fromList(fieldKey);
    final plain = jsonEncode(snapshot.form);
    // 接在上一次后面：连续两次锁定时，后拍的快照不能被先拍的盖掉
    final previous = _encrypting ?? Future<void>.value();
    _encrypting = () async {
      await previous;
      _discardPending();
      try {
        final ciphertext = await FieldEncryptor.encrypt(plain, key);
        _pending = _PendingDraft(
          snapshot!.itemId,
          ciphertext,
          snapshot.unsavedIcon,
        );
      } catch (e) {
        debugPrint('Edit draft encrypt failed: ${e.runtimeType}');
        final icon = snapshot!.unsavedIcon;
        if (icon != null) deleteIcon(icon);
      } finally {
        key.fillRange(0, key.length, 0);
      }
    }();
  }

  /// 还有没取走的草稿。它只在内存里，退出 App 就没了。
  Future<bool> hasDraft() async {
    await _encrypting;
    return _pending != null;
  }

  /// 解锁后列表页调用：有草稿就返回要打开的编辑页路由，只返回一次。
  Future<String?> takeRouteToRestore() async {
    await _encrypting;
    final pending = _pending;
    if (pending == null || pending.routeOpened) return null;
    pending.routeOpened = true;
    final id = pending.itemId;
    return id == null ? '/vault/edit' : '/vault/$id/edit';
  }

  /// 编辑页打开时调用：草稿属于这个条目（新建时 [itemId] 为 null）就取走并解密。
  /// 密钥对不上（比如期间改了主密码）就作废。
  Future<({Map<String, dynamic> form, String? unsavedIcon})?> take(
    String? itemId,
    Uint8List? fieldKey,
  ) =>
      _open(itemId, fieldKey, take: true);

  /// 只看不取走：条目已经不在了，要靠草稿里记的原样打开编辑页。
  Future<Map<String, dynamic>?> peek(
    String itemId,
    Uint8List? fieldKey,
  ) async =>
      (await _open(itemId, fieldKey, take: false))?.form;

  Future<({Map<String, dynamic> form, String? unsavedIcon})?> _open(
    String? itemId,
    Uint8List? fieldKey, {
    required bool take,
  }) async {
    final locks = _locks;
    await _encrypting;
    final pending = _pending;
    if (pending == null || pending.itemId != itemId || fieldKey == null) {
      return null;
    }
    // 途中又锁定过：编辑页马上随锁定销毁，接不住草稿，留到下次解锁。锁定还会清零
    // 会话密钥，这时解密失败也不能当成密钥对不上
    bool interrupted() => _locks != locks || !identical(_pending, pending);
    try {
      final plain = await FieldEncryptor.decrypt(pending.ciphertext, fieldKey);
      if (interrupted()) return null;
      if (take) _pending = null;
      return (
        form: (jsonDecode(plain) as Map).cast<String, dynamic>(),
        unsavedIcon: pending.unsavedIcon,
      );
    } catch (e) {
      debugPrint('Edit draft decrypt failed: ${e.runtimeType}');
      if (!interrupted()) _discardPending();
      return null;
    }
  }

  void _discardPending() {
    final icon = _pending?.unsavedIcon;
    if (icon != null) deleteIcon(icon);
    _pending = null;
  }
}
