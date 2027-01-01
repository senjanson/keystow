import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

/// 安全剪贴板服务
///
/// 复制密码后在指定时间内自动清除剪贴板内容。
///
/// 切到后台时不能立即清除：移动端的主要用法就是“复制 → 切到其他 App → 粘贴”，
/// 进后台就清空会让复制功能形同虚设。
///
/// 清除前要确认剪贴板里还是自己复制的那条：用户可能已在别的 App 里复制了新内容，
/// 到期清除不能把它抹掉。移动端在后台读不到剪贴板（Android 10+ 的限制），
/// 所以后台到期时先不清，留到回到前台再判断。
///
/// 只有清除成功，或者确实读到剪贴板已换成别的内容，才放下这次复制；读写失败时
/// 留着，下次回到前台或锁定时再试。
class ClipboardService {
  /// 原生写入敏感内容（A2）：Android 标记 EXTRA_IS_SENSITIVE，系统的剪贴板预览不显示明文；
  /// iOS 只留在本机（不经通用剪贴板同步）并设到期时间，由系统清掉；macOS 标记为隐藏内容，同样只留在
  /// 本机，到期由原生端清空；Windows 不进剪贴板历史（Win+V）和云剪贴板；Linux 带上
  /// KDE 等剪贴板工具认的密码标记，不进历史。
  static const sensitiveChannel = MethodChannel('com.sen.password_vault/clipboard');

  /// 测试用：覆盖“是否走原生通道”的判断。按真实运行的平台判断，不看
  /// [defaultTargetPlatform]：测试里模拟成 Android 时并没有原生侧。测试本身跑在电脑上，
  /// 所以桌面系统还要排除测试环境。
  @visibleForTesting
  static bool? debugUseNativeOverride;

  static bool get _useNative =>
      debugUseNativeOverride ??
      (!kIsWeb &&
          (Platform.isAndroid ||
              Platform.isIOS ||
              ((Platform.isMacOS || Platform.isWindows || Platform.isLinux) &&
                  !Platform.environment.containsKey('FLUTTER_TEST'))));

  static Timer? _clearTimer;
  static DateTime? _clearAt;

  /// 该清了但还没清掉：计时器到期时读不到剪贴板、锁定时要清、或者上次清除失败。
  /// 回到前台时据此补清。
  static bool _due = false;

  /// 最近一次复制成功的内容，确认已不在剪贴板里或已清除后置空
  static String? _owned;
  static int _ownedGeneration = 0;

  /// 最近一次是 iOS、macOS 原生端写的：清除时由它比较变化计数，不用读剪贴板
  /// （读到别的 App 的内容，系统会弹窗问用户）
  static bool _ownedNatively = false;

  /// 每次发起复制加一。读剪贴板是异步的，期间发起过复制的话，读到的结果和要写的
  /// 清除都可能跟新复制交错，这次检查作废。
  static int _generation = 0;

  /// 还没写完的复制。锁定时它们还没成为 [_owned]，要等写完再清。
  static int _copiesInFlight = 0;
  static bool _clearWhenCopiesDone = false;

  /// 正在进行的检查及其对应的复制。iOS 回到前台时到期的计时器和 [onAppResumed]
  /// 会同时触发，同一次复制只读一次剪贴板。
  static Future<void>? _pending;
  static int? _pendingGeneration;

  /// [text] 是不是本应用刚复制、还没清掉的那条
  static bool owns(String text) => text == _owned;

  /// 将文本复制到剪贴板，并在 [clearAfterSeconds] 秒后自动清除
  ///
  /// [clearAfterSeconds] 为 0 时不自动清除（[clear] 仍会清掉它）。
  /// 复制失败时返回 false（异常被捕获、计时器不会启动）。
  static Future<bool> copyWithAutoClear(
    String text, {
    int clearAfterSeconds = 30,
  }) async {
    final generation = ++_generation;
    _copiesInFlight++;
    final bool native;
    try {
      native = await _writeSensitive(text, clearAfterSeconds);
    } catch (e, st) {
      debugPrint('Clipboard copy failed: $e\n$st');
      _copiesInFlight--;
      // 剪贴板里还是上一次的内容，上一次的归属和计时都保留
      _afterCopySettled();
      return false;
    }
    _copiesInFlight--;

    // 平台按发送顺序处理写入，后完成的就是剪贴板里的内容
    _cancelTimer();
    _owned = text;
    _ownedGeneration = generation;
    _ownedNatively = native &&
        (defaultTargetPlatform == TargetPlatform.macOS ||
            defaultTargetPlatform == TargetPlatform.iOS);
    if (clearAfterSeconds > 0) {
      final delay = Duration(seconds: clearAfterSeconds);
      _clearAt = DateTime.now().add(delay);
      _clearTimer = Timer(delay, _onExpired);
    }
    _afterCopySettled();
    return true;
  }

  /// 只换写入这一步：走原生通道标记为敏感内容，没有原生侧或原生调用失败时退回
  /// Flutter 的 [Clipboard.setData]，返回 false。归属判断和计时清除不受影响。
  static Future<bool> _writeSensitive(String text, int clearAfterSeconds) async {
    if (_useNative) {
      try {
        final ok = await sensitiveChannel.invokeMethod<bool>(
          'setSensitiveText',
          {'text': text, 'expireSeconds': clearAfterSeconds},
        );
        if (ok == true) return true;
      } on MissingPluginException {
        // 原生侧没注册（比如旧的宿主或测试环境），退回普通写入
      } catch (e) {
        // 异常信息里可能带着剪贴板内容，只记类型
        debugPrint('Sensitive clipboard write failed: ${e.runtimeType}');
      }
    }
    await Clipboard.setData(ClipboardData(text: text));
    return false;
  }

  /// 清除自己复制的内容（锁定时调用）
  ///
  /// 剪贴板已被换成别的内容时不动它。正在写入的复制，写完后立即清。
  static Future<void> clear() {
    if (_copiesInFlight > 0) _clearWhenCopiesDone = true;
    _due = true;
    return _clearIfOwned();
  }

  /// 退出前调用：计时器跟着进程没了，而 Windows 的剪贴板不会跟着清空。
  ///
  /// 剪贴板可能正被别的程序占用，隔一会儿再试，但最多等 1 秒，不能拦着退出。
  static Future<void> clearBeforeExit() {
    Future<void> attempt() async {
      for (var i = 0; i < 10; i++) {
        await clear();
        if (_owned == null && _copiesInFlight == 0) return;
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }

    return attempt().timeout(const Duration(seconds: 1), onTimeout: () {});
  }

  /// App 回到前台时调用：后台到期没清的在这里补清。iOS 在后台会挂起计时器，
  /// 只能按到期时间判断。
  static Future<void> onAppResumed() async {
    final clearAt = _clearAt;
    if (_due || (clearAt != null && !DateTime.now().isBefore(clearAt))) {
      await _clearIfOwned();
    }
  }

  static void _onExpired() {
    _clearTimer = null;
    _due = true;
    // 读不到剪贴板就无法确认归属，回到前台时再判断
    if (!_canReadClipboard()) return;
    unawaited(_clearIfOwned());
  }

  static void _afterCopySettled() {
    if (_copiesInFlight > 0) return;
    if (_clearWhenCopiesDone) {
      _clearWhenCopiesDone = false;
      _due = true;
    }
    // 复制失败时，上一次的复制可能正等着清，作废的检查要补上
    if (_due) unawaited(_clearIfOwned());
  }

  /// 当前能否读剪贴板。Android 10+ 只有获得焦点的 App 能读；iOS 失去焦点
  /// （inactive）时还能读，进后台后会被挂起；桌面端随时能读。
  static bool _canReadClipboard() {
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return true;
    }
    switch (SchedulerBinding.instance.lifecycleState) {
      case null:
      case AppLifecycleState.resumed:
        return true;
      case AppLifecycleState.inactive:
        return defaultTargetPlatform == TargetPlatform.iOS;
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        return false;
    }
  }

  static void _cancelTimer() {
    _clearTimer?.cancel();
    _clearTimer = null;
    _clearAt = null;
    _due = false;
  }

  /// 放下第 [ownedGeneration] 次复制。期间又有复制成功的话，归属已经是新的，不动。
  static void _release(int ownedGeneration) {
    if (_ownedGeneration != ownedGeneration) return;
    _owned = null;
    _cancelTimer();
  }

  static Future<void> _clearIfOwned() {
    if (_owned == null) return Future.value();
    final generation = _generation;
    final running = _pending;
    if (running != null && _pendingGeneration == generation) return running;

    // 上一次检查针对的是更早的复制，排在它后面，不和它同时读写剪贴板
    late final Future<void> task;
    task = (running ?? Future<void>.value())
        .then((_) => _checkAndClear(generation))
        .whenComplete(() {
      if (identical(_pending, task)) {
        _pending = null;
        _pendingGeneration = null;
      }
    });
    _pending = task;
    _pendingGeneration = generation;
    return task;
  }

  static Future<void> _checkAndClear(int generation) async {
    // 排队期间发起过新复制，这次检查作废：新复制有自己的计时，旧的若还要清，
    // 由 _due 在之后的复制完成、回到前台或锁定时补上
    if (generation != _generation) return;
    final owned = _owned;
    if (owned == null) return;
    final ownedGeneration = _ownedGeneration;
    try {
      if (_ownedNatively) {
        await sensitiveChannel.invokeMethod<void>('clearOwned');
        _release(ownedGeneration);
        return;
      }
      final current = await Clipboard.getData(Clipboard.kTextPlain);
      if (generation != _generation) return;
      final text = current?.text;
      if (text == null) {
        // Android 读不到多半是失去了焦点，留着下次再试。iOS 读不到只可能是用户
        // 拒绝了粘贴授权（剪贴板里是别的 App 的内容）或剪贴板为空，重试会反复弹授权。
        if (defaultTargetPlatform == TargetPlatform.android) {
          _due = true;
        } else {
          _release(ownedGeneration);
        }
        return;
      }
      if (text != owned) {
        _release(ownedGeneration);
        return;
      }

      // 某些平台（尤其 iOS 14+）对 `setData('')` 的处理不一致：空字符串会生成
      // 一条空的剪贴板记录，仍可能触发"已粘贴"提示。先写入单空格再写入空串，
      // 可覆盖掉原有敏感内容并降低上述提示的概率。每次写之前都确认期间没有新复制。
      await Clipboard.setData(const ClipboardData(text: ' '));
      if (generation == _generation) {
        await Clipboard.setData(const ClipboardData(text: ''));
      }
      // 写了空格，密码已不在剪贴板里
      _release(ownedGeneration);
    } catch (e, st) {
      // 捕获所有异常，避免计时器回调里的系统异常冒泡；留着下次再试
      debugPrint('Clipboard clear failed: $e\n$st');
      if (_ownedGeneration == ownedGeneration) _due = true;
    }
  }
}
