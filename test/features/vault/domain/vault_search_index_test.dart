import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/domain/vault_search_index.dart';

VaultItemModel _model(String id, String title, {VaultItemType? type}) =>
    VaultItemModel(
      id: id,
      type: type ?? VaultItemType.login,
      title: title,
      isFavorite: false,
      createdAt: 1,
      updatedAt: 1,
      useCount: 0,
    );

void main() {
  VaultSearchIndex indexOf(List<VaultItemDetail> details) {
    final index = VaultSearchIndex();
    for (final d in details) {
      index.put(d.item.id, d.item.updatedAt, VaultSearchDocument.fromDetail(d));
    }
    return index;
  }

  final details = [
    VaultItemDetail(
      item: _model('bank', '中国银行'),
      loginData: const LoginData(username: 'zhang'),
    ),
    VaultItemDetail(
      item: _model('gh', 'GitHub'),
      loginData: const LoginData(
        username: 'octo@example.com',
        urls: ['https://github.com/login?next=/secret-path'],
        notes: 'Work account, recovery codes in drawer',
      ),
    ),
    VaultItemDetail(
      item: _model('note', 'Wifi', type: VaultItemType.secureNote),
      secureNoteData: const SecureNoteData(notes: 'Router PASSWORD is hunter2'),
    ),
    VaultItemDetail(
      item: _model('card', 'Visa', type: VaultItemType.card),
      cardData: const CardData(cardholderName: 'Li Lei', notes: 'travel'),
    ),
  ];
  final order = [for (final d in details) d.item.id];

  test('标题、用户名、网址主机名、备注都能搜到，不区分大小写', () {
    final index = indexOf(details);
    expect(index.search('github', order), ['gh']);
    expect(index.search('OCTO@', order), ['gh']);
    expect(index.search('drawer', order), ['gh']);
    expect(index.search('hunter2', order), ['note']);
    expect(index.search('li lei', order), ['card']);
    expect(index.search('travel', order), ['card']);
  });

  test('网址只按主机名搜，路径和参数不参与', () {
    final index = indexOf(details);
    expect(index.search('github.com', order), ['gh']);
    expect(index.search('secret-path', order), isEmpty);
  });

  test('中文标题能按全拼和首字母搜，拼音里的空格不影响', () {
    final index = indexOf(details);
    expect(index.search('zhongguo', order), ['bank']);
    expect(index.search('yin hang', order), ['bank']);
    expect(index.search('zgyh', order), ['bank']);
    expect(index.search('银行', order), ['bank']);
  });

  test('标题命中的排在只命中其他字段的前面', () {
    final index = indexOf([
      VaultItemDetail(
        item: _model('a', 'Other'),
        loginData: const LoginData(notes: 'mail me'),
      ),
      VaultItemDetail(item: _model('b', 'Mail'), loginData: const LoginData()),
    ]);
    expect(index.search('mail', ['a', 'b']), ['b', 'a']);
  });

  test('查询词首尾空格忽略，空查询没有结果', () {
    final index = indexOf(details);
    expect(index.search(' github ', order), ['gh']);
    expect(index.search('   ', order), isEmpty);
  });

  test('不在列表顺序里的条目（已删除）不返回', () {
    final index = indexOf(details);
    expect(index.search('github', ['bank']), isEmpty);
  });

  test('解不开的条目按标题和副标题索引', () {
    final index = VaultSearchIndex()
      ..put(
        'x',
        1,
        VaultSearchDocument.fromModel(
          _model('x', '招商').copyWith(subtitle: 'me@x.com'),
        ),
      );
    expect(index.search('zs', ['x']), ['x']);
    expect(index.search('me@x', ['x']), ['x']);
  });

  test('清空和保留', () {
    final index = indexOf(details);
    index.retainOnly({'gh'});
    expect(index.length, 1);
    expect(index.isFresh('gh', 1), isTrue);
    expect(index.isFresh('gh', 2), isFalse);
    index.clear();
    expect(index.length, 0);
  });
}
