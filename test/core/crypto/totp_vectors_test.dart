import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/crypto/totp.dart';

/// iOS 自动填充扩展（Swift）和 Android 自动填充（Kotlin）各自实现了一遍 TOTP，三边靠同一份
/// 测试向量对齐：这里保证向量和 Dart 的 [TotpConfig] 一致，另外两边的测试读同一个文件。
///
/// 这里失败说明解析规则或算法变了，要同时改扩展和 Android。确认要改时重新生成：
/// `UPDATE_AUTOFILL_VECTORS=1 fvm flutter test test/core/crypto/totp_vectors_test.dart`
const _path = 'test/fixtures/autofill/totp_vectors.json';

// RFC 6238 附录 B 的密钥：ASCII 的 1234567890 重复到 20 / 32 / 64 字节
const _sha1 = 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ';
const _sha256 = 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZA';
const _sha512 =
    'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3T'
    'QOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNA';

/// 首尾边界、周期交界（毫秒向下取整）、RFC 的时间点，以及超过 32 位的秒数。
const _times = [
  0,
  29999,
  30000,
  59000,
  1111111109000,
  1111111111000,
  1234567890000,
  2000000000000,
  20000000000000,
];

const _valid = {
  '纯密钥': _sha1,
  '纯密钥带空格、小写和连字符': ' gezd gnbv-gy3t qojq GEZD GNBV GY3T QOJQ ',
  '纯密钥带不换行空格': 'GEZD\u00a0GNBV\u00a0GY3T\u00a0QOJQ',
  '纯密钥带补位': 'MZXW6===',
  '纯密钥不带补位': 'MZXW6',
  '密钥长度余 2': 'GE',
  '密钥长度余 4': 'GEZA',
  '密钥长度余 7': 'GEZDGNA',
  '默认参数的 URI': 'otpauth://totp/Example:me@example.com?secret=$_sha1&issuer=Example',
  'SHA1 八位': 'otpauth://totp/x?secret=$_sha1&digits=8',
  'SHA256 八位': 'otpauth://totp/x?secret=$_sha256&algorithm=SHA256&digits=8',
  'SHA512 八位': 'otpauth://totp/x?secret=$_sha512&algorithm=SHA512&digits=8',
  '算法名小写': 'otpauth://totp/x?secret=$_sha256&algorithm=sha256',
  '六十秒周期': 'otpauth://totp/x?secret=$_sha1&period=60',
  '一位': 'otpauth://totp/x?secret=$_sha1&digits=1',
  '十位，前面补零': 'otpauth://totp/x?secret=$_sha1&digits=10',
  '协议和类型大写': 'OTPAUTH://TOTP/x?secret=$_sha1',
  '首尾有空白': '  otpauth://totp/x?secret=$_sha1\n',
  '没有标签': 'otpauth://totp?secret=$_sha1',
  '标签带空格和中文': 'otpauth://totp/我的 网站:me?secret=$_sha1',
  '标签不是合法 UTF-8': 'otpauth://totp/%D5%C5%C8%FD?secret=$_sha1',
  '密钥里用加号和 %20 表示空格': 'otpauth://totp/x?secret=GEZD+GNBV%20GY3T-QOJQ',
  '密钥带编码后的补位': 'otpauth://totp/x?secret=MZXW6%3D%3D%3D',
  '重复的参数取最后一个': 'otpauth://totp/x?secret=MZXW6&secret=$_sha1',
  '补位的个数不对': 'MZXW6=',
  '密钥全是零字节': 'AAAAAAAA',
  '参数名带百分号编码': 'otpauth://totp/x?s%65cret=$_sha1',
  '多余的 & 和空参数名': 'otpauth://totp/x?&secret=$_sha1&=a&',
  '参数后面有 #': 'otpauth://totp/x?secret=$_sha1#frag',
  '参数值里有没编码的中文': 'otpauth://totp/x?secret=$_sha1&issuer=公司',
  '参数值里有落单的百分号': 'otpauth://totp/x?secret=$_sha1&issuer=50%',
  '不认识的参数忽略': 'otpauth://totp/x?secret=$_sha1&image=https%3A%2F%2Fexample.com&foo',
};

const _invalid = {
  '空': '',
  '只有空白': '   ',
  '不是 Base32': 'not base32 !!!',
  '含 0、1、8、9': 'GEZD0189',
  '普通网址': 'https://example.com',
  'Steam': 'steam://GEZDGNBVGY3TQOJQ',
  'HOTP': 'otpauth://hotp/x?secret=$_sha1&counter=1',
  'Google 迁移码': 'otpauth-migration://offline?data=abc',
  '没有密钥': 'otpauth://totp/x',
  '密钥为空': 'otpauth://totp/x?secret=',
  '参数名大小写不对': 'otpauth://totp/x?SECRET=$_sha1',
  '标签里的 # 截断了参数': 'otpauth://totp/a#b?secret=$_sha1',
  '不支持的算法': 'otpauth://totp/x?secret=$_sha1&algorithm=MD5',
  '算法为空': 'otpauth://totp/x?secret=$_sha1&algorithm=',
  '零位': 'otpauth://totp/x?secret=$_sha1&digits=0',
  '十一位': 'otpauth://totp/x?secret=$_sha1&digits=11',
  '位数不是数字': 'otpauth://totp/x?secret=$_sha1&digits=six',
  '周期为零': 'otpauth://totp/x?secret=$_sha1&period=0',
  '周期为负': 'otpauth://totp/x?secret=$_sha1&period=-30',
  '规范化后为空': '---',
  '只有补位': '=',
  'URI 密钥规范化后为空': 'otpauth://totp/x?secret=--',
  '纯密钥中间夹着补位': 'GEZD=GNBV',
  '纯密钥开头是补位': '=GEZDGNBV',
  'URI 密钥中间夹着补位': 'otpauth://totp/x?secret=GEZDGNBV%3DGY3TQOJQ',
  '没有双斜杠': 'otpauth:totp/x?secret=$_sha1',
  '第二个问号之后不算新参数': 'otpauth://totp/x?a=b?secret=$_sha1',
  '参数值不是合法 UTF-8': 'otpauth://totp/x?secret=$_sha1&issuer=%D5%C5',
  '位数为空': 'otpauth://totp/x?secret=$_sha1&digits=',
  '周期超出范围': 'otpauth://totp/x?secret=$_sha1&period=99999999999999999999',
  '密钥长度余 1': 'GEZDGNBVG',
  '密钥长度余 3': 'ABC',
  '密钥长度余 6': 'ABCDEF',
};

void main() {
  test('自动填充的 TOTP 测试向量和当前实现一致', () async {
    final file = File(_path);
    if (Platform.environment['UPDATE_AUTOFILL_VECTORS'] == '1') {
      await file.parent.create(recursive: true);
      await file.writeAsString(_generate());
    }
    expect(jsonDecode(await file.readAsString()), jsonDecode(_generate()));
  });

  // 向量是用 Dart 实现生成的，再拿标准里的结果核对一遍，免得三边一起错
  test('和 RFC 6238 附录 B 的结果一致', () {
    const expected = {
      'SHA1 八位': [
        '94287082', '07081804', '14050471', '89005924', '69279037', '65353130', //
      ],
      'SHA256 八位': [
        '46119246', '68084774', '67062674', '91819424', '90698825', '77737706', //
      ],
      'SHA512 八位': [
        '90693936', '25091201', '99943326', '93441116', '38618901', '47863826', //
      ],
    };
    final times = _times.sublist(3);
    expected.forEach((name, codes) {
      final config = TotpConfig.tryParse(_valid[name]!)!;
      expect([for (final t in times) config.generate(t)], codes, reason: name);
    });
  });
}

String _generate() => '${const JsonEncoder.withIndent('  ').convert({
      'valid': [
        for (final MapEntry(key: name, value: raw) in _valid.entries)
          _validVector(name, raw),
      ],
      'invalid': [
        for (final MapEntry(key: name, value: raw) in _invalid.entries)
          _invalidVector(name, raw),
      ],
    })}\n';

Map<String, Object> _validVector(String name, String raw) {
  final config = TotpConfig.tryParse(raw);
  if (config == null) fail('应该能解析：$name');
  return {
    'name': name,
    'raw': raw,
    'algorithm': config.algorithm.name,
    'digits': config.digits,
    'period': config.period,
    'codes': [
      for (final t in _times)
        {
          'timeMs': t,
          'code': config.generate(t),
          'secondsLeft': config.secondsLeft(t),
        },
    ],
  };
}

Map<String, String> _invalidVector(String name, String raw) {
  if (TotpConfig.tryParse(raw) != null) fail('不应该能解析：$name');
  return {'name': name, 'raw': raw};
}
