import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../../vault/data/vault_repository.dart';
import '../../vault/domain/vault_item_model.dart';

const _uuid = Uuid();

class ImportResult {
  final int imported;
  final int skipped;
  final int replaced;
  final List<String> errors;

  const ImportResult({
    required this.imported,
    required this.skipped,
    this.replaced = 0,
    this.errors = const [],
  });
}

/// 备份导入模式
///
/// - [merge]：遇到相同 id 跳过（追加导入，保留当前数据）
/// - [overwrite]：遇到相同 id 用备份内容覆盖（恢复语义，确保导入后
///   备份中存在的条目都回到备份时刻的状态；当前库独有的条目保留不动）
enum BackupImportMode { merge, overwrite }

/// Bitwarden CSV 导入器
///
/// 支持 Bitwarden 导出的 CSV 格式：
/// folder,favorite,type,name,notes,fields,reprompt,login_uri,login_username,login_password,login_totp
class BwImporter {
  /// 解析 Bitwarden CSV 并批量导入到 VaultRepository
  ///
  /// [onProgress] 每处理一行调用一次：(已处理行数, 总数据行数)
  static Future<ImportResult> importCsv(
    String csvContent,
    VaultRepository repo, {
    void Function(int current, int total)? onProgress,
  }) async {
    final lines = _splitCsvRows(csvContent);

    if (lines.isEmpty) {
      return const ImportResult(imported: 0, skipped: 0);
    }

    // 构建现有条目的去重 key 集合（title|subtitle）
    final existing = await repo.getAll();
    final existingKeys = existing
        .map((m) => '${m.title}|${m.subtitle ?? ''}')
        .toSet();

    final headers = _parseCsvLine(lines[0]);
    int imported = 0;
    int skipped = 0;
    final errors = <String>[];

    for (int i = 1; i < lines.length; i++) {
      try {
        final fields = _parseCsvLine(lines[i]);
        final row = <String, String>{};
        for (int j = 0; j < headers.length && j < fields.length; j++) {
          row[headers[j].trim()] = fields[j];
        }

        final type = row['type'] ?? '';
        final name = row['name'] ?? '';

        if (name.isEmpty) {
          skipped++;
          continue;
        }

        final isFavorite = row['favorite'] == '1';
        final now = DateTime.now().millisecondsSinceEpoch;

        if (type == 'login') {
          final username = _nonEmpty(row['login_username']);
          final dupKey = '$name|${username ?? ''}';
          if (existingKeys.contains(dupKey)) {
            skipped++;
            continue;
          }
          existingKeys.add(dupKey); // 同一批次内也去重
          final loginData = LoginData(
            urls: _splitUris(row['login_uri']),
            username: username,
            // 密码首尾的空格也是密码的一部分，不能 trim
            password: (row['login_password']?.isEmpty ?? true)
                ? null
                : row['login_password'],
            totp: _nonEmpty(row['login_totp']),
            notes: _nonEmpty(row['notes']),
          );
          final model = VaultItemModel(
            id: _uuid.v4(),
            type: VaultItemType.login,
            title: name,
            subtitle: username,
            isFavorite: isFavorite,
            createdAt: now,
            updatedAt: now,
            useCount: 0,
          );
          await repo.create(model, jsonEncode(loginData.toJson()));
          imported++;
        } else if (type == 'note') {
          final noteDupKey = '$name|';
          if (existingKeys.contains(noteDupKey)) {
            skipped++;
            continue;
          }
          existingKeys.add(noteDupKey);
          final noteData = SecureNoteData(notes: row['notes'] ?? '');
          final model = VaultItemModel(
            id: _uuid.v4(),
            type: VaultItemType.secureNote,
            title: name,
            isFavorite: isFavorite,
            createdAt: now,
            updatedAt: now,
            useCount: 0,
          );
          await repo.create(model, jsonEncode(noteData.toJson()));
          imported++;
        } else {
          skipped++;
        }
      } catch (e) {
        errors.add('行 $i: $e');
      } finally {
        // 放在 finally：跳过的行也要算进度
        onProgress?.call(i, lines.length - 1);
      }
    }

    return ImportResult(imported: imported, skipped: skipped, errors: errors);
  }

  /// Bitwarden 把一个条目的多个网址用逗号拼在 login_uri 一列里
  static List<String> _splitUris(String? raw) => (raw ?? '')
      .split(',')
      .map((u) => u.trim())
      .where((u) => u.isNotEmpty)
      .toList();

  static String? _nonEmpty(String? s) =>
      (s == null || s.trim().isEmpty) ? null : s.trim();

  /// RFC 4180 兼容的 CSV 行拆分（支持引号内换行）
  static List<String> _splitCsvRows(String content) {
    final rows = <String>[];
    final buf = StringBuffer();
    bool inQuote = false;

    for (int i = 0; i < content.length; i++) {
      final c = content[i];
      if (c == '"') {
        buf.write(c);
        if (inQuote && i + 1 < content.length && content[i + 1] == '"') {
          buf.write('"');
          i++;
        } else {
          inQuote = !inQuote;
        }
      } else if ((c == '\n' || c == '\r') && !inQuote) {
        final row = buf.toString().trimRight();
        if (row.isNotEmpty) rows.add(row);
        buf.clear();
        if (c == '\r' && i + 1 < content.length && content[i + 1] == '\n') {
          i++;
        }
      } else {
        buf.write(c);
      }
    }
    final last = buf.toString().trimRight();
    if (last.isNotEmpty) rows.add(last);
    return rows;
  }

  /// RFC 4180 兼容的 CSV 行解析（支持引号内逗号和双引号转义）
  static List<String> _parseCsvLine(String line) {
    final fields = <String>[];
    final buf = StringBuffer();
    bool inQuote = false;

    for (int i = 0; i < line.length; i++) {
      final c = line[i];
      if (c == '"') {
        if (inQuote && i + 1 < line.length && line[i + 1] == '"') {
          // 双引号转义 → 输出单个 "
          buf.write('"');
          i++;
        } else {
          inQuote = !inQuote;
        }
      } else if (c == ',' && !inQuote) {
        fields.add(buf.toString());
        buf.clear();
      } else {
        buf.write(c);
      }
    }
    fields.add(buf.toString());
    return fields;
  }
}
