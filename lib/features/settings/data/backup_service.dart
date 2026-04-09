import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../../core/crypto/field_encryptor.dart';
import '../../../core/crypto/key_derivation.dart';
import '../../vault/data/vault_repository.dart';
import '../../vault/domain/vault_item_model.dart';
import 'bitwarden_importer.dart';

const _uuid = Uuid();
const _saltPrefKey = 'vault_salt';

/// 备份文件格式版本
const _backupVersion = 1;

/// 加密备份服务
///
/// 备份格式（JSON）：
/// {
///   "version": 1,
///   "createdAt": (ms timestamp),
///   "pbkdf2SaltBase64": "(用于导出时的 PBKDF2 salt)",
///   "encryptedPayload": "(AES-256-GCM encrypted payload)"
/// }
///
/// plainPayload 是 JSON 数组，每个元素包含密码条目的明文数据。
/// 导入时用主密码 + salt 重新派生 fieldKey，解密后批量写入。
class BackupService {
  /// 生成备份 JSON 字符串（不写入文件）
  ///
  /// 供 [export] 和 AutoBackupService 共用。
  static Future<String> generateBackupJson(
    VaultRepository repo,
    Uint8List fieldKey,
  ) async {
    // 1. 读取所有条目并解密
    final allItems = await repo.watchAll().first;
    final payload = <Map<String, dynamic>>[];

    for (final item in allItems) {
      final detail = await repo.getDetail(item.id);
      if (detail == null) continue;
      payload.add({
        'id': item.id,
        'categoryId': item.categoryId,
        'type': item.type.dbValue,
        'title': item.title,
        'subtitle': item.subtitle,
        'isFavorite': item.isFavorite,
        'createdAt': item.createdAt,
        'updatedAt': item.updatedAt,
        'lastUsedAt': item.lastUsedAt,
        'useCount': item.useCount,
        'plainJson': detail.toEncryptedJson(),
      });
    }

    // 2. 加密 payload
    final payloadStr = jsonEncode(payload);
    final encrypted = await FieldEncryptor.encrypt(payloadStr, fieldKey);

    // 3. 读取 PBKDF2 salt（用于 import 时重新派生 fieldKey）
    final prefs = await SharedPreferences.getInstance();
    final pbkdf2Salt = prefs.getString(_saltPrefKey) ?? '';

    return jsonEncode({
      'version': _backupVersion,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
      'pbkdf2SaltBase64': pbkdf2Salt,
      'encryptedPayload': encrypted,
    });
  }

  /// 导出加密备份并通过系统分享
  ///
  /// [repo]      已解锁的 VaultRepository
  /// [fieldKey]  当前 session 的字段加密密钥
  static Future<void> export(
    VaultRepository repo,
    Uint8List fieldKey,
  ) async {
    final backupJson = await generateBackupJson(repo, fieldKey);

    final dir = await getTemporaryDirectory();
    final ts = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-')
        .substring(0, 19);
    final file = File('${dir.path}/password_vault_backup_$ts.pvbak');
    await file.writeAsString(backupJson);

    try {
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/octet-stream')],
        subject: '密码库备份 $ts',
      );
    } finally {
      if (await file.exists()) await file.delete();
    }
  }

  /// 从备份文件导入
  ///
  /// [fileContent]  .pvbak 文件内容（JSON 字符串）
  /// [password]     备份时使用的主密码
  /// [repo]         当前已解锁的 VaultRepository
  static Future<ImportResult> import(
    String fileContent,
    String password,
    VaultRepository repo,
  ) async {
    final Map<String, dynamic> map;
    try {
      map = jsonDecode(fileContent) as Map<String, dynamic>;
    } catch (_) {
      throw Exception('文件格式错误，无法解析备份');
    }

    final version = map['version'] as int? ?? 0;
    if (version != _backupVersion) {
      throw Exception('不支持的备份版本: $version');
    }

    final pbkdf2Salt = map['pbkdf2SaltBase64'] as String? ?? '';
    final encryptedPayload = map['encryptedPayload'] as String? ?? '';

    if (pbkdf2Salt.isEmpty || encryptedPayload.isEmpty) {
      throw Exception('备份文件不完整');
    }

    // 1. 用主密码重新派生 fieldKey
    final keys = await KeyDerivationService.deriveKeys(
      password: password,
      saltBase64: pbkdf2Salt,
    );

    // 2. 解密 payload（密码错误会抛出异常）
    final String payloadStr;
    try {
      payloadStr = await FieldEncryptor.decrypt(encryptedPayload, keys.fieldKey);
    } catch (_) {
      throw Exception('密码错误或备份文件损坏');
    }

    // 3. 解析并导入条目
    final List<dynamic> items;
    try {
      items = jsonDecode(payloadStr) as List<dynamic>;
    } catch (_) {
      throw Exception('备份内容解析失败');
    }

    int imported = 0;
    final errors = <String>[];

    for (int i = 0; i < items.length; i++) {
      try {
        final item = items[i] as Map<String, dynamic>;
        final model = VaultItemModel(
          id: _uuid.v4(), // 新 ID 避免与现有条目冲突
          categoryId: item['categoryId'] as String?,
          type: VaultItemTypeX.fromDb(item['type'] as int),
          title: item['title'] as String,
          subtitle: item['subtitle'] as String?,
          isFavorite: item['isFavorite'] as bool? ?? false,
          createdAt: item['createdAt'] as int,
          updatedAt: item['updatedAt'] as int,
          lastUsedAt: item['lastUsedAt'] as int?,
          useCount: item['useCount'] as int? ?? 0,
        );
        final plainJson = item['plainJson'] as String;
        await repo.create(model, plainJson, preserveMetadata: true);
        imported++;
      } catch (e) {
        errors.add('条目 $i: $e');
      }
    }

    return ImportResult(
      imported: imported,
      skipped: 0,
      errors: errors,
    );
  }
}
