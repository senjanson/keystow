import '../../vault/data/vault_repository.dart';
import '../../vault/domain/vault_item_model.dart';

/// 将密码库导出为 Bitwarden 兼容的明文 CSV
class CsvExporter {
  /// 生成 CSV 字符串（仅含 login 和 note 类型）
  static Future<String> generate(VaultRepository repo) async {
    final items = await repo.getAll();
    final buf = StringBuffer();
    buf.writeln(
      'folder,favorite,type,name,notes,fields,reprompt,'
      'login_uri,login_username,login_password,login_totp',
    );

    for (final model in items) {
      final detail = await repo.getDetail(model.id);
      if (detail == null) continue;

      final fav = model.isFavorite ? '1' : '0';

      switch (model.type) {
        case VaultItemType.login:
          final d = detail.loginData ?? const LoginData();
          buf.writeln(_row([
            '',
            fav,
            'login',
            model.title,
            d.notes ?? '',
            '',
            '0',
            d.urls.firstOrNull ?? '',
            d.username ?? '',
            d.password ?? '',
            d.totp ?? '',
          ]));
        case VaultItemType.secureNote:
          final d = detail.secureNoteData;
          buf.writeln(_row([
            '',
            fav,
            'note',
            model.title,
            d?.notes ?? '',
            '',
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

  /// 将字段列表拼成一行 CSV（RFC 4180 转义）
  static String _row(List<String> fields) =>
      fields.map(_escape).join(',');

  static String _escape(String s) {
    if (s.contains(',') || s.contains('"') || s.contains('\n') || s.contains('\r')) {
      return '"${s.replaceAll('"', '""')}"';
    }
    return s;
  }
}
