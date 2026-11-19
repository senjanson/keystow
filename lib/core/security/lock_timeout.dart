/// app_settings 里 `lockTimeout` 的取值约定（单位：秒）。
///
/// - 正数：离开 App（后台）或前台无操作超过这么多秒就锁定，最短 30 秒。
/// - [kLockTimeoutNever]（0）：不自动锁定。
/// - [kLockTimeoutImmediate]（-1）：一离开 App 就锁定；前台无操作按
///   [kMinForegroundIdleSeconds] 计时。
const String kLockTimeoutSettingKey = 'lockTimeout';
const int kLockTimeoutNever = 0;
const int kLockTimeoutImmediate = -1;
const int kDefaultLockTimeoutSeconds = 30;
const int kMinForegroundIdleSeconds = 30;

/// 前台无操作多久锁定；null 表示不锁定。和后台共用 lockTimeout 设置：
/// 「立即」（-1）只管离开 App，前台按最短的 [kMinForegroundIdleSeconds] 计时；
/// 其他值也不短于这个时间，免得正在看的时候被锁。
Duration? foregroundIdleLimit(int timeoutSeconds) {
  if (timeoutSeconds == kLockTimeoutNever) return null;
  if (timeoutSeconds < kMinForegroundIdleSeconds) {
    return const Duration(seconds: kMinForegroundIdleSeconds);
  }
  return Duration(seconds: timeoutSeconds);
}
