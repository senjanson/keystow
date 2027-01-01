import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/crypto/password_generator.dart';

void main() {
  group('助记词强度按熵评估', () {
    test('按 EFF 长词表算：每词约 12.9 bit', () {
      expect(PasswordGenerator.wordListSize, 7772);
      // 3 词约 39 bit，4 词约 52 bit，5 词约 65 bit，6 词约 78 bit
      expect(
        PasswordGenerator.evaluatePassphrase(3),
        PasswordStrength.weak,
      );
      expect(
        PasswordGenerator.evaluatePassphrase(4),
        PasswordStrength.fair,
      );
      expect(
        PasswordGenerator.evaluatePassphrase(5),
        PasswordStrength.strong,
      );
      expect(
        PasswordGenerator.evaluatePassphrase(6),
        PasswordStrength.strong,
      );
    });

    test('生成的助记词能按词数认出来', () {
      final passphrase = PasswordGenerator.generatePassphrase(
        const PassphraseOptions(wordCount: 8, separator: '-'),
      );
      expect(PasswordGenerator.passphraseWordCount(passphrase), 8);
    });

    test('词数越多强度不降', () {
      var last = PasswordStrength.weak;
      for (var words = 3; words <= 12; words++) {
        final strength = PasswordGenerator.evaluatePassphrase(words);
        expect(strength.index, greaterThanOrEqualTo(last.index));
        last = strength;
      }
      expect(last.index, greaterThanOrEqualTo(PasswordStrength.strong.index));
    });

    test('历史里旧词表生成的助记词按旧词表算，不高估', () {
      // 旧 440 词表：6 词约 53 bit，只算一般
      expect(
        PasswordGenerator.evaluateGenerated('able-acid-aged-also-arch-army'),
        PasswordStrength.fair,
      );
      expect(
        PasswordGenerator.estimateGeneratedBits(
            'able-acid-aged-also-arch-army'),
        53,
      );
      // 不在任何词表里的词也按旧词表保守估算
      expect(
        PasswordGenerator.estimateGeneratedBits('qwzx-plok-mnbv'),
        26,
      );
      // EFF 词表里的词按 EFF 算
      expect(
        PasswordGenerator.estimateGeneratedBits('abacus-abdomen-abide-zebra'),
        52,
      );
    });

    test('默认词数生成出来的不是弱密码', () {
      expect(
        PasswordGenerator.evaluatePassphrase(
          const PassphraseOptions().wordCount,
        ),
        isNot(PasswordStrength.weak),
      );
    });
  });

  group('用户自己输入的密码', () {
    test('常见密码变形后仍是弱', () {
      for (final pwd in [
        'Passw0rd!',
        'P@ssw0rd123',
        'Qwerty2024!',
        'Admin@1234',
        'Iloveyou!1',
        'Woaini1314!',
        'aaaaaaaaaaaa',
        // 常见词后面再接一串连续数字、年份，还是很容易猜
        'Password123456!',
        'Qwerty123456!',
        'P@ssw0rd1234567890',
        'Dragon19981998!',
        'AdminWelcome2024!',
        'Monkey987654321#',
      ]) {
        expect(
          PasswordGenerator.evaluate(pwd),
          PasswordStrength.weak,
          reason: pwd,
        );
      }
    });

    test('常见词只是长密码里的一小段时照常评估', () {
      expect(
        PasswordGenerator.evaluate('Password-Plum-Orbit-77'),
        isNot(PasswordStrength.weak),
      );
      expect(
        PasswordGenerator.evaluate('k8#Vd2!mQz9@Lp'),
        isNot(PasswordStrength.weak),
      );
      // 去掉常见词和年份后还剩 9 个字符
      expect(
        PasswordGenerator.evaluate('k8#Vd2!mQz-admin2024'),
        PasswordStrength.veryStrong,
      );
      // 只有年份、没有常见词的不归这条管
      expect(PasswordGenerator.isCommonPassword('Kz7#Qm9x2024'), isFalse);
    });

    test('重复的字母用分隔符隔开，不当成助记词', () {
      for (final pwd in [
        'a-a-a-a-a-a-a-a',
        'aaaa aaaa aaaa aaaa',
        'aaaa-aaaa-aaaa-aaaa-aaaa',
        'zzzz-zzzz-zzzz-zzzz-zzzz-zzzz-zzzz',
      ]) {
        expect(
          PasswordGenerator.evaluate(pwd),
          PasswordStrength.weak,
          reason: pwd,
        );
      }
      expect(
        PasswordGenerator.evaluate('a-b-c-d-e-f-g-h'),
        isNot(PasswordStrength.veryStrong),
      );
    });

    test('助记词存进条目后，评分和生成器里一样', () {
      for (var words = 3; words <= 8; words++) {
        for (final separator in ['-', '_', '.', ' ']) {
          final passphrase = PasswordGenerator.generatePassphrase(
            PassphraseOptions(wordCount: words, separator: separator),
          );
          expect(
            PasswordGenerator.evaluate(passphrase),
            PasswordGenerator.evaluateGenerated(passphrase),
            reason: passphrase,
          );
        }
      }
      expect(
        PasswordGenerator.evaluate('correct-horse-planet'),
        PasswordStrength.weak,
      );
      expect(
        PasswordGenerator.evaluate('correct-horse-battery-staple'),
        PasswordStrength.fair,
      );
    });

    test('中间有分隔符的随机小写字母不当成助记词', () {
      expect(
        PasswordGenerator.evaluate('xkqzvbwjtrpm-wqzjxkvbnrtd'),
        PasswordStrength.strong,
      );
    });
  });

  group('生成的密码按熵评强度', () {
    test('只开符号的 16 位密码按 26 个符号算，约 75 bit，是强而不是弱', () {
      final password = PasswordGenerator.generate(const PasswordOptions(
        length: 16,
        useUppercase: false,
        useLowercase: false,
        useDigits: false,
        useSymbols: true,
      ));
      expect(PasswordGenerator.estimateGeneratedBits(password), 75);
      expect(
        PasswordGenerator.evaluateGenerated(password),
        PasswordStrength.strong,
      );
    });

    test('默认四类全开的 16 位密码按 88 个字符算', () {
      final password = PasswordGenerator.generate(const PasswordOptions());
      expect(PasswordGenerator.estimateGeneratedBits(password), 103);
    });

    test('6 位数字码是弱', () {
      expect(
        PasswordGenerator.evaluateGenerated('482913'),
        PasswordStrength.weak,
      );
    });

    test('助记词按词数算，不按字符数算', () {
      expect(PasswordGenerator.passphraseWordCount('able-acid-aged'), 3);
      expect(PasswordGenerator.passphraseWordCount('Abc123!x'), isNull);
      expect(
        PasswordGenerator.evaluateGenerated('abacus-abdomen-abide-zebra'),
        PasswordGenerator.evaluatePassphrase(4),
      );
    });
  });
}
