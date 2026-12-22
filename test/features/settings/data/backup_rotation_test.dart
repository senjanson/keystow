import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:password_vault/features/settings/data/auto_backup_service.dart';
import 'package:password_vault/features/settings/data/backup_rotation.dart';

const _me = '0123456789ab';
const _other = 'ba9876543210';

String _name(String vaultId, DateTime utc, [int seq = 1]) =>
    autoBackupFileName(utc, seq, vaultId);

void main() {
  group('文件名', () {
    test('带 UTC 时间戳和库 ID，能解析回来', () {
      final t = DateTime.utc(2026, 4, 10, 12, 30, 45, 123);
      final name = _name(_me, t, 7);
      expect(name, 'pv_auto_u2026-04-10T12-30-45-123-0007_$_me.pvbak');
      final parsed = AutoBackupName.parse(name)!;
      expect(parsed.time, t);
      expect(parsed.vaultId, _me);
      expect(isOwnAutoBackup(name, _me), isTrue);
      expect(isOwnAutoBackup(name, _other), isFalse);
    });

    test('旧命名能解析时间，但没有库 ID', () {
      final utc =
          AutoBackupName.parse('pv_auto_u2026-04-10T12-30-45-123-0001.pvbak')!;
      expect(utc.time, DateTime.utc(2026, 4, 10, 12, 30, 45, 123));
      expect(utc.vaultId, isNull);

      final local =
          AutoBackupName.parse('pv_auto_2026-04-10T12-30-45-123-0001.pvbak')!;
      expect(local.time, DateTime(2026, 4, 10, 12, 30, 45, 123));
      expect(local.vaultId, isNull);

      expect(AutoBackupName.parse('password_vault_backup_x.pvbak'), isNull);
    });

    test('同一个库的新文件名按字符串排序就是时间顺序，并且排在旧 UTC 命名的同一时刻之后', () {
      final a = _name(_me, DateTime.utc(2026, 1, 1, 0, 0, 0), 9999);
      final b = _name(_me, DateTime.utc(2026, 1, 1, 0, 0, 1), 1);
      expect(a.compareTo(b), lessThan(0));
      expect(
        b.compareTo('pv_auto_u2026-01-01T00-00-00-000-0001.pvbak'),
        greaterThan(0),
      );
    });
  });

  group('selectBackupsToDelete', () {
    test('只删本库的文件：别的库和旧命名一律不删', () {
      final base = DateTime.utc(2026, 5, 1, 8);
      final mine = [
        for (var i = 0; i < 6; i++)
          _name(_me, base.add(Duration(minutes: i)), i),
      ];
      final others = [
        for (var i = 0; i < 6; i++)
          _name(_other, base.add(Duration(minutes: i)), i),
      ];
      const legacy = [
        'pv_auto_u2026-05-01T07-00-00-000-0001.pvbak',
        'pv_auto_2026-05-01T07-00-00-000-0001.pvbak',
        'password_vault_backup_2026.pvbak',
        'notes.txt',
      ];

      final deleted = selectBackupsToDelete(
        [...mine, ...others, ...legacy],
        vaultId: _me,
      );

      // 同一天：保留最近 3 份（当天最新的一份已在其中）
      expect(deleted.toSet(), mine.take(3).toSet());
    });

    test('最近 3 份 + 最近 7 个有备份的日子各留最新一份', () {
      final names = <String>[];
      // 10 天，每天 3 份
      for (var d = 0; d < 10; d++) {
        for (var h = 0; h < 3; h++) {
          names.add(_name(_me, DateTime.utc(2026, 6, 1 + d, 9 + h), d * 3 + h));
        }
      }

      final deleted = selectBackupsToDelete(names, vaultId: _me).toSet();
      final kept = names.toSet().difference(deleted);

      final expected = <String>{
        // 最近 3 份：6 月 10 日的三份
        for (var h = 0; h < 3; h++)
          _name(_me, DateTime.utc(2026, 6, 10, 9 + h), 27 + h),
        // 6 月 4 日到 10 日每天最晚的一份
        for (var d = 3; d < 10; d++)
          _name(_me, DateTime.utc(2026, 6, 1 + d, 11), d * 3 + 2),
      };
      expect(kept, expected);
      expect(kept.length, 3 + 6);
    });

    test('隔了很久才再写：之前每天的备份不会一下删光', () {
      final names = [
        for (var d = 0; d < 7; d++)
          _name(_me, DateTime.utc(2026, 1, 1 + d, 12), d),
        _name(_me, DateTime.utc(2026, 3, 1, 12), 100),
      ];

      final deleted = selectBackupsToDelete(names, vaultId: _me);

      // 8 个日子，只有最早的一天超出 7 个
      expect(deleted, [_name(_me, DateTime.utc(2026, 1, 1, 12), 0)]);
    });

    test('刚写入的那份永远不删：系统时间回拨后它的时间戳最旧', () {
      final newer = [
        for (var i = 0; i < 5; i++)
          _name(_me, DateTime.utc(2026, 8, 1, 10, i), i),
      ];
      final justWritten = _name(_me, DateTime.utc(2025, 8, 1, 10), 99);

      final deleted = selectBackupsToDelete(
        [...newer, justWritten],
        vaultId: _me,
        justWritten: justWritten,
      );

      expect(deleted, isNot(contains(justWritten)));
      expect(deleted.toSet(), newer.take(2).toSet());
    });

    test('列表里还没有刚写入的那份时，加上它也只留 3 份', () {
      final older = [
        for (var i = 0; i < 4; i++)
          _name(_me, DateTime.utc(2026, 12, 22, 10, i), i),
      ];

      final deleted = selectBackupsToDelete(
        older,
        vaultId: _me,
        justWritten: _name(_me, DateTime.utc(2026, 12, 22, 10, 9), 9),
      );

      expect(deleted.toSet(), older.take(2).toSet());
    });

    test('库 ID 不合法时什么都不删', () {
      final names = [
        for (var i = 0; i < 10; i++)
          _name(_me, DateTime.utc(2026, 5, 1, 8, i), i),
      ];
      expect(selectBackupsToDelete(names, vaultId: ''), isEmpty);
      expect(selectBackupsToDelete(names, vaultId: 'ABC'), isEmpty);
    });
  });

  group('rotateBackupsInDirectory', () {
    late Directory dir;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('rotation_test');
    });

    tearDown(() async {
      await dir.delete(recursive: true);
    });

    test('在真实目录里按规则删除，别的文件都留着', () async {
      final mine = [
        for (var i = 0; i < 5; i++)
          _name(_me, DateTime.utc(2026, 5, 1, 8, i), i),
      ];
      final other = _name(_other, DateTime.utc(2026, 4, 1), 1);
      const legacy = 'pv_auto_u2026-04-01T00-00-00-000-0001.pvbak';
      for (final name in [...mine, other, legacy]) {
        await File(p.join(dir.path, name)).writeAsString('x');
      }

      await AutoBackupService.rotateBackupsInDirectory(
        dir,
        vaultId: _me,
        justWritten: mine.last,
      );

      final left = dir.listSync().map((e) => p.basename(e.path)).toSet();
      expect(left, {...mine.skip(2), other, legacy});
    });
  });
}
