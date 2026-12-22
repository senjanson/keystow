import 'package:flutter_test/flutter_test.dart';
import 'package:otp/otp.dart';

import 'package:password_vault/core/crypto/totp.dart';

void main() {
  // RFC 6238 附录 B 的测试向量，时间 59 秒
  const sha1Secret = 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ';
  const sha256Secret = 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZA';

  group('TotpConfig.tryParse', () {
    test('纯密钥按默认参数计算，容忍空格和小写', () {
      final config = TotpConfig.tryParse(' gezd gnbv gy3t qojq gezd gnbv gy3t qojq ');

      expect(config, isNotNull);
      expect(config!.isDefault, isTrue);
      expect(config.secret, sha1Secret);
      expect(config.generate(59000), '287082');
    });

    test('otpauth URI 的算法、位数、周期都生效', () {
      final config = TotpConfig.tryParse(
        'otpauth://totp/Example:me?secret=$sha256Secret&algorithm=SHA256&digits=8&period=30',
      );

      expect(config, isNotNull);
      expect(config!.algorithm, Algorithm.SHA256);
      expect(config.digits, 8);
      expect(config.generate(59000), '46119246');
    });

    test('周期决定倒计时', () {
      final config = TotpConfig.tryParse(
        'otpauth://totp/x?secret=$sha1Secret&period=60',
      )!;

      expect(config.period, 60);
      expect(config.secondsLeft(10000), 50);
    });

    test('无法正确计算的内容返回 null', () {
      for (final raw in [
        '',
        '   ',
        'not base32 !!!',
        'https://example.com',
        'otpauth://hotp/x?secret=$sha1Secret&counter=1',
        'otpauth-migration://offline?data=abc',
        'otpauth://totp/x',
        'otpauth://totp/x?secret=$sha1Secret&algorithm=MD5',
        'otpauth://totp/x?secret=$sha1Secret&digits=0',
        'otpauth://totp/x?secret=$sha1Secret&period=0',
        // 规范化后为空，或长度不是合法 Base32：密钥库会静默丢字符，用空密钥算出假验证码
        '---',
        '=',
        'otpauth://totp/x?secret=--',
        'A',
        'ABC',
        'ABCDEF',
        'GEZDGNBVG',
        'otpauth://totp/x?secret=A',
        // 补位夹在中间：密钥库只解到第一个 =，会算出假验证码
        'GEZD=GNBV',
        '=GEZDGNBV',
        'otpauth://totp/x?secret=GEZDGNBV%3DGY3TQOJQ',
      ]) {
        expect(TotpConfig.tryParse(raw), isNull, reason: raw);
      }
    });

    test('带 = 补位的密钥和不带的算出同样的验证码', () {
      final padded = TotpConfig.tryParse('MZXW6===');
      final bare = TotpConfig.tryParse('MZXW6');

      expect(padded, isNotNull);
      expect(padded!.generate(59000), bare!.generate(59000));
    });

    test('label 不是合法 UTF-8 编码时仍能解析', () {
      final config = TotpConfig.tryParse(
        'otpauth://totp/%D5%C5%C8%FD?secret=$sha1Secret',
      );

      expect(config?.secret, sha1Secret);
    });
  });

  group('TotpConfig.storageValueFor', () {
    test('默认参数只保存密钥', () {
      expect(
        TotpConfig.storageValueFor('otpauth://totp/x?secret=$sha1Secret'),
        sha1Secret,
      );
    });

    test('非默认参数保存完整 URI，否则验证码会算错', () {
      final uri = 'otpauth://totp/x?secret=$sha1Secret&digits=8';

      expect(TotpConfig.storageValueFor(uri), uri);
    });

    test('无法解析时返回 null', () {
      expect(TotpConfig.storageValueFor('https://example.com'), isNull);
    });
  });
}
