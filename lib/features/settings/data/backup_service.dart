import 'dart:convert';
import 'dart:io';
import 'dart:typed_data' show BytesBuilder;
import 'dart:ui' show Rect;
import 'package:flutter/foundation.dart';

import 'package:archive/archive.dart';
import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart' as drift;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/crypto/field_encryptor.dart';
import '../../../core/crypto/key_derivation.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/tables.dart';
import '../../../core/security/auto_lock_hold.dart';
import '../../../core/security/session_manager.dart';
import '../../categories/data/category_repository.dart';
import '../../sync/data/sync_pause.dart';
import '../../sync/service/wire.dart' show isConflictCopy;
import '../../vault/data/icon_storage.dart';
import '../../vault/data/vault_repository.dart';
import '../../vault/domain/vault_item_model.dart';
import 'bitwarden_importer.dart';
import 'vault_id.dart';

const _saltPrefKey = 'vault_salt';

/// 备份文件格式版本
///
/// v1：纯 JSON 文件（无图标数据，无分类数据，无废纸篓）—— 仅用于兼容老备份
/// v2：zip 包，含 data.json（条目加密 payload）和 icons/；无分类、不备份废纸篓
/// v3：zip 包，新增 categories（分类元数据）和 includeTrash 字段，payload 含 deletedAt
///
/// data.json 里新加的字段（如 vaultId）都是可选的，不升版本号：旧版本 App 只认
/// version 2 / 3，升了版本号旧 App 就打不开新备份了；它们会忽略不认识的字段。
/// 只有旧 App 读了会出错（比如 payload 结构变了）时才升版本号。
///
/// 自定义图标原先以明文 PNG 放在 zip 的 icons/ 下，拿到备份文件的人不用密码就能
/// 看到。现在放进加密的 payload（icons 字段），同样不升版本号：旧 App 读新备份时
/// 找不到 icons/ 文件，条目照常导入，只是换成默认图标。
const _backupVersion = 3;

/// 这个版本能读的最高版本号。更大的说明是更新版本的 App 写的，提示升级而不是报损坏。
const kMaxSupportedBackupVersion = _backupVersion;

/// 加密备份服务
///
/// 备份格式（v3）：zip 包
///   data.json  →  {
///     version, createdAt, pbkdf2SaltBase64,
///     vaultId            (可选，写入这份备份的密码库 ID，A3),
///     encryptedPayload   (AES-256-GCM(fieldKey) of
///                         {items, categories, icons, conflicts}),
///   }
///   icons/     →  只有旧备份有：明文的自定义图标 PNG。新备份不再写，导入时仍然认
///
/// encryptedPayload 解密后为 {"items": [...], "categories": [...], "icons": {...}}：
///   - items 覆盖全部条目（含废纸篓，通过 deletedAt 区分）
///   - categories 保留分类元数据，确保导入时外键完整，避免静默丢失带分类的条目
///   - icons 是 {文件名: base64(PNG)}，只有用了自定义图标才有这个字段
///   - conflicts 是“两边都改过”里还没选的那些份，里面可能有唯一的一份密码；没有冲突时
///     不写这个字段。旧 App 不认识，会忽略
///
/// 导入时用主密码 + salt 重新派生 fieldKey，解密后在单个事务内批量写入：
/// 先分类、再条目，按原 id 去重（同 id 跳过）。
/// 单条数据格式错误会被记录到 errors，其余合法数据继续导入。
class BackupService {
  /// 生成备份 zip 字节（data.json + icons/）
  ///
  /// 供 [export] 和 AutoBackupService 共用。
  static Future<Uint8List> generateBackupBytes(
    VaultRepository vaultRepo,
    CategoryRepository categoryRepo,
    Uint8List fieldKey,
  ) async {
    final prepared = await prepareBackup(vaultRepo, categoryRepo, fieldKey);
    return encodeBackup(prepared, fieldKey);
  }

  /// 读出要备份的内容（还没加密），并算出内容指纹。
  ///
  /// 自动备份先比较指纹，内容没变就不再加密和写入（B6）。
  static Future<PreparedBackup> prepareBackup(
    VaultRepository vaultRepo,
    CategoryRepository categoryRepo,
    Uint8List fieldKey,
  ) async {
    // 用私有副本：锁定会把会话里的 key 清零。要是中途用全零 key 加密，会写出一份
    // 谁也解不开的备份，还可能把好的备份轮转掉。
    if (fieldKey.every((b) => b == 0)) {
      throw FieldKeyWipedError();
    }
    final macKey = Uint8List.fromList(fieldKey);

    // 读条目前后各读一次冲突：这中间选了冲突或同步来新的冲突，没选的那份也不会漏掉
    final db = vaultRepo.db;
    final conflicts = {
      for (final c in await db.select(db.syncConflicts).get()) c.id: c,
    };
    // 一次 DB 查询读取所有条目（含废纸篓）并解密，消除 N+1
    final allDetails = await vaultRepo.getAllDetails(includeTrash: true);
    for (final c in await db.select(db.syncConflicts).get()) {
      conflicts[c.id] = c;
    }
    final allCategories = await categoryRepo.getAll();

    final itemsPayload = <Map<String, dynamic>>[];
    // 自定义图标跟条目一起加密：图标本身就能看出用户有哪些账号
    final iconsPayload = <String, String>{};
    Future<void> addIcon(String name) async {
      try {
        final iconFile = await IconStorage.getFile(name);
        if (await iconFile.exists()) {
          iconsPayload[name] = base64Encode(await iconFile.readAsBytes());
        }
      } catch (e) {
        // 图标文件不存在，跳过；恢复时该条目降级为默认图标
        debugPrint('[BackupService] 图标读取失败，已跳过: $name ($e)');
      }
    }

    for (final detail in allDetails) {
      final item = detail.item;

      itemsPayload.add({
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
        'deletedAt': item.deletedAt,
        'iconType': item.iconType.dbValue,
        'iconValue': item.iconValue,
        'plainJson': detail.toEncryptedJson(),
      });

      // 仅 custom 图标需要打包文件；auto/preset 只存字符串值，不打包文件
      if (item.iconType == VaultIconType.custom && item.iconValue != null) {
        await addIcon(item.iconValue!);
      }
    }

    final itemIds = {for (final d in allDetails) d.item.id};
    final conflictsPayload = <Map<String, dynamic>>[];
    for (final id in conflicts.keys.toList()..sort()) {
      final c = conflicts[id]!;
      if (!itemIds.contains(c.itemId)) continue;
      // 坏掉的一份用户也看不到，不能让它拦住整个备份
      final String content;
      try {
        content = await FieldEncryptor.decrypt(c.encryptedData, macKey);
      } catch (e) {
        debugPrint('[BackupService] 冲突副本读取失败，已跳过 (${e.runtimeType})');
        continue;
      }
      if (!isConflictCopy(content)) continue;
      conflictsPayload.add({
        'id': c.id,
        'itemId': c.itemId,
        'updatedAt': c.updatedAt,
        'editor': c.editor,
        'content': content,
      });
      if (_copyIcon(content) case final icon?) await addIcon(icon);
    }

    final categoriesPayload = <Map<String, dynamic>>[];
    for (final cat in allCategories) {
      categoriesPayload.add({
        'id': cat.id,
        'name': cat.name,
        'icon': cat.icon,
        'colorValue': cat.colorValue,
        'parentId': cat.parentId,
        'sortOrder': cat.sortOrder,
      });
    }

    // 条目、分类、自定义图标、没选的冲突一起加密，都受主密码保护。没有自定义图标或
    // 冲突时不写那个字段，payload 和以前一样，指纹不变，升级后不会平白多写一份备份
    final payloadStr = jsonEncode({
      'items': itemsPayload,
      'categories': categoriesPayload,
      if (iconsPayload.isNotEmpty) 'icons': iconsPayload,
      if (conflictsPayload.isNotEmpty) 'conflicts': conflictsPayload,
    });

    // 读取 PBKDF2 salt（用于 import 时重新派生 fieldKey）
    final prefs = await SharedPreferences.getInstance();
    final pbkdf2Salt = prefs.getString(_saltPrefKey) ?? '';
    final vaultId = await ensureVaultId(vaultRepo.db);

    // 指纹覆盖解密后能看到的全部内容（图标在 payload 里），加上 salt（改主密码后
    // 旧备份要旧密码才能解开，内容没变也得写一份新的）。用 fieldKey 做 HMAC，
    // 指纹存在 SharedPreferences 里也推不出内容。
    final message = BytesBuilder(copy: false)
      ..add(utf8.encode(payloadStr))
      ..addByte(0)
      ..add(utf8.encode(pbkdf2Salt))
      ..addByte(0)
      ..add(utf8.encode(vaultId));
    final mac = await Hmac.sha256().calculateMac(
      message.takeBytes(),
      secretKey: SecretKey(macKey),
    );
    macKey.fillRange(0, macKey.length, 0);

    return PreparedBackup._(
      payload: payloadStr,
      saltBase64: pbkdf2Salt,
      vaultId: vaultId,
      fingerprint: base64Encode(mac.bytes),
    );
  }

  /// 加密并打包成 zip。
  static Future<Uint8List> encodeBackup(
    PreparedBackup prepared,
    Uint8List fieldKey,
  ) async {
    if (fieldKey.every((b) => b == 0)) {
      throw FieldKeyWipedError();
    }
    final encryptionKey = Uint8List.fromList(fieldKey);
    final encrypted =
        await FieldEncryptor.encrypt(prepared.payload, encryptionKey);
    encryptionKey.fillRange(0, encryptionKey.length, 0);

    final archive = Archive();

    final dataJson = jsonEncode({
      'version': _backupVersion,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
      'pbkdf2SaltBase64': prepared.saltBase64,
      'vaultId': prepared.vaultId,
      'encryptedPayload': encrypted,
    });

    final dataBytes = utf8.encode(dataJson);
    archive.addFile(ArchiveFile('data.json', dataBytes.length, dataBytes));

    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  /// 导出加密备份并通过系统分享
  ///
  /// [shareSubjectPrefix] 是分享对话框 subject 的本地化前缀（如 "Keystow Backup"），
  /// 调用方从 `AppLocalizations` 取，service 内部把时间戳拼到后面。
  /// [sharePositionOrigin] 是 iPad 分享弹窗的锚点，iPad 上不传会直接报错。
  ///
  /// 返回 true 表示 iPhone 上存进了 Keystow 自己的文件夹：卸载时会一起删掉，界面要提醒。
  static Future<bool> export(
    VaultRepository vaultRepo,
    CategoryRepository categoryRepo,
    Uint8List fieldKey, {
    required String shareSubjectPrefix,
    Rect? sharePositionOrigin,
  }) async {
    final zipBytes =
        await generateBackupBytes(vaultRepo, categoryRepo, fieldKey);

    final dir = await getTemporaryDirectory();
    final now = DateTime.now();
    // 文件名含微秒，避免用户连续两次导出时临时文件互相覆盖
    final ts = now
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-')
        .substring(0, 19);
    final uniqueSuffix = now.microsecondsSinceEpoch.toString();
    final file = File(
      '${dir.path}/password_vault_backup_${ts}_$uniqueSuffix.pvbak',
    );
    await file.writeAsBytes(zipBytes);

    final before = await _backupsInAppFolder();
    Future<void> share() => Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/octet-stream')],
      subject: '$shareSubjectPrefix $ts',
      sharePositionOrigin: sharePositionOrigin,
    );

    try {
      // iPhone 的分享面板开着时触摸到不了 App，照常计时的话 30 秒就锁了，后面的
      // 提醒也弹不出来
      await (defaultTargetPlatform == TargetPlatform.iOS
          ? AutoLockHold.during(share)
          : share());
    } finally {
      if (await file.exists()) await file.delete();
    }
    return (await _backupsInAppFolder()).difference(before).isNotEmpty;
  }

  /// “文件”App 里 Keystow 文件夹中的备份。分享面板不说存到了哪里，存的时候还能改
  /// 名字，只能前后各看一次。其他系统上没有这个文件夹，是空的。
  static Future<Set<String>> _backupsInAppFolder() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return const {};
    try {
      final dir = await getApplicationDocumentsDirectory();
      return {
        await for (final entity in dir.list(recursive: true))
          if (entity is File && entity.path.endsWith('.pvbak')) entity.path,
      };
    } catch (e) {
      debugPrint('Look for backups in app folder failed: ${e.runtimeType}');
      return const {};
    }
  }

  /// 从备份文件导入
  ///
  /// 等于 [decrypt] 再 [importDecrypted]。界面上要在选模式前显示备份时间和条数、
  /// 密码输错时让用户重输，所以分成两步调用。
  ///
  /// 整个导入在单个 DB 事务内完成。
  /// 若某条分类/条目本身格式非法，会记录到 errors 并跳过该条；
  /// 其余合法数据仍会提交。已存在的条目/分类按原 id 跳过，支持幂等重复导入。
  static Future<ImportResult> import(
    Uint8List fileBytes,
    String password,
    VaultRepository vaultRepo,
    CategoryRepository categoryRepo, {
    BackupImportMode mode = BackupImportMode.overwrite,
  }) async {
    final backup = await decrypt(fileBytes, password);
    return importDecrypted(backup, vaultRepo, categoryRepo, mode: mode);
  }

  /// 读出备份头（不需要密码）：版本、创建时间、写入它的库。
  ///
  /// 自动检测格式：
  ///   - zip（以 PK 魔数开头）→ v2 / v3 格式
  ///   - 其他 → v1 旧 JSON 格式，无图标/分类/废纸篓
  ///
  /// 不是备份文件或已损坏时抛 [VaultErrorKind.backupCorrupted]；版本号比这个
  /// App 能读的高时抛 [VaultErrorKind.backupNewerVersion]（提示升级）。
  static BackupHeader readHeader(Uint8List fileBytes) =>
      _parse(fileBytes).header;

  /// 用 [password] 解开备份。
  ///
  /// 密码不对时抛 [VaultErrorKind.backupWrongPassword]，可以让用户直接重输；
  /// 其他错误同 [readHeader]。
  static Future<DecryptedBackup> decrypt(
    Uint8List fileBytes,
    String password,
  ) async {
    final parsed = _parse(fileBytes);
    final header = parsed.header;

    final keys = await _deriveBackupKeys(password, parsed.saltBase64);
    final String payloadStr;
    try {
      payloadStr =
          await FieldEncryptor.decrypt(parsed.encryptedPayload, keys.fieldKey);
    } on SecretBoxAuthenticationError {
      // AES-GCM 校验不过：绝大多数情况是密码不对（也可能被篡改，分不出来）
      throw const VaultOperationException(
        VaultErrorKind.backupWrongPassword,
        detail: 'wrong password or payload tampered',
      );
    } catch (_) {
      throw const VaultOperationException(
        VaultErrorKind.backupCorrupted,
        detail: 'payload malformed',
      );
    }

    // v1 是 List，v2 兼容 List，v3 是 {items, categories, icons, conflicts}
    List<dynamic> itemsRaw;
    List<dynamic> categoriesRaw;
    var iconsRaw = const <String, dynamic>{};
    var conflictsRaw = const <dynamic>[];
    try {
      final decoded = jsonDecode(payloadStr);
      if (decoded is List) {
        itemsRaw = decoded;
        categoriesRaw = const [];
      } else if (decoded is Map<String, dynamic> && header.version >= 2) {
        itemsRaw = (decoded['items'] as List<dynamic>?) ?? const [];
        categoriesRaw = (decoded['categories'] as List<dynamic>?) ?? const [];
        final icons = decoded['icons'];
        if (icons is Map<String, dynamic>) iconsRaw = icons;
        final conflicts = decoded['conflicts'];
        if (conflicts is List) conflictsRaw = conflicts;
      } else {
        throw const FormatException('unexpected payload shape');
      }
    } catch (_) {
      throw const VaultOperationException(
        VaultErrorKind.backupCorrupted,
        detail: 'payload parse failed',
      );
    }

    return DecryptedBackup._(
      header: header,
      itemsRaw: itemsRaw,
      categoriesRaw: categoriesRaw,
      iconsRaw: iconsRaw,
      conflictsRaw: conflictsRaw,
      archive: parsed.archive,
    );
  }

  /// 把 [decrypt] 解开的备份写进当前库。
  static Future<ImportResult> importDecrypted(
    DecryptedBackup backup,
    VaultRepository vaultRepo,
    CategoryRepository categoryRepo, {
    BackupImportMode mode = BackupImportMode.overwrite,
  }) {
    return _writeImport(
      itemsRaw: backup.itemsRaw,
      categoriesRaw: backup.categoriesRaw,
      iconsRaw: backup.iconsRaw,
      conflictsRaw: backup.conflictsRaw,
      archive: backup.archive,
      vaultRepo: vaultRepo,
      categoryRepo: categoryRepo,
      mode: mode,
    );
  }

  static _ParsedBackup _parse(Uint8List fileBytes) {
    // zip 文件以 PK（0x50 0x4B）开头
    final isZip =
        fileBytes.length > 2 && fileBytes[0] == 0x50 && fileBytes[1] == 0x4B;

    Archive? archive;
    final Map<String, dynamic> map;
    if (isZip) {
      try {
        archive = ZipDecoder().decodeBytes(fileBytes);
      } catch (_) {
        throw const VaultOperationException(
          VaultErrorKind.backupCorrupted,
          detail: 'invalid file format',
        );
      }
      final dataFile = archive.findFile('data.json');
      if (dataFile == null) {
        throw const VaultOperationException(
          VaultErrorKind.backupCorrupted,
          detail: 'missing data.json',
        );
      }
      try {
        map = jsonDecode(utf8.decode(dataFile.content as List<int>))
            as Map<String, dynamic>;
      } catch (_) {
        throw const VaultOperationException(
          VaultErrorKind.backupCorrupted,
          detail: 'data.json invalid',
        );
      }
    } else {
      try {
        map = jsonDecode(utf8.decode(fileBytes)) as Map<String, dynamic>;
      } catch (_) {
        throw const VaultOperationException(
          VaultErrorKind.backupCorrupted,
          detail: 'invalid file format',
        );
      }
    }

    // 文件选择器不限类型，选到别的 JSON 时字段类型可能不对，要当作无效文件而不是抛类型错误
    final version = map['version'];
    if (version is int && version > kMaxSupportedBackupVersion) {
      throw VaultOperationException(
        VaultErrorKind.backupNewerVersion,
        detail: 'unsupported version: $version',
      );
    }
    final supported = isZip ? (version == 2 || version == 3) : version == 1;
    if (!supported) {
      throw VaultOperationException(
        VaultErrorKind.backupCorrupted,
        detail: 'unsupported version: $version',
      );
    }

    final pbkdf2Salt = map['pbkdf2SaltBase64'];
    final encryptedPayload = map['encryptedPayload'];
    if (pbkdf2Salt is! String ||
        pbkdf2Salt.isEmpty ||
        encryptedPayload is! String ||
        encryptedPayload.isEmpty) {
      throw const VaultOperationException(
        VaultErrorKind.backupCorrupted,
        detail: 'missing salt or payload',
      );
    }

    final createdAt = map['createdAt'];
    final vaultId = map['vaultId'];
    return _ParsedBackup(
      header: BackupHeader(
        version: version as int,
        createdAt: createdAt is int
            ? DateTime.fromMillisecondsSinceEpoch(createdAt)
            : null,
        vaultId: vaultId is String && vaultIdPattern.hasMatch(vaultId)
            ? vaultId
            : null,
      ),
      saltBase64: pbkdf2Salt,
      encryptedPayload: encryptedPayload,
      archive: archive,
    );
  }

  /// 放到后台 isolate，否则界面会卡住好几秒
  static Future<DerivedKeys> _deriveBackupKeys(
    String password,
    String pbkdf2Salt,
  ) async {
    try {
      return await KeyDerivationService.deriveKeysInBackground(
        password: password,
        saltBase64: pbkdf2Salt,
      );
    } on FormatException {
      throw const VaultOperationException(
        VaultErrorKind.backupCorrupted,
        detail: 'invalid salt',
      );
    }
  }

  /// 备份里某个自定义图标的字节：新备份在加密的 payload 里，旧备份在 zip 的
  /// icons/ 下。都没有或内容坏了时返回 null（条目改用默认图标）。
  static Uint8List? _backupIconBytes(
    String name,
    Map<String, dynamic> iconsRaw,
    Archive? archive,
  ) {
    try {
      final encoded = iconsRaw[name];
      if (encoded is String) return base64Decode(encoded);
      final entry = archive?.findFile('icons/$name');
      if (entry != null) return Uint8List.fromList(entry.content as List<int>);
    } catch (e) {
      debugPrint('[BackupService] 备份里的图标读不出来 (${e.runtimeType})');
    }
    return null;
  }

  /// 冲突副本用的自定义图标。[content] 要先过 [isConflictCopy]
  static String? _copyIcon(String content) {
    final copy = jsonDecode(content) as Map<String, dynamic>;
    return copy['iconType'] == VaultIconType.custom.dbValue
        ? copy['iconValue'] as String?
        : null;
  }

  /// 写回还没选的冲突。[itemIds] 是这次写入的条目，其余的保留当前数据，不动它们。
  static Future<void> _restoreConflicts(
    AppDatabase db,
    Uint8List fieldKey,
    List<dynamic> conflictsRaw,
    Set<String> itemIds,
    Map<String, dynamic> iconsRaw,
    Set<String> iconsToCleanup,
  ) async {
    for (final raw in conflictsRaw) {
      if (raw
          case {
            'id': final String id,
            'itemId': final String itemId,
            'updatedAt': final int updatedAt,
            'content': final String content,
          }
          when id.isNotEmpty &&
              itemIds.contains(itemId) &&
              isConflictCopy(content)) {
        final icon = _copyIcon(content);
        if (icon != null) {
          iconsToCleanup.remove(icon);
          final bytes = _backupIconBytes(icon, iconsRaw, null);
          try {
            if (bytes != null) await IconStorage.saveImage(bytes, icon);
          } catch (_) {
            // 没有图标文件时，选这一份会改用现在的图标
          }
        }
        final editor = raw['editor'];
        await db.into(db.syncConflicts).insert(
              SyncConflictsCompanion.insert(
                id: id,
                itemId: itemId,
                encryptedData: await FieldEncryptor.encrypt(content, fieldKey),
                updatedAt: updatedAt,
                editor: drift.Value(editor is String ? editor : null),
              ),
              mode: drift.InsertMode.insertOrIgnore,
            );
      }
    }
  }

  // ── 统一写入 ──────────────────────────────────────────────────────
  //
  // 在单个事务内：先写分类、再写条目。
  //  - merge 模式：相同 id 跳过（保留当前数据）
  //  - overwrite 模式：相同 id 用备份覆盖（恢复语义），并清理被覆盖
  //    条目残留的旧自定义图标文件
  // 导入期间禁用 VaultRepository.onChanged，避免每条触发自动备份；
  // 全部成功后手动触发一次 onChanged，交由自动备份完成一次整库备份。

  static Future<ImportResult> _writeImport({
    required List<dynamic> itemsRaw,
    required List<dynamic> categoriesRaw,
    required Map<String, dynamic> iconsRaw,
    required List<dynamic> conflictsRaw,
    required Archive? archive,
    required VaultRepository vaultRepo,
    required CategoryRepository categoryRepo,
    required BackupImportMode mode,
  }) async {
    final fieldKey = vaultRepo.fieldKey;
    final db = vaultRepo.db;

    final prevOnChanged = vaultRepo.onChanged;
    vaultRepo.onChanged = null;

    int imported = 0;
    int skipped = 0;
    int skippedInTrash = 0;
    int replaced = 0;
    int categoriesImported = 0;
    final errors = <String>[];
    // 失败条目的标题，结果里列给用户看
    final failedTitles = <String>[];
    void itemFailed(int i, String reason) {
      errors.add('条目 $i: $reason');
      final raw = itemsRaw[i];
      final title = raw is Map ? raw['title'] : null;
      failedTitles
          .add(title is String && title.isNotEmpty ? title : '#${i + 1}');
    }

    // overwrite 模式下被覆盖的旧自定义图标文件名，事务提交后再删除
    final iconsToCleanup = <String>{};

    try {
      await db.transaction(() async {
        // 恢复出来的旧内容不能直接推给其他设备，先停下来问用户
        if (mode == BackupImportMode.overwrite) await pauseSyncAfterRestore(db);

        // 和其他设备同步过、后来彻底删除的条目。追加时把它们找回来，也要先停下来问，
        // 否则旧内容会直接推给其他设备，盖掉那边的“已删”
        final purged = {
          for (final r in await (db.select(db.syncRecords)
                ..where(
                  (t) =>
                      t.kind.equals(SyncKinds.item) &
                      t.deleted.equals(0).not() &
                      t.contentVersion.equals('{}').not(),
                ))
              .get())
            r.id,
        };
        final written = <String>{};
        // 恢复的都算这台设备新改的，和现在一模一样的也算：用户选了“更新其他设备”的话，
        // 那边删掉的才会回来
        Future<void> markChanged(int kind, String id) async {
          if (mode != BackupImportMode.overwrite) return;
          await (db.update(db.syncRecords)
                ..where((t) => t.kind.equals(kind) & t.id.equals(id)))
              .write(const SyncRecordsCompanion(dirty: drift.Value(3)));
        }

        // 预加载现有条目（含图标信息），用于覆盖判断与旧图标清理
        final existingItems = await db.select(db.vaultItems).get();
        final existingItemMap = {for (final r in existingItems) r.id: r};
        final existingCategoryIds =
            (await db.getAllCategories()).map((c) => c.id).toSet();

        // 先插入分类（被条目外键引用）
        final now = DateTime.now().millisecondsSinceEpoch;
        for (int i = 0; i < categoriesRaw.length; i++) {
          try {
            final cat = categoriesRaw[i] as Map<String, dynamic>;
            final id = cat['id'] as String?;
            if (id == null || id.isEmpty) {
              errors.add('分类 $i: 缺少 id');
              continue;
            }
            final exists = existingCategoryIds.contains(id);
            if (exists && mode == BackupImportMode.merge) continue;
            final companion = CategoriesCompanion(
              id: drift.Value(id),
              name: drift.Value(cat['name'] as String? ?? 'Untitled'),
              icon: drift.Value(cat['icon'] as String?),
              colorValue: drift.Value(cat['colorValue'] as int?),
              parentId: drift.Value(cat['parentId'] as String?),
              sortOrder: drift.Value(cat['sortOrder'] as int? ?? 0),
              createdAt: drift.Value(now),
              updatedAt: drift.Value(now),
            );
            if (exists) {
              await db.updateCategory(companion);
            } else {
              await db.insertCategory(companion);
              existingCategoryIds.add(id);
            }
            await markChanged(SyncKinds.category, id);
            categoriesImported++;
          } catch (e) {
            errors.add('分类 $i: $e');
          }
        }

        // 再插入条目（preserveMetadata + 原 id 去重）
        for (int i = 0; i < itemsRaw.length; i++) {
          try {
            final item = itemsRaw[i] as Map<String, dynamic>;
            final originalId = item['id'] as String?;
            if (originalId == null || originalId.isEmpty) {
              itemFailed(i, '缺少 id');
              continue;
            }
            final existingRow = existingItemMap[originalId];
            if (existingRow != null && mode == BackupImportMode.merge) {
              skipped++;
              if (existingRow.deletedAt != null) skippedInTrash++;
              continue;
            }

            // 别的工具或更新版本写的备份可能带着不认识的类型。写进去的话，读列表时
            // VaultItemTypeX.fromDb 会抛 RangeError，整个密码库和自动备份都没法用
            final type = item['type'];
            if (type is! int ||
                type < 0 ||
                type >= VaultItemType.values.length) {
              itemFailed(i, '不支持的类型 $type');
              continue;
            }

            // 内容解析不了的条目不能写进去：详情页打不开还是小事，之后每次备份和导出
            // 都要解析全部条目，有一条失败就整体失败。放在存图标之前，免得留下孤儿文件
            final plainJson = item['plainJson'] as String;
            VaultItemDetail.fromDecryptedJson(
              VaultItemModel(
                id: originalId,
                type: VaultItemTypeX.fromDb(type),
                title: '',
                isFavorite: false,
                createdAt: 0,
                updatedAt: 0,
                useCount: 0,
              ),
              plainJson,
            );

            // 读取图标信息
            var iconType = VaultIconTypeX.fromDb(item['iconType'] as int? ?? 0);
            var iconValue = item['iconValue'] as String?;

            // 恢复 custom 图标文件
            if (iconType == VaultIconType.custom && iconValue != null) {
              if (!IconStorage.isSafeFilename(iconValue)) {
                // 条目照常导入，只是换成默认图标：和图标文件缺失一样处理，
                // 不能既算导入成功又算失败
                debugPrint('[BackupService] 条目 $i 的图标文件名非法，已改用默认图标');
                iconType = VaultIconType.auto;
                iconValue = null;
              } else {
                final iconBytes =
                    _backupIconBytes(iconValue, iconsRaw, archive);
                if (iconBytes != null) {
                  try {
                    await IconStorage.saveImage(iconBytes, iconValue);
                  } catch (_) {
                    iconType = VaultIconType.auto;
                    iconValue = null;
                  }
                } else {
                  iconType = VaultIconType.auto;
                  iconValue = null;
                }
              }
            }

            // 校验外键：若引用了不存在的分类则降级为无分类
            var categoryId = item['categoryId'] as String?;
            if (categoryId != null &&
                !existingCategoryIds.contains(categoryId)) {
              categoryId = null;
            }

            final encryptedData =
                await FieldEncryptor.encrypt(plainJson, fieldKey);

            // 废纸篓里的条目从导入这一刻重新计 30 天。沿用备份里的删除时间的话，
            // 旧备份里的条目下次解锁就被过期清理彻底删掉，想找回误删的条目也来不及
            final deletedAt = (item['deletedAt'] as int?) == null ? null : now;

            final companion = VaultItemsCompanion(
              id: drift.Value(originalId),
              categoryId: drift.Value(categoryId),
              type: drift.Value(type),
              title: drift.Value(item['title'] as String),
              subtitle: drift.Value(item['subtitle'] as String?),
              isFavorite:
                  drift.Value((item['isFavorite'] as bool? ?? false) ? 1 : 0),
              encryptedData: drift.Value(encryptedData),
              createdAt: drift.Value(item['createdAt'] as int),
              updatedAt: drift.Value(item['updatedAt'] as int),
              lastUsedAt: drift.Value(item['lastUsedAt'] as int?),
              useCount: drift.Value(item['useCount'] as int? ?? 0),
              deletedAt: drift.Value(deletedAt),
              iconType: drift.Value(iconType.dbValue),
              iconValue: drift.Value(iconValue),
            );

            if (existingRow != null) {
              // overwrite：若旧条目持有 custom 图标且文件名不同，
              // 标记旧文件待删除（避免磁盘残留与潜在的明文/品牌信息泄漏）
              if (existingRow.iconType == VaultIconType.custom.dbValue &&
                  existingRow.iconValue != null &&
                  existingRow.iconValue != iconValue) {
                iconsToCleanup.add(existingRow.iconValue!);
              }
              await db.updateVaultItem(companion);
              existingItemMap[originalId] = await (db.select(db.vaultItems)
                    ..where((t) => t.id.equals(originalId)))
                  .getSingle();
              replaced++;
            } else {
              // 放在写条目之前：停不下来就不能写进去
              if (mode == BackupImportMode.merge &&
                  purged.contains(originalId)) {
                await pauseSyncAfterRestore(db);
              }
              await db.insertVaultItem(companion);
              existingItemMap[originalId] = await (db.select(db.vaultItems)
                    ..where((t) => t.id.equals(originalId)))
                  .getSingle();
              imported++;
            }
            await markChanged(SyncKinds.item, originalId);
            written.add(originalId);
          } catch (e) {
            itemFailed(i, '$e');
          }
        }
        await _restoreConflicts(
          db,
          fieldKey,
          conflictsRaw,
          written,
          iconsRaw,
          iconsToCleanup,
        );
      });
    } finally {
      vaultRepo.onChanged = prevOnChanged;
    }

    // 事务提交后再清理被覆盖条目残留的旧自定义图标文件
    for (final filename in iconsToCleanup) {
      try {
        await IconStorage.delete(filename);
      } catch (_) {
        // 单个图标删除失败不影响导入结果
      }
    }

    // 整库发生变更，手动触发一次 onChanged（由防抖合并为单次自动备份）
    if (imported > 0 || replaced > 0 || categoriesImported > 0) {
      prevOnChanged?.call();
    }

    // 界面上显示的是“跳过 N 条”，不能把分类算进去
    return ImportResult(
      imported: imported,
      skipped: skipped,
      skippedInTrash: skippedInTrash,
      replaced: replaced,
      errors: errors,
      failedTitles: failedTitles,
    );
  }
}

/// [BackupService.prepareBackup] 的结果：还没加密的备份内容和它的指纹。
///
/// [payload] 是明文，用完就丢，不要存下来。
class PreparedBackup {
  final String payload;
  final String saltBase64;
  final String vaultId;

  /// 加密前内容的 HMAC-SHA256（base64）。备份文件每次加密的字节都不同，
  /// 判断内容有没有变只能比这个。
  final String fingerprint;

  const PreparedBackup._({
    required this.payload,
    required this.saltBase64,
    required this.vaultId,
    required this.fingerprint,
  });
}

/// 备份头里不需要密码就能读的信息。
class BackupHeader {
  final int version;

  /// 备份生成的时间；很老的备份可能没有。
  final DateTime? createdAt;

  /// 写入这份备份的密码库（A3 之后的备份才有）。
  final String? vaultId;

  const BackupHeader({required this.version, this.createdAt, this.vaultId});
}

/// [BackupService.decrypt] 解开的备份，交给 [BackupService.importDecrypted] 写入。
///
/// 里面是明文，用完就丢。
class DecryptedBackup {
  final BackupHeader header;
  final List<dynamic> itemsRaw;
  final List<dynamic> categoriesRaw;

  /// 自定义图标 {文件名: base64(PNG)}；旧备份没有，图标在 [archive] 的 icons/ 下。
  final Map<String, dynamic> iconsRaw;

  /// 还没选的冲突；没有冲突的备份、旧备份是空的。
  final List<dynamic> conflictsRaw;
  final Archive? archive;

  const DecryptedBackup._({
    required this.header,
    required this.itemsRaw,
    required this.categoriesRaw,
    required this.iconsRaw,
    required this.conflictsRaw,
    required this.archive,
  });

  /// 条目数（含废纸篓里的）。
  int get itemCount => itemsRaw.length;

  /// 废纸篓里的条目数。
  int get trashCount => itemsRaw
      .where((e) => e is Map<String, dynamic> && e['deletedAt'] != null)
      .length;
}

class _ParsedBackup {
  final BackupHeader header;
  final String saltBase64;
  final String encryptedPayload;
  final Archive? archive;

  const _ParsedBackup({
    required this.header,
    required this.saltBase64,
    required this.encryptedPayload,
    required this.archive,
  });
}
