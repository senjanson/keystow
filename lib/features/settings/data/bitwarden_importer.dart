import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:uuid/uuid.dart';

import '../../../core/crypto/field_encryptor.dart';
import '../../categories/data/category_repository.dart';
import '../../categories/domain/category_model.dart';
import '../../vault/data/vault_repository.dart';
import '../../vault/domain/vault_item_model.dart';
import 'bitwarden_encrypted_json.dart';
import 'bitwarden_json_importer.dart';
import 'csv_import_formats.dart';
import 'enpass_json_importer.dart';
import 'gb18030_decoder.dart';
import 'import_entry.dart';
import 'import_file.dart';
import 'kdbx_reader.dart';
import 'keepass_xml_importer.dart';
import 'onepassword_1pux_importer.dart';

export 'bitwarden_json_importer.dart' show EncryptedImportFileException;
export 'csv_import_formats.dart' show CsvImportFormat;
export 'import_entry.dart'
    show
        ImportBatch,
        ImportWrongPasswordException,
        UnsupportedImportFileException;
export 'import_file.dart';

const _uuid = Uuid();

class ImportResult {
  final int imported;
  final int skipped;

  /// [skipped] 里现在在废纸篓的有几条，列表里看不到它们
  final int skippedInTrash;
  final int replaced;
  final List<String> errors;

  /// 失败条目的标题（备份恢复用），给用户看哪些没导进来。
  final List<String> failedTitles;

  /// 导入到一半时密码库被锁定，后面的行没有处理。
  final bool interrupted;

  /// 文件里的数据行数，[interrupted] 时用来告诉用户还差多少。
  final int total;

  /// 导入的条目里，原来带着通行密钥、附件的各有几条。这两样都没有导进来，要提醒用户
  /// 留着原来的库，否则删掉后可能登不上，文件也没了。
  final int lostPasskeys;
  final int lostAttachments;

  const ImportResult({
    required this.imported,
    required this.skipped,
    this.skippedInTrash = 0,
    this.replaced = 0,
    this.errors = const [],
    this.failedTitles = const [],
    this.interrupted = false,
    this.total = 0,
    this.lostPasskeys = 0,
    this.lostAttachments = 0,
  });
}

/// 备份导入模式
///
/// - [merge]：遇到相同 id 跳过（追加导入，保留当前数据）
/// - [overwrite]：遇到相同 id 用备份内容覆盖（恢复语义，确保导入后
///   备份中存在的条目都回到备份时刻的状态；当前库独有的条目保留不动）
enum BackupImportMode { merge, overwrite }

/// 认不出文件的格式：不是支持的密码管理器导出的 CSV，也不是 Bitwarden 的 JSON。
///
/// 不校验的话，选错文件只会显示“已导入 0 条”，用户不知道哪里不对。
class CsvFormatNotRecognizedException implements Exception {
  const CsvFormatNotRecognizedException();

  @override
  String toString() => 'CsvFormatNotRecognizedException';
}

/// 从别的密码管理器导入（各家的 CSV 和 Bitwarden 的 JSON）。
///
/// 每一行先按来源转成 [ImportEntry]，后面的去重、建分类、写入是同一套。
class BwImporter {
  /// 按表头判断是哪种导出格式，认不出返回 null。
  static CsvImportFormat? detectFormat(List<String> headers) =>
      detectCsvFormat(headers);

  /// 打开一个导出文件，按内容判断格式，不看扩展名（手机上选到的文件名不一定可靠）：
  ///
  /// - KeePass 的签名 → .kdbx，要主密码，返回 [LockedImportFile]；
  /// - zip → 1Password 的 .1pux，或者装着几个 CSV 的 zip（Dashlane 的导出）；
  /// - 其余先解码成文本（[decodeText]），再交给 [openText]。
  ///
  /// 认不出时抛 [CsvFormatNotRecognizedException]；文本编码不对时抛
  /// [FormatException]；认得但版本或加密方式不支持时抛 [UnsupportedImportFileException]；
  /// Bitwarden 只用账号加密的导出抛 [EncryptedImportFileException]。
  static OpenedImportFile openFile(Uint8List bytes) {
    if (isKeePassDatabase(bytes)) {
      // 先读头：版本或算法不支持时，不必让用户白输一次密码
      KdbxFile.parseHeader(bytes);
      return LockedImportFile.keePass(bytes);
    }
    if (bytes.length >= 4 &&
        bytes[0] == 0x50 &&
        bytes[1] == 0x4B &&
        bytes[2] == 0x03 &&
        bytes[3] == 0x04) {
      return ReadyImportFile(_openZip(bytes));
    }
    return openText(decodeText(bytes));
  }

  /// 打开文本形式的导出：`<` 开头的当 KeePass XML，`{` / `[` 开头的当 JSON
  /// （Bitwarden 或 Enpass），其余当 CSV。异常同 [openFile]。
  static OpenedImportFile openText(String content) {
    final text = _stripBom(content);
    final head = text.trimLeft();
    if (head.startsWith('<')) {
      final batch = KeePassXmlExport.tryParse(text);
      if (batch == null) throw const CsvFormatNotRecognizedException();
      return ReadyImportFile(batch);
    }
    if (head.startsWith('{') || head.startsWith('[')) {
      final Object? decoded;
      try {
        decoded = jsonDecode(text);
      } on FormatException {
        throw const CsvFormatNotRecognizedException();
      }
      final locked = BitwardenPasswordProtectedExport.tryParse(decoded);
      if (locked != null) return LockedImportFile.bitwarden(locked);
      // Enpass 和 Bitwarden 的顶层都有 items，Enpass 的判断更严，先认它
      final enpass = EnpassJsonExport.tryParse(decoded);
      if (enpass != null) return ReadyImportFile(enpass);
      final bitwarden = BitwardenJsonExport.tryParse(decoded);
      if (bitwarden == null) throw const CsvFormatNotRecognizedException();
      return ReadyImportFile(
        ImportBatch.build(bitwarden.length, bitwarden.entryAt),
      );
    }
    return ReadyImportFile(_csvBatch(text));
  }

  /// zip 里有 `export.data` 的是 1PUX；否则把里面认得出的 CSV 都读出来接在一起
  /// （Dashlane 导出的 zip 里有 credentials、securenotes、payments、ids、
  /// personalInfo 几个 CSV）。
  static ImportBatch _openZip(Uint8List bytes) {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      throw const CsvFormatNotRecognizedException();
    }
    final onePux = OnePuxExport.tryParse(archive);
    if (onePux != null) return onePux;

    final batches = <ImportBatch>[];
    for (final file in archive.files) {
      final name = file.name.toLowerCase();
      if (!file.isFile ||
          !name.endsWith('.csv') ||
          // macOS 压缩时带上的资源文件
          name.startsWith('__macosx/')) {
        continue;
      }
      try {
        batches.add(_csvBatch(decodeText(file.readBytes() ?? const [])));
      } on CsvFormatNotRecognizedException {
        // 只跳过认不出的那一个，别的照常导入
      }
    }
    if (batches.isEmpty) throw const CsvFormatNotRecognizedException();
    return ImportBatch.concat(batches);
  }

  /// 把读出来的条目写进密码库。没有标题的条目用 [untitled] 当标题，其余参数的含义和
  /// [importCsv] 一样。
  static Future<ImportResult> importBatch(
    ImportBatch batch,
    VaultRepository repo, {
    CategoryRepository? categoryRepo,
    String untitled = '',
    void Function(int current, int total)? onProgress,
    bool Function()? shouldStop,
  }) =>
      _importEntries(
        batch.length,
        batch.entryAt,
        repo,
        categoryRepo: categoryRepo,
        untitled: untitled,
        onProgress: onProgress,
        shouldStop: shouldStop,
      );

  /// 导入一个导出文件的文本内容，格式判断同 [openText]。
  ///
  /// 认不出格式时抛 [CsvFormatNotRecognizedException]；要密码的导出（Bitwarden
  /// 设了文件密码的、账号加密的）抛 [EncryptedImportFileException]，要密码的请用
  /// [openFile]。这些情况都什么也不写。
  static Future<ImportResult> importFile(
    String content,
    VaultRepository repo, {
    CategoryRepository? categoryRepo,
    void Function(int current, int total)? onProgress,
    bool Function()? shouldStop,
  }) async {
    final opened = openText(content);
    if (opened is! ReadyImportFile) throw const EncryptedImportFileException();
    return importBatch(
      opened.batch,
      repo,
      categoryRepo: categoryRepo,
      onProgress: onProgress,
      shouldStop: shouldStop,
    );
  }

  /// 解析 CSV 并批量导入到 VaultRepository
  ///
  /// [onProgress] 每处理一行调用一次：(已处理行数, 总数据行数)
  ///
  /// 传了 [categoryRepo] 时，来源里的文件夹会变成分类：同名分类已存在就直接用，
  /// 没有就新建。不传则忽略文件夹。
  ///
  /// [shouldStop] 返回 true（密码库已锁定）时停止处理剩下的行，结果里
  /// [ImportResult.interrupted] 为 true。不停的话后面每一行都会写入失败，
  /// 几千行的文件要白跑很久，错误数也没有意义。
  static Future<ImportResult> importCsv(
    String csvContent,
    VaultRepository repo, {
    CategoryRepository? categoryRepo,
    void Function(int current, int total)? onProgress,
    bool Function()? shouldStop,
  }) async {
    return importBatch(
      _csvBatch(csvContent),
      repo,
      categoryRepo: categoryRepo,
      onProgress: onProgress,
      shouldStop: shouldStop,
    );
  }

  /// 按表头认出格式，把每一行转成条目。认不出时抛 [CsvFormatNotRecognizedException]。
  static ImportBatch _csvBatch(String csvContent) {
    // Excel 等存的 UTF-8 CSV 开头有 BOM，留着的话首列表头的引号认不出来
    final content = _stripBom(csvContent);
    var lines = _splitCsvRows(content);
    if (lines.isEmpty) return ImportBatch.build(0, (_) => null);

    // 先认表头，认不出就什么都不写
    final headers = _parseCsvLine(lines[0]);
    final format = detectCsvFormat(headers);
    if (format == null) throw const CsvFormatNotRecognizedException();

    // KeePass 的 CSV (1.x) 用反斜杠转义引号（\"），不是两个引号，要重新拆行
    final backslash = format == CsvImportFormat.keePass;
    if (backslash) lines = _splitCsvRows(content, backslashEscapes: true);

    final truncated = !content.endsWith('\n') && !content.endsWith('\r');
    return ImportBatch.build(lines.length - 1, (i) {
      final fields = _parseCsvLine(lines[i + 1], backslashEscapes: backslash);
      // 照样导入的话密码会少一截：
      // - 比表头多：密码里的逗号没加引号。RoboForm 除外，它最后一列起每个单元格是
      //   一个自定义字段
      // - 最后一行比表头少，后面又没有换行：文件被截断了。别的行少几列是正常的，
      //   Excel 存 CSV 时会省掉行尾的空列
      if ((fields.length > headers.length &&
              format != CsvImportFormat.roboForm) ||
          (fields.length < headers.length &&
              truncated &&
              i == lines.length - 2)) {
        throw const FormatException('Column count does not match the header');
      }
      return csvRowToEntry(format, headers, fields);
    });
  }

  /// 导入 Bitwarden 的未加密 JSON 导出，登录、安全备注、银行卡、身份都导入。
  /// 参数的含义和 [importCsv] 一样。
  static Future<ImportResult> importBitwardenJson(
    String jsonContent,
    VaultRepository repo, {
    CategoryRepository? categoryRepo,
    void Function(int current, int total)? onProgress,
    bool Function()? shouldStop,
  }) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(_stripBom(jsonContent));
    } on FormatException {
      throw const CsvFormatNotRecognizedException();
    }
    final export = BitwardenJsonExport.tryParse(decoded);
    if (export == null) throw const CsvFormatNotRecognizedException();

    return _importEntries(
      export.length,
      export.entryAt,
      repo,
      categoryRepo: categoryRepo,
      onProgress: onProgress,
      shouldStop: shouldStop,
    );
  }

  /// 把文件内容解码成文本：有 UTF-16 的 BOM 按 UTF-16，其余先按 UTF-8，不是合法的
  /// UTF-8 再按 GB18030（含 GBK）。中文 Windows 上 Excel 另存的 CSV 默认是 GBK。
  ///
  /// 都不是合法的编码时抛 [FormatException]。不做容错解码：替换字符会悄悄改掉密码。
  static String decodeText(List<int> bytes) {
    final littleEndian =
        bytes.length >= 2 && bytes[0] == 0xFF && bytes[1] == 0xFE;
    final bigEndian = bytes.length >= 2 && bytes[0] == 0xFE && bytes[1] == 0xFF;
    if (!littleEndian && !bigEndian) {
      try {
        return utf8.decode(bytes);
      } on FormatException {
        // 带 UTF-8 BOM 却不是合法的 UTF-8，说明文件坏了，不该再猜成 GBK
        if (bytes.length >= 3 &&
            bytes[0] == 0xEF &&
            bytes[1] == 0xBB &&
            bytes[2] == 0xBF) {
          rethrow;
        }
        return decodeGb18030(bytes);
      }
    }
    if (bytes.length.isOdd) {
      throw const FormatException('Truncated UTF-16 text');
    }
    final units = <int>[
      for (int i = 2; i < bytes.length; i += 2)
        littleEndian
            ? bytes[i] | (bytes[i + 1] << 8)
            : (bytes[i] << 8) | bytes[i + 1],
    ];
    return String.fromCharCodes(units);
  }

  static String _stripBom(String s) => s.startsWith('﻿') ? s.substring(1) : s;

  /// 一次提交多少条
  static const _importBatch = 100;

  /// 把 [total] 条数据写进密码库。[entryAt] 返回 null 表示这一条跳过，
  /// 抛异常表示这一条读不出来（记进错误，不影响别的条目）。
  static Future<ImportResult> _importEntries(
    int total,
    ImportEntry? Function(int index) entryAt,
    VaultRepository repo, {
    CategoryRepository? categoryRepo,
    String untitled = '',
    void Function(int current, int total)? onProgress,
    bool Function()? shouldStop,
  }) async {
    // 现有条目的去重 key：标题、用户名加上全部内容。只丢完全相同的条目，同名同
    // 用户名但密码或网址不同的是两条数据（比如同一网站的两个环境）。
    // 重新导入同一个文件时内容完全相同，照样跳过，被打断的导入可以靠重导补齐。
    String titleOr(String title) => title.trim().isEmpty ? untitled : title;
    final existingKeys = <String>{};
    for (final d in await _existingDetails(repo)) {
      final content = switch (d.item.type) {
        VaultItemType.login => d.loginData?.toJson(),
        VaultItemType.card => d.cardData?.toJson(),
        VaultItemType.identity => d.identityData?.toJson(),
        VaultItemType.secureNote => d.secureNoteData?.toJson(),
      };
      if (content == null) continue;
      existingKeys.add(_dupKey(
        d.item.type,
        titleOr(d.item.title),
        d.item.type == VaultItemType.login ? d.item.subtitle : null,
        jsonEncode(content),
      ));
    }

    // 分类名（小写）→ id。用到某个文件夹时才建分类：整行被跳过的话不该留下空分类。
    final categoryIds = <String, String>{};
    var nextCategorySort = 0;
    if (categoryRepo != null) {
      for (final c in await categoryRepo.getAll()) {
        categoryIds.putIfAbsent(c.name.trim().toLowerCase(), () => c.id);
        if (c.sortOrder >= nextCategorySort) nextCategorySort = c.sortOrder + 1;
      }
    }
    Future<String?> categoryIdFor(String? folder) async {
      final name = folder?.trim() ?? '';
      if (categoryRepo == null || name.isEmpty) return null;
      final key = name.toLowerCase();
      final known = categoryIds[key];
      if (known != null) return known;
      final created = await categoryRepo.create(
        CategoryModel(
          id: '',
          name: name,
          icon: 'folder',
          colorValue: kCategoryColors.first.toARGB32(),
          sortOrder: nextCategorySort++,
        ),
      );
      return categoryIds[key] = created.id;
    }

    int imported = 0;
    int skipped = 0;
    int lostPasskeys = 0;
    int lostAttachments = 0;
    final errors = <String>[];
    bool interrupted = false;

    // 每条单独提交要等一次写盘，列表也跟着刷新一次，几千条要一两分钟，所以一批
    // 一起提交
    Future<void> importRange(int from, int to) async {
      for (int i = from; i < to; i++) {
        if (shouldStop?.call() ?? false) {
          interrupted = true;
          break;
        }
        try {
          final entry = entryAt(i);
          if (entry == null || (entry.title.trim().isEmpty && entry.isEmpty)) {
            skipped++;
            continue;
          }
          final title = titleOr(entry.title);
          final plainJson = entry.plainJson;
          final dupKey = _dupKey(
            entry.type,
            title,
            entry.type == VaultItemType.login ? entry.subtitle : null,
            plainJson,
          );
          if (existingKeys.contains(dupKey)) {
            skipped++;
            continue;
          }
          existingKeys.add(dupKey); // 同一批次内也去重
          // 在将来的时间不可信：同步时会一直压过别的设备上的改动
          final now = DateTime.now().millisecondsSinceEpoch;
          final created = math.min(entry.createdAt ?? now, now);
          final updated = math.min(entry.updatedAt ?? now, now);
          final model = VaultItemModel(
            id: _uuid.v4(),
            categoryId: await categoryIdFor(entry.folder),
            type: entry.type,
            title: title,
            subtitle: entry.subtitle,
            isFavorite: entry.favorite,
            createdAt: created,
            updatedAt: math.max(created, updated),
            useCount: 0,
          );
          await repo.create(model, plainJson, preserveMetadata: true);
          imported++;
          if (entry.lostPasskey) lostPasskeys++;
          if (entry.lostAttachment) lostAttachments++;
        } on FieldKeyWipedError {
          interrupted = true;
          break;
        } catch (e) {
          errors.add('行 ${i + 1}: $e');
        } finally {
          // 放在 finally：跳过的行也要算进度
          onProgress?.call(i + 1, total);
        }
      }
    }

    for (int from = 0; from < total && !interrupted; from += _importBatch) {
      final before = imported;
      final to = math.min(from + _importBatch, total);
      try {
        await repo.db.transaction(() => importRange(from, to));
      } catch (e) {
        // 这一批没提交成功，等于一条都没导进去。锁定时数据库会先关掉
        imported = before;
        if (shouldStop?.call() ?? false) interrupted = true;
        if (!interrupted) rethrow;
      }
    }

    return ImportResult(
      imported: imported,
      skipped: skipped,
      // 锁定时数据库先关、密钥后清，中间那几行报的是“数据库已关闭”，不是文件的问题
      errors: interrupted ? const [] : errors,
      interrupted: interrupted,
      total: total,
      lostPasskeys: lostPasskeys,
      lostAttachments: lostAttachments,
    );
  }

  /// 同名不同类型不算重复：没有用户名的登录和同名的安全备注是两条数据。
  /// [content] 是条目内容的 JSON，内容不同也不算重复。
  static String _dupKey(
    VaultItemType type,
    String title,
    String? subtitle,
    String content,
  ) =>
      jsonEncode([type.dbValue, title, subtitle ?? '', content]);

  /// 一条解不开的旧条目不能让整个导入失败：整批读失败时逐条读，跳过读不出的。
  static Future<List<VaultItemDetail>> _existingDetails(
    VaultRepository repo,
  ) async {
    try {
      return await repo.getAllDetails();
    } catch (_) {
      final details = <VaultItemDetail>[];
      for (final m in await repo.getAll()) {
        try {
          final d = await repo.getDetail(m.id);
          if (d != null) details.add(d);
        } catch (_) {}
      }
      return details;
    }
  }

  /// RFC 4180 兼容的 CSV 行拆分（支持引号内换行）
  ///
  /// 引号只在字段开头才有特殊含义，否则密码里的一个 `"` 会把后面的行都吞进这一行。
  /// 文件结束时引号还没闭合说明文件被截断或已损坏，直接报错，不导入半截数据。
  ///
  /// [backslashEscapes] 为 true 时，引号里的 `\"` 和 `\\` 是转义，不结束字段。
  static List<String> _splitCsvRows(
    String content, {
    bool backslashEscapes = false,
  }) {
    final rows = <String>[];
    final buf = StringBuffer();
    bool inQuote = false;
    bool atFieldStart = true;

    for (int i = 0; i < content.length; i++) {
      final c = content[i];
      if (inQuote) {
        buf.write(c);
        if (backslashEscapes && c == r'\' && i + 1 < content.length) {
          buf.write(content[++i]);
        } else if (c == '"') {
          if (i + 1 < content.length && content[i + 1] == '"') {
            buf.write('"');
            i++;
          } else {
            inQuote = false;
          }
        }
      } else if (c == '"' && atFieldStart) {
        buf.write(c);
        inQuote = true;
        atFieldStart = false;
      } else if (c == '\n' || c == '\r') {
        // 只用空白判断空行，不能 trim 整行：最后一列没加引号时末尾空格是值的一部分
        final row = buf.toString();
        if (row.trim().isNotEmpty) rows.add(row);
        buf.clear();
        atFieldStart = true;
        if (c == '\r' && i + 1 < content.length && content[i + 1] == '\n') {
          i++;
        }
      } else {
        buf.write(c);
        atFieldStart = c == ',';
      }
    }
    if (inQuote) {
      throw const FormatException('Unterminated quote in CSV');
    }
    final last = buf.toString();
    if (last.trim().isNotEmpty) rows.add(last);
    return rows;
  }

  /// RFC 4180 兼容的 CSV 行解析（支持引号内逗号和双引号转义）
  ///
  /// [backslashEscapes] 为 true 时，引号里的 `\"` 和 `\\` 还原成 `"` 和 `\`。
  static List<String> _parseCsvLine(
    String line, {
    bool backslashEscapes = false,
  }) {
    final fields = <String>[];
    final buf = StringBuffer();
    bool inQuote = false;
    bool atFieldStart = true;

    for (int i = 0; i < line.length; i++) {
      final c = line[i];
      if (inQuote) {
        if (backslashEscapes &&
            c == r'\' &&
            i + 1 < line.length &&
            (line[i + 1] == '"' || line[i + 1] == r'\')) {
          buf.write(line[++i]);
        } else if (c != '"') {
          buf.write(c);
        } else if (i + 1 < line.length && line[i + 1] == '"') {
          // 双引号转义 → 输出单个 "
          buf.write('"');
          i++;
        } else {
          inQuote = false;
        }
      } else if (c == '"' && atFieldStart) {
        inQuote = true;
        atFieldStart = false;
      } else if (c == ',') {
        fields.add(buf.toString());
        buf.clear();
        atFieldStart = true;
      } else {
        buf.write(c);
        atFieldStart = false;
      }
    }
    fields.add(buf.toString());
    return fields;
  }
}
