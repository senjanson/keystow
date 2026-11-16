import 'dart:math';

/// Passphrase 生成选项
class PassphraseOptions {
  final int wordCount;
  final String separator;

  // 词表只有几百个词，4 个词只有约 35 bit，属于弱密码，不能当默认值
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
      return (wordCount * log(wordListSize) / ln2).round();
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

  // 内置常用英文单词词表
  static const _wordList = [
    'able', 'acid', 'aged', 'also', 'arch', 'army', 'atom', 'aunt',
    'baby', 'back', 'ball', 'band', 'bank', 'base', 'bath', 'bear',
    'beat', 'bell', 'belt', 'bird', 'bite', 'blow', 'blue', 'boat',
    'bold', 'bolt', 'bond', 'book', 'boom', 'born', 'boss', 'bowl',
    'bulk', 'burn', 'byte', 'calm', 'camp', 'card', 'care', 'cart',
    'cave', 'cell', 'chip', 'city', 'clam', 'clay', 'clip', 'club',
    'coal', 'coat', 'code', 'coil', 'cold', 'cook', 'cool', 'copy',
    'cord', 'core', 'corn', 'cost', 'crew', 'crop', 'curl', 'cute',
    'dark', 'data', 'date', 'dawn', 'deal', 'dear', 'debt', 'deck',
    'deep', 'deer', 'deny', 'desk', 'diet', 'dirt', 'disk', 'dock',
    'door', 'dose', 'down', 'draw', 'drip', 'drop', 'drum', 'dual',
    'duke', 'dust', 'duty', 'each', 'earn', 'east', 'easy', 'edge',
    'epic', 'even', 'exam', 'face', 'fact', 'fail', 'fair', 'fall',
    'fame', 'farm', 'fast', 'fate', 'feel', 'feet', 'file', 'fill',
    'film', 'find', 'fire', 'fish', 'fist', 'flag', 'flat', 'flip',
    'flow', 'foam', 'fold', 'folk', 'food', 'foot', 'fork', 'form',
    'fort', 'free', 'fuel', 'full', 'fund', 'fury', 'fuse', 'gaze',
    'gear', 'glow', 'glue', 'goal', 'gold', 'golf', 'gone', 'good',
    'grab', 'gray', 'grid', 'grow', 'gust', 'half', 'hall', 'hand',
    'hang', 'hard', 'harm', 'hate', 'head', 'heat', 'heel', 'helm',
    'help', 'hide', 'high', 'hill', 'hint', 'hold', 'hole', 'holy',
    'home', 'hood', 'hook', 'hope', 'host', 'huge', 'hunt', 'hurt',
    'icon', 'idea', 'inch', 'iris', 'iron', 'isle', 'item', 'jack',
    'jest', 'join', 'joke', 'jump', 'just', 'keep', 'kick', 'kill',
    'kind', 'king', 'know', 'lack', 'lake', 'land', 'lane', 'last',
    'late', 'lead', 'leaf', 'lean', 'leap', 'left', 'lens', 'less',
    'life', 'lift', 'limb', 'lime', 'link', 'lion', 'list', 'live',
    'load', 'lock', 'loft', 'long', 'look', 'loop', 'lose', 'loss',
    'loud', 'love', 'luck', 'lung', 'lush', 'made', 'mail', 'main',
    'make', 'male', 'many', 'mark', 'mass', 'mast', 'meal', 'mean',
    'meet', 'melt', 'menu', 'mesh', 'mine', 'mint', 'miss', 'mist',
    'mode', 'mood', 'moon', 'more', 'moss', 'most', 'move', 'much',
    'myth', 'name', 'navy', 'near', 'neck', 'need', 'nest', 'next',
    'node', 'noon', 'nose', 'note', 'oath', 'once', 'open', 'oven',
    'over', 'pack', 'page', 'peak', 'peel', 'peer', 'plan', 'play',
    'plug', 'plus', 'pool', 'port', 'pose', 'post', 'pour', 'pull',
    'pump', 'pure', 'push', 'rack', 'raid', 'rail', 'rain', 'rake',
    'ramp', 'rare', 'rate', 'read', 'rear', 'reel', 'reef', 'rely',
    'rent', 'rest', 'rice', 'rich', 'ride', 'ring', 'risk', 'road',
    'rock', 'role', 'roll', 'roof', 'room', 'root', 'rope', 'rose',
    'rule', 'rush', 'rust', 'safe', 'sage', 'sail', 'salt', 'sand',
    'save', 'seal', 'seed', 'self', 'sell', 'send', 'shed', 'ship',
    'shot', 'show', 'shut', 'sign', 'silk', 'sing', 'sink', 'site',
    'size', 'skip', 'slam', 'slow', 'snap', 'snow', 'soap', 'sock',
    'soft', 'some', 'song', 'soon', 'sort', 'soul', 'soup', 'span',
    'star', 'stay', 'stem', 'step', 'such', 'suit', 'swim', 'tale',
    'talk', 'tall', 'tank', 'tape', 'task', 'team', 'tear', 'tell',
    'tent', 'term', 'test', 'text', 'tick', 'tide', 'till', 'time',
    'tire', 'toll', 'tone', 'tool', 'torn', 'tour', 'trap', 'tree',
    'trim', 'true', 'tube', 'tune', 'turf', 'turn', 'twin', 'type',
    'unit', 'upon', 'used', 'user', 'vain', 'vary', 'vast', 'view',
    'vine', 'void', 'vote', 'wade', 'wage', 'wake', 'walk', 'wall',
    'want', 'ward', 'warm', 'warp', 'wash', 'wave', 'weak', 'wear',
    'weed', 'week', 'well', 'went', 'west', 'wolf', 'wood', 'word',
    'work', 'worm', 'wrap', 'yard', 'year', 'your', 'zero', 'zone',
  ];
}
