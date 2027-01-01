import 'dart:async';

import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../l10n/line_break.dart';
import 'auto_lock_hold.dart';

/// 生物识别服务封装
class BiometricService {
  static final _auth = LocalAuthentication();

  /// Android 弹窗上的文案。插件默认只有英文，按当前语言替换。
  static AndroidAuthMessages? _androidMessages;

  /// iOS 上“没录入 → 去设置”“失败太多次被锁定”两个弹窗是插件自己弹的，
  /// 默认只有英文（Face ID / Touch ID 的系统弹窗才由系统按语言给出）。
  static IOSAuthMessages? _iosMessages;

  /// 语言变化时由 App 调用。
  static void localize(AppLocalizations loc) {
    // 弹窗由系统排版，不需要 App 文案里的断行控制符
    const f = stripLineBreakHints;
    _androidMessages = AndroidAuthMessages(
      signInTitle: f(loc.bioPromptTitle),
      biometricHint: f(loc.bioPromptHint),
      biometricNotRecognized: f(loc.bioNotRecognized),
      biometricSuccess: f(loc.bioSuccess),
      biometricRequiredTitle: f(loc.bioRequiredTitle),
      cancelButton: f(loc.commonCancel),
      deviceCredentialsRequiredTitle: f(loc.bioScreenLockRequiredTitle),
      deviceCredentialsSetupDescription: f(loc.bioScreenLockSetupDescription),
      goToSettingsButton: f(loc.bioGoToSettings),
      goToSettingsDescription: f(loc.bioGoToSettingsDescription),
    );
    _iosMessages = IOSAuthMessages(
      lockOut: f(loc.bioLockedOut),
      goToSettingsButton: f(loc.bioGoToSettings),
      goToSettingsDescription: f(loc.bioGoToSettingsDescription),
      cancelButton: f(loc.commonCancel),
    );
  }

  /// Linux 没有插件可用；Windows Hello 不能只认指纹和面容（总能改用 PIN），插件收到
  /// biometricOnly 会直接报错。这两个平台只能用主密码
  static bool get isSupported =>
      defaultTargetPlatform != TargetPlatform.linux &&
      defaultTargetPlatform != TargetPlatform.windows;

  static const enrollmentChannel =
      MethodChannel('com.sen.password_vault/biometric_enrollment');

  /// 系统里录入的指纹、面容的标识：新录一个就会变，内容没有别的意义。
  ///
  /// 取不到时返回 null（没录入、暂时被锁定、只有安全等级低的人脸识别等），不代表变过。
  static Future<String?> enrollmentState() async {
    if (!isSupported) return null;
    try {
      return await enrollmentChannel.invokeMethod<String>('state');
    } catch (e) {
      debugPrint('Read biometric enrollment failed: ${e.runtimeType}');
      return null;
    }
  }

  /// Android 上按安全等级分：`STRONG` 能用，`NOT_ENROLLED` 有硬件还没录入，
  /// `WEAK_ONLY` 只录入了低等级的，其他的用不了。见 StrongBiometrics.kt
  static Future<String?> _androidLevel() async {
    try {
      return await enrollmentChannel.invokeMethod<String>('level');
    } catch (e) {
      debugPrint('Read biometric level failed: ${e.runtimeType}');
      return null;
    }
  }

  static bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;

  /// 只录入了安全等级低的人脸识别：新录入一个时系统不通知应用，自动填充也不接受，
  /// 不能用来解锁。
  static Future<bool> isWeakFaceOnly() async =>
      _isAndroid && await _androidLevel() == 'WEAK_ONLY';

  /// 检查设备是否支持生物识别
  static Future<bool> isAvailable() async {
    if (!isSupported) return false;
    if (_isAndroid) {
      final level = await _androidLevel();
      return level == 'STRONG' || level == 'NOT_ENROLLED';
    }
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final isDeviceSupported = await _auth.isDeviceSupported();
      return canCheck && isDeviceSupported;
    } catch (e, st) {
      debugPrint('Biometric availability check failed: $e\n$st');
      return false;
    }
  }

  /// 获取可用的生物识别类型
  static Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (e, st) {
      debugPrint('Get available biometrics failed: $e\n$st');
      return [];
    }
  }

  /// 发起生物识别认证
  ///
  /// 返回 true 表示认证通过。[reason] 必须由调用方传入本地化字符串
  /// （会显示在系统弹出的生物识别对话框上）。
  ///
  /// 只接受生物识别，不降级到手机锁屏密码：知道锁屏密码的人不能借此打开密码库。
  /// 认证失败或取消时返回 false，调用方回到主密码。自动填充的认证页
  /// （AutofillAuthActivity.kt）同样不接受锁屏密码。
  static Future<bool> authenticate({required String reason}) =>
      switch (defaultTargetPlatform) {
        // 电脑上切到别的 App 就算离开，设成“立即”锁定时触控 ID 的弹窗一出来就锁了
        TargetPlatform.macOS =>
          AutoLockHold.during(() => _authenticateOnMac(reason)),
        TargetPlatform.android => _authenticateOnAndroid(reason),
        _ => _authenticate(reason),
      };

  /// 插件也接受低等级的人脸识别，所以弹窗自己弹。
  static Future<bool> _authenticateOnAndroid(String reason) async {
    if (await _androidLevel() == 'NOT_ENROLLED') {
      // 还没录入：借插件那个“去设置”的弹窗，它回答什么都不算通过
      await _authenticate(reason);
      return false;
    }
    final messages = (_androidMessages ?? const AndroidAuthMessages()).args;
    try {
      return await enrollmentChannel.invokeMethod<bool>('authenticate', {
            'title': messages['signInTitle'],
            'subtitle': messages['biometricHint'],
            'cancel': messages['cancelButton'],
            'reason': stripLineBreakHints(reason),
          }) ??
          false;
    } catch (e) {
      debugPrint('Biometric authentication failed: ${e.runtimeType}');
      return false;
    }
  }

  /// Mac 上还在等结果的认证
  static final _waiting = <Completer<bool>>{};

  /// 电脑锁屏、睡眠时调用：还在等的认证都算没通过，晚到的结果不要。
  static void cancelPending() {
    for (final c in _waiting.toList()) {
      if (!c.isCompleted) c.complete(false);
    }
  }

  /// 等结果期间锁不上、主密码解锁也排在后面，所以最多等到放宽的上限。
  static Future<bool> _authenticateOnMac(String reason) async {
    final given = Completer<bool>();
    _waiting.add(given);
    final timer = Timer(AutoLockHold.maxHold, () {
      if (!given.isCompleted) given.complete(false);
    });
    try {
      return await Future.any([_authenticate(reason), given.future]);
    } finally {
      timer.cancel();
      _waiting.remove(given);
    }
  }

  static Future<bool> _authenticate(String reason) async {
    final androidMessages = _androidMessages;
    final iosMessages = _iosMessages;
    try {
      return await _auth.authenticate(
        localizedReason: stripLineBreakHints(reason),
        authMessages: [
          if (androidMessages != null) androidMessages,
          if (iosMessages != null) iosMessages,
        ],
        options: AuthenticationOptions(
          biometricOnly: true,
          // Mac 上被系统中断（锁屏、合盖）后，插件会一直等着不回答
          stickyAuth: defaultTargetPlatform != TargetPlatform.macOS,
        ),
      );
    } catch (e, st) {
      debugPrint('Biometric authentication failed: $e\n$st');
      return false;
    }
  }
}
