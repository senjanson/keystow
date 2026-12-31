import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/features/settings/data/backup_status.dart';
import 'package:password_vault/features/settings/providers/backup_health_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<BackupHealth> readHealth(ProviderContainer container) async {
    await container.read(backupStatusProvider.future);
    return container.read(backupHealthProvider);
  }

  test('还没有任何记录时不提示', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final health = await readHealth(container);

    expect(health.needsAttention, isFalse);
    expect(health.consecutiveFailures, 0);
    expect(health.lastSuccessAt, isNull);
  });

  test('连续失败达到阈值才提示，成功一次后清零；状态变化时自动刷新', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    // 保持订阅，状态变化时 provider 才会重新读
    container.listen(backupHealthProvider, (_, __) {});
    await readHealth(container);

    for (var i = 1; i < kBackupFailureAlertThreshold; i++) {
      await BackupStatusStore.record(
          BackupTarget.googleDrive, BackupTargetOutcome.failed);
    }
    var health = await readHealth(container);
    expect(health.consecutiveFailures, kBackupFailureAlertThreshold - 1);
    expect(health.cloudFailing, isTrue);
    expect(health.localFailing, isFalse);
    expect(health.needsAttention, isFalse);

    await BackupStatusStore.record(
        BackupTarget.googleDrive, BackupTargetOutcome.failed);
    health = await readHealth(container);
    expect(health.needsAttention, isTrue);

    final t = DateTime(2026, 11, 19, 8, 30);
    await BackupStatusStore.record(
      BackupTarget.googleDrive,
      BackupTargetOutcome.success,
      now: t,
    );
    health = await readHealth(container);
    expect(health.needsAttention, isFalse);
    expect(health.lastSuccessAt, t);
  });

  test('“内容没变”和“没启用”不改变失败次数', () async {
    await BackupStatusStore.record(
        BackupTarget.local, BackupTargetOutcome.failed);
    await BackupStatusStore.record(
        BackupTarget.local, BackupTargetOutcome.upToDate);
    await BackupStatusStore.record(
        BackupTarget.local, BackupTargetOutcome.notConfigured);

    final status = await BackupStatusStore.read();
    expect(status.local.consecutiveFailures, 1);
  });

  test('iCloud 空间不足持续几天才提示，传上去后不再提示', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(backupHealthProvider, (_, __) {});
    final now = DateTime.now();

    await BackupStatusStore.markICloudFull(
      now: now.subtract(kICloudFullAlertAfter - const Duration(hours: 1)),
    );
    expect((await readHealth(container)).needsAttention, isFalse);

    await BackupStatusStore.clearICloudFull();
    await BackupStatusStore.markICloudFull(
      now: now.subtract(kICloudFullAlertAfter),
    );
    // 之后每次查到都还是满的，不会重新计时
    await BackupStatusStore.markICloudFull();
    expect((await readHealth(container)).needsAttention, isTrue);

    await BackupStatusStore.clearICloudFull();
    expect((await readHealth(container)).needsAttention, isFalse);
  });

  test('升级前留下的“上次失败”布尔值也算失败', () async {
    SharedPreferences.setMockInitialValues({'auto_backup_last_failed': true});

    final status = await BackupStatusStore.read();

    expect(status.local.lastFailed, isTrue);
  });

  test('升级前记在“云端”下的状态归 iCloud', () async {
    SharedPreferences.setMockInitialValues({
      'backup_cloud_fail_count': 2,
      'backup_cloud_last_success': 1000,
    });

    final status = await BackupStatusStore.read();

    expect(status.iCloud.consecutiveFailures, 2);
    expect(status.iCloud.lastSuccessAt!.millisecondsSinceEpoch, 1000);
    expect(status.failing, [BackupTarget.iCloud]);
  });
}
