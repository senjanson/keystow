import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';

void main() {
  group('pushPasswordHistory', () {
    test('密码变了把旧值压到最前面', () {
      final history = pushPasswordHistory(
        const [PasswordHistoryEntry(password: 'a', changedAt: 1)],
        oldPassword: 'b',
        newPassword: 'c',
        now: 2,
      );
      expect(history.map((e) => e.password), ['b', 'a']);
      expect(history.first.changedAt, 2);
    });

    test('密码没变、原来没有密码时不记', () {
      const history = [PasswordHistoryEntry(password: 'a', changedAt: 1)];
      expect(
        pushPasswordHistory(history, oldPassword: 'x', newPassword: 'x', now: 2),
        same(history),
      );
      expect(
        pushPasswordHistory(history, oldPassword: null, newPassword: 'x', now: 2),
        same(history),
      );
      expect(
        pushPasswordHistory(history, oldPassword: '', newPassword: 'x', now: 2),
        same(history),
      );
    });

    test('清空密码时旧密码也记下来', () {
      final history = pushPasswordHistory(
        const [],
        oldPassword: 'a',
        newPassword: null,
        now: 3,
      );
      expect(history.single.password, 'a');
    });

    test('只保留最近 10 条', () {
      var history = <PasswordHistoryEntry>[];
      for (var i = 0; i < 15; i++) {
        history = pushPasswordHistory(
          history,
          oldPassword: 'p$i',
          newPassword: 'p${i + 1}',
          now: i,
        );
      }
      expect(history, hasLength(kPasswordHistoryLimit));
      expect(history.first.password, 'p14');
      expect(history.last.password, 'p5');
    });
  });

  group('LoginData JSON', () {
    test('历史随加密 JSON 往返', () {
      const data = LoginData(
        password: 'now',
        passwordHistory: [
          PasswordHistoryEntry(password: 'before', changedAt: 1700000000000),
        ],
      );
      final back = LoginData.fromJson(
        jsonDecode(jsonEncode(data.toJson())) as Map<String, dynamic>,
      );
      expect(back.passwordHistory.single.password, 'before');
      expect(back.passwordHistory.single.changedAt, 1700000000000);
    });

    test('旧数据没有历史字段时读出空列表，写出时也不加这个字段', () {
      final back = LoginData.fromJson(
        jsonDecode('{"username":"u","password":"p"}') as Map<String, dynamic>,
      );
      expect(back.passwordHistory, isEmpty);
      expect(back.toJson().containsKey('passwordHistory'), isFalse);
    });

    test('坏掉的历史记录跳过，不影响条目本身', () {
      final back = LoginData.fromJson(
        jsonDecode(
          '{"password":"p","passwordHistory":[{"password":"ok","changedAt":1},'
          '{"password":5},null,"x",{"password":"","changedAt":2}]}',
        ) as Map<String, dynamic>,
      );
      expect(back.password, 'p');
      expect(back.passwordHistory.map((e) => e.password), ['ok']);
    });

    test('字段类型不对时也不报错', () {
      final back = LoginData.fromJson(
        jsonDecode('{"passwordHistory":"oops"}') as Map<String, dynamic>,
      );
      expect(back.passwordHistory, isEmpty);
    });
  });

  group('其他类型的自定义字段', () {
    test('卡片、身份、安全备注读写自定义字段，旧数据没有时为空', () {
      const field = CustomField(name: 'n', value: 'v', hidden: true);
      final card = CardData.fromJson(
        jsonDecode(jsonEncode(const CardData(customFields: [field]).toJson()))
            as Map<String, dynamic>,
      );
      expect(card.customFields.single.hidden, isTrue);
      final id = IdentityData.fromJson(
        jsonDecode(jsonEncode(const IdentityData(customFields: [field]).toJson()))
            as Map<String, dynamic>,
      );
      expect(id.customFields.single.value, 'v');
      final note = SecureNoteData.fromJson(
        jsonDecode(jsonEncode(
          const SecureNoteData(notes: 'x', customFields: [field]).toJson(),
        )) as Map<String, dynamic>,
      );
      expect(note.customFields.single.name, 'n');

      expect(CardData.fromJson(const {}).customFields, isEmpty);
      expect(const CardData().toJson().containsKey('customFields'), isFalse);
      expect(SecureNoteData.fromJson(const {'notes': 'a'}).customFields, isEmpty);
    });
  });
}
