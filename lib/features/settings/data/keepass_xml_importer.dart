import 'dart:convert';

import 'package:xml/xml.dart';

import '../../vault/domain/vault_item_model.dart';
import 'import_entry.dart';

/// KeePass 的“字段引用”：`{REF:P@I:46C9…}` 表示编号（UUID）是 46C9… 的条目的密码。
/// 几个条目共用一个密码时常这么写，原样导入的话密码栏里是一串引用，登录不了。
///
/// 只认按编号找的（KeePass 和 KeePassXC 自动生成的都是这种）。
class _References {
  static final _pattern = RegExp(
    r'\{REF:([TUPANI])@([TUPANIO]):([^{}]*)\}',
    caseSensitive: false,
  );

  /// 十六进制的编号 → 条目。
  final _entries = <String, XmlElement>{};

  void add(XmlElement entry) {
    final id = _hexId(entry);
    if (id != null) _entries[id] = entry;
  }

  static String? _hexId(XmlElement entry) {
    final raw = entry.getElement('UUID')?.innerText.trim() ?? '';
    try {
      final bytes = base64Decode(raw);
      if (bytes.isEmpty) return null;
      return [
        for (final b in bytes) b.toRadixString(16).padLeft(2, '0'),
      ].join();
    } on FormatException {
      return null;
    }
  }

  static bool pointsToPassword(String value) =>
      _pattern.allMatches(value).any((m) => m[1]!.toUpperCase() == 'P');

  /// 把 [value] 里的引用换成真正的内容。被引用的条目找不到、互相引用成环时抛
  /// [FormatException]。[seen] 是正在换的引用。
  String resolve(String value, [Set<String> seen = const {}]) =>
      value.replaceAllMapped(_pattern, (m) {
        final wanted = m[1]!.toUpperCase();
        final id = m[3]!.trim().toLowerCase();
        final entry = m[2]!.toUpperCase() == 'I' ? _entries[id] : null;
        final reference = '$wanted@$id';
        if (entry == null || seen.contains(reference)) {
          throw const FormatException('Unresolved KeePass field reference');
        }
        if (wanted == 'I') return id.toUpperCase();
        final key = switch (wanted) {
          'T' => 'Title',
          'U' => 'UserName',
          'P' => 'Password',
          'A' => 'URL',
          _ => 'Notes',
        };
        for (final s in entry.childElements) {
          if (s.name.local == 'String' &&
              s.getElement('Key')?.innerText == key) {
            return resolve(
              s.getElement('Value')?.innerText ?? '',
              {...seen, reference},
            );
          }
        }
        return '';
      });
}

/// KeePass 2 的 XML（「导出 → KeePass XML (2.x)」，以及 .kdbx 解密后的内容）。
///
/// 结构照 KeePass 的 `KDBX_XML.xsd` 和 KeePassXC 的 `KdbxXmlReader.cpp`：
/// `KeePassFile/Root/Group` 是根分组，分组可以嵌套，条目的字段都是 `String` 键值对。
class KeePassXmlExport {
  KeePassXmlExport._();

  /// [xml] 不是 KeePass 的 XML 时返回 null。
  static ImportBatch? tryParse(String xml) {
    final XmlDocument doc;
    try {
      doc = XmlDocument.parse(xml.startsWith('﻿') ? xml.substring(1) : xml);
    } on XmlException {
      return null;
    }
    if (doc.rootElement.name.local != 'KeePassFile') return null;
    return fromDocument(doc);
  }

  /// 受保护的值必须已经是明文（.kdbx 由 `KdbxFile.decrypt` 还原）。
  static ImportBatch fromDocument(XmlDocument doc) {
    final root = doc.rootElement;
    final meta = root.getElement('Meta');
    // 回收站里的条目是用户删掉的，不导入
    final recycleBin =
        meta?.getElement('RecycleBinEnabled')?.innerText.trim().toLowerCase() ==
                'false'
            ? null
            : _uuid(meta?.getElement('RecycleBinUUID'));

    final references = _References();
    final sources = <(XmlElement, String?)>[];
    void walk(XmlElement group, List<String> path) {
      if (recycleBin != null && _uuid(group.getElement('UUID')) == recycleBin) {
        return;
      }
      final folder = path.isEmpty ? null : path.join('/');
      for (final child in group.childElements) {
        if (child.name.local == 'Entry') sources.add((child, folder));
      }
      for (final child in group.childElements) {
        if (child.name.local == 'Group') {
          final name = child.getElement('Name')?.innerText.trim() ?? '';
          walk(child, [...path, if (name.isNotEmpty) name]);
        }
      }
    }

    // 根分组本身（通常叫 Root 或数据库名）不算分类，和 KeePassXC 的 CSV 导出一致
    final top = root.getElement('Root')?.getElement('Group');
    if (top != null) walk(top, const []);
    // 回收站里的条目自己不导入，但别的条目可以引用它
    for (final entry in top?.findAllElements('Entry') ?? const <XmlElement>[]) {
      if (entry.parentElement?.name.local != 'History') references.add(entry);
    }
    return ImportBatch.map(sources, (s) => _entry(s.$1, s.$2, references));
  }

  static String? _uuid(XmlElement? element) {
    final value = element?.innerText.trim() ?? '';
    // 全 0 的 UUID 表示“没有”
    if (value.isEmpty || value == 'AAAAAAAAAAAAAAAAAAAAAA==') return null;
    return value;
  }

  static ImportEntry? _entry(
    XmlElement entry,
    String? folder,
    _References references,
  ) {
    final strings = <String, ({String value, bool hidden})>{};
    for (final s in entry.childElements) {
      if (s.name.local != 'String') continue;
      final key = s.getElement('Key')?.innerText;
      final valueElement = s.getElement('Value');
      if (key == null || valueElement == null) continue;
      final hidden =
          valueElement.getAttribute('ProtectInMemory')?.toLowerCase() ==
                  'true' ||
              valueElement.getAttribute('Protected')?.toLowerCase() == 'true';
      final raw = valueElement.innerText;
      String value;
      try {
        value = references.resolve(raw);
      } on FormatException {
        // 备注里只是一段文字，换不了就原样留着；别的栏位换不了，导进来也用不了
        if (key != 'Notes') rethrow;
        value = raw;
      }
      strings[key] = (
        value: value,
        hidden: hidden || _References.pointsToPassword(raw),
      );
    }
    String? take(String key) => strings.remove(key)?.value;

    final title = importNonEmpty(take('Title'));
    final username = importNonEmpty(take('UserName'));
    final password = importSecret(take('Password'));
    final url = importNonEmpty(take('URL'));
    final notes = take('Notes');
    final totp = _takeTotp(strings);

    // KeePassXC 的附加网址存成 KP2A_URL、KP2A_URL_1……
    final moreUrls = <String>[];
    for (final key in strings.keys.toList()..sort()) {
      if (key.startsWith('KP2A_URL')) {
        if (importNonEmpty(strings.remove(key)!.value) case final u?) {
          moreUrls.add(u);
        }
      }
    }

    final tags = importNonEmpty(entry.getElement('Tags')?.innerText);
    final attachments = [
      for (final b in entry.childElements)
        if (b.name.local == 'Binary')
          if (importNonEmpty(b.getElement('Key')?.innerText) case final name?)
            name,
    ];
    final custom = [
      for (final e in strings.entries)
        if (e.value.value.isNotEmpty)
          CustomField(
              name: e.key, value: e.value.value, hidden: e.value.hidden),
      if (tags != null) CustomField(name: 'Tags', value: tags),
      // 附件存不下，至少留下名字，让用户知道原来有
      if (attachments.isNotEmpty)
        CustomField(name: 'Attachments', value: attachments.join('\n')),
    ];

    final urls = [if (url != null) url, ...moreUrls];
    final name =
        title ?? (urls.isEmpty ? null : importTitleFromUrl(urls.first));
    final history = _history(entry, password, references);
    final isLogin = username != null ||
        password != null ||
        urls.isNotEmpty ||
        totp != null ||
        // 安全备注里放不下旧密码
        history.isNotEmpty;
    if (!isLogin) {
      // 只有备注的条目是安全备注，和 Bitwarden 导入 KeePass 的做法一致
      if (importNonEmpty(notes) == null && custom.isEmpty) return null;
      return ImportEntry.note(
        name ?? '',
        SecureNoteData(notes: notes ?? '', customFields: custom),
        folder: folder,
      ).withSource(lostAttachment: attachments.isNotEmpty);
    }
    return ImportEntry.login(
      name ?? username ?? '',
      LoginData(
        urls: urls,
        username: username,
        password: password,
        totp: totp,
        notes: importNonEmpty(notes),
        customFields: custom,
        passwordHistory: history,
      ),
      folder: folder,
    ).withSource(lostAttachment: attachments.isNotEmpty);
  }

  /// 读出 TOTP 并从字段里拿掉；读不懂的保持原样留在自定义字段里。
  ///
  /// 认三种写法：KeePassXC 的 `otp`（otpauth URI）、旧版 KeePassXC 的
  /// `TOTP Seed` + `TOTP Settings`、KeePass 2.47 起内置的 `TimeOtp-*`。
  static String? _takeTotp(Map<String, ({String value, bool hidden})> strings) {
    final otp = importNonEmpty(strings['otp']?.value);
    if (otp != null && otp.toLowerCase().startsWith('otpauth://')) {
      strings.remove('otp');
      return otp;
    }

    final seed = importNonEmpty(strings['TOTP Seed']?.value);
    if (seed != null) {
      final settings =
          (strings['TOTP Settings']?.value ?? '').trim().split(';');
      final period = int.tryParse(settings.first) ?? 30;
      final digitsText = settings.length > 1 ? settings[1].trim() : '6';
      // "S" 是 Steam 的 5 位字母验证码，这里生成不了，原样留着
      if (digitsText.toUpperCase() == 'S') return null;
      final digits = int.tryParse(digitsText) ?? 6;
      strings.remove('TOTP Seed');
      strings.remove('TOTP Settings');
      return _otpauth(
          seed.replaceAll(' ', '').toUpperCase(), digits, period, 'SHA1');
    }

    final secrets = [
      for (final key in const [
        'TimeOtp-Secret',
        'TimeOtp-Secret-Hex',
        'TimeOtp-Secret-Base32',
        'TimeOtp-Secret-Base64',
      ])
        if (importNonEmpty(strings[key]?.value) != null) key,
    ];
    // KeePass 要求密钥字段恰好一个，多了说明数据不对，不去猜
    if (secrets.length != 1) return null;
    final raw = strings[secrets.single]!.value.trim();
    final List<int> secretBytes;
    try {
      secretBytes = switch (secrets.single) {
        'TimeOtp-Secret' => utf8.encode(raw),
        'TimeOtp-Secret-Hex' => [
            for (final m in RegExp('[0-9a-fA-F]{2}')
                .allMatches(raw.replaceAll(RegExp(r'\s'), '')))
              int.parse(m.group(0)!, radix: 16),
          ],
        'TimeOtp-Secret-Base64' => base64Decode(raw),
        _ => const [],
      };
    } on FormatException {
      return null;
    }
    final base32 = secrets.single == 'TimeOtp-Secret-Base32'
        ? raw.replaceAll(RegExp(r'\s'), '').toUpperCase()
        : _base32(secretBytes);
    if (base32.isEmpty) return null;
    final algorithm = switch (
        (strings['TimeOtp-Algorithm']?.value ?? '').trim().toUpperCase()) {
      '' || 'HMAC-SHA-1' => 'SHA1',
      'HMAC-SHA-256' => 'SHA256',
      'HMAC-SHA-512' => 'SHA512',
      _ => null,
    };
    if (algorithm == null) return null;
    final digits =
        int.tryParse(strings['TimeOtp-Length']?.value.trim() ?? '') ?? 6;
    final period =
        int.tryParse(strings['TimeOtp-Period']?.value.trim() ?? '') ?? 30;
    for (final key in [
      ...secrets,
      'TimeOtp-Length',
      'TimeOtp-Period',
      'TimeOtp-Algorithm',
    ]) {
      strings.remove(key);
    }
    return _otpauth(base32, digits, period, algorithm);
  }

  static String _otpauth(
      String secret, int digits, int period, String algorithm) {
    // 默认参数时只存密钥，和手动输入的一样
    if (digits == 6 && period == 30 && algorithm == 'SHA1') return secret;
    return 'otpauth://totp/?secret=$secret&digits=$digits&period=$period'
        '&algorithm=$algorithm';
  }

  static String _base32(List<int> bytes) {
    const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
    final out = StringBuffer();
    var buffer = 0;
    var bits = 0;
    for (final b in bytes) {
      buffer = (buffer << 8) | b;
      bits += 8;
      while (bits >= 5) {
        out.write(alphabet[(buffer >> (bits - 5)) & 31]);
        bits -= 5;
      }
      buffer &= (1 << bits) - 1;
    }
    if (bits > 0) out.write(alphabet[(buffer << (5 - bits)) & 31]);
    return out.toString();
  }

  /// 历史版本里和当前不同的密码，时间取那个版本的最后修改时间。
  static List<PasswordHistoryEntry> _history(
    XmlElement entry,
    String? current,
    _References references,
  ) {
    final history = entry.getElement('History');
    if (history == null) return const [];
    final result = <PasswordHistoryEntry>[];
    final seen = <String>{if (current != null) current};
    for (final old in history.childElements.toList().reversed) {
      if (old.name.local != 'Entry') continue;
      String? password;
      for (final s in old.childElements) {
        if (s.name.local == 'String' &&
            s.getElement('Key')?.innerText == 'Password') {
          password = s.getElement('Value')?.innerText;
        }
      }
      if (password == null) continue;
      try {
        password = references.resolve(password);
      } on FormatException {
        // 引用的条目已经没了，这个旧密码本来就找不回来
        continue;
      }
      if (password.isEmpty || !seen.add(password)) continue;
      final changedAt = _time(
        old.getElement('Times')?.getElement('LastModificationTime')?.innerText,
      );
      if (changedAt == null) continue;
      result.add(PasswordHistoryEntry(
        password: password,
        changedAt: changedAt.millisecondsSinceEpoch,
      ));
    }
    result.sort((a, b) => b.changedAt.compareTo(a.changedAt));
    return result.take(kPasswordHistoryLimit).toList();
  }

  /// 时间有两种写法：ISO 8601（KDBX 3 和 KeePass 的 XML 导出），或者 KDBX 4 的
  /// base64（从 0001-01-01 起的秒数，64 位小端）。
  static DateTime? _time(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) return null;
    final iso = DateTime.tryParse(value);
    if (iso != null) return iso;
    try {
      final bytes = base64Decode(value);
      if (bytes.length != 8) return null;
      var seconds = 0;
      for (int i = 7; i >= 0; i--) {
        seconds = (seconds << 8) | bytes[i];
      }
      return DateTime.utc(1).add(Duration(seconds: seconds));
    } on FormatException {
      return null;
    }
  }
}
