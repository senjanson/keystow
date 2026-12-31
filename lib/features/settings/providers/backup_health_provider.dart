import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/backup_status.dart';

/// 连续失败多少次后在密码库首页提示。设置页在第一次失败时就提示。
const int kBackupFailureAlertThreshold = 3;

/// iCloud 空间不足持续多久后在密码库首页提示。设置页当时就会写明。
const Duration kICloudFullAlertAfter = Duration(days: 3);

/// 本地和两个云端的备份状态（成功时间、连续失败次数），备份结果变化时自动刷新。
final backupStatusProvider = FutureProvider<BackupStatus>((ref) {
  final revision = BackupStatusStore.revision;
  void listener() => ref.invalidateSelf();
  revision.addListener(listener);
  ref.onDispose(() => revision.removeListener(listener));
  return BackupStatusStore.read();
});

/// 首页用的备份健康摘要。
class BackupHealth {
  /// 各个目标里最大的连续失败次数。
  final int consecutiveFailures;

  /// 连续失败的是哪些目标。
  final bool localFailing;
  final bool cloudFailing;

  /// 最近一次任一目标成功备份的时间；从没成功过为 null。
  final DateTime? lastSuccessAt;

  /// iCloud 空间不足从什么时候开始，新备份一直没传上去。
  final DateTime? iCloudFullSince;

  const BackupHealth({
    this.consecutiveFailures = 0,
    this.localFailing = false,
    this.cloudFailing = false,
    this.lastSuccessAt,
    this.iCloudFullSince,
  });

  factory BackupHealth.fromStatus(BackupStatus status) {
    DateTime? latest;
    var failures = 0;
    for (final target in BackupTarget.values) {
      final BackupTargetStatus(:lastSuccessAt, :consecutiveFailures) =
          status.of(target);
      if (lastSuccessAt != null &&
          (latest == null || lastSuccessAt.isAfter(latest))) {
        latest = lastSuccessAt;
      }
      if (consecutiveFailures > failures) failures = consecutiveFailures;
    }
    return BackupHealth(
      consecutiveFailures: failures,
      localFailing: status.local.lastFailed,
      cloudFailing: status.iCloud.lastFailed || status.googleDrive.lastFailed,
      lastSuccessAt: latest,
      iCloudFullSince: status.iCloudFullSince,
    );
  }

  /// 连续失败达到 [kBackupFailureAlertThreshold] 次。
  bool get keepsFailing => consecutiveFailures >= kBackupFailureAlertThreshold;

  /// iCloud 空间不足持续了 [kICloudFullAlertAfter]。
  bool get iCloudStaysFull {
    final since = iCloudFullSince;
    return since != null &&
        DateTime.now().difference(since) >= kICloudFullAlertAfter;
  }

  /// 首页该提示了。
  bool get needsAttention => keepsFailing || iCloudStaysFull;
}

/// 首页提示用：`ref.watch(backupHealthProvider).needsAttention`。
///
/// 状态还没读出来时返回全零的 [BackupHealth]（不提示）。
final backupHealthProvider = Provider<BackupHealth>((ref) {
  final status = ref.watch(backupStatusProvider).valueOrNull;
  return status == null
      ? const BackupHealth()
      : BackupHealth.fromStatus(status);
});
