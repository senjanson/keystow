import '../../../core/database/app_database.dart';

const _pausedSettingKey = 'syncPausedAfterRestore';

/// 从备份恢复时，在写入的同一个事务里调用。
///
/// 恢复出来的旧内容在版本上是“最新的改动”，不停下来的话两秒后就会推给其他设备。放在
/// 事务里，恢复和暂停要么都生效要么都不生效，App 中途被杀也一样。
Future<void> pauseSyncAfterRestore(AppDatabase db) =>
    db.setSetting(_pausedSettingKey, '1');

Future<bool> isSyncPaused(AppDatabase db) async =>
    await db.getSetting(_pausedSettingKey) == '1';

Future<void> clearSyncPause(AppDatabase db) =>
    (db.delete(db.appSettings)..where((t) => t.key.equals(_pausedSettingKey)))
        .go();
