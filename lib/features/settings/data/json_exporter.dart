import 'dart:convert';

import '../../categories/data/category_repository.dart';
import '../../categories/domain/category_model.dart';
import '../../vault/data/vault_repository.dart';
import '../../vault/domain/vault_item_model.dart';

/// 将密码库导出为 Bitwarden 兼容的明文 JSON（它的“未加密导出”格式）。
///
/// CSV 里放不下银行卡和身份信息；这个格式四种类型都有。本 App 的导入
/// （`BitwardenJsonExport`）读的也是它，导出的文件可以再导回来，也能导入
/// Bitwarden 等别的密码管理器。
///
/// 不导出废纸篓里的条目、自定义图标和使用统计：格式里没有对应的位置。
/// 要完整迁移用加密备份。
class JsonExporter {
  /// 生成 JSON 文本。传了 [categoryRepo] 时分类写成文件夹，导入时会变回分类。
  static Future<String> generate(
    VaultRepository repo, {
    CategoryRepository? categoryRepo,
  }) async {
    final details = await repo.getAllDetails();
    final categories = categoryRepo == null
        ? const <CategoryModel>[]
        : await categoryRepo.getAll();
    final folderIds = {for (final c in categories) c.id};

    return const JsonEncoder.withIndent('  ').convert({
      'encrypted': false,
      'folders': [
        for (final c in categories) {'id': c.id, 'name': c.name},
      ],
      'items': [for (final d in details) _item(d, folderIds)],
    });
  }

  /// Bitwarden 的条目类型：1 登录、2 安全备注、3 银行卡、4 身份。
  static Map<String, dynamic> _item(
    VaultItemDetail detail,
    Set<String> folderIds,
  ) {
    final model = detail.item;
    final String? notes;
    final List<CustomField> fields;
    final int type;
    final Map<String, dynamic> body;

    switch (model.type) {
      case VaultItemType.login:
        final d = detail.loginData ?? const LoginData();
        type = 1;
        notes = d.notes;
        fields = d.customFields;
        body = {
          'login': {
            'uris': [
              for (final url in d.urls) {'match': null, 'uri': url},
            ],
            'username': d.username,
            'password': d.password,
            'totp': d.totp,
          },
          'passwordHistory': d.passwordHistory.isEmpty
              ? null
              : [
                  for (final h in d.passwordHistory)
                    {
                      'lastUsedDate': _iso(h.changedAt),
                      'password': h.password,
                    },
                ],
        };
      case VaultItemType.secureNote:
        final d = detail.secureNoteData ?? const SecureNoteData(notes: '');
        type = 2;
        notes = d.notes;
        fields = d.customFields;
        body = {
          'secureNote': {'type': 0},
        };
      case VaultItemType.card:
        final d = detail.cardData ?? const CardData();
        type = 3;
        notes = d.notes;
        fields = d.customFields;
        final month = int.tryParse(d.expMonth?.trim() ?? '');
        body = {
          'card': {
            'cardholderName': d.cardholderName,
            'brand': d.brand,
            'number': d.number,
            // Bitwarden 存的是 "6"，这里的月份是两位
            'expMonth': month == null ? d.expMonth : month.toString(),
            'expYear': d.expYear,
            'code': d.cvv,
          },
        };
      case VaultItemType.identity:
        final d = detail.identityData ?? const IdentityData();
        type = 4;
        notes = d.notes;
        fields = d.customFields;
        body = {
          'identity': {
            'title': null,
            'firstName': d.firstName,
            'middleName': null,
            'lastName': d.lastName,
            // 这里的地址是一整段文字，不拆成省市邮编：拆错了比不拆更糟
            'address1': d.address,
            'address2': null,
            'address3': null,
            'city': null,
            'state': null,
            'postalCode': null,
            'country': null,
            'company': null,
            'email': d.email,
            'phone': d.phone,
            'ssn': null,
            'username': null,
            'passportNumber': null,
            'licenseNumber': null,
          },
        };
    }

    return {
      'id': model.id,
      'organizationId': null,
      'folderId': folderIds.contains(model.categoryId) ? model.categoryId : null,
      'type': type,
      'reprompt': 0,
      'name': model.title,
      'notes': (notes == null || notes.isEmpty) ? null : notes,
      'favorite': model.isFavorite,
      'fields': [
        for (final f in fields)
          {
            'name': f.name,
            'value': f.value,
            // 0 文本、1 隐藏
            'type': f.hidden ? 1 : 0,
            'linkedId': null,
          },
      ],
      ...body,
      'collectionIds': null,
      'creationDate': _iso(model.createdAt),
      'revisionDate': _iso(model.updatedAt),
      'deletedDate': null,
    };
  }

  static String _iso(int millis) =>
      DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true)
          .toIso8601String();
}
