import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/crypto/password_generator.dart';

void main() {
  group('助记词强度按熵评估', () {
    test('词数少时不能显示为强', () {
      // 词表 440 个词，每词不到 9 bit：5 个词约 44 bit
      expect(
        PasswordGenerator.evaluatePassphrase(4),
        PasswordStrength.weak,
      );
      expect(
        PasswordGenerator.evaluatePassphrase(5),
        PasswordStrength.fair,
      );
      expect(
        PasswordGenerator.evaluatePassphrase(6),
        PasswordStrength.fair,
      );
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

    test('默认词数生成出来的不是弱密码', () {
      expect(
        PasswordGenerator.evaluatePassphrase(
          const PassphraseOptions().wordCount,
        ),
        isNot(PasswordStrength.weak),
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
        PasswordGenerator.evaluateGenerated('able-acid-aged-also'),
        PasswordGenerator.evaluatePassphrase(4),
      );
    });
  });
}
