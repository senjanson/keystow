import 'dart:math';

import 'eff_wordlist.dart';
import 'legacy_wordlist.dart';

/// Passphrase 生成选项
class PassphraseOptions {
  final int wordCount;
  final String separator;

  // 4 个词约 52 bit，只算一般，默认取 6 个词（约 78 bit）
  const PassphraseOptions({this.wordCount = 6, this.separator = '-'});

  PassphraseOptions copyWith({int? wordCount, String? separator}) =>
      PassphraseOptions(
        wordCount: wordCount ?? this.wordCount,
        separator: separator ?? this.separator,
      );
}

/// 密码生成选项
class PasswordOptions {
  final int length;
  final bool useUppercase;
  final bool useLowercase;
  final bool useDigits;
  final bool useSymbols;
  final String customSymbols;

  const PasswordOptions({
    this.length = 16,
    this.useUppercase = true,
    this.useLowercase = true,
    this.useDigits = true,
    this.useSymbols = true,
    this.customSymbols = PasswordGenerator.defaultSymbols,
  });

  PasswordOptions copyWith({
    int? length,
    bool? useUppercase,
    bool? useLowercase,
    bool? useDigits,
    bool? useSymbols,
    String? customSymbols,
  }) {
    return PasswordOptions(
      length: length ?? this.length,
      useUppercase: useUppercase ?? this.useUppercase,
      useLowercase: useLowercase ?? this.useLowercase,
      useDigits: useDigits ?? this.useDigits,
      useSymbols: useSymbols ?? this.useSymbols,
      customSymbols: customSymbols ?? this.customSymbols,
    );
  }
}

/// 密码强度等级
enum PasswordStrength { weak, fair, strong, veryStrong }

/// CSPRNG 密码生成器
class PasswordGenerator {
  static const _uppercase = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static const _lowercase = 'abcdefghijklmnopqrstuvwxyz';
  static const _digits = '0123456789';

  /// 默认符号表，26 个互不相同的符号。界面上不能改。
  static const defaultSymbols = r'!@#$%^&*()-_=+[]{}|;:,.<>?';

  /// 根据选项生成随机密码
  ///
  /// 确保每类字符至少出现一次（如该类已启用）
  static String generate(PasswordOptions options) {
    final charPool = StringBuffer();
    final mustInclude = <String>[];

    if (options.useLowercase) {
      charPool.write(_lowercase);
      mustInclude.add(_randomChar(_lowercase));
    }
    if (options.useUppercase) {
      charPool.write(_uppercase);
      mustInclude.add(_randomChar(_uppercase));
    }
    if (options.useDigits) {
      charPool.write(_digits);
      mustInclude.add(_randomChar(_digits));
    }
    if (options.useSymbols && options.customSymbols.isNotEmpty) {
      charPool.write(options.customSymbols);
      mustInclude.add(_randomChar(options.customSymbols));
    }

    if (charPool.isEmpty) {
      charPool.write(_lowercase);
      mustInclude.add(_randomChar(_lowercase));
    }

    final pool = charPool.toString();
    final random = Random.secure();

    // 确保长度不小于必须包含的字符数
    final effectiveLength = options.length < mustInclude.length
        ? mustInclude.length
        : options.length;

    // 先放必须字符，再随机补满剩余长度
    final remaining = effectiveLength - mustInclude.length;
    final chars = [
      ...mustInclude,
      ...List.generate(
        remaining,
        (_) => pool[random.nextInt(pool.length)],
      ),
    ];

    // Fisher-Yates 洗牌，消除位置偏差
    for (var i = chars.length - 1; i > 0; i--) {
      final j = random.nextInt(i + 1);
      final tmp = chars[i];
      chars[i] = chars[j];
      chars[j] = tmp;
    }

    return chars.join();
  }

  /// 评估密码强度
  static PasswordStrength evaluate(String password) {
    if (password.length < 8) return PasswordStrength.weak;
    if (isCommonPassword(password)) return PasswordStrength.weak;

    int score = 0;
    if (password.contains(RegExp(r'[a-z]'))) score++;
    if (password.contains(RegExp(r'[A-Z]'))) score++;
    if (password.contains(RegExp(r'[0-9]'))) score++;
    if (password.contains(RegExp(r'[^a-zA-Z0-9]'))) score++;

    if (password.length >= 20) score++;
    if (password.length >= 12) score++;

    if (score <= 2) return PasswordStrength.weak;
    if (score == 3) return PasswordStrength.fair;
    if (score == 4) return PasswordStrength.strong;
    return PasswordStrength.veryStrong;
  }

  /// 按熵评估助记词强度。
  ///
  /// [evaluate] 只看字符类别和长度，5 个小写单词就够“强”，实际只有约 44 bit。
  /// 常见密码换个大小写、把字母换成形近的数字或符号、前后加几位：`Passw0rd!`、
  /// `P@ssw0rd123`、`Qwerty2024!`。只看字符类别和长度的话它们都是“强”，实际上
  /// 都在字典攻击的前几千个里。
  static bool isCommonPassword(String password) {
    const leet = {
      '0': 'o', '1': 'i', '!': 'i', '|': 'i', '3': 'e', '4': 'a', '@': 'a',
      '5': 's', r'$': 's', '7': 't', '+': 't', '8': 'b', '9': 'g',
    };
    final lower = password.toLowerCase();
    // 两种读法：数字按形近字母读（p4ssw0rd），或者数字就是数字（qwerty123）
    final asLetters = lower.split('').map((c) => leet[c] ?? c).join();
    for (final base in _commonPasswordBases) {
      for (final candidate in [asLetters, lower]) {
        final at = candidate.indexOf(base);
        if (at < 0) continue;
        // 去掉常见词之后只剩一点点（四位年份加一个符号）才算
        final rest = candidate.length - base.length;
        if (rest <= 5) return true;
      }
    }
    // 整串只有一两种字符反复，或者是连续的键位/数字
    if (lower.split('').toSet().length <= 2) return true;
    return false;
  }

  static const _commonPasswordBases = [
    'password', 'passw0rd', 'qwerty', 'qwertyuiop', 'asdfgh', 'zxcvbn',
    '123456', '1234567890', '654321', '111111', '000000', 'abc123', 'abcdef',
    'iloveyou', 'letmein', 'welcome', 'admin', 'administrator', 'monkey',
    'dragon', 'sunshine', 'princess', 'football', 'baseball', 'master',
    'shadow', 'superman', 'batman', 'trustno1', 'whatever', 'starwars',
    'login', 'secret', 'changeme', 'default', 'hello', 'freedom',
    'woaini', 'aini1314', '5201314', '1qaz2wsx', 'qazwsx', '1q2w3e4r',
  ];

  static PasswordStrength evaluatePassphrase(int wordCount) =>
      strengthForBits(wordCount * (log(wordListSize) / ln2));

  static PasswordStrength strengthForBits(num bits) {
    // 熵是取整后显示给用户的，这里也取整，免得显示 80 bits 却按 79.9 算
    final rounded = bits.round();
    if (rounded < 40) return PasswordStrength.weak;
    if (rounded < 60) return PasswordStrength.fair;
    if (rounded < 80) return PasswordStrength.strong;
    return PasswordStrength.veryStrong;
  }

  static final _passphrasePattern =
      RegExp(r'^[a-z]+([-_. ])[a-z]+(?:\1[a-z]+)*$');

  /// 返回助记词的词数，不是助记词时返回 null。
  ///
  /// 看内容而不是当前模式：从历史记录取回的密码可能来自另一种模式或另一个分隔符。
  static int? passphraseWordCount(String password) {
    final separator = _passphrasePattern.firstMatch(password)?.group(1);
    return separator == null ? null : password.split(separator).length;
  }

  /// 估算生成器产出的密码有多少 bit 熵。
  ///
  /// 只适用于随机生成的密码：按出现过的字符类推算字符集大小，用户自己起的密码
  /// 远没有这么随机。
  static int estimateGeneratedBits(String pwd) {
    // 助记词的熵取决于词表大小和词数，和字符数无关
    final wordCount = passphraseWordCount(pwd);
    if (wordCount != null) {
      return (wordCount * log(_dictionarySizeFor(pwd)) / ln2).round();
    }

    int alphabet = 0;
    bool hasUpper = false, hasLower = false, hasDigit = false, hasSym = false;
    for (final code in pwd.codeUnits) {
      if (code >= 0x41 && code <= 0x5A) {
        hasUpper = true;
      } else if (code >= 0x61 && code <= 0x7A) {
        hasLower = true;
      } else if (code >= 0x30 && code <= 0x39) {
        hasDigit = true;
      } else {
        hasSym = true;
      }
    }
    if (hasUpper) alphabet += 26;
    if (hasLower) alphabet += 26;
    if (hasDigit) alphabet += 10;
    // 按生成器实际用的符号表算，不是可打印符号的总数（32）
    if (hasSym) alphabet += defaultSymbols.length;
    if (alphabet == 0) return 0;
    return (pwd.length * log(alphabet) / ln2).round();
  }

  /// 生成器产出的密码按熵评强度。[evaluate] 是给用户自己输入的密码用的，它数字符
  /// 类别：只开符号的 16 位随机密码有 75 bit，却只能得“弱”。
  static PasswordStrength evaluateGenerated(String password) =>
      strengthForBits(estimateGeneratedBits(password));

  static String _randomChar(String pool) {
    return pool[Random.secure().nextInt(pool.length)];
  }

  // ── Passphrase ─────────────────────────────────────────────────────

  /// 生成助记词密码（随机单词组合）
  static String generatePassphrase(PassphraseOptions options) {
    final random = Random.secure();
    final words = List.generate(
      options.wordCount,
      (_) => _wordList[random.nextInt(_wordList.length)],
    );
    return words.join(options.separator);
  }

  /// 助记词词表大小，用于计算熵
  static int get wordListSize => _wordList.length;

  static final _effWords = effLargeWordlist.toSet();
  static final _legacyWords = legacyPassphraseWordlist.toSet();

  /// 估算一个助记词是从多大的词表里抽的。
  ///
  /// 历史记录里可能有旧版本用 440 词表生成的助记词，只存了密码本身。只有每个词
  /// 都在 EFF 词表里、又不全在旧词表里，才按 EFF 词表算；其余一律按旧词表保守估算，
  /// 不高估。
  static int _dictionarySizeFor(String passphrase) {
    final separator = _passphrasePattern.firstMatch(passphrase)!.group(1)!;
    final words = passphrase.split(separator);
    final allEff = words.every(_effWords.contains);
    final allLegacy = words.every(_legacyWords.contains);
    return allEff && !allLegacy
        ? effLargeWordlist.length
        : legacyPassphraseWordlist.length;
  }

  // EFF 长词表，见 eff_wordlist.dart
  static const _wordList = effLargeWordlist;
}
