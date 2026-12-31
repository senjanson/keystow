import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../categories/data/category_repository.dart';
import '../../vault/data/vault_repository.dart';
import '../../vault/domain/vault_item_model.dart';

/// 将密码库导出为 Bitwarden 兼容的明文 CSV
class CsvExporter {
  /// share_plus 在 Android 上把文件另存到 `<缓存目录>/share_plus/`，下次分享才清，
  /// 所以明文 CSV 会一直留着。分享返回时接收方可能还在读，不能马上删，过一会儿再删；
  /// 这期间进程被杀的话，启动时的清理会兜底。
  static void scheduleShareCopyCleanup(
    String exportedPath, {
    Duration delay = const Duration(minutes: 5),
  }) {
    final copy = File(
      p.join(p.dirname(exportedPath), 'share_plus', p.basename(exportedPath)),
    );
    Timer(delay, () => copy.delete().ignore());
  }

  /// 生成 CSV 字符串（仅含 login 和 note 类型）
  ///
  /// 传了 [categoryRepo] 时 folder 列写分类名，导入时会变回分类（B13）。
  static Future<String> generate(
    VaultRepository repo, {
    CategoryRepository? categoryRepo,
  }) async {
    final details = await repo.getAllDetails();
    final folders = <String, String>{
      if (categoryRepo != null)
        for (final c in await categoryRepo.getAll()) c.id: c.name,
    };
    final buf = StringBuffer();
    buf.writeln(
      'folder,favorite,type,name,notes,fields,reprompt,'
      'login_uri,login_username,login_password,login_totp',
    );

    for (final detail in details) {
      final model = detail.item;

      final fav = model.isFavorite ? '1' : '0';
      final folder = folders[model.categoryId] ?? '';

      switch (model.type) {
        case VaultItemType.login:
          final d = detail.loginData ?? const LoginData();
          buf.writeln(_row([
            folder,
            fav,
            'login',
            model.title,
            d.notes ?? '',
            _fields(d.customFields),
            '0',
            // Bitwarden 格式：多个网址用逗号拼在一列
            d.urls.join(','),
            d.username ?? '',
            d.password ?? '',
            d.totp ?? '',
          ]));
        case VaultItemType.secureNote:
          final d = detail.secureNoteData;
          buf.writeln(_row([
            folder,
            fav,
            'note',
            model.title,
            d?.notes ?? '',
            _fields(d?.customFields ?? const []),
            '0',
            '',
            '',
            '',
            '',
          ]));
        default:
          // Card / Identity 无对应 Bitwarden CSV 列，跳过
          break;
      }
    }

    return buf.toString();
  }

  /// Bitwarden 格式：每行一个 name: value
  static String _fields(List<CustomField> fields) =>
      fields.map((f) => '${f.name}: ${f.value}').join('\n');

  /// 将字段列表拼成一行 CSV（RFC 4180 转义）
  static String _row(List<String> fields) => fields.map(_escape).join(',');

  static String _escape(String s) {
    if (s.contains(',') ||
        s.contains('"') ||
        s.contains('\n') ||
        s.contains('\r')) {
      return '"${s.replaceAll('"', '""')}"';
    }
    return s;
  }
}
