import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/features/vault/domain/url_host.dart';

void main() {
  test('取主机名', () {
    expect(urlHost('https://accounts.Google.com/signin?x=1'), 'accounts.google.com');
    expect(urlHost('github.com/login'), 'github.com');
    expect(urlHost('example.com:8443/path'), 'example.com');
    expect(urlHost('  http://user@host.net:80/a  '), 'host.net');
    expect(urlHost('androidapp://com.example.app'), 'com.example.app');
  });

  test('解析不出主机名时原样返回', () {
    expect(urlHost(''), '');
    expect(urlHost('   '), '');
    expect(urlHost('not a url'), 'not a url');
  });
}
