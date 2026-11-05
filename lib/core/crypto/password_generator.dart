import 'dart:math';

/// Passphrase 生成选项
class PassphraseOptions {
  final int wordCount;
  final String separator;

  const PassphraseOptions({this.wordCount = 4, this.separator = '-'});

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
    this.customSymbols = r'!@#$%^&*()-_=+[]{}|;:,.<>?',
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
