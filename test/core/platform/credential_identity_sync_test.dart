import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/core/platform/credential_identity_sync.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

VaultItemDetail _login(
  String id, {
  List<String> urls = const [],
  String? username,
  String? password = 'pw',
  String? totp,
  int? deletedAt,
  VaultItemType type = VaultItemType.login,
}) {
  final item = VaultItemModel(
    id: id,
    type: type,
    title: id,
    subtitle: 'sub-$id',
    isFavorite: false,
    useCount: 0,
    createdAt: 1,
    updatedAt: 1,
    deletedAt: deletedAt,
  );
  return VaultItemDetail(
    item: item,
    loginData: type == VaultItemType.login
        ? LoginData(
            urls: urls, username: username, password: password, totp: totp)
        : null,
  );
}

void main() {
  group('autofillHost（和扩展 LoginMatcher.savedHost 一致）', () {
    final cases = <String, String?>{
      'https://www.Example.COM/login?x=1': 'example.com',
      'example.com': 'example.com',
      'login.example.com:8443/path': 'login.example.com',
      'https://user:pw@accounts.example.org/#a': 'accounts.example.org',
      'https://example.com./': 'example.com',
      '  https://app.localhost  ': 'app.localhost',
      'androidapp://com.example.app': null,
      'AndroidApp://com.example.app': null,
      'https://localhost/': null,
      'https://[::1]:8080/': null,
      '': null,
      '   ': null,
      'https://': null,
    };
    cases.forEach((input, expected) {
      test('"$input" → $expected', () {
        expect(autofillHost(input), expected);
      });
    });
  });

  group('buildCredentialIdentities', () {
    test('每个主机名一条，跳过没密码、废纸篓、非登录和无效网址', () {
      final result = buildCredentialIdentities([
        _login('a',
            urls: ['https://www.example.com', 'example.com/x', 'b.org'],
            username: 'alice'),
        _login('nopw', urls: ['c.com'], password: '  '),
        _login('trash', urls: ['d.com'], deletedAt: 5),
        _login('card', urls: ['e.com'], type: VaultItemType.card),
        _login('bad', urls: ['androidapp://x', 'localhost']),
        _login('nouser', urls: ['f.com']),
      ]);
      expect(result, const [
        CredentialIdentity(domain: 'example.com', user: 'alice', recordId: 'a'),
        CredentialIdentity(domain: 'b.org', user: 'alice', recordId: 'a'),
        CredentialIdentity(domain: 'f.com', user: 'sub-nouser', recordId: 'nouser'),
      ]);
      // 不含密码
      expect(result.first.toMap().keys, unorderedEquals(['domain', 'user', 'recordId']));
    });
  });

  group('验证码的建议', () {
    const secret = 'GEZDGNBVGY3TQOJQ';

    test('有密码也有验证码时两种都给，只有验证码的也给', () {
      final result = buildCredentialIdentities([
        _login('both', urls: ['a.com'], username: 'alice', totp: secret),
        _login('codeonly',
            urls: ['b.com'], username: '', password: null, totp: secret),
      ]);
      expect(result, const [
        CredentialIdentity(domain: 'a.com', user: 'alice', recordId: 'both'),
        CredentialIdentity(
            domain: 'a.com',
            user: 'alice',
            recordId: 'both',
            oneTimeCode: true),
        // 没有用户名时显示标题
        CredentialIdentity(
            domain: 'b.com',
            user: 'codeonly',
            recordId: 'codeonly',
            oneTimeCode: true),
      ]);
      expect(result[1].toMap(), {
        'domain': 'a.com',
        'user': 'alice',
        'recordId': 'both',
        'oneTimeCode': true,
      });
      expect(result.map((i) => i.toMap().toString()).join(),
          isNot(contains(secret)));
    });

    test('密钥不合法、在废纸篓里的不给', () {
      expect(
        buildCredentialIdentities([
          _login('bad', urls: ['a.com'], password: null, totp: 'not a key!'),
          _login('trash',
              urls: ['b.com'], password: null, totp: secret, deletedAt: 1),
        ]),
        isEmpty,
      );
    });
  });

  group('CredentialIdentitySyncController', () {
    test('结果没变不重复推，resync 强制推，dispose 后不再推', () async {
      var details = [_login('a', urls: ['a.com'], username: 'u')];
      final pushed = <List<CredentialIdentity>>[];
      final controller = CredentialIdentitySyncController(
        () async => details,
        push: (ids) async => pushed.add(ids),
      );

      await controller.sync();
      await controller.sync();
      expect(pushed, hasLength(1));

      details = [];
      await controller.sync();
      expect(pushed, hasLength(2));
      expect(pushed.last, isEmpty);

      await controller.resync();
      expect(pushed, hasLength(3));

      controller.dispose();
      await controller.resync();
      expect(pushed, hasLength(3));
    });

    test('读取失败不会抛出，之后还能继续同步', () async {
      var fail = true;
      final pushed = <List<CredentialIdentity>>[];
      final controller = CredentialIdentitySyncController(
        () async {
          if (fail) throw StateError('locked');
          return [_login('a', urls: ['a.com'])];
        },
        push: (ids) async => pushed.add(ids),
      );
      await controller.sync();
      expect(pushed, isEmpty);
      fail = false;
      await controller.sync();
      expect(pushed, hasLength(1));
    });
  });
}
