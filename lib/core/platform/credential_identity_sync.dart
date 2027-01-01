import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../features/vault/domain/vault_item_model.dart';
import '../crypto/totp.dart';

/// 交给 iOS 系统的一条键盘建议：网站域名 + 用户名 + 条目 id，不含密码、验证码和密钥。
@immutable
class CredentialIdentity {
  final String domain;
  final String user;
  final String recordId;

  /// 是验证码的建议（iOS 18 起），不是账号密码的。
  final bool oneTimeCode;

  const CredentialIdentity({
    required this.domain,
    required this.user,
    required this.recordId,
    this.oneTimeCode = false,
  });

  Map<String, Object> toMap() => {
        'domain': domain,
        'user': user,
        'recordId': recordId,
        if (oneTimeCode) 'oneTimeCode': true,
      };

  @override
  bool operator ==(Object other) =>
      other is CredentialIdentity &&
      other.domain == domain &&
      other.user == user &&
      other.recordId == recordId &&
      other.oneTimeCode == oneTimeCode;

  @override
  int get hashCode => Object.hash(domain, user, recordId, oneTimeCode);
}

/// Android App，不是网站。`android://签名@包名/` 是 Chrome 导出的写法
final _appPrefix = RegExp('^android(app)?://', caseSensitive: false);

final _schemePrefix = RegExp(r'^[a-zA-Z][a-zA-Z0-9+.\-]*://');

/// 保存的网址里给自动填充用的主机名。规则和扩展的 `LoginMatcher.savedHost`
/// （ios/AutofillExtension/LoginMatching.swift）一致：去首尾空白、小写、去结尾的点、
/// 去开头的 `www.`，至少含一个点；`androidapp://`、`android://` 是 App，忽略；scheme
/// 可以不写；反斜杠和浏览器一样当成 `/`。
/// 不符合时返回 null。
String? autofillHost(String url) {
  final trimmed = url.trim();
  if (trimmed.isEmpty || _appPrefix.hasMatch(trimmed)) return null;
  // 只认开头的 scheme：查询参数里可能也有网址（example.com/login?next=https://…）
  var authority = trimmed.replaceFirst(_schemePrefix, '');
  final pathStart = authority.indexOf(RegExp(r'[/\\?#]'));
  if (pathStart >= 0) authority = authority.substring(0, pathStart);
  final at = authority.lastIndexOf('@');
  if (at >= 0) authority = authority.substring(at + 1);
  if (authority.startsWith('[')) {
    // IPv6 字面量没有点，规范化时会被丢掉
    final close = authority.indexOf(']');
    if (close < 0) return null;
    authority = authority.substring(1, close);
  } else {
    final colon = authority.lastIndexOf(':');
    if (colon >= 0) authority = authority.substring(0, colon);
  }
  if (authority.isEmpty) return null;
  return _normalizeHost(authority);
}

String? _normalizeHost(String host) {
  var h = host.trim().toLowerCase();
  while (h.endsWith('.')) {
    h = h.substring(0, h.length - 1);
  }
  if (h.startsWith('www.')) h = h.substring(4);
  return h.contains('.') ? h : null;
}

/// 从解密后的条目算出要交给系统的建议：只要登录类条目，每个不同的主机名一条；有密码的
/// 给账号密码的建议，验证码密钥合法的再给验证码的建议。顺序按传入顺序，去重。
List<CredentialIdentity> buildCredentialIdentities(
  Iterable<VaultItemDetail> details,
) {
  final result = <CredentialIdentity>[];
  final seen = <CredentialIdentity>{};
  for (final detail in details) {
    final login = detail.loginData;
    if (detail.item.type != VaultItemType.login || login == null) continue;
    if (detail.item.deletedAt != null) continue;
    final hasPassword = (login.password ?? '').trim().isNotEmpty;
    final hasCode = TotpConfig.tryParse(login.totp ?? '') != null;
    if (!hasPassword && !hasCode) continue;
    final user = login.username ?? detail.item.subtitle ?? '';
    // 验证码的建议只显示这一个名字，没有用户名时用标题
    final codeLabel = user.trim().isEmpty ? detail.item.title : user;
    for (final url in login.urls) {
      final host = autofillHost(url);
      if (host == null) continue;
      for (final identity in [
        if (hasPassword)
          CredentialIdentity(
            domain: host,
            user: user,
            recordId: detail.item.id,
          ),
        if (hasCode)
          CredentialIdentity(
            domain: host,
            user: codeLabel,
            recordId: detail.item.id,
            oneTimeCode: true,
          ),
      ]) {
        if (seen.add(identity)) result.add(identity);
      }
    }
  }
  return result;
}

/// 把键盘建议同步给 iOS 的 `ASCredentialIdentityStore`（原生在 AppDelegate.swift 的
/// `CredentialIdentitySync`）。只在 iOS 上生效；系统里没打开 Keystow 的自动填充时
/// 原生侧直接忽略。
class CredentialIdentityChannel {
  CredentialIdentityChannel._();

  @visibleForTesting
  static const channel = MethodChannel('com.sen.password_vault/autofill_status');

  /// 测试用：覆盖平台判断。
  @visibleForTesting
  static bool? debugIsSupportedOverride;

  static bool get isSupported =>
      debugIsSupportedOverride ?? (!kIsWeb && Platform.isIOS);

  /// 整体替换系统里的建议。失败只记日志。
  static Future<void> replaceAll(List<CredentialIdentity> identities) async {
    if (!isSupported) return;
    try {
      await channel.invokeMethod<bool>(
        'replaceCredentialIdentities',
        jsonEncode([for (final i in identities) i.toMap()]),
      );
    } catch (e) {
      // 只记类型：异常文本里可能带着用户名
      debugPrint('Sync credential identities failed: ${e.runtimeType}');
    }
  }
}

/// 跟着条目列表变化同步键盘建议。和搜索索引一样只活在一次解锁里。
///
/// 同一份结果不重复推；[resync] 在回到前台时调用，让刚在系统设置里打开自动填充
/// 后也能拿到建议。
class CredentialIdentitySyncController {
  final Future<List<VaultItemDetail>> Function() _loadDetails;
  final Future<void> Function(List<CredentialIdentity>) _push;
  Future<void> _pending = Future<void>.value();
  List<CredentialIdentity>? _lastPushed;
  bool _disposed = false;

  CredentialIdentitySyncController(
    this._loadDetails, {
    Future<void> Function(List<CredentialIdentity>)? push,
  }) : _push = push ?? CredentialIdentityChannel.replaceAll;

  /// 条目有变化时调用。串行执行，返回这次同步完成的 Future。
  Future<void> sync({bool force = false}) {
    final next = _pending.then((_) => _syncNow(force));
    _pending = next.catchError((Object e) {
      debugPrint('Credential identity sync failed: ${e.runtimeType}');
    });
    return _pending;
  }

  Future<void> resync() => sync(force: true);

  Future<void> _syncNow(bool force) async {
    if (_disposed) return;
    final details = await _loadDetails();
    if (_disposed) return;
    final identities = buildCredentialIdentities(details);
    if (!force && listEquals(identities, _lastPushed)) return;
    await _push(identities);
    _lastPushed = identities;
  }

  void dispose() {
    _disposed = true;
  }
}
