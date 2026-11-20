import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:xml/xml.dart';

import 'import_entry.dart';

const _sig1 = 0x9AA2D903;
const _sig2 = 0xB54BFB67;

/// KeePass 1.x 的 .kdb，格式完全不同，不支持。
const _sig2KeePass1 = 0xB54BFB65;

const _cipherAes256 = '31c1f2e6bf714350be5805216afc5aff';
const _cipherChaCha20 = 'd6038a2b8b6f4cb5a524339a31dbb59a';
const _cipherTwofish = 'ad68f29f576f4bb9a36ad47af965346c';

const _kdfAes = 'c9d9f39a628a4460bf740d08c18a4fea';

/// KeePassXC 给 KDBX 3.1 的 AES-KDF 另起的 UUID，算法相同。
const _kdfAesKdbx3 = '7c02bb8279a74ac0927d114a00648238';
const _kdfArgon2d = 'ef636ddf8c29444b91f7a9a403e30a0c';
const _kdfArgon2id = '9e298b1956db4773b23dfc3ec6f0a1e6';

/// Argon2 要的内存超过这个数时不去算：手机上会被系统直接杀掉，比报错更糟。
const _maxArgon2Memory = 1024 * 1024 * 1024;

/// 文件开头是 KeePass 的签名（.kdbx，或者 KeePass 1.x 的 .kdb）。
bool isKeePassDatabase(List<int> bytes) =>
    bytes.length >= 8 &&
    _u32(bytes, 0) == _sig1 &&
    (_u32(bytes, 4) == _sig2 || _u32(bytes, 4) == _sig2KeePass1);

int _u32(List<int> b, int o) =>
    b[o] | (b[o + 1] << 8) | (b[o + 2] << 16) | (b[o + 3] << 24);

String _hex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

/// .kdbx（KDBX 3.1 和 4.x）的读取：解析外层头、派生密钥、解密，得到里面的 XML。
///
/// 格式照 KeePassXC 的 `src/format/Kdbx3Reader.cpp`、`Kdbx4Reader.cpp` 和
/// keepass.info 上的 KDBX 4 说明。支持 AES-256 和 ChaCha20 加密，AES-KDF、
/// Argon2d、Argon2id 三种 KDF，主密码加可选的密钥文件。
class KdbxFile {
  final Uint8List _bytes;
  final int major;
  final int minor;
  final String _cipher;
  final bool _gzip;
  final Uint8List _masterSeed;
  final Uint8List _iv;
  final _Kdf _kdf;

  /// 外层头的原始字节（含签名），KDBX 4 用来校验头的 SHA-256 和 HMAC。
  final int _headerEnd;

  // 只有 KDBX 3.x 有的字段
  final Uint8List? _streamStartBytes;
  final Uint8List? _protectedStreamKey;
  final int? _innerRandomStreamId;

  KdbxFile._(
    this._bytes, {
    required this.major,
    required this.minor,
    required String cipher,
    required bool gzip,
    required Uint8List masterSeed,
    required Uint8List iv,
    required _Kdf kdf,
    required int headerEnd,
    Uint8List? streamStartBytes,
    Uint8List? protectedStreamKey,
    int? innerRandomStreamId,
  })  : _cipher = cipher,
        _gzip = gzip,
        _masterSeed = masterSeed,
        _iv = iv,
        _kdf = kdf,
        _headerEnd = headerEnd,
        _streamStartBytes = streamStartBytes,
        _protectedStreamKey = protectedStreamKey,
        _innerRandomStreamId = innerRandomStreamId;

  /// 只读外层头，不需要密码。版本、加密算法或 KDF 不支持时抛
  /// [UnsupportedImportFileException]，在让用户输密码之前就能告诉他；头损坏时抛
  /// [FormatException]。
  static KdbxFile parseHeader(Uint8List bytes) {
    if (!isKeePassDatabase(bytes)) {
      throw const FormatException('Not a KeePass database');
    }
    if (_u32(bytes, 4) == _sig2KeePass1) {
      throw const UnsupportedImportFileException('KeePass 1.x (.kdb)');
    }
    if (bytes.length < 12) throw const FormatException('Truncated header');
    final view = ByteData.sublistView(bytes);
    final minor = view.getUint16(8, Endian.little);
    final major = view.getUint16(10, Endian.little);
    // 4.0 之前的版本（KeePass 2.20 之前写的 2.x、3.0、3.1）都是同一种结构
    if (major < 2 || major > 4) {
      throw UnsupportedImportFileException('KDBX $major.$minor');
    }

    final fields = <int, Uint8List>{};
    var pos = 12;
    while (true) {
      final lengthSize = major >= 4 ? 4 : 2;
      if (pos + 1 + lengthSize > bytes.length) {
        throw const FormatException('Truncated header');
      }
      final id = bytes[pos];
      final length = major >= 4
          ? view.getUint32(pos + 1, Endian.little)
          : view.getUint16(pos + 1, Endian.little);
      pos += 1 + lengthSize;
      if (pos + length > bytes.length) {
        throw const FormatException('Truncated header');
      }
      final value = Uint8List.sublistView(bytes, pos, pos + length);
      pos += length;
      if (id == 0) break;
      fields[id] = value;
    }

    Uint8List need(int id) =>
        fields[id] ?? (throw FormatException('Missing header field $id'));

    final cipher = _hex(need(2));
    if (cipher == _cipherTwofish) {
      throw const UnsupportedImportFileException('Twofish');
    }
    if (cipher != _cipherAes256 && cipher != _cipherChaCha20) {
      throw const UnsupportedImportFileException('KDBX cipher');
    }
    final compression = need(3);
    if (compression.length != 4) throw const FormatException('Bad compression');
    final compressionFlag = _u32(compression, 0);
    if (compressionFlag > 1) {
      throw const UnsupportedImportFileException('KDBX compression');
    }
    final masterSeed = need(4);
    if (masterSeed.length != 32) throw const FormatException('Bad master seed');
    final iv = need(7);
    if (iv.length != (cipher == _cipherChaCha20 ? 12 : 16)) {
      throw const FormatException('Bad encryption IV');
    }

    if (major < 4) {
      final rounds = need(6);
      final streamId = need(10);
      if (rounds.length != 8 || streamId.length != 4) {
        throw const FormatException('Bad KDBX 3 header');
      }
      final innerId = _u32(streamId, 0);
      _checkInnerStream(innerId);
      return KdbxFile._(
        bytes,
        major: major,
        minor: minor,
        cipher: cipher,
        gzip: compressionFlag == 1,
        masterSeed: masterSeed,
        iv: iv,
        kdf: _AesKdf(
          need(5),
          ByteData.sublistView(rounds).getUint64(0, Endian.little),
        ),
        headerEnd: pos,
        streamStartBytes: need(9),
        protectedStreamKey: need(8),
        innerRandomStreamId: innerId,
      );
    }

    return KdbxFile._(
      bytes,
      major: major,
      minor: minor,
      cipher: cipher,
      gzip: compressionFlag == 1,
      masterSeed: masterSeed,
      iv: iv,
      kdf: _Kdf.fromParameters(_readVariantDictionary(need(11))),
      headerEnd: pos,
    );
  }

  static void _checkInnerStream(int id) {
    // 1 是早就弃用的 ArcFour，KeePass 2.x 和 KeePassXC 都不再写
    if (id != 2 && id != 3) {
      throw UnsupportedImportFileException('KDBX inner stream $id');
    }
  }

  /// 用主密码和可选的密钥文件解开，返回明文 XML：受保护的值已经还原成明文，
  /// 去掉了 `Protected` 属性，改标 `ProtectInMemory="True"`，和 KeePass 自己的
  /// 「导出为 XML」一样。密码或密钥文件不对时抛 [ImportWrongPasswordException]。
  ///
  /// 派生密钥要几秒，调用方应放在后台 isolate 里跑。
  Future<XmlDocument> decrypt(String password, {List<int>? keyFile}) async {
    final keyFileHash = keyFile == null ? null : await keyFileKey(keyFile);
    for (final composite in await _compositeCandidates(password, keyFileHash)) {
      final transformed = await _kdf.transform(composite);
      final result = major >= 4
          ? await _openKdbx4(transformed)
          : await _openKdbx3(transformed);
      if (result != null) return result;
    }
    throw const ImportWrongPasswordException();
  }

  /// 复合密钥：密码的 SHA-256 和密钥文件的 32 字节依次拼起来再做 SHA-256。
  ///
  /// 密码框留空时，数据库可能没有设密码（只用密钥文件），也可能设的就是空密码，
  /// 两种都试，和 KeePassXC 解锁时的做法一样。
  static Future<List<List<int>>> _compositeCandidates(
    String password,
    List<int>? keyFileHash,
  ) async {
    Future<List<int>> composite(bool withPassword) async {
      final parts = <int>[
        if (withPassword) ...(await _sha256(utf8.encode(password))),
        ...?keyFileHash,
      ];
      return _sha256(parts);
    }

    return [
      if (password.isEmpty && keyFileHash != null) await composite(false),
      await composite(true),
    ];
  }

  Future<Uint8List> _masterKey(List<int> transformed) =>
      _sha256([..._masterSeed, ...transformed]);

  // ── KDBX 3.x ──────────────────────────────────────────────────────

  Future<XmlDocument?> _openKdbx3(List<int> transformed) async {
    final key = await _masterKey(transformed);
    final Uint8List plain;
    try {
      plain = await _decryptPayload(
        Uint8List.sublistView(_bytes, _headerEnd),
        key,
      );
    } on SecretBoxPaddingError {
      // 密钥不对时 CBC 的填充几乎一定是乱的
      return null;
    }
    final start = _streamStartBytes!;
    if (plain.length < start.length) return null;
    for (int i = 0; i < start.length; i++) {
      if (plain[i] != start[i]) return null;
    }
    var payload = await _readHashedBlocks(
      Uint8List.sublistView(plain, start.length),
    );
    if (_gzip) payload = _gunzip(payload);
    final doc = _parseXml(payload);
    await _unprotect(
      doc,
      await _InnerStream.create(_innerRandomStreamId!, _protectedStreamKey!),
    );
    return doc;
  }

  /// HashedBlockStream：每块是 序号(u32) + SHA-256(32) + 长度(i32) + 数据，长度为 0 的块结束。
  static Future<Uint8List> _readHashedBlocks(Uint8List data) async {
    final out = BytesBuilder(copy: false);
    final view = ByteData.sublistView(data);
    var pos = 0;
    var index = 0;
    while (true) {
      if (pos + 40 > data.length) {
        throw const FormatException('Truncated block');
      }
      if (view.getUint32(pos, Endian.little) != index) {
        throw const FormatException('Bad block index');
      }
      final hash = Uint8List.sublistView(data, pos + 4, pos + 36);
      final size = view.getInt32(pos + 36, Endian.little);
      pos += 40;
      if (size == 0) {
        if (hash.any((b) => b != 0)) {
          throw const FormatException('Bad end block');
        }
        break;
      }
      if (size < 0 || pos + size > data.length) {
        throw const FormatException('Truncated block');
      }
      final block = Uint8List.sublistView(data, pos, pos + size);
      if (!_equals(await _sha256(block), hash)) {
        throw const FormatException('Block hash mismatch');
      }
      out.add(block);
      pos += size;
      index++;
    }
    return out.takeBytes();
  }

  // ── KDBX 4.x ──────────────────────────────────────────────────────

  Future<XmlDocument?> _openKdbx4(List<int> transformed) async {
    final header = Uint8List.sublistView(_bytes, 0, _headerEnd);
    if (_bytes.length < _headerEnd + 64) {
      throw const FormatException('Truncated file');
    }
    final storedHash =
        Uint8List.sublistView(_bytes, _headerEnd, _headerEnd + 32);
    final storedHmac =
        Uint8List.sublistView(_bytes, _headerEnd + 32, _headerEnd + 64);
    // 头的 SHA-256 不需要密钥，对不上说明文件坏了，不是密码的问题
    if (!_equals(await _sha256(header), storedHash)) {
      throw const FormatException('Header hash mismatch');
    }

    final hmacKey = await _sha512([..._masterSeed, ...transformed, 1]);
    if (!_equals(await _blockHmac(hmacKey, -1, header), storedHmac)) {
      return null;
    }

    final encrypted = await _readHmacBlocks(
      Uint8List.sublistView(_bytes, _headerEnd + 64),
      hmacKey,
    );
    var payload =
        await _decryptPayload(encrypted, await _masterKey(transformed));
    if (_gzip) payload = _gunzip(payload);

    // 内层头：类型(u8) + 长度(u32) + 数据；1 是内层流算法，2 是它的密钥，3 是附件
    final view = ByteData.sublistView(payload);
    var pos = 0;
    int? streamId;
    Uint8List? streamKey;
    while (true) {
      if (pos + 5 > payload.length) {
        throw const FormatException('Truncated inner header');
      }
      final id = payload[pos];
      final length = view.getUint32(pos + 1, Endian.little);
      pos += 5;
      if (pos + length > payload.length) {
        throw const FormatException('Truncated inner header');
      }
      final value = Uint8List.sublistView(payload, pos, pos + length);
      pos += length;
      if (id == 0) break;
      if (id == 1 && length == 4) streamId = _u32(value, 0);
      if (id == 2) streamKey = value;
    }
    if (streamId == null || streamKey == null) {
      throw const FormatException('Missing inner stream');
    }
    _checkInnerStream(streamId);

    final doc = _parseXml(Uint8List.sublistView(payload, pos));
    await _unprotect(doc, await _InnerStream.create(streamId, streamKey));
    return doc;
  }

  /// 每块 HMAC 的密钥是 SHA-512(块序号(u64) || hmacKey)，内容是 块序号 || 长度(i32) || 数据。
  /// 头的 HMAC 用的块序号是 UINT64_MAX（这里传 -1，按 64 位补码写出来就是它），
  /// 内容只有头本身（[isBlock] 为 false）。
  static Future<Uint8List> _blockHmac(
    List<int> hmacKey,
    int index,
    List<int> data, {
    bool isBlock = false,
  }) async {
    final indexBytes = Uint8List(8)
      ..buffer.asByteData().setInt64(0, index, Endian.little);
    final blockKey = await _sha512([...indexBytes, ...hmacKey]);
    final lengthBytes = Uint8List(4)
      ..buffer.asByteData().setInt32(0, data.length, Endian.little);
    final mac = await const DartHmac(DartSha256()).calculateMac(
      [if (isBlock) ...indexBytes, if (isBlock) ...lengthBytes, ...data],
      secretKey: SecretKey(blockKey),
    );
    return Uint8List.fromList(mac.bytes);
  }

  /// HmacBlockStream：每块是 HMAC(32) + 长度(i32) + 数据，长度为 0 的块结束。
  static Future<Uint8List> _readHmacBlocks(
    Uint8List data,
    List<int> hmacKey,
  ) async {
    final out = BytesBuilder(copy: false);
    final view = ByteData.sublistView(data);
    var pos = 0;
    var index = 0;
    while (true) {
      if (pos + 36 > data.length) {
        throw const FormatException('Truncated block');
      }
      final mac = Uint8List.sublistView(data, pos, pos + 32);
      final size = view.getInt32(pos + 32, Endian.little);
      pos += 36;
      if (size < 0 || pos + size > data.length) {
        throw const FormatException('Truncated block');
      }
      final block = Uint8List.sublistView(data, pos, pos + size);
      final expected = await _blockHmac(hmacKey, index, block, isBlock: true);
      if (!_equals(expected, mac)) {
        throw const FormatException('Block HMAC mismatch');
      }
      if (size == 0) break;
      out.add(block);
      pos += size;
      index++;
    }
    return out.takeBytes();
  }

  // ── 共用 ──────────────────────────────────────────────────────────

  Future<Uint8List> _decryptPayload(Uint8List data, List<int> key) async {
    // 长度不对说明文件被截断了；不先查的话 cryptography 抛的是 ArgumentError
    if (_cipher == _cipherAes256 && (data.isEmpty || data.length % 16 != 0)) {
      throw const FormatException('Truncated payload');
    }
    final box = SecretBox(data, nonce: _iv, mac: Mac.empty);
    final secretKey = SecretKey(key);
    final List<int> plain = _cipher == _cipherChaCha20
        ? await DartChacha20(macAlgorithm: MacAlgorithm.empty)
            .decrypt(box, secretKey: secretKey)
        : await DartAesCbc.with256bits(macAlgorithm: MacAlgorithm.empty)
            .decrypt(box, secretKey: secretKey);
    return plain is Uint8List ? plain : Uint8List.fromList(plain);
  }

  static Uint8List _gunzip(Uint8List data) =>
      Uint8List.fromList(const GZipDecoder().decodeBytes(data, verify: true));

  static XmlDocument _parseXml(Uint8List bytes) {
    var text = utf8.decode(bytes);
    if (text.startsWith('﻿')) text = text.substring(1);
    return XmlDocument.parse(text);
  }

  /// 按文档顺序把每个 `Protected="True"` 的值和内层流的密钥流异或，还原成明文。
  /// 历史版本里的值、KDBX 3 放在 Meta 里的附件也要按顺序消耗密钥流，否则后面全错位。
  static Future<void> _unprotect(XmlDocument doc, _InnerStream stream) async {
    final elements = [
      for (final e in doc.descendantElements)
        if (e.getAttribute('Protected')?.toLowerCase() == 'true') e,
    ];
    final values = [
      for (final e in elements)
        base64Decode(e.innerText.replaceAll(RegExp(r'\s'), '')),
    ];
    final keyStream =
        await stream.keyStream(values.fold<int>(0, (n, v) => n + v.length));
    var offset = 0;
    for (int i = 0; i < elements.length; i++) {
      final value = values[i];
      for (int j = 0; j < value.length; j++) {
        value[j] ^= keyStream[offset + j];
      }
      offset += value.length;
      final element = elements[i];
      // 只有字符串值要还原；附件不导入，消耗掉密钥流就行
      if (element.name.local != 'Value') continue;
      element.innerText = utf8.decode(value);
      element.removeAttribute('Protected');
      element.setAttribute('ProtectInMemory', 'True');
    }
  }

  /// 密钥文件换成 32 字节。规则照 KeePassXC 的 `FileKey::load`：
  /// XML（1.0 版是 base64，2.0 版是十六进制并带校验）、恰好 32 字节的原始数据、
  /// 恰好 64 个十六进制字符，其余任何文件都取整个文件的 SHA-256。
  static Future<List<int>> keyFileKey(List<int> bytes) async {
    final xmlKey = _xmlKeyFile(bytes);
    if (xmlKey != null) {
      if (xmlKey.$2 != null) {
        final hash = await _sha256(xmlKey.$1);
        if (_hex(hash.sublist(0, 4)) != xmlKey.$2) {
          throw const FormatException('Key file hash mismatch');
        }
      }
      return xmlKey.$1;
    }
    if (bytes.length == 32) return bytes;
    if (bytes.length == 64) {
      final text = String.fromCharCodes(bytes);
      if (RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(text)) return _fromHex(text);
    }
    return _sha256(bytes);
  }

  /// 是 KeePass 的 XML 密钥文件时返回（密钥, 2.0 版的校验值），否则返回 null。
  static (List<int>, String?)? _xmlKeyFile(List<int> bytes) {
    final XmlDocument doc;
    try {
      var text = utf8.decode(bytes);
      if (text.startsWith('﻿')) text = text.substring(1);
      if (!text.trimLeft().startsWith('<')) return null;
      doc = XmlDocument.parse(text);
    } on FormatException {
      return null;
    } on XmlException {
      return null;
    }
    final root = doc.rootElement;
    if (root.name.local != 'KeyFile') return null;
    final version =
        root.getElement('Meta')?.getElement('Version')?.innerText.trim() ?? '';
    final data = root.getElement('Key')?.getElement('Data');
    if (data == null) return null;
    final text = data.innerText.replaceAll(RegExp(r'\s'), '');
    if (version.startsWith('2.')) {
      if (!RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(text)) {
        throw const FormatException('Bad key file data');
      }
      return (_fromHex(text), data.getAttribute('Hash')?.trim().toLowerCase());
    }
    if (version.startsWith('1.')) return (base64Decode(text), null);
    throw const UnsupportedImportFileException('Key file version');
  }

  static List<int> _fromHex(String hex) => [
        for (int i = 0; i < hex.length; i += 2)
          int.parse(hex.substring(i, i + 2), radix: 16),
      ];
}

Future<Uint8List> _sha256(List<int> data) async =>
    Uint8List.fromList((await const DartSha256().hash(data)).bytes);

Future<Uint8List> _sha512(List<int> data) async =>
    Uint8List.fromList((await const DartSha512().hash(data)).bytes);

bool _equals(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (int i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}

/// KDBX 4 的 VariantDictionary：版本(u16)，然后每项是 类型(u8) + 名字长度(i32) + 名字 +
/// 值长度(i32) + 值，类型 0 结束。
Map<String, Object> _readVariantDictionary(Uint8List data) {
  final view = ByteData.sublistView(data);
  if (data.length < 2 || data[1] != 1) {
    throw const UnsupportedImportFileException('KDBX KDF parameters');
  }
  final result = <String, Object>{};
  var pos = 2;
  while (true) {
    if (pos >= data.length) {
      throw const FormatException('Truncated KDF parameters');
    }
    final type = data[pos++];
    if (type == 0) break;
    if (pos + 4 > data.length) {
      throw const FormatException('Truncated KDF parameters');
    }
    final nameLength = view.getInt32(pos, Endian.little);
    pos += 4;
    if (nameLength < 0 || pos + nameLength + 4 > data.length) {
      throw const FormatException('Truncated KDF parameters');
    }
    final name =
        utf8.decode(Uint8List.sublistView(data, pos, pos + nameLength));
    pos += nameLength;
    final valueLength = view.getInt32(pos, Endian.little);
    pos += 4;
    if (valueLength < 0 || pos + valueLength > data.length) {
      throw const FormatException('Truncated KDF parameters');
    }
    final value = Uint8List.sublistView(data, pos, pos + valueLength);
    pos += valueLength;
    final v = ByteData.sublistView(value);
    result[name] = switch (type) {
      0x04 when valueLength == 4 => v.getUint32(0, Endian.little),
      0x05 when valueLength == 8 => v.getUint64(0, Endian.little),
      0x08 when valueLength == 1 => value[0] != 0,
      0x0C when valueLength == 4 => v.getInt32(0, Endian.little),
      0x0D when valueLength == 8 => v.getInt64(0, Endian.little),
      0x18 => utf8.decode(value),
      0x42 => Uint8List.fromList(value),
      _ => throw const FormatException('Bad KDF parameter'),
    };
  }
  return result;
}

sealed class _Kdf {
  const _Kdf();

  Future<List<int>> transform(List<int> compositeKey);

  static _Kdf fromParameters(Map<String, Object> p) {
    final uuid = p[r'$UUID'];
    if (uuid is! Uint8List) throw const FormatException('Missing KDF UUID');
    int number(String key) => switch (p[key]) {
          int v => v,
          _ => throw FormatException('Missing KDF parameter $key'),
        };
    Uint8List bytes(String key) => switch (p[key]) {
          Uint8List v => v,
          _ => throw FormatException('Missing KDF parameter $key'),
        };
    Uint8List? optional(String key) =>
        p[key] is Uint8List ? p[key] as Uint8List : null;

    switch (_hex(uuid)) {
      case _kdfAes:
      case _kdfAesKdbx3:
        return _AesKdf(bytes('S'), number('R'));
      case _kdfArgon2d:
      case _kdfArgon2id:
        final memory = number('M');
        if (memory > _maxArgon2Memory) {
          throw UnsupportedImportFileException(
            'Argon2 ${memory ~/ (1024 * 1024)} MiB',
          );
        }
        return _Argon2Kdf(
          id: _hex(uuid) == _kdfArgon2id,
          salt: bytes('S'),
          parallelism: number('P'),
          memoryKiB: memory ~/ 1024,
          iterations: number('I'),
          version: number('V'),
          secret: optional('K'),
          associatedData: optional('A'),
        );
      default:
        throw const UnsupportedImportFileException('KDBX KDF');
    }
  }
}

/// AES-KDF：复合密钥的前后两个 16 字节各用 [seed] 做 [rounds] 次 AES-256-ECB，
/// 结果再做一次 SHA-256。
class _AesKdf extends _Kdf {
  final Uint8List seed;
  final int rounds;

  const _AesKdf(this.seed, this.rounds);

  /// 一次交给 AES 的块数，1 MiB，几千万轮也不会一次占很多内存。
  static const _chunkBlocks = 65536;

  @override
  Future<List<int>> transform(List<int> compositeKey) async {
    if (seed.length != 32) throw const FormatException('Bad AES-KDF seed');
    final aes = DartAesCbc.with256bits(
      macAlgorithm: MacAlgorithm.empty,
      paddingAlgorithm: PaddingAlgorithm.zero,
    );
    final key = SecretKey(seed);
    final zeros = Uint8List(min(rounds, _chunkBlocks) * 16);
    final result = <int>[];
    for (final half in [
      compositeKey.sublist(0, 16),
      compositeKey.sublist(16, 32)
    ]) {
      // CBC 下明文全为 0 时 C[i] = E(C[i-1])，IV 当成上一块，就是连续做 ECB；
      // 比一块一块调 ECB 快得多
      var block = half;
      var remaining = rounds;
      while (remaining > 0) {
        final n = min(remaining, _chunkBlocks);
        final box = await aes.encrypt(
          n == _chunkBlocks ? zeros : Uint8List.sublistView(zeros, 0, n * 16),
          secretKey: key,
          nonce: block,
        );
        block = box.cipherText.sublist((n - 1) * 16, n * 16);
        remaining -= n;
      }
      result.addAll(block);
    }
    return _sha256(result);
  }
}

class _Argon2Kdf extends _Kdf {
  final bool id;
  final Uint8List salt;
  final int parallelism;
  final int memoryKiB;
  final int iterations;
  final int version;
  final Uint8List? secret;
  final Uint8List? associatedData;

  const _Argon2Kdf({
    required this.id,
    required this.salt,
    required this.parallelism,
    required this.memoryKiB,
    required this.iterations,
    required this.version,
    this.secret,
    this.associatedData,
  });

  @override
  Future<List<int>> transform(List<int> compositeKey) async {
    if (parallelism < 1 || iterations < 1 || memoryKiB < 8 * parallelism) {
      throw const FormatException('Bad Argon2 parameters');
    }
    // cryptography 的 Argon2 只实现了 1.3 版（0x13），KeePass 和 KeePassXC 也只写这一版
    if (version != 0x13) {
      throw UnsupportedImportFileException('Argon2 version $version');
    }
    final state = DartArgon2State(
      mode: id ? DartArgon2Mode.argon2id : DartArgon2Mode.argon2d,
      parallelism: parallelism,
      memory: memoryKiB,
      iterations: iterations,
      hashLength: 32,
      version: version,
    );
    try {
      return await state.deriveKeyBytes(
        password: compositeKey,
        nonce: salt,
        optionalSecret: secret ?? const [],
        associatedData: associatedData ?? const [],
      );
    } finally {
      state.tryReleaseMemory();
    }
  }
}

/// 保护字段用的内层流：2 是 Salsa20，3 是 ChaCha20。
class _InnerStream {
  final int id;
  final List<int> key;
  final List<int> nonce;

  const _InnerStream._(this.id, this.key, this.nonce);

  static Future<_InnerStream> create(int id, List<int> streamKey) async {
    if (id == 2) {
      // Salsa20 的密钥是流密钥的 SHA-256，nonce 是固定的
      return _InnerStream._(
        id,
        await _sha256(streamKey),
        const [0xE8, 0x30, 0x09, 0x4B, 0x97, 0x20, 0x5D, 0x2A],
      );
    }
    // ChaCha20：SHA-512 的前 32 字节是密钥，接着 12 字节是 nonce
    final hash = await _sha512(streamKey);
    return _InnerStream._(id, hash.sublist(0, 32), hash.sublist(32, 44));
  }

  Future<Uint8List> keyStream(int length) async {
    if (id == 2) return _salsa20KeyStream(key, nonce, length);
    final box = await DartChacha20(macAlgorithm: MacAlgorithm.empty).encrypt(
      Uint8List(length),
      secretKey: SecretKey(key),
      nonce: nonce,
    );
    return Uint8List.fromList(box.cipherText);
  }
}

/// Salsa20/20 的密钥流（32 字节密钥、8 字节 nonce、64 位计数器从 0 开始）。
/// `cryptography` 没有 Salsa20，KDBX 3.1 的保护字段又都用它，只能自己实现。
Uint8List _salsa20KeyStream(List<int> key, List<int> nonce, int length) {
  int word(List<int> b, int o) =>
      b[o] | (b[o + 1] << 8) | (b[o + 2] << 16) | (b[o + 3] << 24);
  // "expand 32-byte k"
  const sigma = [0x61707865, 0x3320646e, 0x79622d32, 0x6b206574];
  final input = Uint32List(16)
    ..[0] = sigma[0]
    ..[5] = sigma[1]
    ..[10] = sigma[2]
    ..[15] = sigma[3];
  for (int i = 0; i < 4; i++) {
    input[1 + i] = word(key, i * 4);
    input[11 + i] = word(key, 16 + i * 4);
  }
  input[6] = word(nonce, 0);
  input[7] = word(nonce, 4);

  final out = Uint8List(length);
  final x = Uint32List(16);
  int rotl(int v, int n) => ((v << n) | (v >> (32 - n))) & 0xFFFFFFFF;
  void quarter(int a, int b, int c, int d) {
    x[b] ^= rotl((x[a] + x[d]) & 0xFFFFFFFF, 7);
    x[c] ^= rotl((x[b] + x[a]) & 0xFFFFFFFF, 9);
    x[d] ^= rotl((x[c] + x[b]) & 0xFFFFFFFF, 13);
    x[a] ^= rotl((x[d] + x[c]) & 0xFFFFFFFF, 18);
  }

  var counter = 0;
  for (int pos = 0; pos < length; pos += 64) {
    input[8] = counter & 0xFFFFFFFF;
    input[9] = (counter >> 32) & 0xFFFFFFFF;
    x.setAll(0, input);
    for (int round = 0; round < 10; round++) {
      quarter(0, 4, 8, 12);
      quarter(5, 9, 13, 1);
      quarter(10, 14, 2, 6);
      quarter(15, 3, 7, 11);
      quarter(0, 1, 2, 3);
      quarter(5, 6, 7, 4);
      quarter(10, 11, 8, 9);
      quarter(15, 12, 13, 14);
    }
    for (int i = 0; i < 16 && pos + i * 4 < length; i++) {
      final v = (x[i] + input[i]) & 0xFFFFFFFF;
      for (int k = 0; k < 4 && pos + i * 4 + k < length; k++) {
        out[pos + i * 4 + k] = (v >> (8 * k)) & 0xFF;
      }
    }
    counter++;
  }
  return out;
}
