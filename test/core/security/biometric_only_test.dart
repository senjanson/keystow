import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/security/auto_lock_hold.dart';
import 'package:password_vault/core/security/biometric_service.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';
import 'package:password_vault/l10n/line_break.dart';

import '../../support/biometrics.dart';

/// B2：生物识别不降级到手机锁屏密码。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel('plugins.flutter.io/local_auth');

  late List<MethodCall> calls;
  Object? result;

  setUp(() {
    calls = [];
    result = true;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (result is PlatformException) throw result as PlatformException;
      return result;
    });
  });

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  group('iPhone', () {
    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.iOS);
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('只允许生物识别', () async {
      expect(await BiometricService.authenticate(reason: 'unlock'), isTrue);

      final call = calls.singleWhere((c) => c.method == 'authenticate');
      final args = call.arguments as Map<Object?, Object?>;
      expect(args['biometricOnly'], isTrue);
      expect(args['localizedReason'], 'unlock');
    });

    test('用户取消或认证失败时返回 false，由调用方回到主密码', () async {
      result = false;
      expect(await BiometricService.authenticate(reason: 'unlock'), isFalse);
    });

    test('平台报错（比如没录入生物识别）时返回 false，不抛出', () async {
      result = PlatformException(code: 'NotEnrolled');
      expect(await BiometricService.authenticate(reason: 'unlock'), isFalse);
    });
  });

  group('Android', () {
    test('走 App 自己的弹窗，不用插件（它也接受低等级的人脸）', () async {
      final asked = <MethodCall>[];
      mockAndroidBiometrics();
      messenger.setMockMethodCallHandler(
        BiometricService.enrollmentChannel,
        (call) async {
          asked.add(call);
          return call.method == 'level' ? 'STRONG' : true;
        },
      );
      expect(await BiometricService.authenticate(reason: 'unlock'), isTrue);
      final args = asked.last.arguments as Map<Object?, Object?>;
      expect(asked.last.method, 'authenticate');
      expect(args['reason'], 'unlock');
      expect(args['title'], isNotEmpty);
      expect(args['cancel'], isNotEmpty);
      expect(calls, isEmpty);
    });

    test('没通过、报错都返回 false', () async {
      mockAndroidBiometrics(authenticate: () => false);
      expect(await BiometricService.authenticate(reason: 'unlock'), isFalse);
      mockAndroidBiometrics(
        authenticate: () => throw PlatformException(code: 'x'),
      );
      expect(await BiometricService.authenticate(reason: 'unlock'), isFalse);
    });

    test('还没录入：由插件提示去设置，它说通过也不算', () async {
      mockAndroidBiometrics(level: 'NOT_ENROLLED');
      expect(await BiometricService.isAvailable(), isTrue);
      expect(await BiometricService.authenticate(reason: 'unlock'), isFalse);
      expect(calls.map((c) => c.method), contains('authenticate'));
    });

    test('只录入了低等级的人脸：不能用', () async {
      mockAndroidBiometrics(level: 'WEAK_ONLY');
      expect(await BiometricService.isAvailable(), isFalse);
      expect(await BiometricService.isWeakFaceOnly(), isTrue);
    });
  });

  group('Mac：触控 ID 一直不回答', () {
    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.macOS);
    tearDown(() {
      debugDefaultTargetPlatformOverride = null;
      AutoLockHold.debugMaxHold = null;
    });

    test('不用 stickyAuth：被系统中断后插件会一直等着', () async {
      await BiometricService.authenticate(reason: 'unlock');
      final call = calls.singleWhere((c) => c.method == 'authenticate');
      expect((call.arguments as Map)['stickyAuth'], isFalse);
    });

    test('锁屏、睡眠时取消，放宽跟着结束，晚到的“通过”不算', () async {
      final late = Completer<Object?>();
      messenger.setMockMethodCallHandler(channel, (_) => late.future);
      final result = BiometricService.authenticate(reason: 'unlock');
      await pumpEventQueue();
      expect(AutoLockHold.active, isTrue);

      BiometricService.cancelPending();
      expect(await result, isFalse);
      expect(AutoLockHold.active, isFalse);
      late.complete(true);
      await pumpEventQueue();
      expect(await result, isFalse);
    });

    test('等太久按没通过算', () async {
      AutoLockHold.debugMaxHold = const Duration(milliseconds: 50);
      messenger.setMockMethodCallHandler(
        channel,
        (_) => Completer<Object?>().future,
      );
      expect(await BiometricService.authenticate(reason: 'unlock'), isFalse);
      expect(AutoLockHold.active, isFalse);
    });
  });

  test('Windows、Linux 上不提供，也不去问系统', () async {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    for (final platform in [TargetPlatform.windows, TargetPlatform.linux]) {
      debugDefaultTargetPlatformOverride = platform;
      expect(await BiometricService.isAvailable(), isFalse);
    }
    expect(calls, isEmpty);
  });

  test('交给系统弹窗的文字不带断行控制符', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    for (final code in ['ko', 'ja']) {
      final loc = wrapLineBreak(lookupAppLocalizations(Locale(code)));
      expect(loc.bioPromptTitle, contains(wordJoiner), reason: code);
      BiometricService.localize(loc);
      calls.clear();
      await BiometricService.authenticate(reason: loc.authLockBiometricReason);
      final call = calls.singleWhere((c) => c.method == 'authenticate');
      expect(call.arguments.toString(), isNot(contains(wordJoiner)),
          reason: code);
    }
  });
}
