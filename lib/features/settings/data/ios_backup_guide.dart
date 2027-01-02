import 'package:shared_preferences/shared_preferences.dart';

/// iOS 首次备份的引导该不该弹。
///
/// 没设置过备份时弹一次；点了“稍后再说”的，过一周或存满十条时再提醒一次，只这一次。
class IosBackupGuide {
  IosBackupGuide._();

  static const shownKey = 'ios_backup_guide_shown_v1';
  static const _laterAtKey = 'ios_backup_guide_later_at';
  static const _laterCountKey = 'ios_backup_guide_later_count';
  static const _finishedKey = 'ios_backup_guide_finished';

  static const remindAfter = Duration(days: 7);
  static const remindItemCount = 10;

  /// [itemCount] 是密码库里现有的条数，只在要用时才读。
  static Future<bool> shouldShow({
    required Future<int> Function() itemCount,
    DateTime? now,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(shownKey) ?? false)) return true;
    if (prefs.getBool(_finishedKey) ?? false) return false;

    final time = now ?? DateTime.now();
    final laterAt = prefs.getInt(_laterAtKey);
    final count = await itemCount();
    // 旧版本点“稍后再说”时没记时间，从更新后第一次打开算起。系统时间被改早了也重新算，
    // 不然要等到原来的时间再过一周
    if (laterAt == null || time.millisecondsSinceEpoch < laterAt) {
      await _startWaiting(prefs, time, count);
      return false;
    }
    final waited = Duration(
      milliseconds: time.millisecondsSinceEpoch - laterAt,
    );
    // 点的时候就已经满十条的，只按一周算，不然下次打开又弹
    final reachedCount = (prefs.getInt(_laterCountKey) ?? 0) < remindItemCount &&
        count >= remindItemCount;
    return waited >= remindAfter || reachedCount;
  }

  /// 现在该弹的是“稍后再说”之后的那次提醒，不是第一次。
  static Future<bool> isReminder() async =>
      (await SharedPreferences.getInstance()).getBool(shownKey) ?? false;

  /// 引导就要弹出来了。是再提醒的那次就不再有下次，不管用户接着选什么。
  static Future<void> willShow() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(shownKey) ?? false) {
      await prefs.setBool(_finishedKey, true);
    }
  }

  /// 点了“稍后再说”。
  static Future<void> postpone({
    required Future<int> Function() itemCount,
    DateTime? now,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(shownKey) ?? false) return;
    await _startWaiting(prefs, now ?? DateTime.now(), await itemCount());
    await prefs.setBool(shownKey, true);
  }

  /// 设置好备份了。以后自己停用的，不再提醒。
  static Future<void> finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(shownKey, true);
    await prefs.setBool(_finishedKey, true);
  }

  static Future<void> _startWaiting(
    SharedPreferences prefs,
    DateTime now,
    int itemCount,
  ) async {
    await prefs.setInt(_laterCountKey, itemCount);
    await prefs.setInt(_laterAtKey, now.millisecondsSinceEpoch);
  }
}
