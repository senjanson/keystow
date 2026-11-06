import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/database/app_database.dart';

/// 模拟 rekey 失败。SQLite 真实报错的文本里带完整语句。
class _FailingRekey extends QueryInterceptor {
  @override
  Future<void> runCustom(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    if (statement.contains('rekey')) {
      throw Exception('SqliteException(13): Causing statement: $statement');
    }
    return super.runCustom(executor, statement, args);
  }
}

void main() {
  test('rekey 失败时异常文本里没有密钥，调用方会把它写进日志', () async {
    final db = AppDatabase(
      NativeDatabase.memory().interceptWith(_FailingRekey()),
    );
    addTearDown(db.close);
    const key = 'deadbeefdeadbeef';

    Object? error;
    try {
      await db.rekey(key);
    } catch (e) {
      error = e;
    }

    expect(error, isNotNull);
    expect(error.toString(), isNot(contains(key)));
    expect(error.toString(), contains('SqliteException(13)'));
  });
}
