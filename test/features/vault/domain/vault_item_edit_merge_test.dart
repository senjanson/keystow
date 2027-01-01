import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/features/vault/domain/vault_item_edit_merge.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

const _item = VaultItemModel(
  id: 'a',
  type: VaultItemType.login,
  title: 'GitHub',
  subtitle: 'me',
  isFavorite: false,
  createdAt: 1,
  updatedAt: 1,
  useCount: 0,
);

VaultItemDetail _login({
  VaultItemModel item = _item,
  List<String> urls = const ['a.com'],
  String? username = 'me',
  String? password = 'old',
  String? totp,
  String? notes,
  List<CustomField> customFields = const [],
  List<PasswordHistoryEntry> history = const [],
}) =>
    VaultItemDetail(
      item: item,
      loginData: LoginData(
        urls: urls,
        username: username,
        password: password,
        totp: totp,
        notes: notes,
        customFields: customFields,
        passwordHistory: history,
      ),
    );

void main() {
  VaultItemEditMerge merge(
    VaultItemDetail base,
    VaultItemDetail edited,
    VaultItemDetail current,
  ) =>
      mergeVaultItemEdit(
        base: base,
        edited: edited,
        current: current,
        now: 100,
      );
  List<(String, int)> history(VaultItemDetail d) => [
        for (final h in d.loginData!.passwordHistory) (h.password, h.changedAt),
      ];

  test('库里没变：和表单一样，改掉的密码进历史', () {
    final m = merge(
      _login(notes: ' x '),
      _login(password: 'new', notes: 'x'),
      _login(notes: ' x '),
    );
    expect(m.other, isNull);
    expect(m.merged.loginData!.password, 'new');
    expect(m.merged.loginData!.notes, 'x');
    expect(history(m.merged), [('old', 100)]);
  });

  test('每个字段分开算：用户改的和同步来的都留下', () {
    const pin = CustomField(name: 'pin', value: '1', hidden: true);
    final m = merge(
      _login(),
      _login(
        item: _item.copyWith(title: 'Work', isFavorite: true),
        notes: 'mine',
        totp: 'JBSWY3DPEHPK3PXP',
      ),
      _login(
        item: _item.copyWith(
          categoryId: 'c',
          iconType: VaultIconType.preset,
          iconValue: 'github',
        ),
        username: 'you',
        password: 'NEW',
        urls: ['a.com', 'b.com'],
        customFields: [pin],
        history: [const PasswordHistoryEntry(password: 'old', changedAt: 5)],
      ),
    );
    expect(m.other, isNull);
    final item = m.merged.item;
    expect(
      (item.title, item.subtitle, item.isFavorite, item.categoryId),
      ('Work', 'you', true, 'c'),
    );
    expect((item.iconType, item.iconValue), (VaultIconType.preset, 'github'));
    final login = m.merged.loginData!;
    expect(
      (login.username, login.password, login.notes, login.totp),
      ('you', 'NEW', 'mine', 'JBSWY3DPEHPK3PXP'),
    );
    expect(login.urls, ['a.com', 'b.com']);
    expect(login.customFields.single.value, '1');
    expect(history(m.merged), [('old', 5)], reason: '用户没改密码，历史不动');
  });

  test('密码两边都改了：用表单的，对方的进历史，不算冲突', () {
    final m = merge(
      _login(),
      _login(password: 'mine'),
      _login(
        password: 'theirs',
        history: [const PasswordHistoryEntry(password: 'old', changedAt: 5)],
      ),
    );
    expect(m.other, isNull);
    expect(m.merged.loginData!.password, 'mine');
    expect(history(m.merged), [('theirs', 100), ('old', 5)]);
  });

  test('其他内容两边都改了：另一份只在冲突的地方不同', () {
    final m = merge(
      _login(notes: 'n'),
      _login(notes: 'mine', urls: ['b.com']),
      _login(notes: 'theirs', username: 'you'),
    );
    expect(m.merged.loginData!.notes, 'mine');
    final other = m.other!.loginData!;
    expect(
      (other.notes, other.urls.single, other.username, other.password),
      ('theirs', 'b.com', 'you', 'old'),
    );
  });

  test('改成了一样的不算冲突', () {
    final m = merge(
      _login(),
      _login(item: _item.copyWith(title: 'Same'), notes: 'same'),
      _login(item: _item.copyWith(title: 'Same'), notes: 'same '),
    );
    expect(m.other, isNull);
    expect(m.merged.item.title, 'Same');
  });

  test('保存时顺带去掉的空格不算用户改的', () {
    final base = _login(
      item: _item.copyWith(title: ' GitHub'),
      urls: [' a.com', ''],
      notes: ' n ',
    );
    final m = merge(
      base,
      _login(notes: 'n'),
      _login(
        item: _item.copyWith(title: 'Remote'),
        urls: ['remote.com'],
        notes: 'remote',
      ),
    );
    expect(m.other, isNull);
    expect(m.merged.item.title, 'Remote');
    expect(m.merged.loginData!.urls, ['remote.com']);
    expect(m.merged.loginData!.notes, 'remote');
  });

  test('银行卡：卡号分组的空格不算改动，摘要跟着合并后的持卡人', () {
    final item = _item.copyWith(type: VaultItemType.card);
    VaultItemDetail card(String number, String holder, String cvv) =>
        VaultItemDetail(
          item: item,
          cardData: CardData(number: number, cardholderName: holder, cvv: cvv),
        );
    final m = merge(
      card('4111 1111', 'A', '1'),
      card('41111111', 'A', '2'),
      card('5222', 'B', '1'),
    );
    expect(m.other, isNull);
    final data = m.merged.cardData!;
    expect((data.number, data.cardholderName, data.cvv), ('5222', 'B', '2'));
    expect(m.merged.item.subtitle, 'B');
  });

  group('不认识的部分跟着自定义字段走', () {
    CustomField field(String name, String value, [Object? kind]) => CustomField(
          name: name,
          value: value,
          extra: {if (kind != null) 'kind': kind},
        );
    List<(String, String, Object?)> fields(VaultItemDetail d) => [
          for (final f in d.loginData!.customFields)
            (f.name, f.value, f.extra['kind']),
        ];

    test('改名、改值、换顺序、新加', () {
      final base = _login(
        customFields: [field('a', '1', 'x'), field('b', '2', 'y'), field('c', '3')],
      );
      final m = merge(
        base,
        _login(
          customFields: [
            field('新', '9'),
            field('c', '3'),
            field('b2', '2'),
            field('a', '5'),
          ],
        ),
        base,
      );
      expect(fields(m.merged), [
        ('新', '9', null),
        ('c', '3', null),
        ('b2', '2', 'y'),
        ('a', '5', 'x'),
      ]);
    });

    test('库里只是多了不认识的部分：不算两边都改过', () {
      final m = merge(
        _login(customFields: [field('a', '1')]),
        _login(customFields: [field('a', '2')]),
        _login(customFields: [field('a', '1', 'x')]),
      );
      expect(m.other, isNull);
      expect(fields(m.merged), [('a', '2', 'x')]);
    });
  });

  test('分得清改了内容、只改了分类或收藏、什么都没改', () {
    (bool, bool) edited(VaultItemDetail form) {
      final m = merge(
        _login(notes: ' n '),
        form,
        _login(item: _item.copyWith(deletedAt: 9), password: 'NEW'),
      );
      return (m.contentEdited, m.metaEdited);
    }

    expect(edited(_login(notes: 'n')), (false, false));
    expect(
      edited(_login(item: _item.copyWith(categoryId: 'c'), notes: 'n')),
      (false, true),
    );
    expect(
      edited(_login(item: _item.copyWith(isFavorite: true), notes: 'n')),
      (false, true),
    );
    expect(edited(_login(notes: 'm')), (true, false));
    expect(
      edited(_login(item: _item.copyWith(iconType: VaultIconType.preset))),
      (true, false),
    );
  });

  test('类型被换掉了：用表单的，库里那份整个留着', () {
    final m = merge(
      _login(),
      _login(notes: 'mine'),
      VaultItemDetail(
        item: _item.copyWith(type: VaultItemType.secureNote, title: 'Note'),
        secureNoteData: const SecureNoteData(notes: 'secret'),
      ),
    );
    expect(m.merged.item.type, VaultItemType.login);
    expect(m.merged.loginData!.notes, 'mine');
    expect(m.other!.item.type, VaultItemType.secureNote);
    expect(m.other!.secureNoteData!.notes, 'secret');
  });
}
