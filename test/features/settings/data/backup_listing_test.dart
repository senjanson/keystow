import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:password_vault/features/settings/data/backup_listing.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('backup_listing_test');
  });

  tearDown(() => dir.delete(recursive: true));

  test('列出目录里的备份：自动备份取文件名里的时间和库 ID，其他文件取修改时间', () async {
    const own = 'pv_auto_u2026-11-01T08-00-00-000-0001_0123456789ab.pvbak';
    const legacy = 'pv_auto_u2026-10-01T08-00-00-000-0001.pvbak';
    const manual = 'password_vault_backup_2026-09-01.pvbak';
    for (final name in [own, legacy, manual, 'notes.txt', 'x.pvbak.tmp']) {
      await File(p.join(dir.path, name)).writeAsString('12345');
    }
    await Directory(p.join(dir.path, 'sub.pvbak')).create();

    final entries = await BackupListing.listDirectory(dir);
    final byName = {for (final e in entries) e.name: e};

    expect(byName.keys.toSet(), {own, legacy, manual});
    expect(byName[own]!.time, DateTime.utc(2026, 11, 1, 8));
    expect(byName[own]!.vaultId, '0123456789ab');
    expect(byName[own]!.size, 5);
    expect(byName[own]!.isAutoBackup, isTrue);
    expect(byName[legacy]!.vaultId, isNull);
    expect(byName[manual]!.isAutoBackup, isFalse);
    expect(byName[manual]!.time, isNotNull);
    expect(byName[manual]!.id, p.join(dir.path, manual));

    final bytes = await BackupListing.read(byName[own]!);
    expect(String.fromCharCodes(bytes), '12345');
  });

  test('目录不存在时返回空列表', () async {
    expect(
      await BackupListing.listDirectory(Directory(p.join(dir.path, 'gone'))),
      isEmpty,
    );
  });
}
