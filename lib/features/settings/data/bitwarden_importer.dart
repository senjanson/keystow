import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../../../core/crypto/field_encryptor.dart';
import '../../categories/data/category_repository.dart';
import '../../categories/domain/category_model.dart';
import '../../vault/data/vault_repository.dart';
import '../../vault/domain/vault_item_model.dart';

const _uuid = Uuid();

class ImportResult {
  final int imported;
  final int skipped;
  final int replaced;
  final List<String> errors;

  /// 失败条目的标题（备份恢复用），给用户看哪些没导进来。
  final List<String> failedTitles;

  /// 导入到一半时密码库被锁定，后面的行没有处理。
  final bool interrupted;

  /// 文件里的数据行数，[interrupted] 时用来告诉用户还差多少。
  final int total;

  const ImportResult({
    required this.imported,
    required this.skipped,
    this.replaced = 0,
    this.errors = const [],
    this.failedTitles = const [],
    this.interrupted = false,
    this.total = 0,
  });
}

/// 备份导入模式
///
/// - [merge]：遇到相同 id 跳过（追加导入，保留当前数据）
/// - [overwrite]：遇到相同 id 用备份内容覆盖（恢复语义，确保导入后
///   备份中存在的条目都回到备份时刻的状态；当前库独有的条目保留不动）
enum BackupImportMode { merge, overwrite }

/// 认不出 CSV 的表头：不是 Bitwarden、Chrome / Edge、Safari 导出的格式。
///
/// 不校验的话，选错文件只会显示“已导入 0 条”，用户不知道哪里不对。
class CsvFormatNotRecognizedException implements Exception {
  const CsvFormatNotRecognizedException();

  @override
  String toString() => 'CsvFormatNotRecognizedException';
}

/// 支持的 CSV 来源。
enum CsvImportFormat {
  /// folder,favorite,type,name,notes,fields,reprompt,login_uri,login_username,login_password,login_totp
  bitwarden,

  /// Chrome / Edge：name,url,username,password,note（较早的版本没有 note）
  chrome,

  /// Safari / iCloud 钥匙串：Title,URL,Username,Password,Notes,OTPAuth
  safari,
}

/// CSV 导入器（Bitwarden、Chrome / Edge、Safari）
///
/// Chrome 和 Safari 的列先映射成 Bitwarden 的列名，后面复用同一套解析和去重。
class BwImporter {
  /// 按表头判断是哪种导出格式，认不出返回 null。
  static CsvImportFormat? detectFormat(List<String> headers) {
    final h = headers.map((e) => e.trim().toLowerCase()).toSet();
    if (h.containsAll(const ['type', 'name']) &&
        (h.contains('login_username') ||
            h.contains('login_password') ||
            h.contains('login_uri'))) {
      return CsvImportFormat.bitwarden;
    }
    if (h.containsAll(const ['title', 'url', 'username', 'password'])) {
      return CsvImportFormat.safari;
    }
    if (h.containsAll(const ['name', 'url', 'username', 'password'])) {
      return CsvImportFormat.chrome;
    }
    return null;
  }

  /// 把一行按表头读成 Bitwarden 列名的 map。Chrome / Safari 的网址只有一个，
  /// 放在 [_singleUriKey] 里，不能按逗号拆（网址里可以有逗号）。
  static Map<String, String> _canonicalRow(
    CsvImportFormat format,
    List<String> headers,
    List<String> fields,
  ) {
    final raw = <String, String>{};
    for (int j = 0; j < headers.length && j < fields.length; j++) {
      final key = headers[j].trim();
      raw[format == CsvImportFormat.bitwarden ? key : key.toLowerCase()] =
          fields[j];
    }
    switch (format) {
      case CsvImportFormat.bitwarden:
        return raw;
      case CsvImportFormat.chrome:
        final url = raw['url'] ?? '';
        final name = raw['name'] ?? '';
        return {
          'type': 'login',
          // Chrome 有时导出空名字，用网址代替，否则整行被当成空行跳过
          'name': name.trim().isEmpty ? url.trim() : name,
          _singleUriKey: url,
          'login_username': raw['username'] ?? '',
          'login_password': raw['password'] ?? '',
          'notes': raw['note'] ?? raw['notes'] ?? '',
        };
      case CsvImportFormat.safari:
        final url = raw['url'] ?? '';
        final title = raw['title'] ?? '';
        return {
          'type': 'login',
          'name': title.trim().isEmpty ? url.trim() : title,
          _singleUriKey: url,
          'login_username': raw['username'] ?? '',
          'login_password': raw['password'] ?? '',
          'notes': raw['notes'] ?? '',
          'login_totp': raw['otpauth'] ?? '',
        };
    }
  }

  static const _singleUriKey = '\u0000url';

  /// 解析 Bitwarden CSV 并批量导入到 VaultRepository
  ///
  /// [onProgress] 每处理一行调用一次：(已处理行数, 总数据行数)
  ///
  /// 传了 [categoryRepo] 时，CSV 里的 folder 会变成分类：同名分类已存在就直接用，
  /// 没有就新建。不传则忽略 folder。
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
    // Excel 等存的 UTF-8 CSV 开头有 BOM，留着的话首列表头的引号认不出来
    final content =
        csvContent.startsWith('\uFEFF') ? csvContent.substring(1) : csvContent;
    final lines = _splitCsvRows(content);

    if (lines.isEmpty) {
      return const ImportResult(imported: 0, skipped: 0);
    }

    // 先认表头，认不出就什么都不写
    final headers = _parseCsvLine(lines[0]);
    final format = detectFormat(headers);
    if (format == null) throw const CsvFormatNotRecognizedException();

    // 现有条目的去重 key：标题、用户名加上全部内容。只丢完全相同的条目，同名同
    // 用户名但密码或网址不同的是两条数据（比如同一网站的两个环境）。
    // 重新导入同一个文件时内容完全相同，照样跳过，被打断的导入可以靠重导补齐。
    final existingKeys = <String>{};
    for (final d in await _existingDetails(repo)) {
      final key = switch (d.item.type) {
        VaultItemType.login when d.loginData != null => _dupKey(
            VaultItemType.login,
            d.item.title,
            d.item.subtitle,
            jsonEncode(d.loginData!.toJson()),
          ),
        VaultItemType.secureNote when d.secureNoteData != null => _dupKey(
            VaultItemType.secureNote,
            d.item.title,
            null,
            jsonEncode(d.secureNoteData!.toJson()),
          ),
        _ => null,
      };
      if (key != null) existingKeys.add(key);
    }

    // 分类名（小写）→ id。用到某个 folder 时才建分类：整行被跳过的话不该留下空分类。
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
    final errors = <String>[];
    bool interrupted = false;

    for (int i = 1; i < lines.length; i++) {
      if (shouldStop?.call() ?? false) {
        interrupted = true;
        break;
      }
      try {
        final row = _canonicalRow(format, headers, _parseCsvLine(lines[i]));

        // 这两列是关键字不是用户数据，放在最后一列时可能带着行尾空白
        final type = (row['type'] ?? '').trim();
        final name = row['name'] ?? '';

        if (name.isEmpty) {
          skipped++;
          continue;
        }

        final isFavorite = row['favorite']?.trim() == '1';
        final now = DateTime.now().millisecondsSinceEpoch;

        if (type == 'login') {
          final username = _nonEmpty(row['login_username']);
          final singleUri = row[_singleUriKey]?.trim() ?? '';
          final loginData = LoginData(
            urls: row.containsKey(_singleUriKey)
                ? [if (singleUri.isNotEmpty) singleUri]
                : _splitUris(row['login_uri']),
            username: username,
            // 密码首尾的空格也是密码的一部分，不能 trim
            password: (row['login_password']?.isEmpty ?? true)
                ? null
                : row['login_password'],
            totp: _nonEmpty(row['login_totp']),
            notes: _nonEmpty(row['notes']),
            customFields: _parseCustomFields(row['fields']),
          );
          final plainJson = jsonEncode(loginData.toJson());
          final dupKey =
              _dupKey(VaultItemType.login, name, username, plainJson);
          if (existingKeys.contains(dupKey)) {
            skipped++;
            continue;
          }
          existingKeys.add(dupKey); // 同一批次内也去重
          final model = VaultItemModel(
            id: _uuid.v4(),
            categoryId: await categoryIdFor(row['folder']),
            type: VaultItemType.login,
            title: name,
            subtitle: username,
            isFavorite: isFavorite,
            createdAt: now,
            updatedAt: now,
            useCount: 0,
          );
          await repo.create(model, plainJson);
          imported++;
        } else if (type == 'note') {
          // 安全备注没有自定义字段，并进正文，不能丢
          final noteData = SecureNoteData(
            notes: [
              if (row['notes']?.isNotEmpty ?? false) row['notes']!,
              if (row['fields']?.isNotEmpty ?? false) row['fields']!,
            ].join('\n\n'),
          );
          final notePlainJson = jsonEncode(noteData.toJson());
          final noteDupKey = _dupKey(
            VaultItemType.secureNote,
            name,
            null,
            notePlainJson,
          );
          if (existingKeys.contains(noteDupKey)) {
            skipped++;
            continue;
          }
          existingKeys.add(noteDupKey);
          final model = VaultItemModel(
            id: _uuid.v4(),
            categoryId: await categoryIdFor(row['folder']),
            type: VaultItemType.secureNote,
            title: name,
            isFavorite: isFavorite,
            createdAt: now,
            updatedAt: now,
            useCount: 0,
          );
          await repo.create(model, notePlainJson);
          imported++;
        } else {
          skipped++;
        }
      } on FieldKeyWipedError {
        interrupted = true;
        break;
      } catch (e) {
        errors.add('行 $i: $e');
      } finally {
        // 放在 finally：跳过的行也要算进度
        onProgress?.call(i, lines.length - 1);
      }
    }

    return ImportResult(
      imported: imported,
      skipped: skipped,
      // 锁定时数据库先关、密钥后清，中间那几行报的是“数据库已关闭”，不是文件的问题
      errors: interrupted ? const [] : errors,
      interrupted: interrupted,
      total: lines.length - 1,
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

  /// Bitwarden 把一个条目的多个网址用逗号拼在 login_uri 一列里
  static List<String> _splitUris(String? raw) => (raw ?? '')
      .split(',')
      .map((u) => u.trim())
      .where((u) => u.isNotEmpty)
      .toList();

  /// Bitwarden 的 fields 列：每行一个 `name: value`。没有分隔符的行算上一个值的换行。
  /// CSV 不带字段类型，默认隐藏，免得密保答案之类的直接显示出来。
  static List<CustomField> _parseCustomFields(String? raw) {
    final fields = <CustomField>[];
    for (final line in (raw ?? '').split(RegExp(r'\r\n|\r|\n'))) {
      // 字段开始之后的空行是值的一部分，跳过就会悄悄改掉多行的值
      if (line.isEmpty && fields.isEmpty) continue;
      final delimiter = line.indexOf(': ');
      if (delimiter >= 0) {
        fields.add(CustomField(
          name: line.substring(0, delimiter),
          value: line.substring(delimiter + 2),
          hidden: true,
        ));
      } else if (fields.isNotEmpty) {
        final last = fields.removeLast();
        fields.add(CustomField(
          name: last.name,
          value: '${last.value}\n$line',
          hidden: true,
        ));
      } else {
        fields.add(CustomField(name: '', value: line, hidden: true));
      }
    }
    return fields;
  }

  static String? _nonEmpty(String? s) =>
      (s == null || s.trim().isEmpty) ? null : s.trim();

  /// RFC 4180 兼容的 CSV 行拆分（支持引号内换行）
  ///
  /// 引号只在字段开头才有特殊含义，否则密码里的一个 `"` 会把后面的行都吞进这一行。
  /// 文件结束时引号还没闭合说明文件被截断或已损坏，直接报错，不导入半截数据。
  static List<String> _splitCsvRows(String content) {
    final rows = <String>[];
    final buf = StringBuffer();
    bool inQuote = false;
    bool atFieldStart = true;

    for (int i = 0; i < content.length; i++) {
      final c = content[i];
      if (inQuote) {
        buf.write(c);
        if (c == '"') {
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
  static List<String> _parseCsvLine(String line) {
    final fields = <String>[];
    final buf = StringBuffer();
    bool inQuote = false;
    bool atFieldStart = true;

    for (int i = 0; i < line.length; i++) {
      final c = line[i];
      if (inQuote) {
        if (c != '"') {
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
